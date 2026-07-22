# SCREEN SPECIFICATIONS — LinguaBridge

**Source of truth for every screen in v1.0.**
Traces to PRODUCT_PRINCIPLES.md `[P#]`, USER_STORIES.md `[US-0XX]`, and DESIGN_SYSTEM.md tokens.

---

## 1. Splash Screen

### Purpose
Brand moment + routing decision. Resolves theme, reads `onboarding_complete` from `AppPrefs`, and navigates — never interactive.

### Entry Conditions
- App cold start (process not alive).
- App warm start after being killed by the OS.

### Exit Conditions
| Condition | Destination |
|---|---|
| `onboarding_complete == false` (or key absent) | Onboarding Step 1 |
| `onboarding_complete == true` | Conversation Screen |

Target: route decision completes in **< 1 second** `[P3]`.

### Widgets
| Widget | Description |
|---|---|
| Brand logo | Centered `L` glyph inside a 96 dp rounded-rect (`radius.lg`), `primary` fill, `onPrimary` text. |
| App name | "LinguaBridge" in `headlineMedium` (28/36, w600), `onSurface`, centered below logo. |

No interactive elements. No skip. No tap targets.

### Layout
- Single centered column: logo → 16 dp gap → app name.
- Vertically and horizontally centered in safe area.
- Background: `surface` role from resolved `ColorScheme`.

### Spacing
| Element | Token | dp |
|---|---|---|
| Logo to name gap | `space.lg` | 16 |
| Logo size | — | 96 × 96 |
| Logo corner radius | `radius.lg` | 24 |

### Typography
| Element | Role | Size/Weight |
|---|---|---|
| App name | `headlineMedium` | 28 / 600 |

### Colors
| Element | Light | Dark |
|---|---|---|
| Background | `surface` | `surface` |
| Logo fill | `primary` | `primary` |
| Logo glyph | `onPrimary` | `onPrimary` |
| App name | `onSurface` | `onSurface` |

All resolved from `ColorScheme.fromSeed(#E86A33)`.

### Navigation
- **Forward only.** No back gesture, no app bar.
- Implicit navigation after theme resolve + prefs read.
- Transition: instant (no animation — the screen is < 1 s).

### Loading States
- The screen itself **is** the loading state. No spinner, no progress bar.
- Theme and prefs are read synchronously from shared_preferences (cached in memory on init).

### Error States
- `shared_preferences` read failure: treat as first run → route to Onboarding.
- No network dependency — Splash never calls the Worker.

### Empty States
N/A — Splash has no user content.

### Accessibility
- Logo: `semanticsLabel: "LinguaBridge logo"`.
- App name: standard text semantics.
- No focusable or tappable elements — TalkBack reads the screen as a single announcement: "LinguaBridge, loading".
- Reduce-motion: no animations to reduce.

### Portrait Layout
- Centered column, full bleed to `surface` background.
- Safe area insets respected (status bar, navigation bar).

### Landscape Layout
- Identical centered layout. Logo and name remain centered on the longer axis.

### Tablet Layout
- Same centered layout. No additional content or scaling.

### Dark Mode
- `ColorScheme.fromSeed(seedColor: #E86A33, brightness: Brightness.dark)`.
- Logo fill uses the dark `primary` (lighter, less saturated orange).
- Background uses dark `surface` (warm dark neutral, not pure black).

### Responsive Behaviour
- No breakpoints. The centered cluster fits all form factors.
- Logo and text do not scale with screen size.

### Micro-interactions
None. The screen is static for its entire lifetime (< 1 s).

### Acceptance Criteria
- [ ] Route to Onboarding when `onboarding_complete` is absent or `false`.
- [ ] Route to Conversation when `onboarding_complete == true`.
- [ ] Total time from process start to destination screen ≤ 3 s for returning users `[P3]`.
- [ ] Splash visible for < 1 s — no artificial delay.
- [ ] Correct theme (light/dark) applied before any frame paints.
- [ ] No flicker between themes on cold start.

---

## 2. Onboarding Screen

