# PRODUCT PRINCIPLES — LinguaBridge

These rules outrank any feature request, roadmap item, or clever idea.
If a proposed change violates one, the change is wrong — not the principle.

## Speed of use
1. Every action in ≤ 2 taps from the conversation screen.
2. Translation starts in under 2 seconds on a good connection — measured from
   end of speech to request in flight, enforced with a per-step latency budget.
3. Cold start to talking in under 3 seconds for a returning user.

## Built for two people, one phone
4. Large fonts, always. Both people read at arm's length across a table.
   If text needs squinting, it's a bug.
5. The turn card always shows both sides — what was heard AND the translation.
   Trust comes from verifiability.
6. No text without a way to hear it. Replay is always one tap away.

## Motion & feel
7. Every animation under 300 ms. Motion confirms; it never entertains at the
   user's expense. (Single exception: the live mic amplitude indicator.)
8. Never block the screen. Progressive reveal over spinners; the user should
   always see the pipeline making progress.

## Respect
9. No ads. Ever.
10. No login. No account required. The app works fully on first launch.
11. No conversation content leaves the pipeline. Audio and text are processed
    and forgotten; analytics count requests, never record them.
12. Errors are honest, human, and in the user's language. No stack traces,
    no "something went wrong" dead ends — say what failed and offer retry.

## Engineering
13. Never overengineer. Build for the version we're shipping; abstract only at
    seams we know will change (session strategy, translation provider).
14. Every hand-written file under 300 lines. Enforced in CI.
15. One way to do each thing. One state solution (Riverpod), one HTTP client
    (Dio), one persistence path per version.

## Product discipline
16. The conversation loop is the product. Any feature that doesn't make two
    people understand each other faster goes to the roadmap, not the codebase.
17. Ship, then listen. A smaller app in users' hands beats a bigger app in progress.
