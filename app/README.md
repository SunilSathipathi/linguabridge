# LinguaBridge App (Flutter)

This folder contains the Flutter Android application for LinguaBridge.

## Current Milestone

- `W1-M0` foundation only
- Material 3 app shell
- Riverpod-based dependency injection and configuration
- GoRouter navigation with placeholder screens
- Dio networking foundation
- SharedPreferences settings/prefs wrapper

## Architecture (W1-M0)

The app follows the documented feature-first structure:

- `lib/main.dart`: bootstrap only (`ProviderScope`, prefs initialization)
- `lib/app.dart`: `MaterialApp.router` setup and global theme wiring
- `lib/core`: cross-cutting config, theme, router, prefs, network primitives
- `lib/features`: onboarding, conversation, settings (UI placeholders in M0)
- `lib/services`: API/audio/language service boundaries

## Out of Scope in W1-M0

The following are intentionally deferred to later milestones:

- Speech recording and playback implementation
- Translation pipeline orchestration
- Sarvam API integration
- Cloudflare Worker integration
- Conversation phase machine behavior

## Local Commands

Run from the `app` folder:

```bash
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run
```

## Notes for Next Milestones

- `TODO(W1-M1)` markers identify UI and interaction work.
- `TODO(W2-M2)` markers identify Worker + API integration points.
- `TODO(W2-M3)` markers identify audio/pipeline integration points.
