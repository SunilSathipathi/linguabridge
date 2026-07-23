import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linguabridge/core/network/app_error.dart';
import 'package:linguabridge/features/conversation/application/conversation_phase.dart';
import 'package:linguabridge/features/conversation/application/conversation_state.dart';
import 'package:linguabridge/features/conversation/data/translation_repository.dart';
import 'package:linguabridge/services/audio/audio_player_service.dart';
import 'package:linguabridge/services/audio/audio_recorder_service.dart';
import 'package:linguabridge/services/languages/language_registry.dart';

final conversationControllerProvider =
    NotifierProvider<ConversationController, ConversationState>(
      ConversationController.new,
    );

class ConversationController extends Notifier<ConversationState> {
  static const Duration _recordingAutoStopDuration = Duration(seconds: 30);

  Timer? _autoStopTimer;
  StreamSubscription<double>? _amplitudeSubscription;
  String? _recordedAudioPath;
  int _runId = 0;

  TranslationRepository get _repository =>
      ref.read(translationRepositoryProvider);
  AudioPlayerService get _player => ref.read(audioPlayerServiceProvider);
  AudioRecorderService get _recorder => ref.read(audioRecorderServiceProvider);

  @override
  ConversationState build() {
    ref.onDispose(() {
      _autoStopTimer?.cancel();
      _amplitudeSubscription?.cancel();
      unawaited(_player.dispose());
      unawaited(_deleteRecordedAudioFile());
    });

    final List<Language> languages = ref
        .read(languageRegistryProvider)
        .supportedLanguages;

    final Language languageA = _pickLanguage(
      languages,
      preferredCode: 'te',
      fallbackIndex: 0,
    );
    final Language languageB = _pickLanguage(
      languages,
      preferredCode: 'ta',
      fallbackIndex: 1,
    );

    return ConversationState(
      phase: ConversationPhase.idle,
      turns: const <ConversationTurn>[],
      languageA: languageA,
      languageB: languageB,
    );
  }

  Future<void> onEvent(ConversationEvent event) async {
    switch (event) {
      case MicTapped():
        await _handleMicTapped(event.speaker);
        return;
      case CancelTapped():
        await _handleCancelTapped();
        return;
      case ReplayTapped():
        await _handleReplayTapped();
        return;
      case RetryTapped():
        await _handleRetryTapped();
        return;
      case SwapTapped():
        _handleSwapTapped();
        return;
      case LanguageChanged():
        _handleLanguageChanged(event.speaker, event.language);
        return;
      case AutoStopReached():
        await _handleAutoStopReached();
        return;
      case PermissionRevoked():
        _handlePermissionRevoked();
        return;
      case PermissionGranted():
        await _handlePermissionGranted();
        return;
      case ConnectivityCheckFailed():
        _handleConnectivityCheckFailed();
        return;
    }
  }

  Future<void> _handleMicTapped(Speaker tappedSpeaker) async {
    switch (state.phase) {
      case ConversationPhase.recording:
        if (state.activeSpeaker == tappedSpeaker) {
          await _stopRecordingAndRunPipeline();
        }
        return;
      case ConversationPhase.transcribing:
      case ConversationPhase.translating:
      case ConversationPhase.synthesizing:
        return;
      case ConversationPhase.permissionDenied:
        return;
      case ConversationPhase.idle:
      case ConversationPhase.speaking:
      case ConversationPhase.failure:
      case ConversationPhase.offline:
        await _startRecording(tappedSpeaker);
    }
  }

  Future<void> _handleCancelTapped() async {
    final bool isCancelable =
        state.phase == ConversationPhase.recording ||
        state.phase == ConversationPhase.transcribing ||
        state.phase == ConversationPhase.translating ||
        state.phase == ConversationPhase.synthesizing;

    if (!isCancelable) {
      return;
    }

    if (state.phase == ConversationPhase.recording) {
      await _cancelRecordingSafely();
    } else {
      await _deleteRecordedAudioFile();
    }

    _cancelInFlightWork();
    state = state.copyWith(
      phase: ConversationPhase.idle,
      clearActiveSpeaker: true,
      clearPendingTurn: true,
      clearError: true,
      clearFailedStep: true,
      amplitude: 0,
    );
  }

