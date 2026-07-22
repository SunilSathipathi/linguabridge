# linguabridge

LinguaBridge is a two-person, one-device conversation translator product.

This repository contains:

- app: Flutter Android application
- docs: Product, architecture, design, and UX source-of-truth documents
- worker: Cloudflare Worker workspace for secure API proxy (future milestones)
- LICENSE: Project license assets

## Current Implementation Status

The Flutter app is currently at Milestone W1-M0:

- Production-ready foundation and project structure
- Material 3 theme system
- Riverpod dependency injection setup
- GoRouter routing setup
- Dio network client foundation
- SharedPreferences wrapper
- Placeholder screens for Splash, Onboarding, Conversation, and Settings

No speech, translation, TTS, Worker routing, or conversation pipeline logic is implemented yet.

## Source of Truth Documents

Refer to docs/Product for architecture and delivery constraints:

- PRODUCT_PRINCIPLES.md
- USER_STORIES.md
- DESIGN_SYSTEM.md
- SCREEN_SPECIFICATIONS.md
- COMPONENT_SPECIFICATIONS.md
- STATE_MACHINE.md
- AI_IMPLEMENTATION_GUIDE.md
- linguabridge-plan.md

## Quick Start

```bash
cd app
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run
```
