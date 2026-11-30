# PLAN.md — Mozhi build plan

Phased, agent-driven. Each phase is one agent's lane and should land as a
reviewable commit. **Acceptance criteria are checked with `flutter analyze`,
the stated tests, and `/verify-voice-off` where audio is involved.**

The scaffold in this repo already covers parts of Phases 0–3 (runnable app, theme,
models, FSRS, in-memory pack, review screen, AudioService with silent + device TTS).
Agents extend and harden from there.

---

## Phase 0 — Foundation · `@mozhi-architect`
**First:** `flutter create . --project-name mozhi --org com.mozhi --platforms android,ios`
(generates platform folders; keep existing `lib/`, `test/`, `pubspec.yaml`).
Then platform config: Android `minSdkVersion 21`, `INTERNET` + `RECORD_AUDIO`
permissions and the TTS `<queries>` intent in `AndroidManifest.xml`; iOS
`NSMicrophoneUsageDescription` + `NSSpeechRecognitionUsageDescription` in
`Info.plist`. Run `flutter analyze` and fix anything the compiler flags in the
scaffold (it was written without a local Flutter SDK).
**Done when:** `flutter pub get && flutter run` shows the 5-tab shell;
`flutter analyze` is clean.

## Phase 1 — Design system · `@mozhi-design-system`
Tokens, typography, `KiliMascot`, `GradientCard`, `MozhiButton`, `ProgressRing`,
`StatTile`, `MozhiBottomNav`, `ScriptText`, a `/gallery` debug screen.
**Done when:** gallery renders every component in light; Malayalam renders via
Baloo Chettan 2; reduced-motion respected.

## Phase 2 — Flashcard engine · `@mozhi-flashcard-engine`
Models + **Isar** persistence + **FSRS** scheduler + due-queue (new-cards/day from
goal) + pack import. Replace the scaffold's in-memory store.
**Done when:** `fsrs_test.dart` passes; a card rated over several days schedules
sanely; **queue builder excludes `audioMode==needs` when `audioEnabled==false`**.

## Phase 3 — Screens · `@mozhi-ui-builder`
All 24 screens from `SPEC.md §2`, wired to providers. Open navigation, no hard
gates, encouraging copy.
**Done when:** every flow in `SPEC.md §3` is walkable; audio controls are built to
hide when voice is off; `flutter analyze` clean; key screens have widget tests.

## Phase 4 — Voice layer · `@mozhi-audio-voice`
Harden `AudioService`: cached-clip + Sarvam + Bhashini implementations; the
resolver fallback chain; Settings engine picker + master OFF; disk caching.
**Done when:** `audio_resolver_test.dart` proves the fallback order; keys come
from `--dart-define`; **`/verify-voice-off` passes** (full core loop, audio off,
offline, no mic).

## Phase 5 — Speaking · `@mozhi-speak-coach`
Speak practice (record → ASR → score), conversation role-play, self-rate fallback.
**Done when:** scoring returns an encouraging %; no-mic path self-rates; nothing
here gates core learning.

## Phase 6 — Language packs · `@mozhi-language-packs`
Bundle Malayalam pack, pack repository (list/download/verify/cache), store + detail
screens, import custom/Anki, per-language progress, language switch.
**Done when:** a second pack downloads and becomes learnable; import maps fields;
imported decks use on-device TTS.

## Phase 7 — Polish & QA · `@mozhi-polish-qa`
Micro-interactions, Rive Kili states, confetti + haptics, accessibility, tests.
**Done when:** flip/swipe/streak animations feel good; a11y (large Malayalam text,
contrast, semantics, reduced-motion) checked; test suite green; voice-off path
verified end-to-end.

---

## Suggested commit sequence
`chore: scaffold` → `feat(design): system + gallery` →
`feat(srs): models + FSRS + Isar` → `feat(ui): screens` →
`feat(audio): AudioService + settings` → `feat(speak): practice + roleplay` →
`feat(packs): store + import` → `polish: anim + a11y + tests`.

## Risks / watch-items
- Malayalam on-device TTS quality varies by device → prefer cached clips for the
  bundled pack; treat device TTS as fallback.
- Isar codegen needs `build_runner`; don't annotate models without wiring it.
- Keep API keys out of the repo; never let a missing key break core (SilentAudio).
- Romanization is an aid; verify pack data before shipping.
