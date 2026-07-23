import 'package:linguabridge/core/network/app_error.dart';
import 'package:linguabridge/features/conversation/application/conversation_phase.dart';
import 'package:linguabridge/services/languages/language_registry.dart';

enum Speaker { a, b }

enum FailedStep { transcribing, translating, synthesizing }

final class ConversationTurn {
  const ConversationTurn({
    required this.sourceLanguage,
    required this.targetLanguage,
    this.transcript,
    this.translation,
    this.audioId,
  });

  final Language sourceLanguage;
  final Language targetLanguage;
  final String? transcript;
  final String? translation;
  final String? audioId;

  ConversationTurn copyWith({
    Language? sourceLanguage,
    Language? targetLanguage,
    String? transcript,
    String? translation,
    String? audioId,
  }) {
    return ConversationTurn(
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      transcript: transcript ?? this.transcript,
      translation: translation ?? this.translation,
      audioId: audioId ?? this.audioId,
    );
  }
}

final class ConversationState {
  const ConversationState({
    required this.phase,
    required this.turns,
    required this.languageA,
    required this.languageB,
    this.activeSpeaker,
    this.pendingTurn,
    this.error,
    this.failedStep,
    this.amplitude = 0,
  });

  final ConversationPhase phase;
  final List<ConversationTurn> turns;
  final Language languageA;
  final Language languageB;
  final Speaker? activeSpeaker;
  final ConversationTurn? pendingTurn;
  final AppError? error;
  final FailedStep? failedStep;
  final double amplitude;

  ConversationTurn? get latestResolvedTurn {
    if (turns.isEmpty) {
      return null;
    }
    return turns.last;
  }

  ConversationState copyWith({
    ConversationPhase? phase,
    List<ConversationTurn>? turns,
    Language? languageA,
    Language? languageB,
    Speaker? activeSpeaker,
    bool clearActiveSpeaker = false,
    ConversationTurn? pendingTurn,
    bool clearPendingTurn = false,
    AppError? error,
    bool clearError = false,
    FailedStep? failedStep,
    bool clearFailedStep = false,
    double? amplitude,
  }) {
    return ConversationState(
      phase: phase ?? this.phase,
      turns: turns ?? this.turns,
      languageA: languageA ?? this.languageA,
      languageB: languageB ?? this.languageB,
      activeSpeaker: clearActiveSpeaker
          ? null
          : (activeSpeaker ?? this.activeSpeaker),
      pendingTurn: clearPendingTurn ? null : (pendingTurn ?? this.pendingTurn),
      error: clearError ? null : (error ?? this.error),
      failedStep: clearFailedStep ? null : (failedStep ?? this.failedStep),
      amplitude: amplitude ?? this.amplitude,
    );
  }
}

sealed class ConversationEvent {
  const ConversationEvent();
}

final class MicTapped extends ConversationEvent {
  const MicTapped(this.speaker);

  final Speaker speaker;
}

final class CancelTapped extends ConversationEvent {
  const CancelTapped();
}

final class ReplayTapped extends ConversationEvent {
  const ReplayTapped();
}

final class RetryTapped extends ConversationEvent {
  const RetryTapped();
}

final class SwapTapped extends ConversationEvent {
  const SwapTapped();
}

final class LanguageChanged extends ConversationEvent {
  const LanguageChanged({required this.speaker, required this.language});

  final Speaker speaker;
  final Language language;
}

final class AutoStopReached extends ConversationEvent {
  const AutoStopReached();
}

final class PermissionRevoked extends ConversationEvent {
  const PermissionRevoked();
}

final class PermissionGranted extends ConversationEvent {
  const PermissionGranted();
}

final class ConnectivityCheckFailed extends ConversationEvent {
  const ConnectivityCheckFailed();
}
