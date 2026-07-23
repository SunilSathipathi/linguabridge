import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linguabridge/core/network/app_error.dart';
import 'package:linguabridge/core/theme/spacing.dart';
import 'package:linguabridge/features/conversation/application/conversation_controller.dart';
import 'package:linguabridge/features/conversation/application/conversation_state.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/cancel_control.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/conversation_ui_models.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/error_strip.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/language_dropdown.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/mic_button.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/progress_indicator.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/settings_icon_button.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/split_pane.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/turn_card.dart';
import 'package:linguabridge/features/settings/presentation/settings_screen.dart';
import 'package:linguabridge/services/languages/language_registry.dart';

class ConversationScreen extends ConsumerWidget {
  const ConversationScreen({super.key});

  static const String routeName = 'conversation';
  static const String routePath = '/conversation';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ConversationState state = ref.watch(conversationControllerProvider);
    final ConversationController controller = ref.read(
      conversationControllerProvider.notifier,
    );
    final List<Language> languages = ref
        .watch(languageRegistryProvider)
        .supportedLanguages;

    final bool interactionsEnabled = _isLanguageInteractionEnabled(state.phase);
    final TurnCardData? turnData = _toTurnCardData(state);

    return Scaffold(
      body: SafeArea(
        child: SplitPane(
          onSwap: () {
            if (interactionsEnabled) {
              controller.onEvent(const SwapTapped());
            }
          },
          childA: _ConversationHalf(
            speaker: Speaker.a,
            isRotated: true,
            paneBackground: Theme.of(context).colorScheme.surfaceContainerLow,
            language: state.languageA,
            otherLanguage: state.languageB,
            languages: languages,
            phase: state.phase,
            turnData: turnData,
            activeSpeaker: state.activeSpeaker,
            amplitude: state.activeSpeaker == Speaker.a ? state.amplitude : 0,
            controlsEnabled: interactionsEnabled,
            onLanguageSelected: (Language language) => controller.onEvent(
              LanguageChanged(speaker: Speaker.a, language: language),
            ),
            onDuplicateLanguage: () => controller.onEvent(const SwapTapped()),
            onSettingsTap: () {
              if (interactionsEnabled) {
                context.push(SettingsScreen.routePath);
              }
            },
            onMicTap: () => controller.onEvent(const MicTapped(Speaker.a)),
            onCancelTap: () => controller.onEvent(const CancelTapped()),
            onRetryTap: () => controller.onEvent(const RetryTapped()),
            onReplayTap: () => controller.onEvent(const ReplayTapped()),
            onPermissionActionTap: () =>
                controller.onEvent(const PermissionGranted()),
          ),
          childB: _ConversationHalf(
            speaker: Speaker.b,
            isRotated: false,
            paneBackground: Theme.of(context).colorScheme.surface,
            language: state.languageB,
            otherLanguage: state.languageA,
            languages: languages,
            phase: state.phase,
            turnData: turnData,
            activeSpeaker: state.activeSpeaker,
            amplitude: state.activeSpeaker == Speaker.b ? state.amplitude : 0,
            controlsEnabled: interactionsEnabled,
            onLanguageSelected: (Language language) => controller.onEvent(
              LanguageChanged(speaker: Speaker.b, language: language),
            ),
            onDuplicateLanguage: () => controller.onEvent(const SwapTapped()),
            onSettingsTap: () {
              if (interactionsEnabled) {
                context.push(SettingsScreen.routePath);
              }
            },
            onMicTap: () => controller.onEvent(const MicTapped(Speaker.b)),
            onCancelTap: () => controller.onEvent(const CancelTapped()),
            onRetryTap: () => controller.onEvent(const RetryTapped()),
            onReplayTap: () => controller.onEvent(const ReplayTapped()),
            onPermissionActionTap: () =>
                controller.onEvent(const PermissionGranted()),
          ),
        ),
      ),
    );
  }

  bool _isLanguageInteractionEnabled(ConversationPhase phase) {
    return phase == ConversationPhase.idle ||
        phase == ConversationPhase.speaking ||
        phase == ConversationPhase.failure ||
        phase == ConversationPhase.offline ||
        phase == ConversationPhase.permissionDenied;
  }

  TurnCardData? _toTurnCardData(ConversationState state) {
    final ConversationTurn? turn =
        state.pendingTurn ?? state.latestResolvedTurn;
    if (turn == null) {
      return null;
    }

    return TurnCardData(
      sourceLanguage: turn.sourceLanguage.englishName,
      targetLanguage: turn.targetLanguage.englishName,
      transcript: turn.transcript,
      translation: turn.translation,
      error:
          state.phase == ConversationPhase.failure ||
              state.phase == ConversationPhase.offline
          ? state.error
          : null,
    );
  }
}

