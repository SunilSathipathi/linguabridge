import 'package:flutter/material.dart';
import 'package:linguabridge/core/prefs/app_prefs.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_controller.g.dart';

class SettingsState {
  const SettingsState({
    required this.themeMode,
    required this.langA,
    required this.langB,
    required this.ttsSpeed,
  });

  final ThemeMode themeMode;
  final String langA;
  final String langB;
  final double ttsSpeed;

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? langA,
    String? langB,
    double? ttsSpeed,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      langA: langA ?? this.langA,
      langB: langB ?? this.langB,
      ttsSpeed: ttsSpeed ?? this.ttsSpeed,
    );
  }
}

@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  @override
  SettingsState build() {
    final AppPrefs prefs = ref.watch(appPrefsProvider);
    return SettingsState(
      themeMode: _themeModeFromKey(prefs.themeMode),
      langA: prefs.langA,
      langB: prefs.langB,
      ttsSpeed: prefs.ttsSpeed,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final AppPrefs prefs = ref.read(appPrefsProvider);
    await prefs.setThemeMode(_themeModeToKey(mode));
    state = state.copyWith(themeMode: mode);
  }

  ThemeMode _themeModeFromKey(String key) {
    switch (key) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeToKey(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
