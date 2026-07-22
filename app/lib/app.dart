import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:linguabridge/core/router/app_router.dart';
import 'package:linguabridge/core/theme/app_theme.dart';
import 'package:linguabridge/features/settings/application/settings_controller.dart';

/// Root app shell that wires global theme and router configuration.
class LinguaBridgeApp extends ConsumerWidget {
  const LinguaBridgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SettingsState settingsState = ref.watch(settingsControllerProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'LinguaBridge',
      theme: lightTheme(),
      darkTheme: darkTheme(),
      themeMode: settingsState.themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
