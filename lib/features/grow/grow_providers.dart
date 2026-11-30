import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/flashcard.dart';
import '../../data/srs/fsrs.dart';
import '../learn/topic_catalog.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Items answered per calendar day (local), from the review log. Feeds the
/// week bento on Home and the streak heatmap on Stats.
final activityByDayProvider = Provider<Map<DateTime, int>>((ref) {
  ref.watch(learningProvider); // recompute after every answer
  final logs = ref.read(learningRepositoryProvider).reviewLogs();
  final byDay = <DateTime, int>{};
  for (final l in logs) {
    final d = _day(l.reviewedAt.toLocal());
    byDay[d] = (byDay[d] ?? 0) + 1;
  }
  return byDay;
});

@immutable
class TopicMastery {
  const TopicMastery(this.category, this.known, this.total);
  final String category;
  final int known;
  final int total;
  String get label => TopicCatalog.label(category);
  double get ratio => total == 0 ? 0 : known / total;
}

@immutable
class LearningStats {
  const LearningStats({
    required this.known,
    required this.learning,
    required this.totalCards,
    required this.dueNow,
    required this.forecast,
    required this.retention,
    required this.totalReviews,
    required this.xp,
    required this.streak,
    required this.topics,
  });

  /// Cards in long-term memory (FSRS review phase).
  final int known;

  /// Seen but still settling (learning / relearning).
  final int learning;
  final int totalCards;
  final int dueNow;

  /// Reviews coming due on each of the next 7 days (index 0 = today, incl. overdue).
  final List<int> forecast;

  /// Share of reviews (not first sightings) answered "Got it". Null until there is data.
  final double? retention;
  final int totalReviews;
  final int xp;
  final int streak;
  final List<TopicMastery> topics;
}

final statsProvider = Provider<LearningStats?>((ref) {
  final pack = ref.watch(activePackProvider).valueOrNull;
  final learning = ref.watch(learningProvider);
  if (pack == null) return null;
  final now = ref.read(clockProvider)();
  final today = _day(now);

  var known = 0, inLearning = 0, dueNow = 0;
  final forecast = List.filled(7, 0);
  for (final c in pack.cards) {
    final s = learning.states[c.key];
    if (s == null || s.isNew) continue;
    if (s.phase == CardPhase.review) known++;
    if (s.isLearning) inLearning++;
    if (s.isDue(now)) dueNow++;
    final due = s.due;
    if (due != null) {
      final offset = _day(due).difference(today).inDays.clamp(0, 99);
      if (offset < 7) forecast[offset]++;
    }
  }

  final logs = ref.read(learningRepositoryProvider).reviewLogs(packId: pack.meta.id);
  final recalls = logs.where((l) => !l.wasNew).toList();
  final retention = recalls.isEmpty ? null : recalls.where((l) => l.rating != Rating.again).length / recalls.length;

  return LearningStats(
    known: known,
    learning: inLearning,
    totalCards: pack.cards.length,
    dueNow: dueNow,
    forecast: forecast,
    retention: retention,
    totalReviews: logs.length,
    xp: learning.xp,
    streak: learning.streak,
    topics: [
      for (final cat in pack.categories)
        if (!TopicCatalog.isOptional(cat))
          TopicMastery(cat, learning.knownCount(pack.inCategory(cat)), pack.inCategory(cat).length),
    ],
  );
});

@immutable
class Achievement {
  const Achievement({
    required this.id,
    required this.emoji,
    required this.title,
    required this.blurb,
    required this.current,
    required this.target,
  });

  final String id;
  final String emoji;
  final String title;
  final String blurb;
  final int current;
  final int target;

  bool get unlocked => current >= target;
  double get progress => target == 0 ? 1 : (current / target).clamp(0.0, 1.0);
}

/// Badges derived from real progress — nothing to grind separately.
final achievementsProvider = Provider<List<Achievement>>((ref) {
  final learning = ref.watch(learningProvider);
  final pack = ref.watch(activePackProvider).valueOrNull;
  final milestones = ref.watch(milestonesProvider);
  final spoken = ref.read(progressStoreProvider).spokenCount;
  final cards = pack?.cards ?? const <Flashcard>[];
  final known = learning.knownCount(cards);
  final seen = cards.where((c) => !(learning.states[c.key]?.isNew ?? true)).length;
  final milestonesDone = milestones.where((m) => m.done).length;
  final readTag = pack?.withTag('milestone:read') ?? const <Flashcard>[];
  final lettersKnown = learning.knownCount(readTag);

  return [
    Achievement(id: 'first', emoji: '🌱', title: 'First word', blurb: 'Meet your first card', current: seen, target: 1),
    Achievement(
      id: 'w10',
      emoji: '🗝️',
      title: '10 words',
      blurb: 'Ten words in long-term memory',
      current: known,
      target: 10,
    ),
    Achievement(
      id: 'w50',
      emoji: '📗',
      title: '50 words',
      blurb: 'Enough for simple chats',
      current: known,
      target: 50,
    ),
    Achievement(
      id: 'w100',
      emoji: '🏅',
      title: '100 words',
      blurb: 'The core of everyday talk',
      current: known,
      target: 100,
    ),
    Achievement(
      id: 's3',
      emoji: '🔥',
      title: '3-day streak',
      blurb: 'Three days in a row',
      current: learning.streak,
      target: 3,
    ),
    Achievement(
      id: 's7',
      emoji: '🌟',
      title: 'One-week streak',
      blurb: 'A whole week of practice',
      current: learning.streak,
      target: 7,
    ),
    Achievement(
      id: 's30',
      emoji: '🏆',
      title: '30-day streak',
      blurb: 'A month of Malayalam',
      current: learning.streak,
      target: 30,
    ),
    Achievement(
      id: 'speak',
      emoji: '🎤',
      title: 'Brave speaker',
      blurb: 'Say 5 phrases out loud',
      current: spoken,
      target: 5,
    ),
    Achievement(
      id: 'milestone',
      emoji: '🗺️',
      title: 'Real-world ready',
      blurb: 'Complete your first milestone',
      current: milestonesDone,
      target: 1,
    ),
    Achievement(
      id: 'script',
      emoji: '✍️',
      title: 'Script reader',
      blurb: 'Know 20 letters and sounds',
      current: lettersKnown,
      target: 20,
    ),
    Achievement(id: 'xp', emoji: '✨', title: '500 XP', blurb: 'Keep showing up', current: learning.xp, target: 500),
  ];
});