  Future<void> _handleReplayTapped() async {
    final ConversationTurn? turn = state.latestResolvedTurn;
    if (turn == null || turn.audioId == null) {
      return;
    }

    _cancelInFlightWork();
    final int runId = ++_runId;

    state = state.copyWith(
      phase: ConversationPhase.speaking,
      pendingTurn: turn,
      clearError: true,
      clearFailedStep: true,
      clearActiveSpeaker: true,
    );

    try {
      await _player.play(turn.audioId!);
    } catch (_) {
      // Playback failure should settle back to idle with replay available.
    }
    if (!_isActiveRun(runId)) {
      return;
    }

    state = state.copyWith(
      phase: ConversationPhase.idle,
      clearPendingTurn: true,
      clearError: true,
      clearFailedStep: true,
    );
  }

  Future<void> _handleRetryTapped() async {
    if (state.phase == ConversationPhase.offline) {
      state = state.copyWith(phase: ConversationPhase.idle, clearError: true);
      return;
    }

    if (state.phase != ConversationPhase.failure) {
      return;
    }

    final ConversationTurn? pendingTurn = state.pendingTurn;
    final FailedStep? failedStep = state.failedStep;
    if (pendingTurn == null || failedStep == null) {
      return;
    }

    _cancelInFlightWork();
    final int runId = ++_runId;
    switch (failedStep) {
      case FailedStep.transcribing:
        final String? audioFilePath = _recordedAudioPath;
        if (audioFilePath == null || audioFilePath.isEmpty) {
          _toFailure(
            FailedStep.transcribing,
            pendingTurn,
            const Unknown('Missing recorded audio for retry'),
          );
          return;
        }
        await _runTranscribing(
          runId,
          pendingTurn,
          audioFilePath: audioFilePath,
        );
        return;
      case FailedStep.translating:
        await _runTranslating(runId, pendingTurn);
        return;
      case FailedStep.synthesizing:
        await _runSynthesizing(runId, pendingTurn);
        return;
    }
  }

  void _handleSwapTapped() {
    if (!_isLanguageInteractionEnabled(state.phase)) {
      return;
    }

    state = state.copyWith(
      languageA: state.languageB,
      languageB: state.languageA,
    );
  }

  void _handleLanguageChanged(Speaker speaker, Language language) {
    if (!_isLanguageInteractionEnabled(state.phase)) {
      return;
    }

    final Language other = speaker == Speaker.a
        ? state.languageB
        : state.languageA;
    if (other.code == language.code) {
      _handleSwapTapped();
      return;
    }

    if (speaker == Speaker.a) {
      state = state.copyWith(languageA: language);
    } else {
      state = state.copyWith(languageB: language);
    }
  }

  Future<void> _handleAutoStopReached() async {
    if (state.phase == ConversationPhase.recording) {
      await _stopRecordingAndRunPipeline();
    }
  }

  void _handlePermissionRevoked() {
    _cancelInFlightWork();
    state = state.copyWith(
      phase: ConversationPhase.permissionDenied,
      clearActiveSpeaker: true,
      clearPendingTurn: true,
      clearError: true,
      clearFailedStep: true,
      amplitude: 0,
    );
  }

  Future<void> _handlePermissionGranted() async {
    if (state.phase != ConversationPhase.permissionDenied) {
      return;
    }

    final MicrophonePermissionState permission = await _recorder
        .requestPermission();
    if (permission == MicrophonePermissionState.granted) {
      state = state.copyWith(
        phase: ConversationPhase.idle,
        clearError: true,
        clearFailedStep: true,
      );
      return;
    }

    if (permission == MicrophonePermissionState.permanentlyDenied) {
      await _recorder.openPermissionSettings();
    }

    state = state.copyWith(
      phase: ConversationPhase.permissionDenied,
      clearError: true,
      clearFailedStep: true,
    );
  }

  void _handleConnectivityCheckFailed() {
    _cancelInFlightWork();
    state = state.copyWith(
      phase: ConversationPhase.offline,
      error: const Offline(),
      clearPendingTurn: true,
      clearFailedStep: true,
      clearActiveSpeaker: true,
      amplitude: 0,
    );
  }

