import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linguabridge/features/settings/application/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const String routeName = 'settings';
  static const String routePath = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SettingsState state = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings (W1-M0 Placeholder)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Theme mode placeholder (real settings UX is W1-M1).'),
            const SizedBox(height: 12),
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
            const SizedBox(height: 12),
            const Text(
              'TODO(W1-M1): Implement full settings screen sections and '
              'controls from screen specs.',
            ),
          ],
        ),
      ),
    );
  }
}
