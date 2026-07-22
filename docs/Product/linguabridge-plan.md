# LinguaBridge — Product & Architecture Plan

**Version:** 0.2 (revised per review)
**Platform:** Flutter, Android-first · **AI Backend:** Sarvam AI (via Cloudflare Worker proxy)
**Status:** Approved — coding starts at W1·M0

**Changes from v0.1:** Drift database removed (shared_preferences only) · text-translation screen cut · history/favorites/replay deferred to v1.1 · four screens total · turn-result card specified as the core UI element · Cloudflare Worker proxy from day one (no key in APK, ever) · milestones reordered UI-first · onboarding redesigned as guided flow · ConversationService abstracted for future split-screen vs phone-to-phone · PRODUCT_PRINCIPLES.md added as a sibling document.

---

## 1. Product Requirement Document

### 1.1 Vision
The best Indian-language conversation translator: two people, two languages, one phone between them. Nothing else.

### 1.2 Core User Stories (v1 — complete list)
1. First launch: I choose Language A, choose Language B, allow the microphone, and I'm talking — four steps, no reading.
2. I tap the mic, speak, and see **both** what I said and the translation, then hear it spoken. (See §1.4 — this card is the product.)
3. I tap the other side of the split screen and the other person replies the same way.
4. I change either language from a dropdown at any time — two dropdowns, no auto-detect, no magic.
5. If the network fails, I get one honest message in my language and a retry button.

### 1.3 Screens (all of them)

Splash → (first run only: Onboarding) → Conversation ⇄ Settings (incl. About)

- **Splash:** logo, theme resolve, route decision. < 1s.
- **Onboarding (first run):** Choose Language A → Choose Language B → Allow Microphone → Start Talking. Four full-screen steps, one action each, big tap targets.
- **Conversation:** the app. Split screen, top half rotated 180° so the person across the table reads naturally. Each half: language dropdown + mic button + latest turn card.
- **Settings:** language defaults, theme (system/light/dark), TTS voice speed, About (privacy notice, licenses, version).

### 1.4 The Turn Result Card (the core UI element)
When a translation completes, the speaker's half shows:

```
┌─────────────────────────────┐
│ 🎤 Telugu                   │
│ "నమస్కారం"                    │  ← what STT heard (trust: user can verify)
│                             │
│ → Tamil                     │
│ "வணக்கம்"          🔊 Replay  │  ← translation + replay button
└─────────────────────────────┘
```

Both texts always visible, source above target, replay one tap away. TTS auto-plays once; replay is manual. The card renders **progressively** as the pipeline advances. Typography: `displaySmall`-scale — readable at arm's length by two people.

Current-session turns live **in memory only** (a list in the controller). Closing the app clears them. Persistence is v1.1's job.

### 1.5 Languages (v1)
Driven by Sarvam support: Hindi, Bengali, Tamil, Telugu, Kannada, Malayalam, Marathi, Gujarati, Punjabi, Odia + English. Language registry is a data file; exact list confirmed against Sarvam docs in Milestone 2.

### 1.6 Pipeline

```
🎤 record → Worker /stt (Saarika) → Worker /translate (Mayura)
          → Worker /tts (Bulbul) → 🔊 auto-play + turn card
```

### 1.7 Non-Functional Requirements
- Translation starts (request in flight) < 2s after end of speech on a good connection; perceived latency masked by progressive card reveal.
- Every action reachable in ≤ 2 taps from the conversation screen.
- Recording audio deleted from device immediately after successful transcription.
- No login. No account. No ads. No analytics on conversation content.
- Release APK < 25 MB.

### 1.8 Out of Scope for v1
History, favorites, copy/share, text-input translation, QR pairing, phone-to-phone, streaming, OCR, iOS, offline models. All roadmapped, none built.

---

## 2. Folder Structure

Feature-first, honest that v1 has essentially one feature.

```
lib/
├── main.dart                       # bootstrap only
├── app.dart                        # MaterialApp.router + theme
│
├── core/
│   ├── config/env.dart             # Worker base URL (no secrets)
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── app_error.dart          # sealed error types
│   │   └── retry_interceptor.dart
│   ├── router/app_router.dart
│   ├── theme/                      # app_theme / colors / typography
│   └── prefs/app_prefs.dart        # thin shared_preferences wrapper
│
├── features/
│   ├── onboarding/
│   │   └── presentation/           # 4-step flow (pure UI + prefs writes)
│   ├── conversation/
│   │   ├── application/
│   │   │   ├── conversation_controller.dart  # phase machine + in-memory turns
│   │   │   └── conversation_service.dart      # abstraction (see below)
│   │   ├── data/
│   │   │   └── translation_repository.dart    # orchestrates api + audio
│   │   └── presentation/
│   │       ├── conversation_screen.dart
│   │       └── widgets/            # split_pane, mic_button, turn_card,
│   │                               # language_dropdown, phase_indicator
│   └── settings/
│       ├── application/settings_controller.dart
│       └── presentation/           # settings_screen, about_section
│
├── services/
│   ├── api/lingua_api.dart         # Dio calls to OUR Worker: /stt /translate /tts
│   ├── audio/
│   │   ├── audio_recorder_service.dart
│   │   └── audio_player_service.dart
│   └── languages/language_registry.dart

worker/                             # Cloudflare Worker (TypeScript, same repo)
├── src/index.ts                    # routes: /stt /translate /tts
├── src/rate_limit.ts
└── wrangler.toml
```

