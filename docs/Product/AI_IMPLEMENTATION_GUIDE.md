# AI IMPLEMENTATION GUIDE — LinguaBridge

**For GitHub Copilot and AI-assisted development.**
This document is the coding constitution. Read it before writing any code. Violations are bugs.

---

## Architecture Summary

LinguaBridge is a Flutter Android app for real-time face-to-face conversation translation. Two people share one phone — a split screen with each half showing one language. Speech is recorded, sent to a Cloudflare Worker proxy (which holds the Sarvam AI key), and returns as translated text + TTS audio.

```
Presentation → Application → Data → Services → Worker → Sarvam AI
```

Dependencies point strictly downward. The Worker is a pass-through with secrets, not business logic.

### Key Architectural Decisions
- **No database in v1.** `shared_preferences` only. Drift arrives in v1.1 with history.
- **No login.** No account. No auth tokens.
- **No API key on device.** All Sarvam calls go through the Cloudflare Worker.
- **One state solution:** Riverpod. No BLoC, no ChangeNotifier, no raw streams.
- **One HTTP client:** Dio. No `http` package.
- **Feature-first folder structure.** One feature = one folder with `application/`, `data/`, `presentation/`.
- **ConversationService abstraction:** v1 = `SplitScreenSession` (local). v2 = `PairedDeviceSession` (networked). The interface is ~20 lines; everything else stays the same.

---

## Folder Structure

```
lib/
├── main.dart                       # bootstrap only — ProviderScope, runApp
├── app.dart                        # MaterialApp.router + theme
│
├── core/
│   ├── config/env.dart             # Worker base URL (no secrets)
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── app_error.dart          # sealed error types
│   │   └── retry_interceptor.dart
│   ├── router/app_router.dart      # GoRouter config
│   ├── theme/
│   │   ├── app_theme.dart          # ThemeData builder
│   │   ├── colors.dart             # ColorScheme.fromSeed
│   │   ├── typography.dart         # TextTheme with Noto Sans
│   │   └── spacing.dart            # Spacing constants
│   └── prefs/app_prefs.dart        # shared_preferences wrapper
│
├── features/
│   ├── onboarding/
│   │   └── presentation/           # 4-step flow
│   ├── conversation/
│   │   ├── application/
│   │   │   ├── conversation_controller.dart  # phase machine
│   │   │   └── conversation_service.dart
│   │   ├── data/
│   │   │   └── translation_repository.dart
│   │   └── presentation/
│   │       ├── conversation_screen.dart
│   │       └── widgets/
│   │           ├── split_pane.dart
│   │           ├── mic_button.dart
│   │           ├── turn_card.dart
│   │           ├── language_dropdown.dart
│   │           ├── replay_button.dart
│   │           ├── swap_button.dart
│   │           ├── cancel_control.dart
│   │           ├── error_strip.dart
│   │           └── amplitude_ring.dart
│   └── settings/
│       ├── application/settings_controller.dart
│       └── presentation/
│
├── services/
│   ├── api/lingua_api.dart         # Dio → Worker: /stt /translate /tts
│   ├── audio/
│   │   ├── audio_recorder_service.dart
│   │   └── audio_player_service.dart
│   └── languages/language_registry.dart
│
worker/                             # Cloudflare Worker (TypeScript)
├── src/index.ts
├── src/rate_limit.ts
└── wrangler.toml
```

### Rules
- Every file lives in exactly one of `core/`, `features/`, `services/`, or `worker/`.
- Never import `features/conversation/` from `features/settings/` or vice versa. Cross-feature data flows through `core/` or providers.
- `main.dart` is bootstrap only — no logic, no widgets beyond `ProviderScope` + `App`.

---

## Riverpod Conventions

### Provider Types
| Use case | Provider type |
|---|---|
| Singletons (Dio, AudioRecorder, AudioPlayer) | `Provider` |
| AppPrefs (initialized in bootstrap) | `Provider` |
| Settings state | `Notifier<Settings>` |
| Selected languages | `Notifier<(LangA, LangB)>` |
| Conversation state | `Notifier<ConversationState>` — `autoDispose` |
| ConversationService | `Provider<ConversationService>` |

