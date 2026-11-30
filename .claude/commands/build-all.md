---
description: AUTOMATIC MODE — build every remaining phase of PLAN.md back-to-back without stopping.
---
Run Mozhi's build in **automatic mode**. Read `CLAUDE.md`, `SPEC.md`, `PLAN.md`
and `git log`, find the first unfinished phase, and then loop:

1. Delegate the phase to its owning subagent.
2. Run `flutter analyze` and fix every issue.
3. Run the phase's tests; fix failures.
4. If the phase touches audio or speech, run `/verify-voice-off`; fix violations.
5. Commit: `feat(<scope>): phase N — <summary>`.
6. Append a one-line status to `BUILD_LOG.md`.
7. Continue immediately with the next phase. **Do not stop to ask for review.**

Only stop when all 8 phases are committed, or when a decision cannot be undone
and could reasonably go either way (e.g. deleting user data, force-pushing) —
then write the question into `BUILD_LOG.md` and stop.

Finish with a summary of every phase, test results, and the voice-off verdict.
