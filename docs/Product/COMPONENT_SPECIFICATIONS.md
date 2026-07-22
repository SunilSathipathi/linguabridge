# COMPONENT SPECIFICATIONS — LinguaBridge

**Every reusable component in v1.0.**
Traces to DESIGN_SYSTEM.md tokens, PRODUCT_PRINCIPLES.md `[P#]`, and USER_STORIES.md `[US-0XX]`.

---

## 1. MicButton

### Purpose
The hero control. Starts and stops recording. The single largest, most obvious target on screen `[P4]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `phase` | `ConversationPhase` | required | Current pipeline phase — determines glyph and behavior. |
| `amplitude` | `double` | `0.0` | Live recorder amplitude (0.0–1.0). Drives the ring while recording. |
| `disabled` | `bool` | `false` | `true` when the other half is recording — 38% opacity, no ring, no ripple. |
| `onTap` | `VoidCallback?` | `null` | Fires on tap. `null` disables interaction. |
| `size` | `double` | `88` | Diameter in dp. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onTap` | User taps the button | None. Controller infers action from current phase (idle → start recording, recording → stop). |

### Internal States
| State | Glyph | Fill | Shadow | Ring |
|---|---|---|---|---|
| `idle` | `mic` (filled) | `primary` | Level 2 (`0 6px 18px`) | Hidden |
| `recording` | `stop` (filled) | `primary` | Level 3 (`0 10px 30px`) | Visible, amplitude-driven |
| `disabled` | `mic` (filled) | `primaryContainer` | None | Hidden |
| `permissionDenied` | `mic_off` (filled) | `primaryContainer` | None | Hidden |

### Animations
| Trigger | Animation | Duration | Curve |
|---|---|---|---|
| idle → recording | `mic` → `stop` cross-fade | 150 ms | emphasized-decel |
| recording → idle | `stop` → `mic` cross-fade, ring collapses | 150 ms | emphasized-decel |
| While recording | AmplitudeRing radius tracks `amplitude` | continuous | linear (input-driven) |
| Tap (pressed) | Scale 0.95 + 8% state layer | 100 ms | standard |
| Reduce-motion on | Ring → static pulsing opacity | — | — |

### Accessibility
- `Semantics(button: true, label: ...)`.
- Labels by state:
  - idle: "Microphone, [language], double-tap to record"
  - recording: "Recording, double-tap to stop"
  - disabled: "Microphone disabled, other side is recording"
  - permissionDenied: "Microphone off, double-tap to enable"
- Minimum hit area: 88 dp (exceeds 48 dp minimum).
- High-contrast: `primary` vs `onPrimary` clears WCAG AAA on the glyph.

### Spacing
| Token | Value | Use |
|---|---|---|
| Button diameter | 88 dp | Fixed, never scaled down |
| Glyph size | 40 dp (~44% of diameter) | Centered in button |
| Ring gap | 0 dp | Ring originates from button edge |
| Margin below | `space.huge` (48 dp) | To prompt text in empty state |

### Typography
N/A — icon-only button. Label is semantic only.

### Color Usage
| Element | Light | Dark |
|---|---|---|
| Fill (idle/recording) | `primary` | dark `primary` |
| Glyph | `onPrimary` | dark `onPrimary` |
| Fill (disabled) | `primaryContainer` | dark `primaryContainer` |
| Glyph (disabled) | `onPrimaryContainer` | dark `onPrimaryContainer` |
| Shadow (idle) | `rgba(seed, .35)` | `rgba(0,0,0,.5)` |
| Shadow (recording) | `rgba(seed, .45)` | `rgba(0,0,0,.65)` |
| AmplitudeRing border | `primary` | dark `primary` |

### Elevation
| State | Level | dp |
|---|---|---|
| Idle | 2 | 3 dp shadow offset |
| Recording | 3 | 6 dp shadow offset |
| Disabled | 0 | None |

