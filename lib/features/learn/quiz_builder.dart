import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/models/flashcard.dart';
import '../../data/srs/review_queue.dart';

/// One quick-quiz question. Pure data; the quiz screen renders it.
@immutable
sealed class QuizQuestion {
  const QuizQuestion(this.card);

  /// The card this question checks (for MATCH: the first of the set).
  final Flashcard card;

  /// True only for formats that cannot work silently ("type what you hear").
  bool get needsAudio => false;
}

/// Read the word, pick its meaning.
class McqQuestion extends QuizQuestion {
  const McqQuestion(super.card, this.options);
  final List<Flashcard> options;
}

/// Pair each word with its meaning.
class MatchQuestion extends QuizQuestion {
  MatchQuestion(this.cards) : super(cards.first);
  final List<Flashcard> cards;
}

/// A sentence with a gap; tap the word that fits.
class FillInQuestion extends QuizQuestion {
  const FillInQuestion(
    super.card, {
    required this.before,
    required this.after,
    required this.en,
    required this.options,
  });
  final String before;
  final String after;
  final String en;
  final List<Flashcard> options;
}

/// Hear it, pick the meaning. Needs audio — only built when audio is
/// available, and the screen turns it into a reading question if playback fails.
class ListenQuestion extends McqQuestion {
  const ListenQuestion(super.card, super.options);
  @override
  bool get needsAudio => requiresAudio(card, ExerciseType.listening);
}

/// Builds a short quiz (MCQ / match / fill-in, plus "listen" when audio is
/// available) from the cards a learner just met. Deterministic for a [seed].
class QuizBuilder {
  const QuizBuilder({this.maxQuestions = 6});

  final int maxQuestions;

  List<QuizQuestion> build({
    required List<Flashcard> lessonCards,
    required List<Flashcard> pool,
    required bool audioAvailable,
    int seed = 7,
  }) {
    final rnd = math.Random(seed);
    final cards = _distinctByMeaning(lessonCards);
    if (cards.isEmpty) return const [];
    final questions = <QuizQuestion>[];

    // MATCH first: a quick, confidence-building warm-up over up to 4 words.
    if (cards.length >= 3) questions.add(MatchQuestion(cards.take(4).toList(growable: false)));

    var listened = false;
    for (final c in cards) {
      if (questions.length >= maxQuestions) break;
      final fill = _fillIn(c, pool, rnd);
      if (fill != null) {
        questions.add(fill);
      } else if (audioAvailable && !listened && c.audioMode != AudioMode.ignores) {
        questions.add(ListenQuestion(c, _options(c, pool, rnd)));
        listened = true;
      } else {
        questions.add(McqQuestion(c, _options(c, pool, rnd)));
      }
    }
    assert(audioAvailable || questions.every((q) => !q.needsAudio), 'voice rule: audio-only quiz item with audio off');
    return questions;
  }

  List<Flashcard> _distinctByMeaning(List<Flashcard> cards) {
    final seen = <String>{};
    return [
      for (final c in cards)
        if (c.meaning('en').isNotEmpty && seen.add(c.meaning('en'))) c,
    ];
  }

  /// The answer plus up to 3 distractors (same topic first) with distinct meanings.
  List<Flashcard> _options(Flashcard card, List<Flashcard> pool, math.Random rnd, {int count = 4}) {
    final meanings = {card.meaning('en')};
    final same = pool.where((c) => c.category == card.category).toList()..shuffle(rnd);
    final rest = pool.where((c) => c.category != card.category).toList()..shuffle(rnd);
    final picked = <Flashcard>[card];
    for (final c in [...same, ...rest]) {
      if (picked.length >= count) break;
      if (c.key == card.key || !meanings.add(c.meaning('en'))) continue;
      picked.add(c);
    }
    return picked..shuffle(rnd);
  }

  FillInQuestion? _fillIn(Flashcard card, List<Flashcard> pool, math.Random rnd) {
    for (final ex in card.examples) {
      final at = ex.target.indexOf(card.front);
      if (at < 0 || ex.target.trim() == card.front.trim()) continue;
      final fronts = {card.front};
      final options = <Flashcard>[card];
      final candidates = pool.where((c) => c.category == card.category).toList()..shuffle(rnd);
      for (final c in candidates) {
        if (options.length >= 3) break;
        if (fronts.add(c.front)) options.add(c);
      }
      if (options.length < 2) return null;
      return FillInQuestion(
        card,
        before: ex.target.substring(0, at),
        after: ex.target.substring(at + card.front.length),
        en: ex.en,
        options: options..shuffle(rnd),
      );
    }
    return null;
  }
}
