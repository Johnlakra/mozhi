<div align="center">

# 🐦 Mozhi — മൊഴി

**Learn to speak, not to cram.** A Flutter flashcard app for learning Malayalam
(and any language via downloadable packs) — reading a new script, hearing real
pronunciation, and speaking from day one.

</div>

---

## Why Mozhi
Built on how people actually pick up a language on a trip: the most useful words
first, speaking early, grammar only when you're ready. **Pronunciation is an
optional layer** — every core feature works with audio off and fully offline.

## Quick start
```bash
# one time: generate the android/ and ios/ platform folders (keeps lib/ intact)
flutter create . --project-name mozhi --org com.mozhi --platforms android,ios

flutter pub get
flutter test                      # FSRS, audio fallback, voice-off queue rules
flutter run                       # core app runs with no API keys, offline

# optional: enable premium online pronunciation
flutter run --dart-define=SARVAM_API_KEY=xxxxxxxx
```
Requires Flutter stable ≥ 3.27 (Dart ≥ 3.6).

## Project layout
```
lib/
  core/      theme · router · services/audio (the swappable AudioService)
  data/      models · srs/fsrs.dart · repositories
  features/  onboarding · home · learn · speak · grow · packs · profile
  common/    shared widgets (KiliMascot, GradientCard, …)
assets/packs/ml-core.json          bundled Malayalam pack (247 cards)
tools/build_pack.py                regenerate the pack JSON
test/                              fsrs + audio-resolver tests
```

## Building with Claude Code
This repo is set up to be built by focused subagents in `.claude/agents/`.

1. Open the repo in Claude Code.
2. Paste the **orchestrator prompt** (below). It delegates phase by phase.
3. Review each phase's commit, run the app, iterate.

<details><summary>Orchestrator prompt</summary>

```
You are building "Mozhi", a Flutter language-learning app.
Read CLAUDE.md, SPEC.md and PLAN.md first.

Build in PLAN.md order, delegating each phase to the matching subagent and
continuing automatically after each (commit + BUILD_LOG.md):
  0 @mozhi-architect        1 @mozhi-design-system
  2 @mozhi-flashcard-engine 3 @mozhi-ui-builder
  4 @mozhi-audio-voice      5 @mozhi-speak-coach
  6 @mozhi-language-packs   7 @mozhi-polish-qa

Hard rule: voice is an OPTIONAL layer. Every core feature must work with audio
OFF and offline. Run /verify-voice-off before finishing any audio-touching phase.
Start with @mozhi-architect.
```
</details>

Key docs: **`CLAUDE.md`** (conventions + the voice rule), **`SPEC.md`** (product),
**`PLAN.md`** (phases + acceptance). Slash commands: `/build-next`,
`/verify-voice-off`, `/new-screen`.

## The non-negotiable
> Voice never blocks learning. Flashcards, spaced repetition, reading/tracing the
> script, quizzes, milestones and progress all work with audio disabled and no
> network. Pronunciation (Sarvam → Bhashini → on-device → cached → silent) is pure
> upside.

## License
App code: MIT (see `LICENSE`). Pack content is sourced under its own licenses
(see `SPEC.md §6`); romanization is a pronunciation aid — verify before shipping.
