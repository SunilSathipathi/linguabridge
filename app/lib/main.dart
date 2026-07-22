import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linguabridge/app.dart';
import 'package:linguabridge/core/prefs/app_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App entrypoint.
///
/// W1-M0 bootstrap only: initialize preferences and inject dependencies.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();
  final AppPrefs appPrefs = AppPrefs(sharedPreferences);

  runApp(
    ProviderScope(
      overrides: [appPrefsProvider.overrideWithValue(appPrefs)],
      child: const LinguaBridgeApp(),
    ),
  );
}
