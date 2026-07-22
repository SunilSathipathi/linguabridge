# STATE MACHINE — LinguaBridge

**The Conversation Phase Machine.**
The turn card renders this machine directly — each phase has one honest visual, no ambiguous spinners `[P8]`.

Traces to PRODUCT_PRINCIPLES.md, USER_STORIES.md, and DESIGN_SYSTEM.md.

---

## Overview

The conversation controller manages a single `ConversationPhase` enum that drives the entire Conversation Screen UI. The phase machine is the heart of the app `[P16]`.

```
ConversationState = {
  phase: ConversationPhase,
  turns: List<Turn>,
  activeSpeaker: Speaker? (A or B),
}
```

---

## States

### 1. Idle

#### Entry Condition
- App launches to Conversation (returning user).
- Onboarding completes → first Conversation load.
- Pipeline completes (`speaking` → `idle`).
- Cancel confirmed (any cancelable phase → `idle`).
- Error dismissed or retried successfully.
- Permission re-granted after denial.

#### Exit Condition
- User taps MicButton → `Recording`.

#### Visible UI
| Element | State |
|---|---|
| MicButton | `idle` — `mic` glyph, `primary` fill, level 2 elevation, tappable. |
| TurnCard | Empty (first run) or last resolved turn (subsequent). |
| ReplayButton | `active` on last resolved card; hidden if no turns. |
| CancelControl | Hidden. |
| LanguageTrigger | Enabled, tappable. |
| SettingsButton | Enabled, tappable. |
| SwapButton | Enabled, tappable. |
| Empty prompt | Visible if no turns: bilingual "Tap to speak" + native script. |

#### Allowed Actions
- Tap MicButton → begin recording.
- Tap LanguageTrigger → open LanguagePickerSheet.
- Tap SettingsButton → navigate to Settings.
- Tap SwapButton → swap languages.
- Tap ReplayButton → replay last translation.

#### Disabled Actions
None — all controls are live in idle.

#### Animations
- Card settles to elevation level 1 (if coming from `speaking`).
- MicButton returns to `idle` glyph with 150 ms cross-fade.

#### Events
| Event | Source | Handler |
|---|---|---|
| `micTapped` | User | Transition to `Recording` for the tapped half. |
| `languageChanged` | LanguagePickerSheet | Update `lang_a` or `lang_b`, persist. |
| `swapTapped` | SwapButton | Swap `lang_a` ↔ `lang_b`, persist. |
| `replayTapped` | ReplayButton | Play cached TTS audio. |
| `settingsTapped` | SettingsButton | Push Settings route. |

#### Transitions
| Trigger | → State |
|---|---|
| `micTapped` | `Recording` |

#### Error Handling
N/A — idle has no pending operations.

#### Retry Behaviour
N/A.

#### Cancellation Behaviour
N/A.

---

### 2. Recording

#### Entry Condition
- User taps MicButton while in `Idle`.
- `activeSpeaker` set to the tapping half (A or B).

#### Exit Condition
- User taps MicButton again (stop) → `Transcribing`.
- User taps Cancel → `Idle`.
- Auto-stop at ~30 s → `Transcribing`.
- Permission revoked mid-recording → `PermissionDenied`.

#### Visible UI
| Element | State |
|---|---|
| MicButton (active half) | `recording` — `stop` glyph, amplitude ring visible, level 3 elevation. |
| MicButton (other half) | `disabled` — 38% opacity, no ring, no ripple. |
| AmplitudeRing | Visible, radius driven by live `amplitude` stream. |
| TurnCard | Cleared for new turn (previous card hidden or replaced). |
| CancelControl | Visible — **text button** "Cancel" below mic. |
| LanguageTrigger | Disabled (cannot change language mid-recording). |
| SwapButton | Disabled. |
| ReplayButton (other half) | Disabled at 38% (protects audio session). |
| Status text | "Listening" / native equivalent (e.g. "கேட்கிறது…"). |

#### Allowed Actions
- Tap MicButton (same half) → stop recording, begin pipeline.
- Tap Cancel → abort recording, return to idle.