### Purpose
Four-step guided setup that gets a first-time user from zero to speaking. One action per step, no reading required. Completes with `onboarding_complete = true` so the user never sees it again `[US-011]`.

### Entry Conditions
- Splash routes here when `onboarding_complete == false`.
- Settings → "Reset onboarding" (if ever exposed; not in v1.0).

### Exit Conditions
| Condition | Destination |
|---|---|
| Step 4 "Start Talking" tapped | Conversation Screen |
| Back from Step 1 | Exit app (system back) |

### Steps

#### Step 1 — Choose Language A
| Attribute | Value |
|---|---|
| Kicker | "Choose" |
| Title | "Language A" |
| Body | Full-screen searchable list, native script over English. Becomes the TOP (rotated) pane. |
| Advance trigger | Auto on selection (row tap) |
| Back | System back exits the app |

#### Step 2 — Choose Language B
| Attribute | Value |
|---|---|
| Kicker | "Choose" |
| Title | "Language B" |
| Body | Same picker. Cannot equal A — picking A's language swaps. Becomes the BOTTOM pane. |
| Advance trigger | Auto on selection |
| Back | Returns to Step 1 |
| Guard | Selecting Language A's current value swaps A ↔ B instead of duplicating. |

#### Step 3 — Allow Microphone
| Attribute | Value |
|---|---|
| Kicker | "Allow" |
| Title | "Microphone" |
| Body | One-line reason ("LinguaBridge needs the mic to hear and translate speech"), then system permission prompt `[US-004]`. |
| Advance trigger | Filled button ("Continue") after permission granted |
| Denied state | Inline: `mic_off` icon + "Microphone access needed" + "Enable in Settings" filled-tonal button. Re-checked on return from system settings. Never a dead-end `[P12]`. |
| Back | Returns to Step 2 |

#### Step 4 — Start Talking
| Attribute | Value |
|---|---|
| Kicker | "Go" |
| Title | "Start Talking" |
| Body | Confirmation: shows the chosen pair (e.g. "Telugu ↔ Tamil"). |
| Advance trigger | "Start Talking" filled button |
| Side effect | Sets `onboarding_complete = true`, persists `lang_a` and `lang_b` to `AppPrefs`. |
| Back | Returns to Step 3 |

### Widgets
| Widget | Description |
|---|---|
| StepIndicator | 4-dot progress indicator, `primary` for current, `outlineVariant` for others. |
| LanguageList | Searchable list of supported languages. Rows: native name (`titleLarge`) over English (`labelMedium`). Search filters by either name. Current selection shows leading check in `primary`. |
| SearchField | Pinned at top of list. Placeholder: "Search languages". |
| FilledButton | "Continue" / "Start Talking". Full-width, `primary` / `onPrimary`, `radius.pill`, min height 56 dp. |
| FilledTonalButton | "Enable in Settings". `secondaryContainer` / `onSecondaryContainer`. |
| MicOffIcon | `mic_off` glyph, 88 dp circle, `primaryContainer` fill. Shown on permission-denied state. |

### Layout
- Single full-screen column per step.
- Content vertically centered in safe area.
- Horizontal padding: `space.lg` (16 dp).
- Step indicator at top, content in center, primary action button pinned to bottom.

### Spacing
| Element | Token | dp |
|---|---|---|
| Step indicator top margin | `space.xl` | 24 |
| Title to body | `space.md` | 12 |
| Body to content (list/icon) | `space.xxl` | 32 |
| Content to bottom button | `space.huge` | 48 |
| List row vertical padding | `space.md` | 12 |
| List row horizontal padding | `space.lg` | 16 |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| Step kicker | `labelMedium` | 13 / 500, uppercase |
| Step title | `headlineMedium` | 28 / 600 |
| Step body text | `bodyLarge` | 18 / 400 |
| Language row native name | `titleLarge` | 22 / 600 |
| Language row English name | `labelMedium` | 13 / 500 |
| Button label | `labelLarge` | 16 / 600 |

