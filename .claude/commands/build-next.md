---
description: Build the next phase from PLAN.md by delegating to the right agent.
---
Read `PLAN.md` and the git log. Determine the next unfinished phase, then delegate
it to its owning subagent (`@mozhi-architect`, `@mozhi-design-system`,
`@mozhi-flashcard-engine`, `@mozhi-ui-builder`, `@mozhi-audio-voice`,
`@mozhi-speak-coach`, `@mozhi-language-packs`, `@mozhi-polish-qa`).

Before finishing:
- run `flutter analyze` and fix issues,
- run the phase's tests,
- if the phase touches audio, run `/verify-voice-off`,
- make a single `feat(scope): …` commit,
- summarize what changed and what the next phase is. Then stop for review.