### Rules
- Use `riverpod_annotation` + code generation (`@riverpod`) for all providers.
- Never use `StateProvider` — use `Notifier` instead.
- Never use `StreamProvider` for UI state — Riverpod notifiers are the one way.
- Providers that own resources (audio, recording) must clean up in `ref.onDispose`.
- `autoDispose` on conversation-scoped providers so navigating away releases resources.
- Never read a provider inside `build()` without `ref.watch` — no `ref.read` in build methods.
- `ref.read` only inside callbacks (onTap, lifecycle methods).

---

## Material 3 Rules

### Theme
- `useMaterial3: true` — always.
- `ColorScheme.fromSeed(seedColor: Color(0xFFE86A33))` for both light and dark.
- Never hardcode a color hex in a widget. Use `Theme.of(context).colorScheme.role`.
- Optional Android 12+ dynamic color via Settings toggle (overrides seed).

### Typography
- Base: **Noto Sans** for Latin/UI chrome.
- Indic: **Noto Sans [Script]** per detected language (Tamil, Telugu, Devanagari, etc.).
- Never fall back to system font for Indic text. Bundle the correct variant.
- Minimum on-screen text: `bodyLarge` (18 sp). Nothing smaller in the conversation flow.

### Components
- Only M3 component variants: `FilledButton`, `FilledButton.tonal`, `TextButton`, `IconButton`.
- One primary (filled) action per screen — never two competing filled buttons.
- All buttons: min height **56 dp** `[P4]`.
- Pressed: 8% state-layer overlay + ripple.
- Disabled: 38% opacity, no elevation.

### Elevation
- Tonal surface elevation (surface tint), not heavy shadows.
- Level 0 (screen bg), 1 (card resting), 2 (card speaking / mic), 3 (sheets).

### Shape
- `radius.sm` = 8, `radius.md` = 16, `radius.lg` = 24, `radius.pill` = 999, `radius.circle` = 50%.
- Turn card: `radius.md` (16). Buttons: `radius.pill`. Mic: `radius.circle`.

---

## Theme Rules

### File: `core/theme/app_theme.dart`
- Exports `lightTheme()` and `darkTheme()` — both from `fromSeed`.
- All component themes defined here: `ElevatedButtonTheme`, `CardTheme`, `BottomSheetTheme`, etc.
- Widgets read `Theme.of(context)` — never construct theme data locally.

### File: `core/theme/colors.dart`
- Exports `lightColorScheme` and `darkColorScheme`.
- The seed is a constant: `const kSeedColor = Color(0xFFE86A33)`.

### File: `core/theme/typography.dart`
- Defines the `TextTheme` with Noto Sans + Indic variants.
- Exports helper: `indicFontFamily(String bcp47)` → returns the correct Noto Sans variant.

### File: `core/theme/spacing.dart`
- Constants only: `kSpaceXs = 4.0`, `kSpaceSm = 8.0`, ..., `kSpaceHuge = 48.0`.
- Never use magic numbers for spacing. Always reference these constants.

---

## Widget Rules

### Naming
- One widget per file. File name = `snake_case` of widget name.
- Widget class = `PascalCase`. `MicButton`, `TurnCard`, `SplitPane`.
- Private helper widgets: prefix with `_`. `_AmplitudeRing`, `_SourceBlock`.

### Construction
- Stateless when possible. Use `ConsumerWidget` to read providers.
- Stateful only when widget-local animation or gesture state is needed.
- Never put business logic in widgets. That belongs in notifiers/controllers.
- Widget constructors: `const` when possible. Always specify `Key? key`.

### Sizing
- Mic button: **88 dp**. Never smaller.
- All tap targets: **≥ 56 dp** (icon buttons: 48 dp visual + padding for 56 dp hit area).
- Turn card max-width: 320 dp (phone), 420 dp (tablet).

### Text
- Always use `Theme.of(context).textTheme.roleName` — never construct `TextStyle` with hardcoded sizes.
- Indic text: set `fontFamily` from the language registry per language.
- Never truncate turn card text. Card grows vertically.

---

## Naming Conventions

| Entity | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `mic_button.dart`, `app_theme.dart` |
| Classes | `PascalCase` | `MicButton`, `ConversationController` |
| Variables / functions | `camelCase` | `selectedLanguage`, `startRecording()` |
| Constants | `kPascalCase` | `kSeedColor`, `kSpaceLg` |
| Providers | `camelCase` + `Provider` suffix | `conversationControllerProvider` |
| Enums | `PascalCase` enum, `camelCase` values | `ConversationPhase.recording` |
| Private members | `_camelCase` | `_animController`, `_buildCard()` |
| Test files | `*_test.dart` | `mic_button_test.dart` |
| BCP-47 language codes | lowercase with hyphen | `te`, `ta`, `hi`, `en` |