### Colors
| Element | Role |
|---|---|
| Background | `surface` |
| Step title | `onSurface` |
| Body text | `onSurfaceVariant` |
| Active step dot | `primary` |
| Inactive step dot | `outlineVariant` |
| Language row native | `onSurface` |
| Language row English | `onSurfaceVariant` |
| Selected row check | `primary` |
| Primary button | `primary` / `onPrimary` |
| Tonal button | `secondaryContainer` / `onSecondaryContainer` |
| Permission-denied icon | `onPrimaryContainer` on `primaryContainer` |

### Navigation
- **Step-to-step:** implicit forward on selection (Steps 1–2), explicit button (Steps 3–4).
- **Back:** system back gesture or back button moves to the previous step. Step 1 back exits the app.
- **No skip.** Every step must be completed.
- Transition between steps: shared-axis horizontal fade, 250 ms, emphasized curve.

### Loading States
- Language list: if the registry loads async, show a centered `CircularProgressIndicator` (one of the two permitted uses).
- Permission prompt: system dialog is OS-controlled; the step waits.

### Error States
- Permission denied: inline `mic_off` + "Enable in Settings" affordance `[US-004]`.
- Language registry load failure: show "Couldn't load languages" + "Retry" text button.

### Empty States
- Search with no matches: "No languages found" centered text in `onSurfaceVariant`.

### Accessibility
- TalkBack: each step announced as "Step N of 4: [title]".
- Language rows: "Telugu, తెలుగు" (English first for screen readers using English locale).
- Selected row: "Telugu, selected".
- Mic permission denied: "Microphone access denied. Enable in Settings, button."
- Focus order: step indicator → title → body → content → action button.

### Portrait Layout
- Full-screen single column. Language list fills available space between header and button.

### Landscape Layout
- Two-column: left column holds title + body, right column holds language list or mic icon.
- Button spans full width at bottom.
- Min height 56 dp for all tappable rows.

### Tablet Layout
- Centered content with max-width 600 dp. Horizontal padding increases to `space.xl` (24 dp).
- Language list rows get more generous vertical padding (`space.lg`, 16 dp).

### Dark Mode
- Same layout, all colors from dark `ColorScheme`.
- Step indicator dots: dark `primary` and dark `outlineVariant`.
- `primaryContainer` for mic-off state uses dark-scheme tone.

### Responsive Behaviour
| Breakpoint | Behaviour |
|---|---|
| < 600 dp | Single column, full width |
| 600–839 dp | Centered, max-width 600 dp |
| ≥ 840 dp | Centered, max-width 600 dp, increased padding |

### Micro-interactions
| Element | Animation | Duration | Haptic |
|---|---|---|---|
| Step transition | Shared-axis horizontal fade | 250 ms | — |
| Language row selection | Check icon fades in | 150 ms | Selection tick |
| Search field focus | Outline color → `primary` | 150 ms | — |
| Button press | Ripple from touch point + 8% overlay | 100 ms | Light tick |
| Permission denied state | Cross-fade to mic_off layout | 200 ms | — |

### Acceptance Criteria
- [ ] Flow is exactly: Language A → Language B → Microphone → Start Talking `[US-011]`.
- [ ] One action per step, large tap targets (≥ 56 dp) `[P4]`.
- [ ] Cannot set Language A = Language B; choosing a duplicate swaps `[US-001]`.
- [ ] Language list searchable by English or native name `[US-001]`.
- [ ] Mic permission requested after a one-line reason `[US-004]`.
- [ ] Denied → inline "Enable in Settings", re-checked on return `[US-004]`.
- [ ] Completing Step 4 sets `onboarding_complete = true` and persists `lang_a`, `lang_b`.
- [ ] Returning users never see Onboarding again `[US-011]`.
- [ ] Back from Step 1 exits the app; back from other steps goes to previous step.
- [ ] All text ≥ `bodyLarge` (18 sp).

---

## 3. Conversation Screen

### Purpose
The app. Two people, two languages, one shared phone lying flat between them. Each person sees their half upright, taps their mic, speaks, and sees + hears the translation. This is the product `[P16]`.

