import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// How an attempt landed. Every tier is phrased as encouragement: language
/// isn't math, and a slightly-off ending still communicates (CLAUDE.md).
enum ScoreTier {
  /// ≥ 90 — basically spot on.
  spotOn,

  /// ≥ 70 — a local would understand you.
  understood,

  /// ≥ 40 — close; a sound or two to polish.
  almost,

  /// > 0 — a real try; keep going.
  goodTry,

  /// Nothing usable was heard (silence, noise, empty transcript).
  notHeard,
}

/// One target syllable (akshara) and how close the attempt came to it.
enum SyllableMatch { good, close, off }

@immutable
class SyllableScore {
  const SyllableScore(this.text, this.match);
  final String text;
  final SyllableMatch match;

  /// Spaces between words are kept so the diff can be laid out as written.
  bool get isSpace => text == ' ';

  @override
  String toString() => '$text:${match.name}';
}

@immutable
class ScoreResult {
  const ScoreResult({required this.percent, required this.tier, required this.syllables, required this.transcript});

  /// 0–100. 0 only when nothing was heard.
  final int percent;
  final ScoreTier tier;

  /// The target, split into syllables, each marked good / close / off.
  final List<SyllableScore> syllables;
  final String transcript;

  bool get understood => percent >= PronunciationScorer.understoodAt;
  bool get heard => tier != ScoreTier.notHeard;

  /// Syllables worth another listen (never presented as "wrong").
  List<String> get toPolish => [
    for (final s in syllables)
      if (!s.isSpace && s.match != SyllableMatch.good) s.text,
  ];

  /// Short, warm headline. Never "wrong", never a red cross.
  String get headline => switch (tier) {
    ScoreTier.spotOn => 'Kollam! Spot on.',
    ScoreTier.understood => 'Understood!',
    ScoreTier.almost => 'Almost there!',
    ScoreTier.goodTry => 'Good try!',
    ScoreTier.notHeard => "Kili didn't catch that",
  };

  String get encouragement => switch (tier) {
    ScoreTier.spotOn => 'That sounded just like a local.',
    ScoreTier.understood => 'A local would understand you. Keep going!',
    ScoreTier.almost => 'Nearly! Listen once more and give the highlighted sounds another go.',
    ScoreTier.goodTry => 'Every try trains your ear. Listen, then say it again slowly.',
    ScoreTier.notHeard => "Try once more a little closer to the mic — or tap 'I said it!'.",
  };
}

/// Compares what the recogniser heard with the target phrase.
///
/// Pure Dart, no I/O. Both sides are reduced to a forgiving phonetic key
/// (Malayalam is transliterated; romanised transcripts are de-accented and
/// common spelling variants folded: ā/aa → a, th → t, ṭ → t, kk → k, …), then
/// compared with Levenshtein distance. The alignment is traced back onto the
/// target's syllables to flag which ones to polish.
class PronunciationScorer {
  const PronunciationScorer();

  /// "Understood!" from here up.
  static const understoodAt = 70;

  /// Any heard attempt gets at least this — a try is never worth nothing.
  static const heardFloor = 10;