#### Disabled Actions
- Tap MicButton (other half) — disabled.
- Tap LanguageTrigger — disabled.
- Tap SwapButton — disabled.
- Tap ReplayButton — disabled on both halves.
- Tap SettingsButton — disabled.

#### Animations
| Element | Animation |
|---|---|
| MicButton | `mic` → `stop` cross-fade (150 ms). Shadow deepens. |
| AmplitudeRing | Continuous expansion/contraction tracking amplitude. |
| Status text | Fades in (200 ms). |

#### Events
| Event | Source | Handler |
|---|---|---|
| `micTapped` | User (same half) | Stop recording → transition to `Transcribing`. |
| `cancelTapped` | CancelControl | Abort recording, delete temp file → transition to `Idle`. |
| `autoStopReached` | AudioRecorder (30 s timer) | Same as `micTapped` + gentle visual cue. |
| `amplitudeUpdate` | AudioRecorder stream | Update `amplitude` → drives ring animation. |
| `permissionRevoked` | System | Transition to `PermissionDenied`. |

#### Transitions
| Trigger | → State |
|---|---|
| `micTapped` (stop) | `Transcribing` |
| `cancelTapped` | `Idle` |
| `autoStopReached` | `Transcribing` |
| `permissionRevoked` | `PermissionDenied` |

#### Error Handling
- Recorder initialization failure → transition to `Failure` with appropriate error.
- Permission revoked mid-recording → `PermissionDenied`.

#### Retry Behaviour
N/A — recording errors are not retryable (restart the flow).

#### Cancellation Behaviour
- Cancel stops the recorder immediately.
- Temporary audio file deleted from device.
- No partial turn saved.
- UI returns to `Idle` with 150 ms cross-fade.
- Haptic: medium impact on cancel confirm.

---

### 3. Transcribing

#### Entry Condition
- Recording stops (user tap or auto-stop).
- Audio file ready for STT.

#### Exit Condition
- STT succeeds → `Translating`.
- STT fails → `Failure`.
- User cancels → `Idle`.

#### Visible UI
| Element | State |
|---|---|
| TurnCard source line | **Skeleton shimmer** (82% width × 34 dp). |
| TurnCard source label | Visible: "🎤 [source language]". |
| TurnCard target section | **Hidden** (divider and target not yet shown). |
| MicButton | Hidden (replaced by CancelControl). |
| CancelControl | Visible — **pill button** "✕ Cancel" in mic footprint. |
| LanguageTrigger | Disabled. |
| SwapButton | Disabled. |

#### Allowed Actions
- Tap Cancel → abort pipeline.

#### Disabled Actions
All controls except Cancel.

#### Animations
| Element | Animation |
|---|---|
| Shimmer | `surfaceContainerHigh` gradient sweep, 1200 ms loop. |
| Card appearance | Fade in + rise 4 dp (200 ms, emphasized). |

#### Events
| Event | Source | Handler |
|---|---|---|
| `sttSuccess` | TranslationRepository | Store transcript → transition to `Translating`. |
| `sttFailure` | TranslationRepository | Transition to `Failure`. |
| `cancelTapped` | CancelControl | Cancel CancelToken → transition to `Idle`. |

#### Transitions
| Trigger | → State | Data |
|---|---|---|
| `sttSuccess` | `Translating` | `sourceText` populated |
| `sttFailure` | `Failure` | `AppError` |
| `cancelTapped` | `Idle` | — |

#### Error Handling
- Network timeout → one silent auto-retry → if still fails → `Failure`.
- Offline detected → `Failure(offline)`.

#### Retry Behaviour
One automatic silent retry on transient failure (timeout / 5xx) before exposing error to user.

#### Cancellation Behaviour
- CancelToken cancels the in-flight STT request.
- Temporary audio file deleted.
- No partial turn saved.
- UI returns to `Idle`.

---

### 4. Translating

#### Entry Condition
- STT completes successfully. `sourceText` is available.

#### Exit Condition
- Translation succeeds → `Synthesizing`.
- Translation fails → `Failure`.
- User cancels → `Idle`.

#### Visible UI
| Element | State |
|---|---|
| TurnCard source line | **Solid text** (transcript revealed with fade + rise). |
| TurnCard target label | Visible: "→ [target language]". |
| TurnCard target line | **Skeleton shimmer** (66% width × 34 dp). |
| TurnCard divider | Visible (between source and target sections). |
| CancelControl | Visible — pill. |
| ReplayButton | Hidden. |