---

## Coding Standards

### Dart
- Dart 3+ with null safety. No `!` operator unless the invariant is documented.
- Use `sealed class` for `AppError` and other union types.
- Use `freezed` for immutable state classes (`ConversationState`, `Turn`, DTOs).
- Pattern matching on sealed classes — exhaustive `switch`, no default catch-all.
- No dynamic types. No `as` casts without a type check. No `late` unless absolutely necessary.

### Style
- Follow `flutter_lints` (the strict rule set).
- Max line length: 80 characters.
- Trailing commas on all argument lists (for consistent formatting).
- `const` constructors wherever possible.
- Sort imports: dart → flutter → packages → project (relative).

### Comments
- Doc comments (`///`) on all public APIs.
- No commented-out code. Delete it; git has history.
- No TODO without a linked issue or US-XXX reference.

---

## File Size Limits

**Every hand-written file must be under 300 lines.** Enforced in CI `[P14]`.

If a file approaches 300 lines:
1. Extract a private helper widget into its own file.
2. Extract a utility function into a helper file.
3. Break a large notifier into smaller, composed notifiers.

Never work around this by removing blank lines or cramming logic. The limit exists to keep files readable and focused.

---

## State Management Rules

### The Phase Machine
The conversation controller owns a single `ConversationPhase` enum:

```
idle → recording(amplitude) → transcribing → translating(sourceText)
     → synthesizing(source, translated) → speaking(turn) → idle
     ↘ failure(AppError, retryable)
```

- `ConversationState = (phase, turns, activeSpeaker)`.
- Every phase transition is a pure function → trivially unit-testable.
- The TurnCard renders **directly from the phase**. No separate "loading" boolean.
- One turn at a time per half. No concurrent pipelines.

### Rules
- State flows one direction: Controller → UI. UI sends events (callbacks), never mutates state.
- Never store derived state. Compute in `build()` or in the notifier's getters.
- `activeSpeaker` tracks which half (A or B) is currently recording/translating. Only one at a time.
- In-memory turn list: `List<Turn>` in the controller. Closing the app clears it. Persistence is v1.1.
- Settings state: separate `SettingsNotifier`. Reads/writes `AppPrefs`. Applied immediately.

---

## Error Handling Rules

### Sealed Error Type
```
sealed class AppError {
  Offline()
  Timeout()
  RateLimited()
  ServerError(int statusCode, String? message)
  UnsupportedLanguage(String langCode)
  Unknown(Object error)
}
```

### Rules
- `DioException` → `AppError` conversion happens in `TranslationRepository`. Widgets never see Dio types.
- Every error is mapped to a user-facing message. No raw exception text. No stack traces `[P12]`.
- One silent auto-retry on transient failures (timeout, 5xx) before exposing error.
- Retry re-runs the **failed step only**, not the whole pipeline.
- Offline detected pre-flight via `connectivity_plus` → distinct `Offline` error → "You're offline" `[US-009]`.
- Rate limit from Worker → `RateLimited` → "Please wait a moment" `[US-010]`.
- All error messages are localized to the user's app language.

### CancelToken
- One `CancelToken` per pipeline run.
- Cancel aborts the in-flight HTTP request immediately.
- After cancel: delete temp audio, discard partial turn, return to `idle`.
- Never reuse a cancelled `CancelToken`.

---

## Testing Expectations

### Unit Tests
- `ConversationController`: test every phase transition, cancel, retry, error mapping.
- `TranslationRepository`: test `DioException` → `AppError` mapping.
- `AppPrefs`: test read/write/defaults.
- `LanguageRegistry`: test search, swap guard, BCP-47 lookup.

### Widget Tests
- `MicButton`: test all four visual states (idle, recording, disabled, permissionDenied).
- `TurnCard`: test progressive reveal (shimmer → text per phase).
- `SplitPane`: test portrait vs landscape axis.
- `LanguageDropdown`: test sheet open/close, search, selection, swap guard.
- `CancelControl`: test visibility per phase, tap callback.
- `ErrorStrip`: test all error types render correct icon + message.

