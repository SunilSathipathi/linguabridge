import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linguabridge/core/theme/spacing.dart';
import 'package:linguabridge/features/conversation/presentation/widgets/language_dropdown.dart';
import 'package:linguabridge/features/settings/application/settings_controller.dart';
import 'package:linguabridge/services/languages/language_registry.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static const String routeName = 'settings';
  static const String routePath = '/settings';

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final List<Language> _languages = const <Language>[
    Language(code: 'te', nativeName: 'తెలుగు', englishName: 'Telugu'),
    Language(code: 'ta', nativeName: 'தமிழ்', englishName: 'Tamil'),
    Language(code: 'hi', nativeName: 'हिन्दी', englishName: 'Hindi'),
    Language(code: 'en', nativeName: 'English', englishName: 'English'),
  ];

  late Language _langA = _languages.first;
  late Language _langB = _languages[1];
  double _ttsSpeed = 1.0;

  @override
  Widget build(BuildContext context) {
    final SettingsState state = ref.watch(settingsControllerProvider);
    final bool wide = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
        ),
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: wide ? kSpaceXl : kSpaceLg,
                vertical: kSpaceXl,
              ),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(kSpaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text('Theme', style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: kSpaceMd),
                        SegmentedButton<ThemeMode>(
                          segments: const <ButtonSegment<ThemeMode>>[
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              label: Text('System'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              label: Text('Light'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                            ),
                          ],
                          selected: <ThemeMode>{state.themeMode},
                          onSelectionChanged: (Set<ThemeMode> selection) {
                            ref
                                .read(settingsControllerProvider.notifier)
                                .setThemeMode(selection.first);
                          },
                        ),
                        const SizedBox(height: kSpaceXl),
                        Text(
                          'Default Languages',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: kSpaceMd),
                        LanguageDropdown(
                          language: _langA,
                          otherSelected: _langB,
                          languages: _languages,
                          onSelect: (Language language) {
                            setState(() {
                              _langA = language;
                            });
                          },
                          onDuplicateSelect: () {
                            setState(() {
                              final Language temp = _langA;
                              _langA = _langB;
                              _langB = temp;
                            });
                          },
                        ),
                        const SizedBox(height: kSpaceMd),
                        LanguageDropdown(
                          language: _langB,
                          otherSelected: _langA,
                          languages: _languages,
                          onSelect: (Language language) {
                            setState(() {
                              _langB = language;
                            });
                          },
                          onDuplicateSelect: () {
                            setState(() {
                              final Language temp = _langA;
                              _langA = _langB;
                              _langB = temp;
                            });
                          },
                        ),
                        const SizedBox(height: kSpaceXl),
                        Text('TTS Speed', style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: kSpaceSm),
                        Text(
                          '${_ttsSpeed.toStringAsFixed(2)}x',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Slider(
                          value: _ttsSpeed,
                          min: 0.75,
                          max: 1.5,
                          divisions: 3,
                          onChanged: (double value) {
                            setState(() {
                              _ttsSpeed = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: kSpaceXl),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(kSpaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('About', style: Theme.of(context).textTheme.labelLarge),
                        const SizedBox(height: kSpaceMd),
                        Text(
                          'LinguaBridge translates live conversations between two people sharing one phone. Privacy-first defaults apply.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: kSpaceMd),
                        Text(
                          'Version 1.0.0+1',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