#### Allowed Actions
- Tap Cancel → abort pipeline.

#### Disabled Actions
All controls except Cancel.

#### Animations
| Element | Animation |
|---|---|
| Source text reveal | Fade in + rise 4 dp (200 ms). |
| Target shimmer | Gradient sweep (1200 ms loop). |
| Divider | Fades in with target section (200 ms). |

#### Events
| Event | Source | Handler |
|---|---|---|
| `translateSuccess` | TranslationRepository | Store translation → transition to `Synthesizing`. |
| `translateFailure` | TranslationRepository | Transition to `Failure`. |
| `cancelTapped` | CancelControl | Cancel CancelToken → transition to `Idle`. |

#### Transitions
| Trigger | → State | Data |
|---|---|---|
| `translateSuccess` | `Synthesizing` | `targetText` populated |
| `translateFailure` | `Failure` | `AppError` |
| `cancelTapped` | `Idle` | — |

#### Error Handling
- Same as Transcribing: one silent auto-retry, then `Failure`.

#### Retry Behaviour
One automatic silent retry on transient failure.

#### Cancellation Behaviour
- CancelToken cancels the in-flight translation request.
- Partial turn (source only) discarded.
- UI returns to `Idle`.

---

### 5. Synthesizing

#### Entry Condition
- Translation completes successfully. `targetText` is available.

#### Exit Condition
- TTS audio ready → `Speaking`.
- TTS fails → `Failure`.
- User cancels → `Idle`.

#### Visible UI
| Element | State |
|---|---|
| TurnCard source line | Solid text. |
| TurnCard target line | **Solid text** (translation revealed with fade + rise). |
| ReplayButton | **Dimmed** at 38% opacity (audio not yet ready). |
| CancelControl | Visible — pill. |

#### Allowed Actions
- Tap Cancel → abort pipeline.

#### Disabled Actions
All controls except Cancel. ReplayButton visible but non-interactive (dimmed).

#### Animations
| Element | Animation |
|---|---|
| Target text reveal | Fade in + rise 4 dp (200 ms). |
| ReplayButton | Fades in at 38% (200 ms). |

#### Events
| Event | Source | Handler |
|---|---|---|
| `ttsSuccess` | TranslationRepository | Audio URL/data ready → transition to `Speaking`. |
| `ttsFailure` | TranslationRepository | Transition to `Failure`. |
| `cancelTapped` | CancelControl | Cancel CancelToken → transition to `Idle`. |

#### Transitions
| Trigger | → State | Data |
|---|---|---|
| `ttsSuccess` | `Speaking` | `audioUrl` populated |
| `ttsFailure` | `Failure` | `AppError` |
| `cancelTapped` | `Idle` | — |

#### Error Handling
One silent auto-retry, then `Failure`.

#### Retry Behaviour
One automatic silent retry on transient failure.

#### Cancellation Behaviour
- CancelToken cancels the in-flight TTS request.
- Partial turn (source + target text, no audio) discarded.
- UI returns to `Idle`.

---

### 6. Speaking

#### Entry Condition
- TTS audio is ready. Auto-play begins immediately.

#### Exit Condition
- Audio playback completes → `Idle`.
- User taps Replay → re-plays (stays in `Speaking` or transitions to `Idle` first).

#### Visible UI
| Element | State |
|---|---|
| TurnCard | Full content: source + target + ReplayButton. **Elevation level 2** (lifted). |
| ReplayButton | **Active** — pulsing icon (opacity 0.42 → 1.0, 1200 ms). |
| MicButton | Returns to `idle` (tappable — user can start a new recording). |
| CancelControl | Hidden. |
| LanguageTrigger | Enabled. |
| SwapButton | Enabled. |
| SettingsButton | Enabled. |

#### Allowed Actions
- Tap ReplayButton → re-play audio (interrupts if still playing).
- Tap MicButton → start new recording (audio stops, new pipeline begins).
- Tap LanguageTrigger, SwapButton, SettingsButton — all re-enabled.

#### Disabled Actions
None — all controls active.

