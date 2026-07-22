import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linguabridge/app.dart';
import 'package:linguabridge/core/prefs/app_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app renders foundation shell', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appPrefsProvider.overrideWithValue(AppPrefs(prefs))],
        child: const LinguaBridgeApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(
      find.text('Onboarding (W1-M0 Placeholder)'),
      findsOneWidget,
    );
  });
}
