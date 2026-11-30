# CLAUDE.md — Mozhi

Project memory for Claude Code. Read this first, every session.

## What Mozhi is
A Flutter language-learning app. **Malayalam first**, more languages via
downloadable packs. Flashcards + spaced repetition + reading a new script +
optional pronunciation (listen) and speaking practice.

Mascot: **Kili**, a Kerala mynah (birds that mimic speech). App name **Mozhi**
(മൊഴി = "speech / language").

The full product spec is in `SPEC.md`. The phased build plan with acceptance
criteria is in `PLAN.md`. Build order and ownership are driven by the agents in
`.claude/agents/`.

## Automatic mode is ON
The owner asked for a hands-off build. Wherever an agent file says "stop for
review", instead **commit the phase, log it in `BUILD_LOG.md`, and continue** to
the next phase (use `/build-all`). Do not pause for approval. Only stop for an
irreversible decision that could reasonably go either way (deleting data,
force-pushing, rewriting published history) — write the question to
`BUILD_LOG.md` and stop there.

## The one rule that must never break
**Voice is an optional layer, never a dependency.**
- Core features — flashcards, spaced repetition, reading/tracing the script,
  MCQ/match quizzes, milestones, progress — MUST work fully with **audio OFF and
  offline**, with no network and no microphone.
- Every exercise/card declares an `AudioMode`: `needs`, `enhances`, or `ignores`.
  The review queue must **never serve an `needs`-audio card when audio is
  unavailable or disabled** — it swaps in a reading/recall variant instead.
- Pronunciation is behind one `AudioService` interface with graceful fallback:
  **cached clip → on-device TTS → online (Sarvam → Bhashini) → silent**.
- Any PR that makes a core screen hard-depend on network or mic is wrong.
  `/verify-voice-off` must pass.

## Learning method (shapes product decisions)
1. **Frequency first** — teach the most useful words first (`freqRank`). The
   spine is the "Core 1000".
2. **Speak from day one** — the Speak tab is open immediately, never gated.
3. **Goals = real abilities** — milestones like "order food", not "Level 4".
4. **Grammar is optional and last** — never a gate.
5. **Make it fun** — interest-based content, streaks, Kili.
6. **Mistakes still communicate** — encouraging feedback ("Understood!"), never
   a harsh red cross for an imperfect ending.

## Architecture
Feature-first. State with Riverpod, routing with go_router.
```
lib/
  core/      theme, router, services (AudioService lives here)
  data/      models, srs (FSRS), repositories
  features/  onboarding, home, learn, speak, grow, packs, profile
  common/    shared widgets (KiliMascot, GradientCard, ...)
assets/packs/ml-core.json   the bundled Malayalam pack
```
- **Spaced repetition:** FSRS (`lib/data/srs/fsrs.dart`). Pure Dart, unit-tested.
- **Storage:** the initial scaffold keeps review state **in memory + JSON asset**
  so the app runs immediately. The `mozhi-flashcard-engine` agent swaps in
  **Isar** for persistence (add `isar`, run `build_runner`). Do not add Isar
  codegen to a file without wiring build_runner, or the app stops compiling.
- **Packs:** self-contained JSON (schema in `SPEC.md`). Adding a language is a
  data task, not a code change.

## Conventions
- Dart: `flutter format`, `flutter analyze` clean before committing. Follow
  `analysis_options.yaml` (flutter_lints).
- Null-safe, prefer `final`, small widgets, no business logic in widgets (push to
  providers/services).
- No secrets in the repo. Sarvam / Bhashini keys come from `--dart-define`
  (`SARVAM_API_KEY`) or a server proxy. `AudioService` must read them from config,
  never hardcode.
- Malayalam renders with **Baloo Chettan 2**; UI is **Poppins**; Hindi/Punjabi
  glosses use Noto Sans Devanagari / Gurmukhi. Use the `ScriptText` widget so the
  right font + fallback is always applied.
- Commit style: `feat(scope): …`, `fix(scope): …`. One agent stage per PR-sized
  commit. End commit messages with the standard co-author trailer.

## Definition of done for any screen
Runs with audio off and offline · matches the design tokens · no hard gates ·
encouraging copy · `flutter analyze` clean · a basic widget test exists.

## Useful
- Sarvam TTS: `POST https://api.sarvam.ai/text-to-speech`, header
  `api-subscription-key`, body `{text, target_language_code:"ml-IN", speaker,
  model}` — default model `bulbul:v3` with speaker `kavitha`, overridable via `--dart-define=SARVAM_MODEL` / `SARVAM_SPEAKER` (the speaker must belong to the model), returns base64 `audios`. Sarvam also hosts an MCP server
  for Claude Code at `https://docs.sarvam.ai/_mcp/server`.
- Run: `flutter pub get` then `flutter run`. Regenerate the pack with
  `python3 tools/build_pack.py`.