#### Animations
| Element | Animation |
|---|---|
| Card elevation | Level 1 → 2 (tonal tint shift, 200 ms). |
| ReplayButton icon | Continuous pulse (1200 ms loop). |
| Audio waveform | Subtle visual pulse on the card (optional, subtle). |

#### Events
| Event | Source | Handler |
|---|---|---|
| `audioComplete` | AudioPlayer | Transition to `Idle`. Card settles to level 1. |
| `replayTapped` | ReplayButton | Restart audio playback. Light tick haptic. |
| `micTapped` | MicButton | Stop audio → transition to `Recording`. |

#### Transitions
| Trigger | → State |
|---|---|
| `audioComplete` | `Idle` |
| `micTapped` | `Recording` |

#### Error Handling
- Audio playback failure → transition to `Idle` with card at level 1. ReplayButton remains `active` for retry.

#### Retry Behaviour
User can tap Replay manually. No automatic retry for playback.

#### Cancellation Behaviour
N/A — Speaking is not cancelable. Audio plays to completion or is interrupted by a new action.

---

### 7. Failure

#### Entry Condition
- Any pipeline step fails after the silent auto-retry:
  - STT failure (transcribing → failure)
  - Translation failure (translating → failure)
  - TTS failure (synthesizing → failure)

#### Exit Condition
- User taps Retry → re-runs the failed step.
- User taps MicButton → starts fresh recording.

#### Visible UI
| Element | State |
|---|---|
| TurnCard | Shows whatever data arrived before the failure (source if STT succeeded, both if TTS failed). |
| ErrorStrip | Visible inside the card: icon + message + detail + Retry button `[P12]`. |
| MicButton | `idle` — re-enabled, tappable. |
| CancelControl | Hidden. |
| LanguageTrigger | Enabled. |
| SwapButton | Enabled. |
| ReplayButton | Hidden (target may not have audio). |

#### Error Messages
| Error Type | Icon | Message | Detail |
|---|---|---|---|
| `offline` | `wifi_off` | "You're offline" | "Check your connection and try again" |
| `timeout` | `schedule` | "That took too long" | "The translation timed out" |
| `rateLimited` | `hourglass_top` | "Please wait a moment" | "Too many requests" |
| `serverError` | `error` | "Something didn't work" | "Please try again" |

#### Allowed Actions
- Tap Retry → re-run the failed step only (not the whole pipeline) `[US-009]`.
- Tap MicButton → discard failed turn, start fresh.
- Tap LanguageTrigger, SwapButton, SettingsButton — all enabled.

#### Disabled Actions
- ReplayButton — no audio available.

#### Animations
| Element | Animation |
|---|---|
| ErrorStrip | Fades in (200 ms, emphasized). |
| Retry tap | `refresh` glyph 360° spin (300 ms, emphasized). Medium impact haptic. |

#### Events
| Event | Source | Handler |
|---|---|---|
| `retryTapped` | ErrorStrip | Re-run failed step → transition to the step that failed. |
| `micTapped` | MicButton | Discard failed turn → transition to `Recording`. |

#### Transitions
| Trigger | → State |
|---|---|
| `retryTapped` (STT failed) | `Transcribing` |
| `retryTapped` (translate failed) | `Translating` |
| `retryTapped` (TTS failed) | `Synthesizing` |
| `micTapped` | `Recording` |

#### Error Handling
- Retry may itself fail → remains in `Failure` with updated message.
- Each retry gets its own silent auto-retry (one attempt before showing error again).

#### Retry Behaviour
- Retry re-runs **only the failed step**, preserving data from successful prior steps.
- One silent auto-retry per attempt before exposing error.
- No retry limit in v1.0 (user can tap as many times as they want).

#### Cancellation Behaviour
N/A — Failure is a terminal state until user acts.

---

### 8. Offline

#### Entry Condition
- Pre-flight connectivity check fails **before** the pipeline starts.
- Detected via `connectivity_plus` before sending the first API request.

#### Exit Condition
- User taps Retry (re-checks connectivity).
- User taps MicButton (starts fresh, connectivity re-checked).

