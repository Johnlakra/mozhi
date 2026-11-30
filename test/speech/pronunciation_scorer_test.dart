// The speaking scorer: forgiving, encouraging, and specific about which
// syllables to polish. Pure Dart — no mic, no network.
import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/core/services/speech/pronunciation_scorer.dart';

void main() {
  const scorer = PronunciationScorer();

  final harsh = RegExp(r'wrong|incorrect|fail|bad|error|✗|❌', caseSensitive: false);
  void expectEncouraging(ScoreResult r) {
    expect(r.headline, isNot(matches(harsh)));
    expect(r.encouragement, isNot(matches(harsh)));
    expect(r.encouragement, isNotEmpty);
  }

  group('syllables', () {
    test('keeps conjuncts and chillus with their syllable', () {
      expect(PronunciationScorer.splitSyllables('ഒരു ചായ വേണം'), ['ഒ', 'രു', ' ', 'ചാ', 'യ', ' ', 'വേ', 'ണം']);
      expect(PronunciationScorer.splitSyllables('എത്രയാ?'), ['എ', 'ത്ര', 'യാ']);
      expect(PronunciationScorer.splitSyllables('ഞാൻ'), ['ഞാൻ']);
    });

    test('old-style chillu (virama + ZWJ) equals the atomic chillu', () {
      expect(PronunciationScorer.normalizeMalayalam('ഞാന്‍'), PronunciationScorer.normalizeMalayalam('ഞാൻ'));
    });

    test('Malayalam and its romanisation share a phonetic key', () {
      expect(PronunciationScorer.phoneticKey('ചായ'), PronunciationScorer.phoneticKey('chāya'));
      expect(PronunciationScorer.phoneticKey('എനിക്ക്'), PronunciationScorer.phoneticKey('enikku'));
      expect(PronunciationScorer.phoneticKey('നന്ദി'), PronunciationScorer.phoneticKey('nandi'));
      expect(PronunciationScorer.phoneticKey('പതിനഞ്ച്'), PronunciationScorer.phoneticKey('patinañcu'));
    });
  });

  group('scores', () {
    test('exact match (punctuation/joiners ignored) → 100, spot on', () {
      final r = scorer.score(target: 'ഒരു ചായ വേണം', transcript: 'ഒരു ചായ വേണം.');
      expect(r.percent, 100);
      expect(r.tier, ScoreTier.spotOn);
      expect(r.toPolish, isEmpty);
      expectEncouraging(r);
    });

    test('near miss (dropped ending) → still Understood, flags the off syllable', () {
      final r = scorer.score(target: 'ഒരു ചായ വേണം', transcript: 'ഒരു ചായ വേണ');
      expect(r.percent, inInclusiveRange(PronunciationScorer.understoodAt, 99));
      expect(r.understood, isTrue);
      expect(r.headline, anyOf('Understood!', 'Kollam! Spot on.'));
      expect(r.toPolish, ['ണം']);
      expectEncouraging(r);
    });

    test('romanised transcript is accepted', () {
      final r = scorer.score(target: 'ഒരു ചായ വേണം', roman: 'oru chāya vēṇam', transcript: 'oru chaaya venam');
      expect(r.percent, greaterThanOrEqualTo(90));
      expect(r.understood, isTrue);
      expectEncouraging(r);
    });

    test('poor attempt: low but non-zero, encouraging, flags the off syllables', () {
      final r = scorer.score(target: 'ഒരു ചായ വേണം', transcript: 'ഒരു കാപ്പി');
      expect(r.percent, inInclusiveRange(PronunciationScorer.heardFloor, 69));
      expect(r.understood, isFalse);
      expect(r.tier, anyOf(ScoreTier.almost, ScoreTier.goodTry));
      expect(r.toPolish, containsAll(['വേ', 'ണം']));
      expect(r.syllables.first.match, SyllableMatch.good); // ഒ was right
      expectEncouraging(r);
    });

    test('something unrelated still gets the floor, never zero', () {
      final r = scorer.score(target: 'നന്ദി', transcript: 'hello');
      expect(r.percent, greaterThanOrEqualTo(PronunciationScorer.heardFloor));
      expect(r.tier, isNot(ScoreTier.notHeard));
      expectEncouraging(r);
    });

    test('empty / silence → "didn\'t catch that", not a failure', () {
      for (final t in ['', '   ', '...']) {
        final r = scorer.score(target: 'നന്ദി', transcript: t);
        expect(r.tier, ScoreTier.notHeard);
        expect(r.heard, isFalse);
        expect(r.syllables.where((s) => s.match == SyllableMatch.off), isEmpty);
        expectEncouraging(r);
      }
    });

    test('tiers: ≥70 is Understood', () {
      expect(PronunciationScorer.tierFor(70), ScoreTier.understood);
      expect(PronunciationScorer.tierFor(69), ScoreTier.almost);
      expect(PronunciationScorer.tierFor(95), ScoreTier.spotOn);
      expect(PronunciationScorer.tierFor(15), ScoreTier.goodTry);
    });
  });
}