  Future<void> _startRecording(Speaker speaker) async {
    _cancelInFlightWork();
    await _deleteRecordedAudioFile();

    final MicrophonePermissionState permission = await _recorder
        .currentPermission();
    if (permission != MicrophonePermissionState.granted) {
      final MicrophonePermissionState requested = await _recorder
          .requestPermission();
      if (requested != MicrophonePermissionState.granted) {
        if (requested == MicrophonePermissionState.permanentlyDenied) {
          await _recorder.openPermissionSettings();
        }
        _handlePermissionRevoked();
        return;
      }
    }

    state = state.copyWith(
      phase: ConversationPhase.recording,
      activeSpeaker: speaker,
      clearPendingTurn: true,
      clearError: true,
      clearFailedStep: true,
      amplitude: 0,
    );

    try {
      await _recorder.start();
    } catch (_) {
      _handlePermissionRevoked();
      return;
    }

    _autoStopTimer = Timer(_recordingAutoStopDuration, () {
      unawaited(onEvent(const AutoStopReached()));
    });

    _amplitudeSubscription = _recorder.amplitudeStream.listen((
      double amplitude,
    ) {
      if (state.phase != ConversationPhase.recording) {
        return;
      }

      state = state.copyWith(amplitude: amplitude);
    });
  }

  Future<void> _stopRecordingAndRunPipeline() async {
    final Speaker? speaker = state.activeSpeaker;
    if (speaker == null) {
      return;
    }

    final String? audioFilePath = await _stopRecordingSafely();
    if (audioFilePath == null || audioFilePath.isEmpty) {
      _toFailure(
        FailedStep.transcribing,
        _buildPendingTurnForSpeaker(speaker),
        const Unknown('No recorded audio available'),
      );
      return;
    }

    _recordedAudioPath = audioFilePath;

    final ConversationTurn pendingTurn = _buildPendingTurnForSpeaker(speaker);
    final int runId = ++_runId;
    await _runTranscribing(runId, pendingTurn, audioFilePath: audioFilePath);
  }

  Future<void> _runTranscribing(
    int runId,
    ConversationTurn turn, {
    required String audioFilePath,
  }) async {
    state = state.copyWith(
      phase: ConversationPhase.transcribing,
      pendingTurn: turn,
      clearError: true,
      clearFailedStep: true,
      amplitude: 0,
    );

    try {
      final String transcript = await _repository.transcribe(
        sourceLanguageCode: turn.sourceLanguage.code,
        audioFilePath: audioFilePath,
      );
      if (!_isActiveRun(runId)) {
        return;
      }

      await _deleteRecordedAudioFile();

      final ConversationTurn updatedTurn = turn.copyWith(
        transcript: transcript,
      );
      await _runTranslating(runId, updatedTurn);
    } on PipelineFailure catch (error) {
      if (!_isActiveRun(runId)) {
        return;
      }
      _toFailure(FailedStep.transcribing, turn, error.error);
    } catch (error) {
      if (!_isActiveRun(runId)) {
        return;
      }
      _toFailure(FailedStep.transcribing, turn, Unknown(error));
    }
  }

  Future<void> _runTranslating(int runId, ConversationTurn turn) async {
    state = state.copyWith(
      phase: ConversationPhase.translating,
      pendingTurn: turn,
      clearError: true,
      clearFailedStep: true,
    );

    try {
      final String translation = await _repository.translate(
        sourceText: turn.transcript ?? '',
        sourceLanguageCode: turn.sourceLanguage.code,
        targetLanguageCode: turn.targetLanguage.code,
      );
      if (!_isActiveRun(runId)) {
        return;
      }

      final ConversationTurn updatedTurn = turn.copyWith(
        translation: translation,
      );
      await _runSynthesizing(runId, updatedTurn);
    } on PipelineFailure catch (error) {
      if (!_isActiveRun(runId)) {
        return;
      }
      _toFailure(FailedStep.translating, turn, error.error);
    } catch (error) {
      if (!_isActiveRun(runId)) {
        return;
      }
      _toFailure(FailedStep.translating, turn, Unknown(error));
    }
  }