#### Visible UI
| Element | State |
|---|---|
| ErrorStrip | Full-width strip above the mic area: `wifi_off` + "You're offline" + "Check your connection and try again" + Retry `[US-009]`. |
| MicButton | `idle` — visible below the error strip. |
| CancelControl | Hidden. |
| TurnCard | Last resolved turn (if any) or empty. |

#### Allowed Actions
- Tap Retry → re-check connectivity.
- Tap MicButton → attempt recording (connectivity re-checked on pipeline start).

#### Disabled Actions
None — user can always attempt to act.

#### Animations
| Element | Animation |
|---|---|
| ErrorStrip | Fades in (200 ms). |
| Retry | `refresh` glyph 360° spin (300 ms). |

#### Events
| Event | Source | Handler |
|---|---|---|
| `retryTapped` | ErrorStrip | Re-check connectivity → if online, transition to `Idle`; if still offline, remain with updated timestamp. |
| `micTapped` | MicButton | Attempt recording. If still offline, show error immediately. |

#### Transitions
| Trigger | → State |
|---|---|
| `retryTapped` (online) | `Idle` |
| `retryTapped` (still offline) | `Offline` (stay) |
| `micTapped` | `Recording` (if online) or `Offline` (stay) |

#### Error Handling
Offline is itself an error state. Retry simply re-checks.

#### Retry Behaviour
No auto-retry — the check is instant. User controls retry pace.

#### Cancellation Behaviour
N/A.

---

### 9. PermissionDenied

#### Entry Condition
- Mic permission denied during onboarding `[US-004]`.
- Mic permission denied when tapping MicButton.
- Mic permission revoked by system while app is in background.

#### Exit Condition
- User returns from system Settings with permission granted.
- User taps "Enable in Settings" and grants permission.

#### Visible UI
| Element | State |
|---|---|
| MicButton | `permissionDenied` — `mic_off` glyph, `primaryContainer` fill, no ring. |
| Permission message | "Microphone access needed" (`titleLarge`). |
| Explanation | "LinguaBridge needs the mic to hear and translate speech. Nothing is recorded or stored." (`bodyLarge`). |
| "Enable in Settings" button | Filled-tonal button (`secondaryContainer`). Opens system app settings. |
| CancelControl | Hidden. |
| TurnCard | Last resolved turn (if any) or empty. |

#### Allowed Actions
- Tap "Enable in Settings" → opens system settings for the app.
- Tap MicButton (mic_off) → shows the same permission UI.

#### Disabled Actions
- Recording is impossible — mic is the only disabled action.
- LanguageTrigger, SwapButton, SettingsButton remain enabled.

#### Animations
| Element | Animation |
|---|---|
| Permission UI | Cross-fade in (200 ms, emphasized). |
| Return from settings | Re-check permission. If granted, cross-fade to `idle` (200 ms). |

#### Events
| Event | Source | Handler |
|---|---|---|
| `enableSettingsTapped` | Button | Launch system app settings intent. |
| `appResumed` | System (lifecycle) | Re-check mic permission. If granted → `Idle`. |
| `permissionGranted` | permission_handler | Transition to `Idle`. |

#### Transitions
| Trigger | → State |
|---|---|
| `permissionGranted` | `Idle` |
| `appResumed` (still denied) | `PermissionDenied` (stay) |

#### Error Handling
- Never a dead-end: always show "Enable in Settings" `[P12]`.
- If system settings can't be opened: show a text instruction instead.

#### Retry Behaviour
Permission is re-checked on every `appResumed` lifecycle event.

#### Cancellation Behaviour
N/A.

---

## State Machine Diagram

```mermaid
stateDiagram-v2
    [*] --> Idle : App launch / Onboarding complete

    Idle --> Recording : micTapped
    
    Recording --> Transcribing : micTapped (stop) / autoStop
    Recording --> Idle : cancelTapped
    Recording --> PermissionDenied : permissionRevoked
    
    Transcribing --> Translating : sttSuccess
    Transcribing --> Failure : sttFailure
    Transcribing --> Idle : cancelTapped
    
    Translating --> Synthesizing : translateSuccess
    Translating --> Failure : translateFailure
    Translating --> Idle : cancelTapped
    
    Synthesizing --> Speaking : ttsSuccess
    Synthesizing --> Failure : ttsFailure
    Synthesizing --> Idle : cancelTapped
    
    Speaking --> Idle : audioComplete
    Speaking --> Recording : micTapped
    
    Failure --> Transcribing : retryTapped (STT failed)
    Failure --> Translating : retryTapped (translate failed)
    Failure --> Synthesizing : retryTapped (TTS failed)
    Failure --> Recording : micTapped
    
    Idle --> Offline : connectivityCheckFailed
    Offline --> Idle : retryTapped (online)
    
    Idle --> PermissionDenied : micPermissionDenied
    PermissionDenied --> Idle : permissionGranted
```

