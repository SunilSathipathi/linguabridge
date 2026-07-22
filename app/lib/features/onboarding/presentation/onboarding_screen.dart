import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linguabridge/core/prefs/app_prefs.dart';
import 'package:linguabridge/core/theme/spacing.dart';
import 'package:linguabridge/features/conversation/presentation/conversation_screen.dart';
import 'package:linguabridge/services/languages/language_registry.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const String routeName = 'onboarding';
  static const String routePath = '/onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _search = '';
  bool _permissionGranted = false;

  final List<Language> _languages = const <Language>[
    Language(code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu'),
    Language(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
    Language(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    Language(code: 'en', nativeName: 'English', englishName: 'English'),
  ];

  Language? _langA;
  Language? _langB;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool wide = MediaQuery.of(context).size.width >= 600;
    final _StepContent content = _contentForStep();

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? kSpaceXl : kSpaceLg,
                vertical: kSpaceXl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _OnboardingStepIndicator(currentStep: _step),
                  const SizedBox(height: kSpaceXxl),
                  Text(
                    content.kicker.toUpperCase(),
                    style: textTheme.labelMedium,
                  ),
                  const SizedBox(height: kSpaceSm),
                  Text(content.title, style: textTheme.headlineMedium),
                  const SizedBox(height: kSpaceMd),
                  Text(content.body, style: textTheme.bodyLarge),
                  const SizedBox(height: kSpaceXxl),
                  Expanded(child: content.content),
                  if (content.bottomAction != null) ...<Widget>[
                    const SizedBox(height: kSpaceHuge),
                    content.bottomAction!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _StepContent _contentForStep() {
    switch (_step) {
      case 0:
        return _StepContent(
          kicker: 'Choose',
          title: 'Language A',
          body:
              'Full-screen searchable list, native script over English. This becomes the top rotated pane.',
          content: _buildLanguageList(
            selected: _langA,
            onSelect: (Language language) {
              setState(() {
                _langA = language;
                _step = 1;
              });
            },
          ),
        );
      case 1:
        return _StepContent(
          kicker: 'Choose',
          title: 'Language B',
          body:
              'Select the second language. Choosing Language A swaps A and B instead of duplicating.',
          content: _buildLanguageList(
            selected: _langB,
            onSelect: (Language language) {
              setState(() {
                if (_langA != null && language.code == _langA!.code) {
                  _langB = _langA;
                  _langA = language;
                } else {
                  _langB = language;
                }
                _step = 2;
              });
            },
          ),
        );
      case 2:
        return _StepContent(
          kicker: 'Allow',
          title: 'Microphone',
          body: 'LinguaBridge needs the mic to hear and translate speech.',
          content: _permissionGranted
              ? const SizedBox.shrink()
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.mic_off_rounded,
                        size: 40,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: kSpaceLg),
                    Text(
                      'Microphone access needed',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: kSpaceMd),
                    FilledButton.tonal(
                      onPressed: () {
                        setState(() {
                          _permissionGranted = true;
                        });
                      },
                      child: const Text('Enable in Settings'),
                    ),
                  ],
                ),
          bottomAction: FilledButton(
            onPressed: _permissionGranted
                ? () {
                    setState(() {
                      _step = 3;
                    });
                  }
                : null,
            child: const Text('Continue'),
          ),
        );
      default:
        final String pair = '${_langA?.englishName ?? 'Telugu'} ↔ '
            '${_langB?.englishName ?? 'Tamil'}';
        return _StepContent(
          kicker: 'Go',
          title: 'Start Talking',
          body: 'Your selected language pair is ready: $pair',
          content: const SizedBox.shrink(),
          bottomAction: FilledButton(
            onPressed: () async {
              final AppPrefs prefs = ref.read(appPrefsProvider);
              await prefs.setOnboardingComplete(true);
              await prefs.setLangA(_langA?.code ?? 'te');
              await prefs.setLangB(_langB?.code ?? 'ta');
              if (!mounted) {
                return;
              }
              context.go(ConversationScreen.routePath);
            },
            child: const Text('Start Talking'),
          ),
        );
    }
  }

  Widget _buildLanguageList({
    required Language? selected,
    required ValueChanged<Language> onSelect,
  }) {
    final List<Language> filtered = _languages.where((Language language) {
      final String q = _search.toLowerCase();
      return language.nativeName.toLowerCase().contains(q) ||
          language.englishName.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: <Widget>[
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search languages',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: (String value) {
            setState(() {
              _search = value;
            });
          },
        ),
        const SizedBox(height: kSpaceMd),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No languages found',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Language item = filtered[index];
                    final bool isSelected = selected?.code == item.code;
                    return ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: kSpaceLg,
                        vertical: kSpaceMd,
                      ),
                      leading: isSelected
                          ? Icon(
                              Icons.check_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : const SizedBox(width: 24),
                      title: Text(
                        item.nativeName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      subtitle: Text(
                        item.englishName,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      onTap: () => onSelect(item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _OnboardingStepIndicator extends StatelessWidget {
  const _OnboardingStepIndicator({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(4, (int index) {
        final bool active = index == currentStep;
        return Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: kSpaceXs),
          decoration: BoxDecoration(
            color: active ? colorScheme.primary : colorScheme.outlineVariant,
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

class _StepContent {
  const _StepContent({
    required this.kicker,
    required this.title,
    required this.body,
    required this.content,
    this.bottomAction,
  });

  final String kicker;
  final String title;
  final String body;
  final Widget content;
  final Widget? bottomAction;
}