### The ConversationService abstraction
`ConversationController` never talks to widgets about *how* two people share the experience. It emits turns; a session strategy decides presentation/transport:

```
ConversationController ──▶ ConversationService (interface)
                            ├── SplitScreenSession    (v1: turns render locally)
                            └── PairedDeviceSession    (v2: turns sync to peer)
```

In v1 there is one implementation and zero networking between phones — the interface costs ~20 lines and prevents the v2 refactor from touching the controller, repository, or pipeline. This is the only speculative structure in the plan.

**Removed vs v0.1:** `core/database/`, `features/history/`, `features/text_translate/`, `flutter_secure_storage` service (nothing secret lives on the device anymore).

---

## 3. Architecture Diagram

```
┌────────────────────── PRESENTATION ──────────────────────┐
│ Onboarding · Conversation (split pane, turn cards) ·      │
│ Settings                                                  │
└──────────────▲───────────────────────────┬───────────────┘
   watches     │ phase / turns       calls  │
┌──────────────┴─────── APPLICATION ────────▼──────────────┐
│ ConversationController (phase machine, in-memory turns)   │
│ SettingsController · ConversationService strategy         │
└──────────────▲───────────────────────────┬──────────────┘
               │                            │
┌──────────────┴────────── DATA ────────────▼──────────────┐
│ TranslationRepository        AppPrefs (shared_prefs)      │
└──────▲──────────────▲─────────────────────────────────────┘
       │              │
┌──────┴─────┐  ┌──────┴──────────┐
│ LinguaApi  │  │ Audio services  │   SERVICES
│ (Dio)      │  │ record/playback │
└──────┬─────┘  └─────────────────┘
       │ HTTPS (no API key on device)
┌──────▼───────────────────────────┐
│ Cloudflare Worker                 │   OUR EDGE
│ · holds Sarvam key (secret)       │
│ · rate limiting per device id     │
│ · request logging (counts only)   │
│ · provider swap point             │
└──────┬───────────────────────────┘
       │
┌──────▼───────────────────────────┐
│ Sarvam AI · STT / Translate / TTS │   EXTERNAL
└──────────────────────────────────┘
```

Dependencies point strictly downward. The Worker is a pass-through with secrets, not business logic — orchestration stays in the app so the Worker remains dumb, cheap, and swappable.

---

## 4. Feature Roadmap

| Version | Contents |
|---|---|
| **1.0** | Beautiful UI · split screen · Sarvam STT/Translate/TTS · turn result card · language picker · onboarding · settings |
| **1.1** | Conversation history (Drift arrives here) · favorites · copy · share |
| **2.0** | QR pairing · phone-to-phone (`PairedDeviceSession`) · real-time conversations |
| Later | Text-input mode · OCR · iOS · offline models |

---

## 5. Packages

| Package | Purpose |
|---|---|
| `flutter_riverpod` (+ `riverpod_annotation`/`generator`) | State + DI |
| `dio` | HTTP to our Worker |
| `go_router` | Navigation |
| `shared_preferences` | Languages, theme, settings, onboarding flag |
| `record` | Mic capture with amplitude stream |
| `just_audio` | TTS playback |
| `permission_handler` | Mic permission |
| `freezed`, `json_serializable`, `json_annotation` | State machine + DTOs |
| `intl` + `flutter_localizations` | App-chrome localization |
| `connectivity_plus` | Pre-flight network check |
| dev: `flutter_lints`, `build_runner`, `mocktail` | Quality |

**Removed from v0.1:** `drift`, `drift_flutter`, `flutter_secure_storage`.

---

## 6. Local Persistence

No database in v1. One `AppPrefs` wrapper over shared_preferences:

| Key | Type | Purpose |
|---|---|---|
| `onboarding_complete` | bool | route splash → onboarding vs conversation |
| `lang_a`, `lang_b` | String (BCP-47) | last selected pair |
| `theme_mode` | String | system / light / dark |
| `tts_speed` | double | voice speed |