  ScoreResult score({required String target, String? roman, required String transcript}) {
    final syllables = splitSyllables(target);
    final heard = phoneticKey(transcript);
    if (heard.isEmpty) {
      return ScoreResult(
        percent: 0,
        tier: ScoreTier.notHeard,
        transcript: transcript,
        syllables: [for (final s in syllables) SyllableScore(s, s == ' ' ? SyllableMatch.good : SyllableMatch.close)],
      );
    }

    // Exact match after script normalisation: no need for fuzzy work.
    if (normalizeMalayalam(transcript) == normalizeMalayalam(target)) {
      return ScoreResult(
        percent: 100,
        tier: ScoreTier.spotOn,
        transcript: transcript,
        syllables: [for (final s in syllables) SyllableScore(s, SyllableMatch.good)],
      );
    }

    // Target key, with each character remembering its syllable.
    final chars = <String>[];
    final owner = <int>[];
    for (var i = 0; i < syllables.length; i++) {
      if (syllables[i] == ' ') continue;
      final atWordEnd = i == syllables.length - 1 || syllables[i + 1] == ' ';
      for (final ch in _latinKey(_transliterate(syllables[i], wordFinal: atWordEnd)).split('')) {
        if (chars.isNotEmpty && chars.last == ch) continue; // fold doubles across syllables too
        chars.add(ch);
        owner.add(i);
      }
    }

    final heardChars = heard.split('');
    var matched = _alignedMatches(chars, heardChars);
    var sim = _similarity(chars.length, heardChars.length, matched.distance);
    // Said within a longer sentence ("നമസ്കാരം ചേട്ടാ")? Score the phrase
    // itself, with a small nudge for the extras.
    if (heardChars.length > chars.length) {
      final inside = _alignedMatches(chars, heardChars, freeEnds: true);
      final insideSim = _similarity(chars.length, chars.length, inside.distance) * 0.95;
      if (insideSim > sim) {
        sim = insideSim;
        matched = inside;
      }
    }
    // Also accept the pack's own romanisation as the reference.
    if (roman != null && roman.trim().isNotEmpty) {
      final r = phoneticKey(roman);
      if (r.isNotEmpty) sim = math.max(sim, _similarity(r.length, heard.length, _levenshtein(r, heard)));
    }

    final hits = List<int>.filled(syllables.length, 0);
    final totals = List<int>.filled(syllables.length, 0);
    for (var c = 0; c < chars.length; c++) {
      totals[owner[c]]++;
      if (matched.hits[c]) hits[owner[c]]++;
    }
    final diff = <SyllableScore>[
      for (var i = 0; i < syllables.length; i++)
        SyllableScore(syllables[i], _syllableMatch(syllables[i], hits[i], totals[i])),
    ];

    final percent = math.max(heardFloor, (sim * 100).round()).clamp(0, 100);
    return ScoreResult(percent: percent, tier: tierFor(percent), syllables: diff, transcript: transcript);
  }

  static ScoreTier tierFor(int percent) {
    if (percent <= 0) return ScoreTier.notHeard;
    if (percent >= 90) return ScoreTier.spotOn;
    if (percent >= understoodAt) return ScoreTier.understood;
    if (percent >= 40) return ScoreTier.almost;
    return ScoreTier.goodTry;
  }

  SyllableMatch _syllableMatch(String syllable, int hits, int total) {
    if (syllable == ' ' || total == 0) return SyllableMatch.good;
    final r = hits / total;
    if (r >= 0.99) return SyllableMatch.good;
    if (r >= 0.5) return SyllableMatch.close;
    return SyllableMatch.off;
  }

  double _similarity(int a, int b, int distance) {
    final longest = math.max(a, b);
    return longest == 0 ? 1 : (1 - distance / longest).clamp(0.0, 1.0);
  }

  // ---------------------------------------------------------------------------
  // Normalisation

  static const _zwj = '‍';
  static const _zwnj = '‌';
  static const _virama = '്';

  /// Atomic chillu letters → the consonant they are a "dead" form of.
  static const _chillu = {'ൺ': 'ണ', 'ൻ': 'ന', 'ർ': 'ര', 'ൽ': 'ല', 'ൾ': 'ള', 'ൿ': 'ക', 'ൔ': 'മ', 'ൕ': 'യ', 'ൖ': 'ഴ'};

  /// Canonical Malayalam for exact comparison: atomic chillus, decomposed
  /// two-part vowel signs, no joiners / punctuation, single spaces.
  static String normalizeMalayalam(String s) {
    var t = s.replaceAll('ൊ', 'ൊ').replaceAll('ോ', 'ോ').replaceAll('ൌ', 'ൌ');
    // Old-style chillu (consonant + virama + ZWJ) → atomic chillu.
    _chillu.forEach((atomic, base) => t = t.replaceAll('$base$_virama$_zwj', atomic));
    t = t.replaceAll(_zwj, '').replaceAll(_zwnj, '');
    t = t.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s]', unicode: true), ' ');
    return t.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool _isMlConsonant(int c) => (c >= 0x0D15 && c <= 0x0D3A);
  static bool _isMlVowel(int c) => (c >= 0x0D05 && c <= 0x0D14) || c == 0x0D60 || c == 0x0D61;
  static bool _isMlSign(int c) => (c >= 0x0D3E && c <= 0x0D4C) || c == 0x0D57 || c == 0x0D62 || c == 0x0D63;
  static bool _isMlMod(int c) => c == 0x0D02 || c == 0x0D03 || c == 0x0D4D || c == 0x0D01;