### Reuse Rules
- Appears exactly once per ConversationHalf (2 total on screen).
- Never used outside the Conversation Screen.
- Size is fixed at 88 dp; do not parameterize for smaller contexts.

### Acceptance Criteria
- [ ] 88 dp diameter, largest target on screen `[P4]`.
- [ ] Glyph cross-fades between `mic` and `stop` on state change.
- [ ] AmplitudeRing visible only during recording, driven by live amplitude.
- [ ] Disabled at 38% opacity when the other half is recording `[US-003]`.
- [ ] `mic_off` glyph on permission denied.
- [ ] Haptic: medium impact on tap (idle → recording).
- [ ] Pressed state: scale 0.95 + 8% overlay.
- [ ] TalkBack label changes per state.

---

## 2. TurnCard

### Purpose
The product `[P16]`. Shows what was heard (source transcript) and its translation (target), rendered progressively as the pipeline advances `[P5][P8]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `turn` | `Turn?` | `null` | The turn data: source text/lang, target text/lang, audio URL. |
| `phase` | `ConversationPhase` | required | Determines which lines are visible and their state. |
| `error` | `AppError?` | `null` | If set, replaces the target block with an ErrorStrip. |
| `onRetry` | `VoidCallback?` | `null` | Retry callback passed to ErrorStrip. |
| `onReplay` | `VoidCallback?` | `null` | Replay callback. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onRetry` | User taps "Retry" in the error strip | None. Controller re-runs the failed step. |
| `onReplay` | User taps the Replay button | None. Controller plays the cached TTS audio. |

### Internal States
| Phase | Source line | Target line | Replay | Elevation |
|---|---|---|---|---|
| `transcribing` | Skeleton shimmer (82% × 34 dp) | Hidden | Hidden | Level 1 |
| `translating` | Solid text | Skeleton shimmer (66% × 34 dp) | Hidden | Level 1 |
| `synthesizing` | Solid text | Solid text | Dimmed (38%) | Level 1 |
| `speaking` | Solid text | Solid text | Active (pulsing) | **Level 2** |
| `idle` (resolved) | Solid text | Solid text | Active | Level 1 |
| `failure` | Solid text (if available) | ErrorStrip | Hidden | Level 1 |

### Animations
| Trigger | Animation | Duration | Curve |
|---|---|---|---|
| Source text arrives | Fade in + rise 4 dp | 200 ms | emphasized |
| Target text arrives | Fade in + rise 4 dp | 200 ms | emphasized |
| Speaking begins | Elevation level 1 → 2 (tonal tint shift) | 200 ms | emphasized |
| Speaking ends | Elevation level 2 → 1 | 200 ms | emphasized |
| Shimmer loop | Background gradient sweep | 1200 ms | linear, infinite |
| Error strip appears | Fade in | 200 ms | emphasized |

### Accessibility
- Exposed as a single semantic node: "You said [transcript] in [source lang]. Translation, [target lang]: [translation]."
- Shimmer states: "Transcribing…" / "Translating…" announced via `LiveRegion`.
- Error strip: `role: alert`. "Error: [message]. Retry, button."
- Replay button: "Replay translation, button." / "Replay translation, disabled."

### Spacing
| Element | Token | dp |
|---|---|---|
| Card padding | `space.lg` | 16 |
| Card margin (outer) | `space.xl` | 24 (horizontal from pane edge) |
| Label row icon-to-text gap | `space.sm` | 8 |
| Label row to text | — | 6 |
| Source-to-divider | `space.lg` | 16 |
| Divider-to-target | `space.lg` | 16 |
| Target text to Replay | `space.md` | 12 |
| Card max width | — | 320 dp (phone) / 420 dp (tablet) |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| Transcript / Translation text | `displaySmall` | 34 / 42 lh / 600 |
| Source label ("🎤 Telugu") | `labelMedium` | 14 / 600 |
| Target label ("→ Tamil") | `labelMedium` | 14 / 600 |