## Pipeline Flow Diagram

```mermaid
flowchart LR
    A[🎤 Record] --> B[Worker /stt\nSaarika]
    B --> C[Worker /translate\nMayura]
    C --> D[Worker /tts\nBulbul]
    D --> E[🔊 Auto-play\n+ Turn Card]
    
    B -.->|failure| F[ErrorStrip\n+ Retry]
    C -.->|failure| F
    D -.->|failure| F
    F -.->|retry| B
    F -.->|retry| C
    F -.->|retry| D
```

## Cancel Flow Diagram

```mermaid
flowchart TD
    R[Recording] -->|Cancel| I[Idle]
    T1[Transcribing] -->|Cancel| I
    T2[Translating] -->|Cancel| I
    S[Synthesizing] -->|Cancel| I
    
    R -->|Cancel| D1[Stop recorder]
    T1 -->|Cancel| D2[CancelToken → abort STT]
    T2 -->|Cancel| D3[CancelToken → abort translate]
    S -->|Cancel| D4[CancelToken → abort TTS]
    
    D1 --> D5[Delete temp audio file]
    D2 --> D6[Discard partial turn]
    D3 --> D6
    D4 --> D6
    D5 --> I
    D6 --> I
```

## Progressive Reveal Diagram

```mermaid
flowchart TD
    subgraph TurnCard
        SRC_LABEL["🎤 Source Language"]
        SRC_TEXT["Source text"]
        DIV["─── divider ───"]
        TGT_LABEL["→ Target Language"]
        TGT_TEXT["Target text"]
        REPLAY["🔊 Replay"]
    end
    
    T1[transcribing] -->|shimmer| SRC_TEXT
    T1 -->|visible| SRC_LABEL
    T1 -->|hidden| DIV
    T1 -->|hidden| TGT_LABEL
    T1 -->|hidden| TGT_TEXT
    T1 -->|hidden| REPLAY
    
    T2[translating] -->|solid| SRC_TEXT
    T2 -->|visible| DIV
    T2 -->|visible| TGT_LABEL
    T2 -->|shimmer| TGT_TEXT
    T2 -->|hidden| REPLAY
    
    T3[synthesizing] -->|solid| SRC_TEXT
    T3 -->|solid| TGT_TEXT
    T3 -->|dimmed 38%| REPLAY
    
    T4[speaking] -->|solid| SRC_TEXT
    T4 -->|solid| TGT_TEXT
    T4 -->|active pulsing| REPLAY
```

## Retry Behaviour — Sequence

```mermaid
sequenceDiagram
    participant U as User
    participant C as Controller
    participant R as Repository
    participant W as Worker

    U->>C: micTapped (stop)
    C->>R: transcribe(audio)
    R->>W: POST /stt
    W-->>R: 500 Server Error
    Note over R: Silent auto-retry #1
    R->>W: POST /stt (retry, jittered)
    W-->>R: 500 Server Error
    R-->>C: sttFailure(timeout)
    C->>C: phase = Failure
    Note over U: Sees ErrorStrip: "That took too long" + Retry

    U->>C: retryTapped
    C->>R: transcribe(audio) — same step
    R->>W: POST /stt
    W-->>R: 200 OK + transcript
    R-->>C: sttSuccess(transcript)
    C->>C: phase = Translating
    Note over U: Source text reveals, target shimmer begins
```

---

*Traceability: this state machine is the single source of truth for the ConversationController's phase transitions. The TurnCard, MicButton, CancelControl, and ProgressIndicator all render directly from this phase. Any change here is an architecture decision — update this file first.*
