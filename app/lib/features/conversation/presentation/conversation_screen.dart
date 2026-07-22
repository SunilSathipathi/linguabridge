import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:linguabridge/core/theme/spacing.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/cancel_control.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/conversation_ui_models.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/language_dropdown.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/mic_button.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/progress_indicator.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/settings_icon_button.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/split_pane.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/turn_card.dart';
import 'package:linguabridge/features/settings/presentation/settings_screen.dart';
import 'package:linguabridge/services/languages/language_registry.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  static const String routeName = 'conversation';
  static const String routePath = '/conversation';

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final List<Language> _languages = const <Language>[
    Language(code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu'),
    Language(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
    Language(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    Language(code: 'en', nativeName: 'English', englishName: 'English'),
  ];

  late Language _langA = _languages.first;
  late Language _langB = _languages[1];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SplitPane(
          onSwap: _swapLanguages,
          childA: _ConversationHalf(
            isRotated: true,
            paneBackground: Theme.of(context).colorScheme.surfaceContainerLow,
            language: _langA,
            otherLanguage: _langB,
            languages: _languages,
            phase: ConversationPhase.recording,
            turnData: null,
            onLanguageSelected: (Language language) {
              setState(() {
                _langA = language;
              });
            },
            onDuplicateLanguage: _swapLanguages,
            onSettingsTap: () => context.push(SettingsScreen.routePath),
          ),
          childB: _ConversationHalf(
            isRotated: false,
            paneBackground: Theme.of(context).colorScheme.surface,
            language: _langB,
            otherLanguage: _langA,
            languages: _languages,
            phase: ConversationPhase.speaking,
            turnData: TurnCardData(
              sourceLanguage: _langB.englishName,
              targetLanguage: _langA.englishName,
              transcript: 'வணக்கம், நீங்கள் எப்படி இருக்கிறீர்கள்?',
              translation: 'నమస్కారం, మీరు ఎలా ఉన్నారు?',
            ),
            onLanguageSelected: (Language language) {
              setState(() {
                _langB = language;
              });
            },
            onDuplicateLanguage: _swapLanguages,
            onSettingsTap: () => context.push(SettingsScreen.routePath),
          ),
        ),
      ),
    );
  }

  void _swapLanguages() {
    setState(() {
      final Language temp = _langA;
      _langA = _langB;
      _langB = temp;
    });
  }
}

class _ConversationHalf extends StatelessWidget {
  const _ConversationHalf({
    required this.isRotated,
    required this.paneBackground,
    required this.language,
    required this.otherLanguage,
    required this.languages,
    required this.phase,
    required this.turnData,
    required this.onLanguageSelected,
    required this.onDuplicateLanguage,
    required this.onSettingsTap,
  });

  final bool isRotated;
  final Color paneBackground;
  final Language language;
  final Language otherLanguage;
  final List<Language> languages;
  final ConversationPhase phase;
  final TurnCardData? turnData;
  final ValueChanged<Language> onLanguageSelected;
  final VoidCallback onDuplicateLanguage;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      color: paneBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Fixed header — never scrolled away.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              kSpaceLg, kSpaceLg, kSpaceLg, 0,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: LanguageDropdown(
                    language: language,
                    otherSelected: otherLanguage,
                    languages: languages,
                    onSelect: onLanguageSelected,
                    onDuplicateSelect: onDuplicateLanguage,
                  ),
                ),
                const SizedBox(width: kSpaceMd),
                SettingsIconButton(onTap: onSettingsTap),
              ],
            ),
          ),
          // Scrollable body — card/empty-state scroll freely inside.
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(kSpaceLg),
              child: turnData == null
                  ? _EmptyState(language: language, phase: phase)
                  : TurnCard(
                      turn: turnData!,
                      phase: phase,
                      onReplay: () {},
                      onRetry: () {},
                    ),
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
  const _EmptyState({required this.language, required this.phase});

  final Language language;
  final ConversationPhase phase;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        MicButton(
          phase: phase,
          languageName: language.englishName,
          amplitude: 0.7,
          disabled: false,
          onTap: () {},
        ),
        const SizedBox(height: kSpaceXl),
        Text(language.nativeName, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: kSpaceSm),
        Text('Tap to speak', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: kSpaceMd),
        CancelControl(phase: phase, onCancel: () {}),
      ],
    );
  }
}