When history ships in v1.1, Drift is added behind a `HistoryRepository` interface — nothing in v1 changes shape, because turns are already a typed model in the controller.

---

## 7. State Management Plan

| Provider | Type | Notes |
|---|---|---|
| `dioProvider`, audio service providers | `Provider` | singletons |
| `appPrefsProvider` | `Provider` | initialized in bootstrap |
| `settingsProvider` | `Notifier<Settings>` | reads/writes prefs |
| `selectedLanguagesProvider` | `Notifier<(LangA, LangB)>` | persisted on change |
| `conversationControllerProvider` | `Notifier<ConversationState>` | autoDispose; owns phase + List<Turn> |
| `conversationServiceProvider` | `Provider<ConversationService>` | returns SplitScreenSession in v1 |

**Phase machine (the heart of the app):**

```
idle → recording(amplitude) → transcribing → translating(sourceText)
     → synthesizing(source, translated) → speaking(turn) → idle
     ↘ failure(AppError, retryable)
```

`ConversationState = (phase, turns, activeSpeaker)`. The turn card renders progressively straight from the phase. Every transition is a pure function → trivially unit-testable.

---

## 8. API Layer Design (Worker-first)

### 8.1 Cloudflare Worker (in-repo, `worker/`)
- **Routes:** `POST /stt` (multipart audio), `POST /translate`, `POST /tts` — thin, schema-validated pass-throughs. Sarvam key in a Worker secret (`wrangler secret put SARVAM_KEY`).
- **Rate limiting:** per anonymous installation id (UUID on first launch, sent as header — not an identity), via Workers KV counters.
- **Analytics:** request counts + latency per route only. Never bodies, never audio.
- **Provider swap point:** changing AI vendors doesn't require an app update.
- Free tier: 100k requests/day — enough for beta.

### 8.2 App side
- `LinguaApi`: three methods mirroring the Worker routes. Returns DTOs.
- **Timeouts:** connect 5s, receive 30s. **Retry:** one, jittered, on timeout/5xx only. **Cancellation:** CancelToken per pipeline run.
- **Errors:** `DioException` → sealed `AppError { offline, timeout, rateLimited, serverError, unsupportedLanguage, unknown }` at the repository. UI sees only localized AppError.
- Debug-only logging interceptor, bodies redacted.

*(Exact Sarvam endpoint params verified against live docs when the Worker is built — Milestone 2 — not hardcoded from memory.)*

---

## 9. Theme System (Material 3)

- `ColorScheme.fromSeed` (working seed `#E86A33`), light + dark, follows system by default; optional Android 12+ dynamic color toggle.
- **Noto Sans Indic variants** bundled per supported script — the non-negotiable choice for consistent Devanagari/Tamil/Telugu/Bengali rendering.
- **Arm's-length typography:** turn-card text at `displaySmall`/`headlineMedium`; minimum tap targets 56dp (mic button 88dp).
- All component theming centralized in `app_theme.dart`; widgets never hardcode colors.
- Motion: every animation ≤ 300 ms; mic amplitude animation is the one continuous exception.

---

## 10. Development Milestones (UI-first, ~3 weeks)

| # | Milestone | Contents | Exit criteria |
|---|---|---|---|
| **W1·M0** | Skeleton (1 day) | Project, lints, CI (analyze/test/300-line check), GoRouter, theme | Runs, navigates, both themes |
| **W1·M1** | Full UI with fake data (4 days) | Onboarding, split screen, turn cards, mic animation, dropdowns, settings — driven by a FakeTranslationRepository with canned turns + realistic delays | App looks and feels finished; phase machine widget-tested |
| **W2·M2** | Worker + Sarvam (2–3 days) | Cloudflare Worker (3 routes, secrets, rate limit), LinguaApi, error mapping, verified against live Sarvam | Real text → real translated audio via Worker |
| **W2·M3** | Speech pipeline (2–3 days) | Recorder, permissions, playback, swap fake repo for real one | Speak → hear translation; cancellable; airplane-mode-safe |
| **W3·M4** | Polish & hardening (3–4 days) | Error/empty states, accessibility, icon/splash, R8/signing, size audit, low-end + 3G matrix | Signed release AAB, crash-free on matrix |
| **W3·M5** | Closed beta | Play internal track | Go/no-go for v1.0 |

The fake-repository step makes UI-first safe: the presentation layer is built and tested against the same interface the real repository implements, so M3 is a one-line provider override.

---

## Open Questions Before Coding
1. **Cloudflare account:** do we have one / who owns it?
2. **Sarvam plan/quota:** which tier? Sets the Worker's rate-limit numbers.
3. **Final language list** vs current Sarvam model support.
4. **Package name:** confirm `com.<org>.linguabridge` before M0.
