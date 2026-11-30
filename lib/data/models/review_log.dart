import 'package:flutter/foundation.dart';

import '../srs/fsrs.dart';

/// One answered review. Append-only history used for stats and, later, for
/// re-optimizing FSRS weights per learner.
@immutable
class ReviewLog {
  const ReviewLog({
    required this.cardKey,
    required this.packId,
    required this.rating,
    required this.reviewedAt,
    required this.elapsedDays,
    required this.scheduledDays,
    required this.phaseBefore,
    required this.phaseAfter,
    required this.stabilityBefore,
    required this.stabilityAfter,
    required this.difficultyAfter,
    this.id,
  });

  /// Storage id; null until persisted.
  final int? id;
  final String cardKey;
  final String packId;
  final Rating rating;
  final DateTime reviewedAt;

  /// Days since the previous review (0 for a first sighting).
  final double elapsedDays;

  /// Days until the next due date this review produced.
  final double scheduledDays;
  final CardPhase phaseBefore;
  final CardPhase phaseAfter;
  final double stabilityBefore;
  final double stabilityAfter;
  final double difficultyAfter;

  /// Was this the learner's first time seeing the card?
  bool get wasNew => phaseBefore == CardPhase.fresh;

  /// Builds a log entry from the before/after states of one [Fsrs.review] call.
  factory ReviewLog.fromReview({
    required String cardKey,
    required String packId,
    required MemoryState before,
    required MemoryState after,
    required Rating rating,
    required DateTime now,
  }) {
    double days(Duration d) => d.inSeconds / Duration.secondsPerDay;
    return ReviewLog(
      cardKey: cardKey,
      packId: packId,
      rating: rating,
      reviewedAt: now,
      elapsedDays: before.lastReview == null ? 0 : days(now.difference(before.lastReview!)).clamp(0, double.infinity),
      scheduledDays: after.due == null ? 0 : days(after.due!.difference(now)),
      phaseBefore: before.phase,
      phaseAfter: after.phase,
      stabilityBefore: before.stability,
      stabilityAfter: after.stability,
      difficultyAfter: after.difficulty,
    );
  }

  ReviewLog withId(int id) => ReviewLog(
    id: id,
    cardKey: cardKey,
    packId: packId,
    rating: rating,
    reviewedAt: reviewedAt,
    elapsedDays: elapsedDays,
    scheduledDays: scheduledDays,
    phaseBefore: phaseBefore,
    phaseAfter: phaseAfter,
    stabilityBefore: stabilityBefore,
    stabilityAfter: stabilityAfter,
    difficultyAfter: difficultyAfter,
  );
}