### Entry Conditions
- Splash routes here when `onboarding_complete == true`.
- Onboarding Step 4 "Start Talking" completes.
- Back from Settings screen.

### Exit Conditions
| Condition | Destination |
|---|---|
| Settings icon button tapped | Settings Screen |
| System back | Exit app (with confirmation dialog if recording) |

### Widgets
| Widget | Description |
|---|---|
| SplitPane | Divides the screen into two halves (A top, B bottom in portrait; A left, B right in landscape). |
| SwapButton | Centered on the divider. `swap_vert` icon, 46 dp circle. Swaps languages between panes. |
| ConversationHalf (×2) | One per pane. Contains PaneHeader + HalfBody. Top half (A) is rotated 180°. |
| PaneHeader | Language trigger (dropdown) + Settings icon button. |
| LanguageTrigger | Chip showing native name + English sublabel + `expand_more`. Opens LanguagePickerSheet. |
| SettingsIconButton | 44 dp circle, `settings` glyph. Routes to Settings. |
| HalfBody | Renders the current phase's UI: EmptyPrompt, RecordingView, TurnCard pipeline, PermissionView, OfflineView. |
| MicButton | 88 dp circle, `primary` fill. The hero control `[P4]`. |
| AmplitudeRing | Concentric ring expanding from mic, driven by live audio level. The one continuous animation `[P7]`. |
| TurnCard | The core UI element: source transcript above target translation, with Replay `[P5]`. |
| ReplayButton | `volume_up` + "Replay" pill, `secondaryContainer`. Replays TTS audio `[P6]`. |
| ErrorStrip | `errorContainer` strip inside the card with icon + message + Retry button `[P12]`. |
| CancelControl | Text button (during recording) or pill (during pipeline) — aborts the current operation `[US-005]`. |
| LanguagePickerSheet | Modal bottom sheet, searchable, lists all supported languages. |
| LiveRegion | `aria-live="polite"` announcements for phase changes (invisible). |

### Layout

#### Split Pane Anatomy
```
┌─────────────────────────────┐
│      Pane A (rotated 180°)  │
│  ┌─ PaneHeader ───────────┐ │
│  │ [Lang ▾]         [⚙]  │ │
│  └────────────────────────┘ │
│                             │
│       HalfBody (centered)   │
│                             │
├──────────── ⇅ ──────────────┤ ← SwapButton on divider
│                             │
│       HalfBody (centered)   │
│                             │
│  ┌─ PaneHeader ───────────┐ │
│  │ [Lang ▾]         [⚙]  │ │
│  └────────────────────────┘ │
│      Pane B (upright)       │
└─────────────────────────────┘
```

- Pane A (top/left): rotated 180° so the person across the table reads upright `[US-008]`.
- Pane B (bottom/right): upright, facing the person holding the phone.
- Divider: 1 dp `outlineVariant` hairline with SwapButton centered on it.
- Each pane has its own PaneHeader at its "top" (which is the physical bottom for Pane A due to rotation).

### Spacing
| Element | Token | dp |
|---|---|---|
| Screen horizontal gutter | `space.lg` | 16 |
| PaneHeader padding | `space.md` / `space.lg` | 12 / 16 |
| HalfBody padding | `space.lg` | 16 |
| Mic button to prompt text | `space.xl` | 24 |
| TurnCard inner padding | `space.lg` | 16 |
| TurnCard outer margin | `space.xl` | 24 |
| Card source-to-divider | `space.lg` | 16 |
| Card divider-to-target | `space.lg` | 16 |
| SwapButton diameter | — | 46 |
| MicButton diameter | — | 88 |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| Turn card text (transcript & translation) | `displaySmall` | 34 / 42 line-height / 600 `[P4]` |
| Language trigger native name | `titleLarge` | 22 / 600 (note: using 18 in trigger, 22 in sheet) |
| Language trigger English sublabel | `labelMedium` | 13 / 500 |
| Empty state prompt (native) | `titleLarge` | 22 / 600 |
| Empty state prompt (English) | `bodyLarge` | 18 / 400 |
| Source/target label | `labelMedium` | 14 / 600 |
| Error strip message | `labelLarge` | 16 / 700 |
| Error strip detail | `labelMedium` | 13 / 400 |
| Replay button label | `labelLarge` | 16 / 600 |
| Cancel text | `labelLarge` | 16 / 600 |
| "Listening" status | `bodyLarge` | 16 / 400 |

