import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:linguabridge/features/conversation/presentation/conversation_screen.dart';
import 'package:linguabridge/features/onboarding/presentation/onboarding_screen.dart';
import 'package:linguabridge/features/onboarding/presentation/splash_screen.dart';
import 'package:linguabridge/features/settings/presentation/settings_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Global router for app-level navigation.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: SplashScreen.routePath,
    routes: <RouteBase>[
      GoRoute(
        path: SplashScreen.routePath,
        name: SplashScreen.routeName,
        builder: (BuildContext context, GoRouterState state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: OnboardingScreen.routePath,
        name: OnboardingScreen.routeName,
        builder: (BuildContext context, GoRouterState state) {
          return const OnboardingScreen();
        },
      ),
      GoRoute(
        path: ConversationScreen.routePath,
        name: ConversationScreen.routeName,
        builder: (BuildContext context, GoRouterState state) {
          return const ConversationScreen();
        },
      ),
      GoRoute(
        path: SettingsScreen.routePath,
        name: SettingsScreen.routeName,
        builder: (BuildContext context, GoRouterState state) {
          return const SettingsScreen();
        },
      ),
    ],
  );
}