### Integration Tests
- Full pipeline: record → STT → translate → TTS → playback (against `FakeTranslationRepository`).
- Onboarding: complete all 4 steps → land on Conversation.
- Cancel: start recording → cancel → verify idle state.
- Error + retry: inject failure → verify error strip → tap retry → verify recovery.

### What NOT to Test
- Don't test Flutter framework internals (MaterialApp renders, GoRouter navigates).
- Don't test third-party packages (Dio makes HTTP calls, Riverpod provides state).
- Don't test the Cloudflare Worker in Dart tests — Worker has its own test suite.

---

## Implementation Order

| Phase | Milestone | What to Build | Exit Criteria |
|---|---|---|---|
| 1 | **W1·M0** Skeleton (1 day) | Project setup, lints, CI, GoRouter, theme system (`app_theme.dart`, `colors.dart`, `typography.dart`, `spacing.dart`) | App runs, navigates splash → conversation → settings, both themes work. |
| 2 | **W1·M1** Full UI with fake data (4 days) | All screens, all widgets, `FakeTranslationRepository` with canned turns + realistic delays. Phase machine. | App looks and feels finished. Phase machine widget-tested. Every state visible. |
| 3 | **W2·M2** Worker + Sarvam (2–3 days) | Cloudflare Worker (3 routes, secrets, rate limit), `LinguaApi`, error mapping. | Real text → real translated audio via Worker. |
| 4 | **W2·M3** Speech pipeline (2–3 days) | `AudioRecorderService`, permissions, `AudioPlayerService`, swap fake repo for real. | Speak → hear translation. Cancellable. Airplane-mode-safe. |
| 5 | **W3·M4** Polish & hardening (3–4 days) | Error/empty states, accessibility audit, app icon/splash, R8/signing, size audit, low-end + 3G testing matrix. | Signed release AAB, crash-free on test matrix. |
| 6 | **W3·M5** Closed beta | Play internal track. | Go/no-go for v1.0. |

### Critical Path
`Theme system → SplitPane → MicButton → TurnCard → Phase machine → FakeRepo → Worker → Real pipeline`

---

## Milestone Mapping

| Milestone | User Stories Covered |
|---|---|
| W1·M0 | — (infrastructure only) |
| W1·M1 | US-001, US-002, US-003 (UI), US-005 (UI), US-007 (UI), US-008, US-011, US-012 |
| W2·M2 | US-006 (backend), US-009 (backend), US-010 (backend) |
| W2·M3 | US-003 (real), US-004, US-005 (real), US-006 (real) |
| W3·M4 | US-009 (polish), US-010 (polish), all accessibility |
| W3·M5 | All — regression on everything |

---

## User Story Mapping

| User Story | Primary Files | Components |
|---|---|---|
| US-001 | `language_dropdown.dart`, `language_registry.dart` | LanguageTrigger, LanguagePickerSheet |
| US-002 | `swap_button.dart`, `conversation_controller.dart` | SwapButton |
| US-003 | `mic_button.dart`, `audio_recorder_service.dart`, `amplitude_ring.dart` | MicButton, AmplitudeRing |
| US-004 | `onboarding/`, `mic_button.dart` | Permission flow |
| US-005 | `cancel_control.dart`, `conversation_controller.dart` | CancelControl |
| US-006 | `translation_repository.dart`, `lingua_api.dart`, `audio_player_service.dart` | Pipeline orchestration |
| US-007 | `turn_card.dart`, `replay_button.dart` | TurnCard, ReplayButton |
| US-008 | `split_pane.dart`, `conversation_screen.dart` | SplitPane |
| US-009 | `error_strip.dart`, `app_error.dart`, `retry_interceptor.dart` | ErrorStrip |
| US-010 | `app_error.dart`, `rate_limit.ts` (Worker) | ErrorStrip (rate limit variant) |
| US-011 | `onboarding/`, `app_prefs.dart` | Onboarding steps |
| US-012 | `settings/`, `app_prefs.dart` | Settings screen |

---

## Files to Read Before Coding

Read these files **in this order** before writing any code:

1. `PRODUCT_PRINCIPLES.md` — the 17 rules that outrank everything.
2. `USER_STORIES.md` — every v1.0 story with acceptance criteria.
3. `DESIGN_SYSTEM.md` — every color, size, radius, duration, and component spec.
4. `SCREEN_SPECIFICATIONS.md` — every screen, every state, every pixel.
5. `COMPONENT_SPECIFICATIONS.md` — every reusable widget, every prop, every callback.
6. `STATE_MACHINE.md` — the phase machine, transitions, and Mermaid diagrams.
7. `AI_IMPLEMENTATION_GUIDE.md` — this file. Architecture, conventions, rules.
8. `linguabridge-plan.md` — the full product & architecture plan.

---

## Files That Are Source of Truth

| File | Authority Over |
|---|---|
| `PRODUCT_PRINCIPLES.md` | What the product values. Outranks all other files. |
| `USER_STORIES.md` | What to build and how to verify it. |
| `DESIGN_SYSTEM.md` | Every visual token: color, type, spacing, radius, elevation, animation. |
| `SCREEN_SPECIFICATIONS.md` | Screen layout, states, accessibility, responsive behaviour. |
| `COMPONENT_SPECIFICATIONS.md` | Widget API, props, callbacks, reuse rules. |
| `STATE_MACHINE.md` | Phase transitions, events, retry/cancel behaviour. |
| `AI_IMPLEMENTATION_GUIDE.md` | Architecture, conventions, coding rules. |
| `linguabridge-plan.md` | Overall architecture, folder structure, milestones, packages. |

When files conflict, priority is: **PRODUCT_PRINCIPLES > USER_STORIES > DESIGN_SYSTEM > SCREEN_SPECIFICATIONS > STATE_MACHINE > this guide > linguabridge-plan**.

---

## Rules Copilot Must Never Violate

### Absolute Rules (violation = revert immediately)

1. **Never hardcode a color.** Use `Theme.of(context).colorScheme.role` or spacing constants. Never a hex literal in a widget.

2. **Never use a spinner in the conversation flow.** Progressive reveal (shimmer + step-by-step text arrival) is the only loading pattern on the Conversation Screen `[P8]`.

3. **Never exceed 300 lines per file.** Extract, don't cram `[P14]`.

4. **Never put an API key on the device.** All Sarvam calls go through the Worker. No secrets in Dart code, no secrets in assets, no secrets in build config.

5. **Never shrink text below `bodyLarge` (18 sp) in the conversation flow.** Arm's-length readability is non-negotiable `[P4]`.

6. **Never show raw error messages to users.** All errors are mapped to `AppError` → localized, human-friendly copy `[P12]`.

7. **Never allow both halves to record simultaneously.** One `activeSpeaker` at a time. The other half's mic is disabled at 38% opacity `[US-003]`.

8. **Never break the phase machine sequence.** `idle → recording → transcribing → translating → synthesizing → speaking → idle` (with failure branches). No skipping steps, no invented states.

9. **Never store conversation content persistently in v1.** Turns are in-memory only. No database, no file writes, no shared_preferences for turn data. History is v1.1.

10. **Never use a state management solution other than Riverpod.** No BLoC, no Provider (the old one), no ChangeNotifier, no raw StreamController for UI state `[P15]`.

11. **Never import across features directly.** `features/conversation/` must not import from `features/settings/` or vice versa. Shared code lives in `core/` or `services/`.

12. **Never animate longer than 300 ms.** The one exception: the mic amplitude ring (continuous, input-driven) `[P7]`.

13. **Never make tap targets smaller than 56 dp.** Mic is 88 dp. Icon buttons: 48 dp visual, padded to 56 dp hit area `[P4]`.

14. **Never record or log conversation content.** Audio and text are processed and forgotten. Analytics count requests only, never content `[P11]`.

15. **Never create a dead-end error state.** Every error must have a Retry or a path forward (e.g. "Enable in Settings" for permission denial) `[P12]`.

16. **Never auto-detect language.** Two dropdowns, explicit selection, no magic `[linguabridge-plan §1.2]`.

17. **Never overlap audio streams.** One audio output at a time — TTS auto-play and Replay never play simultaneously.

18. **Never use `setState` in a widget that reads Riverpod providers.** Use `ref.read(provider.notifier).method()` to trigger state changes.

19. **Never write a test that depends on real network calls.** Use `FakeTranslationRepository` or mock Dio responses.

20. **Never commit without passing `flutter analyze` and the 300-line check.** CI enforces both.

---

*This document is the coding constitution for AI-assisted development of LinguaBridge. When in doubt, read PRODUCT_PRINCIPLES.md — it outranks everything.*