### Colors
| Element | Light Role | Dark Role |
|---|---|---|
| Pane A background | `surfaceContainerLow` | dark `surfaceContainerLow` |
| Pane B background | `surface` | dark `surface` |
| Divider | `outlineVariant` | dark `outlineVariant` |
| Mic button fill (idle) | `primary` | dark `primary` |
| Mic button glyph | `onPrimary` | dark `onPrimary` |
| Mic button fill (disabled) | `primaryContainer`, 38% opacity | dark `primaryContainer`, 38% |
| Turn card surface | `surfaceContainerLow` | dark `surfaceContainerLow` |
| Turn card border | `outlineVariant` | dark `outlineVariant` |
| Source label icon + text | `onSurfaceVariant` | dark `onSurfaceVariant` |
| Target label icon + text | `primary` | dark `primary` |
| Card text | `onSurface` | dark `onSurface` |
| Replay button | `secondary` on `secondaryContainer` | dark equivalents |
| Error strip | `onErrorContainer` on `errorContainer` | dark equivalents |
| Retry button | `errorContainer` on `onErrorContainer` | dark equivalents |
| Swap button | `primary` icon on `surfaceContainerHigh` | dark equivalents |
| Cancel pill | `onSecondaryContainer` on `secondaryContainer` | dark equivalents |

### Navigation
| Action | Destination | Transition |
|---|---|---|
| Settings icon (either pane) | Settings Screen | Shared-axis fade-through, 250 ms |
| Language trigger | LanguagePickerSheet (modal) | Sheet slides up, 250 ms |
| System back | Exit app | Confirm dialog if recording active |

### Loading States
- **No full-screen spinner.** The turn card renders progressively `[P8]`:
  - `transcribing`: source line = skeleton shimmer (`surfaceContainerHigh`, 200 ms loop). Target hidden.
  - `translating`: source solid. Target line = skeleton shimmer.
  - `synthesizing`: both texts solid. Replay button dimmed at 38% opacity.
- Shimmer dimensions: 82% width × 34 dp height for source; 66% width × 34 dp for target.

### Error States
| Error | Icon | Message | Detail | Action |
|---|---|---|---|---|
| Offline (pre-flight) | `wifi_off` | "You're offline" | "Check your connection and try again" | Retry |
| Timeout / 5xx | `schedule` | "That took too long" | "The translation timed out" | Retry |
| Rate limit | `hourglass_top` | "Please wait a moment" | "Too many requests" | Wait/Retry |

- Errors display inside the TurnCard as an `errorContainer` strip `[P12]`.
- One silent auto-retry before the user ever sees a failure `[US-009]`.
- Retry re-runs the **failed step only**, not the entire pipeline `[US-009]`.
- Error copy is localized to the app's language.

### Empty States
- **First launch (post-onboarding):** each half shows its language label, full-size mic (88 dp), and a bilingual "Tap to speak" prompt. Native script in the pane's language (`titleLarge`) + English "Tap to speak" below (`bodyLarge`).
- **No turn card visible** until the first turn resolves.

### Accessibility
- **TalkBack semantics:**
  - Mic labeled by state: "Microphone, Telugu, double-tap to record" → "Recording, double-tap to stop" `[US-003]`.
  - Turn card as one node: "You said [transcript] in [source lang]. Translation, [target lang]: [translation]."
  - Phase changes announced via `LiveRegion` (polite): "Translating…", "Translation ready".
