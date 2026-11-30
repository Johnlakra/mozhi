import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/rating.dart';

export '../models/rating.dart';

enum CardPhase { fresh, learning, review, relearning }

/// Memory state FSRS keeps per card. Immutable; [Fsrs.review] returns a new one.
@immutable
class MemoryState {
  const MemoryState({
    this.phase = CardPhase.fresh,
    this.stability = 0,
    this.difficulty = 0,
    this.due,
    this.lastReview,
    this.reps = 0,
    this.lapses = 0,
  });

  final CardPhase phase;

  /// Days until recall probability drops to 90%.
  final double stability;

  /// 1 (easy) .. 10 (hard).
  final double difficulty;
  final DateTime? due;
  final DateTime? lastReview;
  final int reps;
  final int lapses;

  bool get isNew => phase == CardPhase.fresh;

  /// Short-term steps (seen, but not yet graduated to day-scale intervals).
  bool get isLearning => phase == CardPhase.learning || phase == CardPhase.relearning;
  bool isDue(DateTime now) => due == null || !due!.isAfter(now);

  MemoryState copyWith({
    CardPhase? phase,
    double? stability,
    double? difficulty,
    DateTime? due,
    DateTime? lastReview,
    int? reps,
    int? lapses,
  }) => MemoryState(
    phase: phase ?? this.phase,
    stability: stability ?? this.stability,
    difficulty: difficulty ?? this.difficulty,
    due: due ?? this.due,
    lastReview: lastReview ?? this.lastReview,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
  );

  Map<String, dynamic> toJson() => {
    'phase': phase.name,
    'stability': stability,
    'difficulty': difficulty,
    'due': due?.toIso8601String(),
    'lastReview': lastReview?.toIso8601String(),
    'reps': reps,
    'lapses': lapses,
  };

  factory MemoryState.fromJson(Map<String, dynamic> j) => MemoryState(
    phase: CardPhase.values.byName((j['phase'] ?? 'fresh') as String),
    stability: (j['stability'] as num?)?.toDouble() ?? 0,
    difficulty: (j['difficulty'] as num?)?.toDouble() ?? 0,
    due: j['due'] == null ? null : DateTime.parse(j['due'] as String),
    lastReview: j['lastReview'] == null ? null : DateTime.parse(j['lastReview'] as String),
    reps: (j['reps'] as num?)?.toInt() ?? 0,
    lapses: (j['lapses'] as num?)?.toInt() ?? 0,
  );
}

/// FSRS-4.5 scheduler (Free Spaced Repetition Scheduler — the algorithm Anki uses).
///
/// Pure and deterministic: given a state, a rating and "now", returns the next
/// state. Defaults are the published FSRS-4.5 weights; they can be re-optimized
/// per learner later from review logs.
class Fsrs {
  Fsrs({this.desiredRetention = 0.9, this.maximumIntervalDays = 36500, List<double>? weights})
    : w = weights ?? defaultWeights {
    assert(w.length == 17, 'FSRS-4.5 needs 17 weights');
    assert(desiredRetention > 0 && desiredRetention < 1);
  }

  static const defaultWeights = <double>[
    0.4872, 1.4003, 3.7145, 13.8206, 5.1618, 1.2298, 0.8975, 0.031, 1.6474, //
    0.1367, 1.0461, 2.1072, 0.0793, 0.3246, 1.587, 0.2272, 2.8755,
  ];

  static const double _decay = -0.5;
  static const double _factor = 19 / 81; // makes R(S, S) == 0.9

  /// Relearn delay after a lapse, before the card graduates again.
  static const relearnDelay = Duration(minutes: 10);

  final double desiredRetention;
  final int maximumIntervalDays;
  final List<double> w;

  /// Probability of recall after [elapsedDays] for a memory of [stability].
  double retrievability(double elapsedDays, double stability) {
    if (stability <= 0) return 0;
    return math.pow(1 + _factor * elapsedDays / stability, _decay).toDouble();
  }

