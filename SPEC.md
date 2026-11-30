# Mozhi — Product & Build Spec

Interactive design reference (screens rendered): the Claude artifact
"Mozhi — Language Learning App". This file is the text source of truth agents read.

App: **Mozhi** (മൊഴി, "speech/language"). Mascot: **Kili** (Kerala mynah).
Platform: **Flutter** (Android + iOS). Malayalam first; more languages via packs.

---

## 1. Method (why the product is shaped this way)
1. Not all words are equal → teach most-useful first (`freqRank`), "Core 1000".
2. Speak from day one → Speak tab open immediately, never gated.
3. Goals are real abilities → milestone map ("order food", "take an auto").
4. Grammar is optional and last → never a gate.
5. Make it fun → interest-based content, streaks, mascot.
6. Language isn't math → encouraging feedback, mistakes still communicate.

**Voice independence (hard rule):** core works with audio OFF and offline. Each
card has `audioMode ∈ {needs, enhances, ignores}`; scheduler never serves a
`needs` card when audio is off/unavailable.

---

## 2. Screens (24)
**A · Onboarding** — 01 Splash (animated Kili) · 02 Welcome · 03 Choose language
(Malayalam featured, others downloadable) · 04 Why + interests · 05 Daily goal
(5/10/20 min framed as words/day) · (06 Sign in / guest).

**B · Home** — 07 Dashboard (streak + goal ring, next milestone, words-known,
"Speak today", week bento) · 08 Notifications.

**C · Learn (core, offline, voice-optional)** — 09 Topic browser (open, non-gated;
grammar flagged OPTIONAL) · 10 Flashcard front (Malayalam only, optional 🔊) ·
11 Flashcard back (meaning EN/HI/PA, romanization, example, normal + slow audio) ·
12 Quick quiz (MCQ / match / fill-in; "type-what-you-hear" needs audio → degrades) ·
13 Lesson complete (celebrates a real ability; XP, words, streak, confetti) ·
14 Script learn + finger tracing (pure visual/motor, no audio needed).

**D · Speak (optional voice layer, open day one)** — 15 Speak practice (say it →
STT score, encouraging; no mic → self-rate) · 16 Conversation role-play (tea shop,
auto, directions; pick OR speak replies, model answers).

**E · Grow** — 17 Milestone map (real abilities; soft locks, not hard gates) ·
18 Progress & stats (retention, due count, topic mastery, streak heatmap) ·
19 Achievements / streak.

**F · Languages** — 20 Language store (download packs w/ size + audio; import
custom/Anki) · 21 Pack detail & download (word count, size, license, audio cached).

**G · You** — 22 Voice & Audio settings (engine picker: Auto / Offline-only /
Sarvam / Bhashini; master voice toggle) · 23 Profile & settings · (24 Paywall/
Premium, optional: unlimited audio gen + all packs).

---

## 3. Flows
- **Onboarding:** Splash → Welcome → Choose language → Why+interests → Goal → Home.
- **Daily learn (no voice required):** Home → Due/Topic → Flashcards (flip + rate)
  → Quick quiz → Lesson complete → streak + milestone update.
- **Speak (optional):** Home "Speak today" → phrase + 🔊 → 🎤 record → STT score /
  self-rate → conversation role-play.
- **Add language:** Store/Import → Pack detail → Download (audio cached) → switch.

---

## 4. Feature scope
**v1 MVP (valuable with zero audio):** Malayalam deck (247 → Core 1000), flashcards
flip + swipe-rate, FSRS SRS + due queue, open topic browser, MCQ/match quiz,
script + tracing, milestone map, streak/XP/daily goal, progress/retention, listen
(cached + on-device TTS), fully offline & voice-optional.

**v2 Voice & packs:** Sarvam/Bhashini online TTS, speak practice (STT scoring),
conversation role-play, type-what-you-hear, downloadable packs, import custom/Anki,
interest-based tuning, slow / per-syllable audio.

**v3 Delight & social:** Rive mascot reactions, achievements, leagues/friends
(optional), read-along stories, widgets + reminders, premium, optional grammar deck.

---