  Future<void> _runSynthesizing(int runId, ConversationTurn turn) async {
    state = state.copyWith(
      phase: ConversationPhase.synthesizing,
      pendingTurn: turn,
      clearError: true,
      clearFailedStep: true,
    );

    try {
      final String audioId = await _repository.synthesize(
        translatedText: turn.translation ?? '',
        targetLanguageCode: turn.targetLanguage.code,
      );
      if (!_isActiveRun(runId)) {
        return;
      }

      final ConversationTurn completedTurn = turn.copyWith(audioId: audioId);
      final List<ConversationTurn> updatedTurns = <ConversationTurn>[
        ...state.turns,
        completedTurn,
      ];

      state = state.copyWith(
        phase: ConversationPhase.speaking,
        turns: updatedTurns,
        pendingTurn: completedTurn,
        clearError: true,
        clearFailedStep: true,
      );

      try {
        await _player.play(audioId);
      } catch (_) {
        // Playback failure should not drop the resolved turn.
      }
      if (!_isActiveRun(runId)) {
        return;
      }

      state = state.copyWith(
        phase: ConversationPhase.idle,
        clearPendingTurn: true,
        clearActiveSpeaker: true,
        clearError: true,
        clearFailedStep: true,
        amplitude: 0,
      );
    } on PipelineFailure catch (error) {
      if (!_isActiveRun(runId)) {
        return;
      }
      _toFailure(FailedStep.synthesizing, turn, error.error);
    } catch (error) {
      if (!_isActiveRun(runId)) {
        return;
      }
      _toFailure(FailedStep.synthesizing, turn, Unknown(error));
    }
  }

  void _toFailure(
    FailedStep failedStep,
    ConversationTurn turn,
    AppError error,
  ) {
    state = state.copyWith(
      phase: ConversationPhase.failure,
      pendingTurn: turn,
      error: error,
      failedStep: failedStep,
      clearActiveSpeaker: true,
      amplitude: 0,
    );
  }

  ConversationTurn _buildPendingTurnForSpeaker(Speaker speaker) {
    final Language source = speaker == Speaker.a
        ? state.languageA
        : state.languageB;
    final Language target = speaker == Speaker.a
        ? state.languageB
        : state.languageA;
    return ConversationTurn(sourceLanguage: source, targetLanguage: target);
  }

  void _cancelInFlightWork() {
    _autoStopTimer?.cancel();
    _autoStopTimer = null;
    unawaited(_amplitudeSubscription?.cancel());
    _amplitudeSubscription = null;
    unawaited(_player.stop());
    _runId++;
  }

  Future<void> _cancelRecordingSafely() async {
    _autoStopTimer?.cancel();
    _autoStopTimer = null;
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    try {
      await _recorder.cancel();
    } catch (_) {
      // Ignore recorder shutdown errors during cancel.
    }

    await _deleteRecordedAudioFile();
  }

  Future<String?> _stopRecordingSafely() async {
    _autoStopTimer?.cancel();
    _autoStopTimer = null;
    await _amplitudeSubscription?.cancel();
    _amplitudeSubscription = null;

    try {
      return await _recorder.stop();
    } catch (_) {
      // Ignore recorder shutdown errors during stop.
      return null;
    }
  }

  Future<void> _deleteRecordedAudioFile() async {
    final String? path = _recordedAudioPath;
    if (path == null || path.isEmpty) {
      return;
    }

    _recordedAudioPath = null;
    try {
      await _recorder.delete(path);
    } catch (_) {
      // Best effort cleanup for temp audio files.
    }
  }

  bool _isActiveRun(int runId) => runId == _runId;

  bool _isLanguageInteractionEnabled(ConversationPhase phase) {
    return phase == ConversationPhase.idle ||
        phase == ConversationPhase.speaking ||
        phase == ConversationPhase.failure ||
        phase == ConversationPhase.offline ||
        phase == ConversationPhase.permissionDenied;
  }

  Language _pickLanguage(
    List<Language> languages, {
    required String preferredCode,
    required int fallbackIndex,
  }) {
    for (final Language language in languages) {
      if (language.code == preferredCode) {
        return language;
      }
    }

    final int safeIndex = fallbackIndex < 0
        ? 0
        : (fallbackIndex >= languages.length
              ? languages.length - 1
              : fallbackIndex);
    return languages[safeIndex];
  }
}