class _ConversationHalf extends StatelessWidget {
  const _ConversationHalf({
    required this.speaker,
    required this.isRotated,
    required this.paneBackground,
    required this.language,
    required this.otherLanguage,
    required this.languages,
    required this.phase,
    required this.turnData,
    required this.activeSpeaker,
    required this.amplitude,
    required this.controlsEnabled,
    required this.onLanguageSelected,
    required this.onDuplicateLanguage,
    required this.onSettingsTap,
    required this.onMicTap,
    required this.onCancelTap,
    required this.onRetryTap,
    required this.onReplayTap,
    required this.onPermissionActionTap,
  });

  final Speaker speaker;
  final bool isRotated;
  final Color paneBackground;
  final Language language;
  final Language otherLanguage;
  final List<Language> languages;
  final ConversationPhase phase;
  final TurnCardData? turnData;
  final Speaker? activeSpeaker;
  final double amplitude;
  final bool controlsEnabled;
  final ValueChanged<Language> onLanguageSelected;
  final VoidCallback onDuplicateLanguage;
  final VoidCallback onSettingsTap;
  final VoidCallback onMicTap;
  final VoidCallback onCancelTap;
  final VoidCallback onRetryTap;
  final VoidCallback onReplayTap;
  final VoidCallback onPermissionActionTap;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      color: paneBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(kSpaceLg, kSpaceLg, kSpaceLg, 0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Opacity(
                    opacity: controlsEnabled ? 1 : 0.5,
                    child: AbsorbPointer(
                      absorbing: !controlsEnabled,
                      child: LanguageDropdown(
                        language: language,
                        otherSelected: otherLanguage,
                        languages: languages,
                        onSelect: onLanguageSelected,
                        onDuplicateSelect: onDuplicateLanguage,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: kSpaceMd),
                Opacity(
                  opacity: controlsEnabled ? 1 : 0.5,
                  child: AbsorbPointer(
                    absorbing: !controlsEnabled,
                    child: SettingsIconButton(onTap: onSettingsTap),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(kSpaceLg),
              child: turnData == null
                  ? _EmptyState(language: language)
                  : TurnCard(
                      turn: turnData!,
                      phase: phase,
                      onReplay: onReplayTap,
                      onRetry: onRetryTap,
                    ),
            ),
          ),
          if (phase == ConversationPhase.offline && turnData == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: kSpaceLg),
              child: ErrorStrip(error: const Offline(), onRetry: onRetryTap),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(kSpaceLg, 0, kSpaceLg, kSpaceMd),
            child: _HalfControls(
              phase: phase,
              speaker: speaker,
              activeSpeaker: activeSpeaker,
              amplitude: amplitude,
              language: language,
              onMicTap: onMicTap,
              onCancelTap: onCancelTap,
              onPermissionActionTap: onPermissionActionTap,
            ),
          ),
          PhaseProgressIndicator(phase: phase),
        ],
      ),
    );

    return isRotated ? RotatedBox(quarterTurns: 2, child: content) : content;
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.language});

  final Language language;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          language.nativeName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: kSpaceSm),
        Text('Tap to speak', style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}

class _HalfControls extends StatelessWidget {
  const _HalfControls({
    required this.phase,
    required this.speaker,
    required this.activeSpeaker,
    required this.amplitude,
    required this.language,
    required this.onMicTap,
    required this.onCancelTap,
    required this.onPermissionActionTap,
  });

  final ConversationPhase phase;
  final Speaker speaker;
  final Speaker? activeSpeaker;
  final double amplitude;
  final Language language;
  final VoidCallback onMicTap;
  final VoidCallback onCancelTap;
  final VoidCallback onPermissionActionTap;

  @override
  Widget build(BuildContext context) {
    if (phase == ConversationPhase.transcribing ||
        phase == ConversationPhase.translating ||
        phase == ConversationPhase.synthesizing) {
      return Align(
        alignment: Alignment.center,
        child: CancelControl(phase: phase, onCancel: onCancelTap),
      );
    }

    if (phase == ConversationPhase.permissionDenied) {
      return Column(
        children: <Widget>[
          Text(
            'Microphone access needed',
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: kSpaceSm),
          Text(
            'LinguaBridge needs the mic to hear and translate speech.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: kSpaceMd),
          FilledButton.tonal(
            onPressed: onPermissionActionTap,
            child: const Text('Enable in Settings'),
          ),
          const SizedBox(height: kSpaceMd),
          MicButton(
            phase: phase,
            languageName: language.englishName,
            disabled: false,
            onTap: onPermissionActionTap,
          ),
        ],
      );
    }

    final bool otherHalfRecording =
        phase == ConversationPhase.recording && activeSpeaker != speaker;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        MicButton(
          phase: phase,
          languageName: language.englishName,
          amplitude: amplitude,
          disabled: otherHalfRecording,
          onTap: otherHalfRecording ? null : onMicTap,
        ),
        const SizedBox(height: kSpaceSm),
        CancelControl(phase: phase, onCancel: onCancelTap),
      ],
    );
  }
}