### Color Usage
| Element | Light | Dark |
|---|---|---|
| Card surface | `surfaceContainerLow` | dark `surfaceContainerLow` |
| Card border | `outlineVariant` | dark `outlineVariant` |
| Source label icon + text | `onSurfaceVariant` | dark `onSurfaceVariant` |
| Target label icon + text | `primary` | dark `primary` |
| Transcript / Translation | `onSurface` | dark `onSurface` |
| Divider | `outlineVariant` | dark `outlineVariant` |
| Shimmer base | `surfaceContainerHigh` | dark `surfaceContainerHigh` |
| Shimmer sweep | `rgba(255,255,255,.65)` | `rgba(255,255,255,.09)` |

### Elevation
| State | Level | Visual |
|---|---|---|
| Resting / pipeline | 1 | `0 1px 3px` shadow + tonal tint |
| Speaking | 2 | `0 8px 22px` shadow + elevated tint |

### Reuse Rules
- One instance per ConversationHalf (2 on screen at most).
- Card shows **only the latest turn** per half in v1.0. History list (v1.1) will reuse the same component.
- Never used outside the Conversation Screen.
- The card renders Indic text via the correct Noto Sans variant (`fontFamily` set per language from the registry).

### Acceptance Criteria
- [ ] Source above target, both always visible once resolved `[P5]`.
- [ ] Progressive reveal: shimmer → text per pipeline step `[P8]`.
- [ ] Text at `displaySmall` (34 sp) — readable at arm's length `[P4]`.
- [ ] Elevation lifts to level 2 while speaking.
- [ ] Replay button visible and active after pipeline completes `[P6]`.
- [ ] Error strip replaces target block on failure `[P12]`.
- [ ] Correct Indic font variant per language.
- [ ] Card grows with font scale; never truncates.
- [ ] WCAG AA contrast on all text.

---

## 3. LanguageDropdown (LanguageTrigger + LanguagePickerSheet)

### Purpose
Language selection via a trigger chip that opens a searchable modal bottom sheet `[US-001]`.

### Properties — LanguageTrigger
| Property | Type | Default | Description |
|---|---|---|---|
| `language` | `Language` | required | Currently selected language (native name, English name, BCP-47 code). |
| `onTap` | `VoidCallback` | required | Opens the LanguagePickerSheet. |