- **Focus order:** logical top-to-bottom per half. The 180° rotation is visual only; semantic order stays upright.
- **Contrast:** every pair clears WCAG AA (4.5:1 body, 3:1 at ≥ `displaySmall`). Card verified AAA where possible.
- **Touch targets:** ≥ 56 dp everywhere; mic is 88 dp; icon buttons carry 48 dp hit area `[P4]`.
- **Font scaling:** tested at 1.0–2.0× system scale. Card grows, never truncates. Indic at `displaySmall` fits at 1.3× without clipping.
- **Reduce motion:** all animations → instant cross-fades; amplitude ring → static pulsing opacity; haptics honor system toggle.
- **Non-color status:** recording = ring motion + `stop` glyph + label (not just orange). Failure = icon + text + container. Speaking = audio pulse + elevation.

### Portrait Layout
- Split axis: **vertical** (top/bottom).
- Pane A: top half, rotated 180°.
- Pane B: bottom half, upright.
- Divider: horizontal, 1 dp.
- Each half: ~50% screen height.
- SwapButton: horizontal center of divider.

### Landscape Layout
- Split axis: **horizontal** (left/right) — follows the long edge `[US-008]`.
- Pane A: left half, rotated 180°.
- Pane B: right half, upright.
- Divider: vertical, 1 dp.
- Each half: ~50% screen width.
- SwapButton: vertical center of divider.

### Tablet Layout
- Same split anatomy with more generous spacing.
- Turn card `max-width`: 420 dp (prevents overly wide cards).
- Mic button remains 88 dp (does not scale up).
- Larger padding: `space.xl` (24 dp) screen gutter.
- Font sizes unchanged — already designed for arm's-length.

| Tablet variant | Split direction |
|---|---|
| Portrait (narrow tablet) | Vertical (top/bottom) |
| Landscape (wide tablet) | Horizontal (left/right) |

### Dark Mode
- Same seed, `Brightness.dark` from `fromSeed`. No pure-black cards, no pure-white text `[P15]`.
- Depth via warm tonal surface tint, not shadow.
- Indic legibility at `displaySmall` on dark surfaces is a first-class test. If a script gets muddy, raise the surface tone — never shrink the text.
- Mic button shadow: darker, lower opacity (`rgba(0,0,0,.5)`).
- Card shadow: replaced by tonal elevation (shadows barely read on dark).
- Speaking state `speakGreen`: shifts to `#5FD08C` (lighter green on dark).

### Responsive Behaviour
| Screen property | Behaviour |
|---|---|
| Width < height | Portrait split (vertical) |
| Width ≥ height | Landscape split (horizontal) |
| Orientation change | Split axis animates (300 ms, emphasized). Turn state preserved. |
| System font scale 1.0–2.0× | Card grows vertically. No truncation. |
| Foldable / multi-window | Respects display cutouts; split adapts to available space. |

### Micro-interactions
| Element | Animation | Duration | Curve | Haptic |
|---|---|---|---|---|
| Mic idle → recording | `mic` → `stop` cross-fade + amplitude ring expands | 150 ms | emphasized-decel | Medium impact |
| Amplitude ring | Radius tracks live input | continuous | linear (input) | — |
| Mic recording → idle | `stop` → `mic` cross-fade, ring collapses | 150 ms | emphasized-decel | — |
| Cancel pill appearance | Fades in where mic sat | 150 ms | emphasized-decel | — |
| Cancel confirm | Pill press feedback | 100 ms | standard | Medium impact |
| Card line reveal | Fade + rise 4 dp per pipeline step | 200 ms | emphasized | — |
| Speaking elevation lift | Card level 1 → 2 | 200 ms | emphasized | — |
| Replay tap | Icon pulse + audio plays | 100 ms | standard | Light tick |
| Language sheet open | Slides up from bottom | 250 ms | emphasized-decel | Light |
| Language sheet close | Slides down | 250 ms | emphasized-accel | — |
| Language row select | Check fades in, sheet closes | 200 ms | emphasized | Selection tick |
| Swap | Icon 180° rotate, labels cross-fade | 300 ms | emphasized | Medium impact |
| Settings route | Shared-axis fade-through | 250 ms | emphasized | Light tick |
| Retry | `refresh` glyph 360° spin once | 300 ms | emphasized | Medium impact |

