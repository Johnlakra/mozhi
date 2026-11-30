import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../grow/grow_providers.dart';

@immutable
class DayActivity {
  const DayActivity(this.label, this.count, {required this.isToday});
  final String label;
  final int count;
  final bool isToday;
  bool get active => count > 0;
}

@immutable
class Dashboard {
  const Dashboard({
    required this.greeting,
    required this.name,
    required this.streak,
    required this.activeToday,
    required this.today,
    required this.goal,
    required this.dueNow,
    required this.wordsKnown,
    required this.totalWords,
    required this.next,
    required this.week,
    required this.xp,
  });

  final String greeting;
  final String name;
  final int streak;
  final bool activeToday;
  final int today;
  final int goal;
  final int dueNow;
  final int? wordsKnown;
  final int? totalWords;
  final MilestoneProgress? next;
  final List<DayActivity> week;
  final int xp;

  double get goalRatio => goal == 0 ? 1 : (today / goal).clamp(0.0, 1.0);
  bool get goalMet => today >= goal;
  int get remaining => (goal - today).clamp(0, goal);

  String get goalLine => goalMet ? "Today's goal done. Kollam!" : '$remaining more to hit today\'s goal';
}

const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// Today also counts spoken practice (not in the review log).
DayActivity _dayActivity(DateTime d, DateTime today, Map<DateTime, int> activity, int todayCount) {
  final logged = activity[d] ?? 0;
  final isToday = d == today;
  return DayActivity(_weekdays[d.weekday - 1], isToday ? math.max(logged, todayCount) : logged, isToday: isToday);
}

/// A hello in the language being learnt (English when we don't have one).
String _greeting(String lang, {required bool morning}) => switch (lang) {
  'ml' => morning ? 'Suprabhātam,' : 'Namaskāram,',
  'hi' => morning ? 'Suprabhāt,' : 'Namaste,',
  'ta' => 'Vaṇakkam,',
  'es' => morning ? 'Buenos días,' : 'Hola,',
  'fr' => morning ? 'Bonjour,' : 'Salut,',
  _ => morning ? 'Good morning,' : 'Hello,',
};

/// Everything the Home dashboard shows, derived from engine state.
final dashboardProvider = Provider<Dashboard>((ref) {
  final settings = ref.watch(settingsProvider);
  final learning = ref.watch(learningProvider);
  final pack = ref.watch(activePackProvider).valueOrNull;
  final milestones = ref.watch(milestonesProvider);
  final stats = ref.watch(statsProvider);
  final activity = ref.watch(activityByDayProvider);
  final now = ref.read(clockProvider)();
  final today = DateTime(now.year, now.month, now.day);

  // Next ability: the most-progressed milestone that isn't finished yet.
  final pending = milestones.where((m) => !m.done).toList()..sort((a, b) => b.ratio.compareTo(a.ratio));

  return Dashboard(
    greeting: _greeting(pack?.meta.targetLang ?? 'ml', morning: now.hour < 12),
    name: settings.name,
    streak: learning.streak,
    activeToday: learning.today > 0,
    today: learning.today,
    goal: settings.goal.newWords,
    dueNow: stats?.dueNow ?? 0,
    wordsKnown: pack == null ? null : learning.knownCount(pack.cards),
    totalWords: pack?.cards.length,
    next: pending.isEmpty ? null : pending.first,
    week: [
      for (var i = 6; i >= 0; i--) _dayActivity(today.subtract(Duration(days: i)), today, activity, learning.today),
    ],
    xp: learning.xp,
  );
});

@immutable
class Nudge {
  const Nudge({required this.emoji, required this.title, required this.body, required this.route, this.cta = 'Go'});
  final String emoji;
  final String title;
  final String body;
  final String route;
  final String cta;
}

/// 08 · Notifications — a friendly in-app inbox built from current progress.
/// (System push reminders arrive with the polish phase.)
final nudgesProvider = Provider<List<Nudge>>((ref) {
  final d = ref.watch(dashboardProvider);
  return [
    if (d.dueNow > 0)
      Nudge(
        emoji: '🧠',
        title: '${d.dueNow} ${d.dueNow == 1 ? 'word is' : 'words are'} ready to refresh',
        body: 'A quick review now locks them into long-term memory.',
        route: '/review',
        cta: 'Review',
      ),
    if (!d.goalMet)
      Nudge(
        emoji: '🎯',
        title: '${d.remaining} to go for today',
        body: 'A few minutes is all it takes.',
        route: '/review',
        cta: 'Learn',
      )
    else
      const Nudge(
        emoji: '🎉',
        title: "Today's goal is done",
        body: 'Kollam! Anything extra is a bonus.',
        route: '/grow',
        cta: 'See progress',
      ),
    if (d.streak > 0 && !d.activeToday)
      Nudge(
        emoji: '🔥',
        title: 'Keep your ${d.streak}-day streak glowing',
        body: 'One card today keeps it going.',
        route: '/review',
        cta: 'Practise',
      ),
    if (d.next != null && d.next!.ratio >= 0.5)
      Nudge(
        emoji: d.next!.milestone.emoji,
        title: 'Almost there: ${d.next!.milestone.title}',
        body: '${d.next!.total - d.next!.known} words to go.',
        route: '/review?tag=${Uri.encodeComponent(d.next!.milestone.tag)}',
        cta: 'Finish it',
      ),
    const Nudge(
      emoji: '🎤',
      title: 'Say something today',
      body: 'Speaking practice is open any time — even with voice off, read it aloud.',
      route: '/speak',
      cta: 'Speak',
    ),
  ];
});