### Properties — LanguagePickerSheet
| Property | Type | Default | Description |
|---|---|---|---|
| `languages` | `List<Language>` | required | All supported languages. |
| `selected` | `Language` | required | Currently selected language. |
| `otherSelected` | `Language` | required | The other half's language (for swap guard). |
| `onSelect` | `ValueCallback<Language>` | required | Fires when user selects a language. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onTap` (trigger) | Tap on the trigger chip | None — parent opens the sheet. |
| `onSelect` (sheet) | Tap on a language row | `Language` — the selected language. |

### Internal States
| State | Description |
|---|---|
| Closed | Trigger chip visible, sheet hidden. |
| Open | Sheet visible, scrim active. Search field focused or unfocused. |
| Filtered | Search query active, list filtered by English or native name match. |
| Empty search | No results match the query — "No languages found" message. |

### Animations
| Trigger | Animation | Duration | Curve | Haptic |
|---|---|---|---|---|
| Trigger tap → sheet open | Sheet slides up from bottom | 250 ms | emphasized-decel | Light |
| Row selection | Check fades in, sheet closes | 200 ms | emphasized-accel | Selection tick |
| Dismiss (tap scrim / swipe down) | Sheet slides down | 250 ms | emphasized-accel | — |
| Search focus | Outline transitions to `primary` | 150 ms | standard | — |
| Label update (after selection) | Native name cross-fade | 150 ms | emphasized-decel | — |

### Accessibility
- Trigger: "Language, Telugu, తెలుగు, button. Double-tap to change."
- Sheet: modal semantics. Focus trapped while open.
- Search field: "Search languages, text field."
- Language row: "Tamil, தமிழ். Double-tap to select." / "Tamil, தமிழ், selected."
- Dismiss: "Close, button" on drag handle.

### Spacing
| Element | Token | dp |
|---|---|---|
| Trigger height | — | 52 (min) |
| Trigger padding | `space.lg` h / `space.sm` v | 14 h / 9 v |
| Trigger border radius | `radius.md` | 16 |
| Trigger border | — | 1 dp, `outline` |
| Sheet top corners | `radius.lg` | 24 |
| Sheet max height | — | 90% of screen |
| Sheet drag handle | — | 32 × 4 dp, `outlineVariant` |
| Search field padding | `space.lg` | 16 |
| Row height | — | 56 dp min |
| Row padding | `space.lg` h / `space.md` v | 16 h / 12 v |
| Check icon size | — | 24 dp |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| Trigger native name | `titleLarge` | 18 / 600 |
| Trigger English sublabel | `labelMedium` | 12 / 500 |
| Trigger `expand_more` | — | 22 dp icon |
| Sheet row native name | `titleLarge` | 22 / 600 |
| Sheet row English name | `labelMedium` | 13 / 500 |
| Search placeholder | `bodyLarge` | 18 / 400 |

### Color Usage
| Element | Role |
|---|---|
| Trigger background | `surface` (light chip bg) |
| Trigger border | `outline` |
| Trigger native text | `onSurface` |
| Trigger sublabel | `onSurfaceVariant` |
| Trigger `expand_more` | `onSurfaceVariant` |
| Sheet surface | `surfaceContainerHigh` |
| Sheet scrim | `scrim` at 32% |
| Row native text | `onSurface` |
| Row English text | `onSurfaceVariant` |
| Selected check | `primary` |
| Search cursor/outline | `primary` |

### Elevation
- Trigger: level 0 (flat, bordered).
- Trigger pressed: level 1 (tonal + 8% overlay).
- Sheet: level 3.

### Reuse Rules
- LanguageTrigger: appears in PaneHeader of each ConversationHalf (×2) and in Settings (DefaultLanguagesTile).
- LanguagePickerSheet: shared instance — used by both Conversation panes and Settings.
- Guard: selecting the other half's language triggers a swap, not a duplicate `[US-001]`.

### Acceptance Criteria
- [ ] Trigger shows native script + English + chevron `[US-001]`.
- [ ] Sheet is searchable by English or native name `[US-001]`.
- [ ] Selection updates label immediately, sheet closes `[US-001]`.
- [ ] Cannot set A = B; duplicate selection swaps `[US-001]`.
- [ ] Previous language remembered across restarts `[US-001]`.
- [ ] Sheet ≤ 90% screen height, scrollable.
- [ ] Scrim tap and swipe-down dismiss the sheet.
- [ ] Focus trapped inside sheet while open.
- [ ] All rows ≥ 56 dp tap target.

---

## 4. SplitPane

### Purpose
Divides the Conversation Screen into two halves with a divider and SwapButton. Handles axis direction based on orientation `[US-008]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `childA` | `Widget` | required | Content for Pane A (top / left). |
| `childB` | `Widget` | required | Content for Pane B (bottom / right). |
| `orientation` | `Axis` | auto (from `MediaQuery`) | `vertical` for portrait, `horizontal` for landscape. |
| `onSwap` | `VoidCallback` | required | Fires when the swap button is tapped. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onSwap` | Tap on SwapButton | None. Controller swaps `lang_a` ↔ `lang_b`. |

### Internal States
| State | Description |
|---|---|
| Portrait | Vertical split: A on top, B on bottom. |
| Landscape | Horizontal split: A on left, B on right. |
| Animating | Orientation change — axis transition in progress. |

### Animations
| Trigger | Animation | Duration | Curve |
|---|---|---|---|
| Orientation change | Axis cross-fade (rebuild with new `Flex` direction) | 300 ms | emphasized |
| Swap button tap | SwapButton icon rotates 180° | 300 ms | emphasized |

### Accessibility
- SplitPane itself: no semantics (container only).
- Pane A: `Semantics(label: "Speaker A, [language]")`.
- Pane B: `Semantics(label: "Speaker B, [language]")`.
- SwapButton: "Swap the two languages, button."
- Rotated pane: semantic order preserved upright; rotation is visual only.

### Spacing
| Element | Value |
|---|---|
| Divider thickness | 1 dp |
| SwapButton diameter | 46 dp |
| SwapButton offset | Centered on divider (translate -50%, -50%) |
| Pane allocation | 50% / 50% (equal flex) |

### Typography
N/A — SplitPane is a layout container.

### Color Usage
| Element | Role |
|---|---|
| Pane A background | `surfaceContainerLow` (slightly tinted) |
| Pane B background | `surface` |
| Divider | `outlineVariant` |
| SwapButton background | `surfaceContainerHigh` |
| SwapButton border | `outline` |
| SwapButton icon | `primary` |
| SwapButton shadow | `rgba(onSurface, .08)` |

### Elevation
- Divider: level 0.
- SwapButton: level 1 (tonal + soft shadow `0 2px 8px`).

### Reuse Rules
- Single instance on the Conversation Screen. Not used elsewhere.
- Children (ConversationHalf) are self-contained; SplitPane only manages axis and divider.

### Acceptance Criteria
- [ ] Portrait: vertical split (top/bottom) `[US-008]`.
- [ ] Landscape: horizontal split (left/right) `[US-008]`.
- [ ] Top/left pane rotated 180° `[US-008]`.
- [ ] Swap button centered on divider.
- [ ] Swap button 180° rotation animation ≤ 300 ms `[P7]`.
- [ ] Equal 50/50 split.
- [ ] Axis transitions smoothly on orientation change.

---

## 5. ReplayButton

### Purpose
Replays the translation's TTS audio. Always one tap away from a resolved turn `[P6]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `state` | `ReplayState` | required | `off` (hidden), `dim` (38%, audio not ready), `active` (tappable), `playing` (pulsing). |
| `onTap` | `VoidCallback?` | `null` | Fires on tap. `null` when disabled. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onTap` | User taps Replay | None. Controller plays cached TTS audio. |

### Internal States
| State | Opacity | Icon animation | Tappable |
|---|---|---|---|
| `off` | 0 (hidden) | None | No |
| `dim` | 38% | None | No |
| `active` | 100% | None | Yes |
| `playing` | 100% | Pulse (opacity 0.42 → 1.0, 1200 ms loop) | Yes (interrupts and restarts) |

### Animations
| Trigger | Animation | Duration | Curve | Haptic |
|---|---|---|---|---|
| Tap | Icon pulse once | 100 ms | standard | Light tick |
| Playing state | Icon continuous pulse | 1200 ms | ease-in-out, infinite | — |
| Dim → active | Opacity 38% → 100% | 200 ms | emphasized | — |
| Reduce-motion | Pulse disabled; static filled icon | — | — | — |

### Accessibility
- `Semantics(button: true)`.
- Active: "Replay translation, button."
- Dim: "Replay translation, dimmed."
- Playing: "Playing translation."
- Off: excluded from semantics tree.

### Spacing
| Element | Value |
|---|---|
| Button padding | 10 dp vertical / 16 dp horizontal |
| Icon-to-label gap | 6 dp |
| Min height | 48 dp |
| Border radius | `radius.pill` (999) |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| "Replay" label | `labelLarge` | 16 / 600 |

### Color Usage
| Element | Role |
|---|---|
| Background | `secondaryContainer` |
| Icon + label | `secondary` |
| Playing pulse | `secondary` opacity animation |

### Elevation
Level 0 — flat tonal button.

### Reuse Rules
- One per TurnCard (so 2 on screen maximum).
- Never used outside TurnCard.
- One audio stream rule: tapping Replay while TTS is auto-playing interrupts the current stream.

### Acceptance Criteria
- [ ] One tap replays translation audio `[P6]`.
- [ ] Dimmed at 38% while audio is not ready (synthesizing phase).
- [ ] Disabled (38%) while any mic is actively recording.
- [ ] Pulsing icon while playing.
- [ ] Interrupts current audio if tapped during playback (one stream rule).
- [ ] Haptic: light tick on tap.
- [ ] Min hit area 48 dp.

---

## 6. SettingsButton (SettingsIconButton)

### Purpose
Routes to the Settings Screen. Present on both panes so either seated person can reach it in one tap `[P1]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `onTap` | `VoidCallback` | required | Navigates to Settings Screen. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onTap` | User taps the button | None. Router pushes Settings. |

### Internal States
| State | Description |
|---|---|
| Default | `settings` glyph, neutral color. |
| Pressed | 8% overlay + ripple. |

### Animations
| Trigger | Animation | Duration | Haptic |
|---|---|---|---|
| Tap | 8% overlay ripple from touch point | 100 ms | Light tick |
| Route | Shared-axis fade-through to Settings | 250 ms | — |

### Accessibility
- "Settings, button. Double-tap to open settings."
- Min hit area 48 dp (44 dp visual + 4 dp padding).

### Spacing
| Element | Value |
|---|---|
| Visual size | 44 dp diameter circle |
| Hit area | 48 dp (min) |
| Icon size | 24 dp |
| Border | 1 dp, `outline` |
| Border radius | `radius.circle` (50%) |

### Typography
N/A — icon-only.

### Color Usage
| Element | Role |
|---|---|
| Background | `surface` (chip bg) |
| Border | `outline` |
| Icon | `onSurfaceVariant` |
| Pressed overlay | 8% `onSurface` |

### Elevation
Level 0 — flat.

### Reuse Rules
- Appears in PaneHeader of each ConversationHalf (×2 on Conversation Screen).
- Each instance rotates with its pane (the A instance is upside-down physically).
- Not used on any other screen.

### Acceptance Criteria
- [ ] Present on both panes `[P1]`.
- [ ] Routes to Settings in 1 tap `[P1]`.
- [ ] Hit area ≥ 48 dp.
- [ ] Rotates with its pane.

---

## 7. SwapButton

### Purpose
Swaps the two languages between panes in one tap. Languages trade; pane positions and rotation are fixed `[US-002]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `onTap` | `VoidCallback` | required | Triggers the language swap. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onTap` | User taps the button | None. Controller swaps `lang_a` ↔ `lang_b` and persists. |

### Internal States
| State | Description |
|---|---|
| Default | `swap_vert` icon, neutral. |
| Pressed | Scale 0.92. |
| Animating | Icon rotating 180° (cumulative per tap). |

### Animations
| Trigger | Animation | Duration | Curve | Haptic |
|---|---|---|---|---|
| Tap | Icon rotates 180° + label cross-fade on both panes | 300 ms | emphasized | Medium impact |
| Pressed | Scale 0.92 | 100 ms | standard | — |

### Accessibility
- "Swap the two languages, button."
- After swap: announces new pairing via `LiveRegion`.

### Spacing
| Element | Value |
|---|---|
| Button diameter | 46 dp |
| Icon size | 24 dp |
| Position | Centered on the SplitPane divider |
| Border | 1 dp, `outline` |
| Border radius | `radius.circle` (50%) |

### Typography
N/A — icon-only.

### Color Usage
| Element | Role |
|---|---|
| Background | `surfaceContainerHigh` |
| Border | `outline` |
| Icon | `primary` |
| Shadow | `rgba(onSurface, .08)` |

### Elevation
Level 1 — subtle shadow (`0 2px 8px`).

### Reuse Rules
- Single instance, positioned on the SplitPane divider.
- Not used outside ConversationScreen / SplitPane.

### Acceptance Criteria
- [ ] One tap swaps languages `[US-002]`.
- [ ] Swapped pair persisted `[US-002]`.
- [ ] Animation ≤ 300 ms `[P7]`.
- [ ] Pane positions and rotation unchanged — only labels/content trade `[US-002]`.
- [ ] Haptic: medium impact.
- [ ] Hit area ≥ 46 dp.

---

## 8. ProgressIndicator (Phase Indicator)

### Purpose
Invisible component that drives the progressive reveal of TurnCard content and announces phase changes to screen readers. Not a visual progress bar.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `phase` | `ConversationPhase` | required | Current pipeline phase. |

### Callbacks
None — this is an output-only component.

### Internal States
Maps directly to the `ConversationPhase` enum. Each phase determines:
- Which TurnCard lines are visible (shimmer vs solid vs hidden).
- What the `LiveRegion` announces.
- Whether the CancelControl is shown.
- Whether the MicButton is disabled.

| Phase | LiveRegion Announcement |
|---|---|
| `idle` | (silent) |
| `recording` | "Recording" |
| `transcribing` | "Transcribing…" |
| `translating` | "Translating…" |
| `synthesizing` | "Generating audio…" |
| `speaking` | "Translation ready" |
| `failure` | "Error: [message]" |

### Animations
None — ProgressIndicator orchestrates other components' animations, not its own.

### Accessibility
- `LiveRegion(textDirection: TextDirection.ltr, mode: LiveRegionMode.polite)`.
- Announces phase transitions. Does not repeat the same phase.

### Spacing
N/A — invisible.

### Typography
N/A — invisible.

### Color Usage
N/A — invisible.

### Elevation
N/A.

### Reuse Rules
- One per ConversationHalf.
- Reads from `ConversationController` state.
- Coordinates TurnCard, MicButton, and CancelControl states.

### Acceptance Criteria
- [ ] Phase changes announced via `LiveRegion` (polite).
- [ ] No visual output — purely semantic and orchestrating.
- [ ] Does not re-announce the same phase.
- [ ] Each phase maps to correct TurnCard shimmer/solid state.

---

## 9. CancelControl

### Purpose
Allows the user to abort a recording or in-flight translation at any point `[US-005]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `phase` | `ConversationPhase` | required | Determines visibility and visual treatment. |
| `onCancel` | `VoidCallback` | required | Fires on tap. Controller aborts recording + cancels request. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onCancel` | User taps Cancel | None. Controller: stop recording, cancel CancelToken, return to idle. No partial turn saved. |

### Internal States
| Phase | Visible | Visual |
|---|---|---|
| `recording` | Yes | **Text button** ("Cancel") below the MicButton. |
| `transcribing` | Yes | **Pill button** ("✕ Cancel") in the MicButton's footprint. |
| `translating` | Yes | Pill button (same). |
| `synthesizing` | Yes | Pill button (same). |
| All others | No | Hidden. |

### Animations
| Trigger | Animation | Duration | Curve | Haptic |
|---|---|---|---|---|
| Recording → transcribing | Text button cross-fades to pill in mic footprint | 150 ms | emphasized-decel | — |
| Cancel tap confirmed | Pill/text fades out, mic fades in (return to idle) | 150 ms | emphasized-decel | Medium impact |
| Reduce-motion | Instant swap, no cross-fade | 0 ms | — | — |

### Accessibility
- Recording: "Cancel recording, button."
- Pipeline: "Cancel translation, button."
- After cancel: focus returns to MicButton.

### Spacing
| Element | Value |
|---|---|
| Text button padding | 10 dp vertical / 16 dp horizontal |
| Text button min height | 48 dp |
| Pill padding | 14 dp vertical / 24 dp horizontal |
| Pill min height | 56 dp |
| Pill border radius | `radius.pill` (999) |
| Pill icon-to-label gap | 8 dp |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| "Cancel" label | `labelLarge` | 16 / 600 |

### Color Usage
| Element | Role |
|---|---|
| Text button label | `primary` |
| Pill background | `secondaryContainer` |
| Pill icon + label | `onSecondaryContainer` |

### Elevation
Level 0 — flat.

### Reuse Rules
- One per ConversationHalf, visible only during cancelable phases.
- Positioned exactly where the MicButton sits during pipeline phases (same footprint, no layout jump).
- Not used outside Conversation Screen.

### Acceptance Criteria
- [ ] Visible during recording, transcribing, translating, synthesizing `[US-005]`.
- [ ] Cancel stops recording + cancels in-flight request `[US-005]`.
- [ ] UI returns to idle; no partial turn saved `[US-005]`.
- [ ] Text button during recording; pill during pipeline (same footprint as mic).
- [ ] Haptic: medium impact on confirm.
- [ ] Min hit area ≥ 48 dp.

---

## 10. ErrorStrip

### Purpose
Displays error information inside the TurnCard with a retry affordance. Honest, localized error messages — no stack traces, no dead ends `[P12]`.

### Properties
| Property | Type | Default | Description |
|---|---|---|---|
| `error` | `AppError` | required | Sealed error type: `offline`, `timeout`, `rateLimited`, `serverError`. |
| `onRetry` | `VoidCallback` | required | Fires on Retry tap. |

### Callbacks
| Callback | Trigger | Payload |
|---|---|---|
| `onRetry` | User taps the Retry button | None. Controller re-runs the failed step only. |

### Internal States
| Error type | Icon | Message | Detail | Action label |
|---|---|---|---|---|
| `offline` | `wifi_off` | "You're offline" | "Check your connection and try again" | "Retry" |
| `timeout` | `schedule` | "That took too long" | "The translation timed out" | "Retry" |
| `rateLimited` | `hourglass_top` | "Please wait a moment" | "Too many requests" | "Wait" / "Retry" |
| `serverError` | `error` | "Something didn't work" | "Please try again" | "Retry" |

### Animations
| Trigger | Animation | Duration | Curve | Haptic |
|---|---|---|---|---|
| Error appears | Strip fades in | 200 ms | emphasized | — |
| Retry tap | `refresh` icon 360° spin | 300 ms | emphasized | Medium impact |

### Accessibility
- `role: alert`. Announced immediately: "Error: You're offline. Check your connection and try again. Retry, button."
- Retry button: min 44 dp hit area.

### Spacing
| Element | Value |
|---|---|
| Strip padding | 12 dp vertical / 14 dp horizontal |
| Strip border radius | 12 dp |
| Icon-to-text gap | 12 dp |
| Retry button padding | 10 dp vertical / 16 dp horizontal |
| Retry button border radius | `radius.pill` (999) |

### Typography
| Element | Role | Size / Weight |
|---|---|---|
| Error message | `labelLarge` | 16 / 700 |
| Error detail | `labelMedium` | 13 / 400 |
| Retry label | — | 15 / 700 |

### Color Usage
| Element | Role |
|---|---|
| Strip background | `errorContainer` |
| Icon | `onErrorContainer` |
| Message text | `onErrorContainer` |
| Detail text | `onErrorContainer` at 82% opacity |
| Retry button background | `onErrorContainer` |
| Retry button text | `errorContainer` |

### Elevation
Level 0 — flat, inside the card.

### Reuse Rules
- Used inside TurnCard only, replacing the target text block on failure.
- One per TurnCard, so maximum 2 on screen.

### Acceptance Criteria
- [ ] Distinct messages for offline, timeout, rate limit `[P12][US-009][US-010]`.
- [ ] Retry re-runs failed step only `[US-009]`.
- [ ] One silent auto-retry before user sees the strip `[US-009]`.
- [ ] `refresh` icon spins on retry tap.
- [ ] Haptic: medium impact on retry.
- [ ] Announced as alert for TalkBack.
- [ ] Error copy is localized.

---

*Traceability: every component traces to DESIGN_SYSTEM.md tokens and at least one user story or product principle. Changes to component specs are design decisions — update here first.*
