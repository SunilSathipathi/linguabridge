# USER STORIES — LinguaBridge

**Scope:** v1.0 only. v1.1+ stories (history, favorites, copy/share, QR) are
listed at the end as a backlog placeholder, not detailed.

**Conventions**
- Stable ID per story (US-0XX) — referenced in commits and milestones.
- Acceptance criteria are testable: each maps to a widget test, unit test, or manual check.
- [P#] traces to PRODUCT_PRINCIPLES.md (e.g. [P1] = ≤2 taps).

--------------------------------------------------------------------------------

## Epic 1 — Language Selection

### US-001 — Choose my language
As a Telugu speaker
I want to choose my language from a dropdown
So that I can speak Telugu and be understood.

Acceptance Criteria
✓ Dropdown opens on tap, lists all supported languages in native script + English (e.g. తెలుగు · Telugu)
✓ List is searchable by typing (matches English or native name)
✓ Selecting closes the sheet and updates that half's label immediately
✓ Previous language remembered across restarts [shared_prefs]
✓ Cannot set A = B; picking a duplicate swaps them instead

### US-002 — Swap the two languages
As a user
I want one control that swaps Language A and Language B
So that I can flip direction without reopening both dropdowns.

Acceptance Criteria
✓ One tap swaps top/bottom [P1]
✓ Swapped pair is persisted
✓ Swap animation ≤ 300 ms [P7]

--------------------------------------------------------------------------------

## Epic 2 — Recording

### US-003 — Start and stop recording
As a user
I tap the microphone → recording starts → live wave animation → tap again stops.

Acceptance Criteria
✓ First tap starts recording; waveform/amplitude animation shows it's listening
✓ Second tap stops and begins the pipeline
✓ Mic is the largest target on screen (88dp) [P4]
✓ Only one side records at a time; the other side's mic is disabled
✓ Auto-stops at max duration (~30s) to protect quota, with a gentle cue

### US-004 — Grant microphone permission
As a first-time user
I want to be asked for mic access at the right moment, with a plain reason.

Acceptance Criteria
✓ Requested during onboarding, after a one-line reason
✓ Granted → proceed to "Start Talking"
✓ Denied → inline state + "Enable in Settings" shortcut, no crash/dead-end [P12]
✓ Permission re-checked on return from system settings

### US-005 — Cancel a recording or in-flight translation
As a user
I want to abort a recording or a slow translation.

Acceptance Criteria
✓ Visible cancel/stop control during recording, transcribing, translating, synthesizing
✓ Cancel stops recording and cancels in-flight request (CancelToken)
✓ After cancel, UI returns to idle with no partial turn saved

--------------------------------------------------------------------------------

## Epic 3 — Translation Pipeline

### US-006 — Speak and get a translation
As a user
Speech goes to Sarvam (via Worker) → translation → voice plays automatically.

Acceptance Criteria
✓ On stop: STT → Translate → TTS
✓ Translated audio auto-plays once on completion
✓ Request in flight within 2s of end-of-speech on a good connection [P2]
✓ Recording file deleted from device after successful transcription [P11]

### US-007 — See both what I said and the translation
As a user
I want the turn card to show my transcript AND the translation together.

Acceptance Criteria
✓ Source language + transcript on top, target language + translation below
✓ Renders progressively: transcript after STT, translation after translate — no spinner-only wait [P8]
✓ Both texts use large, arm's-length type [P4]
✓ 🔊 Replay re-plays the translation audio on demand [P6]

### US-008 — Reply as the other person
As the second speaker
I want to tap my rotated half and respond in my language.

Acceptance Criteria
✓ Top half rotated 180° so the person across the table reads upright
✓ Tapping the other half's mic records in that half's language and translates back
✓ Latest turn per speaker visible on their half
✓ Turns persist for the current session in memory only; closing the app clears them (history = v1.1)

--------------------------------------------------------------------------------

## Epic 4 — Reliability

### US-009 — Recover from a network error
As a user on a flaky connection
I want a clear message and a Retry button when translation fails.

Acceptance Criteria
✓ Network/timeout/server errors → short, human message in the app's language [P12]
✓ Retry re-runs the failed step (not the whole conversation)
✓ One automatic silent retry on transient failure before the user sees an error
✓ Offline detected pre-flight → distinct "You're offline" message

### US-010 — Hit a rate limit gracefully
As a heavy user (or during abuse)
I want to be told when I've hit the usage limit.

Acceptance Criteria
✓ Worker returns a rate-limit signal; app maps it to a friendly "Please wait a moment"
✓ No stack trace, no silent failure [P12]

--------------------------------------------------------------------------------

## Epic 5 — Onboarding & Settings

### US-011 — Get set up on first launch
As a brand-new user
I want a guided setup so I'm talking within seconds.

Acceptance Criteria
✓ Flow is exactly: Choose Language A → Choose Language B → Allow Microphone → Start Talking
✓ One action per full screen, large targets
✓ Completing sets onboarding_complete=true; never shows again unless reset
✓ Returning users skip straight to Conversation from Splash [P3]

### US-012 — Adjust settings
As a user
I want a settings screen for theme, defaults, and voice speed.

Acceptance Criteria
✓ Theme System/Light/Dark, applied immediately and persisted
✓ Default languages editable
✓ TTS voice speed adjustable, persisted, applied to next playback
✓ About section: privacy notice, licenses, version
✓ Reachable from Conversation in ≤ 2 taps [P1]

--------------------------------------------------------------------------------

## Backlog (not in v1.0 — placeholders only)
- US-101  Conversation history (v1.1)
- US-102  Favorite / pin a turn (v1.1)
- US-103  Copy & share a translation (v1.1)
- US-104  QR pairing between two phones (v2.0)
- US-105  Phone-to-phone real-time conversation (v2.0)

--------------------------------------------------------------------------------
Every v1.0 story maps to milestones in linguabridge-plan.md §10.
Epics 1, 3, 5 build against the fake repository in W1·M1;
Epic 2 and the live half of Epics 3–4 land in W2·M2–M3.
