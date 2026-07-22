import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:linguabridge/core/prefs/app_prefs.dart';
import 'package:linguabridge/features/conversation/presentation/conversation_screen.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static const String routeName = 'onboarding';
  static const String routePath = '/onboarding';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding (W1-M0 Placeholder)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'This is a placeholder onboarding screen for Milestone W1-M0.',
            ),
            const SizedBox(height: 12),
            const Text(
              'TODO(W1-M1): Implement the 4-step onboarding flow from '
              'screen specifications.',
            ),
            const Spacer(),
            FilledButton(
              onPressed: () async {
                final AppPrefs prefs = ref.read(appPrefsProvider);
                await prefs.setOnboardingComplete(true);
                if (!context.mounted) {
                  return;
                }
                context.go(ConversationScreen.routePath);
              },
              child: const Text('Complete Placeholder Onboarding'),
            ),
          ],
        ),
      ),
    );
  }
}
