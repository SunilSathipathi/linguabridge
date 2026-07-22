import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_prefs.g.dart';

@Riverpod(keepAlive: true)
AppPrefs appPrefs(Ref ref) {
  throw UnimplementedError(
    'appPrefsProvider must be overridden in app bootstrap.',
  );
}

class AppPrefs {
  AppPrefs(this._sharedPreferences);

  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String langAKey = 'lang_a';
  static const String langBKey = 'lang_b';
  static const String themeModeKey = 'theme_mode';
  static const String ttsSpeedKey = 'tts_speed';

  final SharedPreferences _sharedPreferences;

  bool get onboardingComplete {
    return _sharedPreferences.getBool(onboardingCompleteKey) ?? false;
  }

  Future<bool> setOnboardingComplete(bool value) {
    return _sharedPreferences.setBool(onboardingCompleteKey, value);
  }

  String get langA {
    return _sharedPreferences.getString(langAKey) ?? 'te';
  }

  Future<bool> setLangA(String value) {
    return _sharedPreferences.setString(langAKey, value);
  }

  String get langB {
    return _sharedPreferences.getString(langBKey) ?? 'ta';
  }

  Future<bool> setLangB(String value) {
    return _sharedPreferences.setString(langBKey, value);
  }

  String get themeMode {
    return _sharedPreferences.getString(themeModeKey) ?? 'system';
  }

  Future<bool> setThemeMode(String value) {
    return _sharedPreferences.setString(themeModeKey, value);
  }

  double get ttsSpeed {
    return _sharedPreferences.getDouble(ttsSpeedKey) ?? 1.0;
  }

  Future<bool> setTtsSpeed(double value) {
    return _sharedPreferences.setDouble(ttsSpeedKey, value);
  }
}