  /// Current probability of recall for [state] at [now] (1.0 for unseen/just-seen cards).
  double retrievabilityAt(MemoryState state, DateTime now) {
    if (state.isNew) return 0;
    if (state.lastReview == null) return 1;
    final elapsed = math.max(0, now.difference(state.lastReview!).inMinutes) / (60 * 24);
    return retrievability(elapsed, state.stability);
  }

  /// Days until recall falls to [desiredRetention].
  int nextIntervalDays(double stability) {
    final raw = stability / _factor * (math.pow(desiredRetention, 1 / _decay) - 1);
    return raw.round().clamp(1, maximumIntervalDays);
  }

  double _initStability(Rating r) => math.max(w[r.grade - 1], 0.1);

  double _initDifficulty(Rating r) => _clampD(w[4] - (r.grade - 3) * w[5]);

  double _nextDifficulty(double d, Rating r) {
    final next = d - w[6] * (r.grade - 3);
    // mean-reversion toward the "easy" initial difficulty keeps D from drifting
    return _clampD(w[7] * _initDifficulty(Rating.easy) + (1 - w[7]) * next);
  }

  double _recallStability(double d, double s, double r, Rating rating) {
    final hardPenalty = rating == Rating.hard ? w[15] : 1.0;
    final easyBonus = rating == Rating.easy ? w[16] : 1.0;
    return s *
        (1 +
            math.exp(w[8]) * (11 - d) * math.pow(s, -w[9]) * (math.exp(w[10] * (1 - r)) - 1) * hardPenalty * easyBonus);
  }

  double _forgetStability(double d, double s, double r) =>
      w[11] * math.pow(d, -w[12]) * (math.pow(s + 1, w[13]) - 1) * math.exp(w[14] * (1 - r));

  static double _clampD(double d) => d.clamp(1.0, 10.0);

  /// Apply a review. Returns the updated memory state including the next due date.
  MemoryState review(MemoryState state, Rating rating, DateTime now) {
    if (state.isNew) {
      final s = _initStability(rating);
      final d = _initDifficulty(rating);
      if (rating == Rating.again) {
        return state.copyWith(
          phase: CardPhase.learning,
          stability: s,
          difficulty: d,
          due: now.add(relearnDelay),
          lastReview: now,
          reps: 1,
        );
      }
      return state.copyWith(
        phase: CardPhase.review,
        stability: s,
        difficulty: d,
        due: now.add(Duration(days: nextIntervalDays(s))),
        lastReview: now,
        reps: 1,
      );
    }

    final elapsed = state.lastReview == null
        ? 0.0
        : math.max(0, now.difference(state.lastReview!).inMinutes) / (60 * 24);
    final r = retrievability(elapsed, state.stability);
    final d = _nextDifficulty(state.difficulty, rating);

    if (rating == Rating.again) {
      final s = math.min(_forgetStability(state.difficulty, state.stability, r), state.stability);
      return state.copyWith(
        phase: CardPhase.relearning,
        stability: math.max(s, 0.1),
        difficulty: d,
        due: now.add(relearnDelay),
        lastReview: now,
        reps: state.reps + 1,
        lapses: state.lapses + 1,
      );
    }

    final s = _recallStability(state.difficulty, state.stability, r, rating);
    var interval = nextIntervalDays(s);
    // keep hard < good < easy spacing sensible for the same card
    if (rating == Rating.hard) interval = math.max(1, (interval * 0.85).round());
    return state.copyWith(
      phase: CardPhase.review,
      stability: s,
      difficulty: d,
      due: now.add(Duration(days: interval)),
      lastReview: now,
      reps: state.reps + 1,
    );
  }

  /// Two-button convenience: "Got it" → [Rating.good], "Again" → [Rating.again].
  MemoryState answer(MemoryState state, {required bool gotIt, required DateTime now}) =>
      review(state, Rating.fromGotIt(gotIt), now);

  /// Preview intervals for each rating (for "Again · 10m / Good · 3d" labels).
  Map<Rating, Duration> preview(MemoryState state, DateTime now) => {
    for (final r in Rating.values) r: review(state, r, now).due!.difference(now),
  };
}