## 5. Tech stack (Flutter)
- **State/nav:** flutter_riverpod, go_router.
- **Storage (offline):** Isar (cards + review logs) + shared_preferences (settings).
  *(Scaffold starts in-memory + JSON; engine agent adds Isar.)*
- **Audio:** just_audio (cached clips), flutter_tts (on-device), record +
  permission_handler (speak), audio_session.
- **Network:** dio, connectivity_plus.
- **Animation:** flutter_animate, rive (mascot), confetti, flutter_svg.
- **Charts/UI:** fl_chart, table_calendar.
- **Fonts:** Baloo Chettan 2 (Malayalam + display), Poppins (UI), Noto Sans
  Devanagari / Gurmukhi (glosses).

### Design tokens
orange `#F4863E` · coral `#F2654E` · purple `#9A7CC6` · teal `#2E8F86` · yellow
`#F6C944` · cream `#FBF4EC` · ink `#3A2B3D`. Radius 20–24, soft shadows.

### Pronunciation — layered, graceful fallback
1. **Cached clips** — pre-generated (Sarvam) MP3/WAV bundled per deck. Offline, best.
2. **On-device TTS** — flutter_tts (Android `ml-IN` Google engine / iOS AVSpeech).
3. **Online** — Sarvam "Bulbul" TTS (`POST https://api.sarvam.ai/text-to-speech`,
   `target_language_code:"ml-IN"`, base64 `audios`) → Bhashini/ULCA free fallback.
4. **Silent** — audio hidden, `needs` cards swapped for reading variants.
One `AudioService` interface; the Settings engine picker chooses. Also viable:
Google Cloud TTS, Azure Neural, AI4Bharat Indic-TTS (self-host), Meta MMS, Piper.

### Speaking feedback (optional)
ASR: Sarvam "Saarika" / Bhashini online, speech_to_text on-device. Score =
normalize + compare to target (exact + fuzzy / transliteration Levenshtein) →
0–100 + per-syllable diff; ≥70 = "Understood!". No mic → self-rate.

### Spaced repetition — FSRS
Difficulty / Stability / Retrievability per card; target recall ≈ 0.90. Ratings
again/hard/good/easy (2-button UI maps to again/good). SM-2 / Leitner as simple
fallback. Implemented in `lib/data/srs/fsrs.dart`, pure + tested.

---

## 6. Language pack schema
```json
{
  "pack": {
    "id": "ml-core-1000", "name": "Malayalam · Core",
    "targetLang": "ml", "script": "Malayalam",
    "baseLangs": ["en","hi","pa"], "version": "1.0.0",
    "cardCount": 247, "sizeMB": 0.3,
    "audioIncluded": false, "license": "CC-BY-SA-4.0"
  },
  "cards": [{
    "id": 1, "freqRank": 3, "category": "Greeting",
    "front": "നമസ്കാരം", "roman": "namaskāram",
    "meanings": { "en": "hello", "hi": "नमस्ते", "pa": "ਸਤ ਸ੍ਰੀ ਅਕਾਲ" },
    "note": "formal; casual: halō",
    "audio": "audio/ml/0001.mp3", "audioMode": "enhances",
    "examples": [{ "ml": "ചേച്ചി, നമസ്കാരം!", "en": "Hello, sister!" }],
    "difficulty": 1, "tags": ["survival","milestone:greet"]
  }]
}
```
`audioMode`: `needs` (exercise can't work without audio) / `enhances` (audio
helps) / `ignores`. Scheduler honors it to keep voice optional. First-party packs
bundle cached audio; imported decks fall back to on-device TTS.

**Content sources:** Tatoeba (CC-BY, sentences+audio), FrequencyWords (MIT, which
1000 first), Wiktionary/kaikki (CC-BY-SA, meanings), Anki shared decks (import
path), AI4Bharat (Indic corpora + TTS/ASR), Sarvam (clip audio).

---

## 7. Milestones (examples)
Greet & introduce · Order food & drink · Take an auto / bus · Shop & pay · Ask
directions · Have a basic chat. Each maps to a set of tags; progress = % of its
cards learned. Soft-locked (jumpable), never hard-gated.
