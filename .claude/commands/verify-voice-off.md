---
description: Prove the core app works with audio OFF, offline, and no microphone.
---
Verify Mozhi's non-negotiable rule: **voice is optional**.

1. Confirm the master voice toggle set to OFF makes `AudioService` resolve to
   `SilentAudio` and `audioAvailableProvider` return false.
2. Statically check that no file under `lib/features/{home,learn,grow}` or
   `lib/data` imports a concrete audio/speech engine or `dio`/network for a core
   path. Report any that do (file + line).
3. Confirm the FSRS due-queue excludes `audioMode == needs` cards when
   `audioEnabled == false` (point to the test; add one if missing).
4. Walk the core loop in code/tests: home → topic → flashcards (flip + rate) →
   quick quiz (non-audio variant) → lesson complete → progress. Confirm none throw
   or block without network/mic/audio.
5. Report PASS/FAIL with a short list of any violations and how to fix them.
Do not change product behavior while verifying; only report (and add tests).