  /// Splits text into syllables (aksharas). Conjuncts stay together
  /// (ത്ര, ക്ക); a chillu or anusvara attaches to the syllable before it.
  /// Word breaks are kept as single `' '` entries; punctuation is dropped.
  static List<String> splitSyllables(String text) {
    final t = normalizeMalayalam(text);
    final out = <String>[];
    var cur = StringBuffer();
    var afterVirama = false;

    void flush() {
      if (cur.isNotEmpty) out.add(cur.toString());
      cur = StringBuffer();
    }

    for (final rune in t.runes) {
      final ch = String.fromCharCode(rune);
      if (ch == ' ') {
        flush();
        if (out.isNotEmpty && out.last != ' ') out.add(' ');
        afterVirama = false;
        continue;
      }
      if (_chillu.containsKey(ch) || _isMlSign(rune) || _isMlMod(rune)) {
        cur.write(ch);
      } else if (_isMlConsonant(rune) && afterVirama) {
        cur.write(ch); // conjunct continues
      } else if (_isMlConsonant(rune) || _isMlVowel(rune)) {
        flush();
        cur.write(ch);
      } else {
        // Latin / digits (e.g. a romanised target): one "syllable" per word.
        cur.write(ch);
      }
      afterVirama = rune == 0x0D4D;
    }
    flush();
    if (out.isNotEmpty && out.last == ' ') out.removeLast();
    return out;
  }

  static const _vowels = {
    'അ': 'a', 'ആ': 'aa', 'ഇ': 'i', 'ഈ': 'ii', 'ഉ': 'u', 'ഊ': 'uu', 'ഋ': 'ru', //
    'എ': 'e', 'ഏ': 'ee', 'ഐ': 'ai', 'ഒ': 'o', 'ഓ': 'oo', 'ഔ': 'au',
  };
  static const _signs = {
    'ാ': 'aa', 'ി': 'i', 'ീ': 'ii', 'ു': 'u', 'ൂ': 'uu', 'ൃ': 'ru', //
    'െ': 'e', 'േ': 'ee', 'ൈ': 'ai', 'ൗ': 'au',
  };
  static const _consonants = {
    'ക': 'k', 'ഖ': 'kh', 'ഗ': 'g', 'ഘ': 'gh', 'ങ': 'ng', //
    'ച': 'ch', 'ഛ': 'chh', 'ജ': 'j', 'ഝ': 'jh', 'ഞ': 'nj',
    'ട': 't', 'ഠ': 'th', 'ഡ': 'd', 'ഢ': 'dh', 'ണ': 'n',
    'ത': 't', 'ഥ': 'th', 'ദ': 'd', 'ധ': 'dh', 'ന': 'n',
    'പ': 'p', 'ഫ': 'ph', 'ബ': 'b', 'ഭ': 'bh', 'മ': 'm',
    'യ': 'y', 'ര': 'r', 'ല': 'l', 'വ': 'v', 'ശ': 'sh',
    'ഷ': 'sh', 'സ': 's', 'ഹ': 'h', 'ള': 'l', 'ഴ': 'zh',
    'റ': 'r', 'ഺ': 't',
  };

  /// Loose Malayalam → Latin. A word-final virama is the short "u" sound
  /// (എനിക്ക് → enikku), matching how the packs romanise.
  static String _transliterate(String s, {bool wordFinal = true}) {
    final b = StringBuffer();
    final runes = s.runes.toList();
    for (var i = 0; i < runes.length; i++) {
      final ch = String.fromCharCode(runes[i]);
      final next = i + 1 < runes.length ? String.fromCharCode(runes[i + 1]) : null;
      final cons = _consonants[ch];
      if (cons != null) {
        b.write(cons);
        if (next == null) {
          b.write('a');
        } else if (next == _virama) {
          final atEnd = i + 2 >= runes.length || runes[i + 2] == 0x20;
          if (atEnd && (wordFinal || i + 2 < runes.length)) b.write('u');
          i++; // consume virama
        } else if (!_signs.containsKey(next)) {
          b.write('a'); // inherent vowel (a following sign supplies its own)
        }
        continue;
      }
      final chillu = _chillu[ch];
      if (chillu != null) {
        b.write(_consonants[chillu]);
        continue;
      }
      final v = _vowels[ch] ?? _signs[ch];
      if (v != null) {
        b.write(v);
        continue;
      }
      if (ch == 'ം') {
        b.write('m');
      } else if (ch == 'ഃ') {
        b.write('h');
      } else if (ch == _virama) {
        // stray virama: nothing
      } else {
        b.write(ch);
      }
    }
    return b.toString();
  }