### Acceptance Criteria
- [ ] Split screen with top half rotated 180° `[US-008]`.
- [ ] Only one side records at a time; other side's mic disabled at 38% `[US-003]`.
- [ ] Mic is the largest target: 88 dp `[P4]`.
- [ ] Turn card shows both source and translation `[P5][US-007]`.
- [ ] Progressive reveal: transcript after STT, translation after translate — no spinner `[P8]`.
- [ ] Replay re-plays translation audio, one tap `[P6][US-007]`.
- [ ] Cancel available through recording, transcribing, translating, synthesizing `[US-005]`.
- [ ] Cancel aborts recording + cancels in-flight request; returns to idle `[US-005]`.
- [ ] Settings reachable from both panes in ≤ 2 taps `[P1][US-012]`.
- [ ] Language dropdown opens searchable sheet `[US-001]`.
- [ ] Swap exchanges languages, not pane positions `[US-002]`.
- [ ] Swap animation ≤ 300 ms `[P7]`.
- [ ] Error messages are honest, localized, with Retry `[P12][US-009]`.
- [ ] One silent auto-retry before user sees error `[US-009]`.
- [ ] Offline detected pre-flight with distinct message `[US-009]`.
- [ ] Auto-stop recording at ~30 s with gentle cue `[US-003]`.
- [ ] Request in flight within 2 s of end-of-speech on good connection `[P2]`.
- [ ] Recording audio deleted after successful transcription `[P11]`.
- [ ] Layout adapts to portrait/landscape/tablet.
- [ ] Dark mode full parity — same structure, tonal elevation.
- [ ] All text ≥ `bodyLarge` (18 sp) in the conversation flow.
- [ ] TalkBack: mic state, turn card, phase changes announced.
- [ ] WCAG AA contrast on all text/background pairs.
- [ ] Touch targets ≥ 56 dp; mic 88 dp.

---

## 4. Settings Screen

### Purpose
User preferences: theme, default languages, TTS speed, and app information. Reachable from both panes of the Conversation Screen in ≤ 2 taps `[P1]` `[US-012]`.

### Entry Conditions
- Settings icon button tapped on either pane of the Conversation Screen.

### Exit Conditions
| Condition | Destination |
|---|---|
| Back button / system back | Conversation Screen |
| Language default change | Stays on Settings (change persisted immediately) |

### Widgets
| Widget | Description |
|---|---|
| AppBar | Back arrow (`arrow_back`) + "Settings" title in `titleLarge`. |
| ThemeTile | Three-option selector: System / Light / Dark. Applied immediately, persisted. |
| DefaultLanguagesTile | Shows current `lang_a` / `lang_b`. Tap opens LanguagePickerSheet to change default. |
| TTSSpeedTile | Slider or picker for TTS playback speed. Persisted, applied to next playback. |
| AboutTile | Opens About section: privacy notice, open-source licenses, app version. |
| LanguagePickerSheet | Reused from Conversation — same searchable modal bottom sheet. |
| AboutSection | Privacy notice text, licenses list (scrollable), version string. |

### Layout
- Single scrollable column.
- AppBar fixed at top.
- Settings tiles in a card group: `surfaceContainerLow`, `radius.md`, vertical stack.
- About section below the card group.
- Each tile: full-width row, min height 56 dp.

### Spacing
| Element | Token | dp |
|---|---|---|
| Screen horizontal padding | `space.lg` | 16 |
| AppBar height | — | 56 (standard Material 3) |
| Tile vertical padding | `space.md` | 12 |
| Tile horizontal padding | `space.lg` | 16 |
| Card group margin top | `space.xl` | 24 |
| Between card groups | `space.xl` | 24 |
| About section padding | `space.lg` | 16 |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| AppBar title | `titleLarge` | 22 / 600 |
| Tile label | `bodyLarge` | 18 / 400 |
| Tile value / description | `bodyLarge` | 18 / 400 |
| Section header | `labelLarge` | 16 / 600 |
| About body text | `bodyLarge` | 18 / 400 |
| Version string | `labelMedium` | 13 / 500 |

