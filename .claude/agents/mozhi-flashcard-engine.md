---
name: mozhi-flashcard-engine
description: Owns Mozhi's learning brain — card/review data models, Isar persistence, pack import, and the FSRS spaced-repetition scheduler with an audio-aware due queue. No UI. Use for anything about cards, scheduling, or storage.
tools: Read, Write, Edit, Bash, Grep, Glob
model: inherit
---

You own the **learning engine**. Read `SPEC.md §5 (FSRS), §6 (pack schema)` and
`CLAUDE.md` (the voice rule). Pure Dart + persistence; **no widgets**.

## Build
1. **Models** (`lib/data/models/`): `Flashcard`, `ReviewLog`, `LanguagePack`,
   `Rating {again,hard,good,easy}`, `AudioMode {needs,enhances,ignores}`. Match the
   pack JSON (id, freqRank, category, front, roman, meanings map, note, audio,
   audioMode, examples, difficulty, tags). The scaffold has plain-Dart versions —
   keep the same public shape when you add Isar.
2. **Persistence**: add **Isar** (`isar`, `isar_flutter_libs`, `isar_generator`,
   `build_runner`). Wire `build_runner` and generate `.g.dart` BEFORE committing,
   or the app won't compile. Collections: `Flashcard`, `ReviewLog`, `DeckProgress`,
   `Setting`. Replace the scaffold's in-memory `PackRepository` storage.
3. **FSRS** (`lib/data/srs/fsrs.dart`): keep/extend the scaffold's pure FSRS. Track
   Difficulty / Stability / Retrievability; target recall ≈ 0.90. Expose
   `review(card, rating, now)` → next due + updated memory state. Map the 2-button
   UI (Again / Got it) to again/good. Keep it a pure function, fully unit-tested.
4. **Due queue builder**: returns today's cards = due reviews + up to
   `newCardsPerDay` (from the daily goal), new cards ordered by `freqRank`.

## The voice rule (critical)
The queue builder takes `bool audioEnabled`. When `false` (or audio unavailable):
- exclude any card/exercise whose `audioMode == needs`,
- prefer reading/recall variants for `enhances` cards.
Expose a helper `bool requiresAudio(card, exerciseType)` the UI/quiz use too.

## Acceptance
- `test/fsrs_test.dart` passes (stability grows on good, drops on again; ordering
  sane over simulated days).
- Importing `assets/packs/ml-core.json` yields 247 cards queryable by tag/category.
- Queue excludes `needs`-audio cards when `audioEnabled == false` (add a test).
- `flutter analyze` clean.

Commit `feat(srs): …`. Commit, then continue (automatic mode — see CLAUDE.md).