  static const _deaccent = {
    'ā': 'a', 'á': 'a', 'à': 'a', 'â': 'a', 'ī': 'i', 'í': 'i', 'ì': 'i', 'î': 'i', //
    'ū': 'u', 'ú': 'u', 'ù': 'u', 'û': 'u', 'ē': 'e', 'é': 'e', 'è': 'e', 'ê': 'e',
    'ō': 'o', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'ṭ': 't', 'ḍ': 'd', 'ṇ': 'n', 'ṉ': 'n',
    'ḷ': 'l', 'ḻ': 'zh', 'ṟ': 'r', 'ṛ': 'r', 'ṙ': 'r', 'ś': 'sh', 'ṣ': 'sh', 'ñ': 'nj',
    'ṅ': 'ng', 'ṃ': 'm', 'ṁ': 'm', 'ḥ': 'h', 'r̥': 'ru', '̥': '', '̄': '', '̣': '',
  };

  /// Folds spelling variants so "chaaya", "chāya" and "caaya" agree.
  static String _latinKey(String s) {
    var t = s.toLowerCase();
    _deaccent.forEach((k, v) => t = t.replaceAll(k, v));
    t = t.replaceAll(RegExp(r'[^a-z]'), '');
    t = t
        .replaceAll('chh', 'ch')
        .replaceAll(RegExp(r'c(?!h)'), 'ch')
        .replaceAll('kh', 'k')
        .replaceAll('gh', 'g')
        .replaceAll('jh', 'j')
        .replaceAll('th', 't')
        .replaceAll('dh', 'd')
        .replaceAll('ph', 'f')
        .replaceAll('bh', 'b')
        .replaceAll('w', 'v')
        .replaceAll('q', 'k')
        .replaceAll('x', 'ks')
        .replaceAll('z', 'zh')
        .replaceAll('zhh', 'zh')
        .replaceAll('f', 'p'); // ഫ is often said "p" in casual speech
    // Collapse doubled letters: aa→a, kk→k, ee→e.
    return t.replaceAllMapped(RegExp(r'([a-z])\1+'), (m) => m[1]!);
  }

  /// Script-agnostic comparison key for any transcript or romanisation.
  static String phoneticKey(String text) {
    final t = normalizeMalayalam(text);
    if (t.isEmpty) return '';
    final words = t.split(' ');
    return _latinKey(words.map((w) => _transliterate(w)).join());
  }

  // ---------------------------------------------------------------------------
  // Edit distance

  static int _levenshtein(String a, String b) => _alignedMatches(a.split(''), b.split('')).distance;

  /// Levenshtein distance plus, for each char of [a], whether the optimal
  /// alignment matched it exactly in [b]. With [freeEnds], extra text before
  /// or after [a] inside [b] costs nothing (the phrase said within a sentence).
  static ({int distance, List<bool> hits}) _alignedMatches(List<String> a, List<String> b, {bool freeEnds = false}) {
    final n = a.length, m = b.length;
    final d = List.generate(n + 1, (i) => List<int>.filled(m + 1, 0));
    for (var i = 0; i <= n; i++) {
      d[i][0] = i;
    }
    for (var j = 0; j <= m; j++) {
      d[0][j] = freeEnds ? 0 : j;
    }
    for (var i = 1; i <= n; i++) {
      for (var j = 1; j <= m; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        d[i][j] = math.min(math.min(d[i - 1][j] + 1, d[i][j - 1] + 1), d[i - 1][j - 1] + cost);
      }
    }
    var j = m;
    if (freeEnds) {
      for (var k = 0; k <= m; k++) {
        if (d[n][k] < d[n][j]) j = k;
      }
    }
    final distance = d[n][j];
    final hits = List<bool>.filled(n, false);
    var i = n;
    // On ties prefer dropping a target char, so matches line up leftmost
    // (എത്ര vs എത്രയാ marks യാ — not ത്ര — as the part to polish).
    while (i > 0 && j > 0) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      if (d[i][j] == d[i - 1][j] + 1) {
        i--;
      } else if (d[i][j] == d[i - 1][j - 1] + cost) {
        hits[i - 1] = cost == 0;
        i--;
        j--;
      } else {
        j--;
      }
    }
    return (distance: distance, hits: hits);
  }
}