### Colors
| Element | Role |
|---|---|
| Background | `surface` |
| AppBar | `surface` (no elevation, transparent) |
| Back arrow | `onSurface` |
| Title | `onSurface` |
| Tile surface | `surfaceContainerLow` |
| Tile label | `onSurface` |
| Tile value | `onSurfaceVariant` |
| Active theme option | `primary` |
| Slider active track | `primary` |
| Slider inactive track | `surfaceContainerHigh` |
| About text | `onSurfaceVariant` |
| Version | `outline` |

### Navigation
| Action | Destination | Transition |
|---|---|---|
| Back arrow / system back | Conversation Screen | Shared-axis fade-through (reverse), 250 ms |
| Language tile tap | LanguagePickerSheet (modal) | Sheet slides up, 250 ms |
| TTS speed tile tap | Speed picker sheet or inline slider | — |
| About tile tap | About section (expand or navigate) | Standard, 200 ms |

### Loading States
- Licenses list in About: `CircularProgressIndicator` centered while loading (permitted use).
- All other content loads instantly from `AppPrefs`.

### Error States
- Prefs write failure: transient snackbar "Couldn't save setting" at bottom. Setting reverts visually. Non-blocking.

### Empty States
N/A — all tiles have persisted defaults from onboarding or system.

### Accessibility
- AppBar: "Settings, screen. Back, button."
- Each tile: "Theme, currently System. Double-tap to change."
- Theme options: radio group semantics. "Light, option 2 of 3, selected."
- Slider: "TTS speed, 1.0×. Adjustable. Swipe up to increase."
- About: standard text + list semantics.
- Focus order: back → title → tiles top-to-bottom → about.

### Portrait Layout
- Full-width single column. Tiles stretch edge-to-edge within padding.

### Landscape Layout
- Same single column, centered with max-width 600 dp.
- Tiles retain min height 56 dp.

### Tablet Layout
- Centered column, max-width 600 dp.
- Increased tile padding (`space.xl`, 24 dp).

### Dark Mode
- All colors from dark `ColorScheme`.
- Card tiles: dark `surfaceContainerLow` (warm dark, not pure black).
- Slider track: dark `primary` / dark `surfaceContainerHigh`.

### Responsive Behaviour
| Breakpoint | Behaviour |
|---|---|
| < 600 dp | Full-width column |
| 600–839 dp | Centered, max-width 600 dp |
| ≥ 840 dp | Centered, max-width 600 dp |

Content does not reflow into multi-column — Settings is a simple list.

### Micro-interactions
| Element | Animation | Duration | Haptic |
|---|---|---|---|
| Route enter | Shared-axis fade-through | 250 ms | Light tick |
| Route exit (back) | Reverse shared-axis | 250 ms | — |
| Theme option select | Filled indicator cross-fade | 150 ms | Selection tick |
| Slider drag | Track fills, value updates live | continuous | — |
| Slider release | Snaps to nearest 0.25× step | 100 ms | Light tick |
| Tile press | 8% overlay + ripple | 100 ms | — |
| Language sheet | Same as Conversation | 250 ms | Light |

### Acceptance Criteria
- [ ] Theme: System / Light / Dark options, applied immediately, persisted `[US-012]`.
- [ ] Default languages editable via same picker as Conversation `[US-012]`.
- [ ] TTS speed adjustable, persisted, applied to next playback `[US-012]`.
- [ ] About section: privacy notice, licenses, version `[US-012]`.
- [ ] Reachable from Conversation in ≤ 2 taps (1 tap: settings icon) `[P1]`.
- [ ] Back returns to Conversation in 1 tap `[P1]`.
- [ ] All text ≥ `bodyLarge` (18 sp).
- [ ] All tap targets ≥ 56 dp.
- [ ] Dark mode parity.
- [ ] Settings changes persist across app restarts via `AppPrefs`.

---

*Traceability: these specifications implement PRODUCT_PRINCIPLES.md, USER_STORIES.md, and DESIGN_SYSTEM.md. Any change to a screen spec is a design decision — update here first, then code.*
