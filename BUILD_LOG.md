# BUILD_LOG.md

Automatic-mode progress log. Each phase appends one line; questions that need
the owner are written here and the build stops.

| Phase | Status | Notes |
|---|---|---|
| Scaffold | done | Runnable app scaffold: theme, router (5-tab shell), onboarding, home, learn, review (flip/MCQ/listening with silent fallback), lesson complete, speak (self-rate + tea-shop role-play), grow (milestones + stats), packs, profile, voice settings. FSRS-4.5 + voice-aware queue + AudioResolver (cached → device → Sarvam → Bhashini → silent). 247-card Malayalam pack. Tests: fsrs, audio_resolver, review_queue. **Not yet compiled** — no Flutter SDK was available when written; Phase 0 starts with `flutter create .`, `flutter analyze`, `flutter test`. |
| 0 Foundation | done | `flutter create` (android, ios); minSdk 24 (Flutter 3.50 floor, not 21); mic/speech/INTERNET/TTS-query config; migrated to `material_ui` (Flutter 3.50 deprecates flutter/material); go_router 18, google_fonts 9, record 7; analyze clean; 25 tests pass; debug APK + iOS sim build OK. |
| 1 Design system | pending | |
| 2 Flashcard engine (Isar) | pending | |
| 3 Screens | pending | |
| 4 Voice layer | pending | |
| 5 Speaking | pending | |
| 6 Language packs | pending | |
| 7 Polish & QA | pending | |
