import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/flashcard.dart';
import '../../data/srs/review_queue.dart';
import 'quiz_builder.dart';
import 'topic_catalog.dart';

// ---------------------------------------------------------------- topics (09)

@immutable
class TopicSummary {
  const TopicSummary({required this.category, required this.known, required this.total});
  final String category;
  final int known;
  final int total;

  String get label => TopicCatalog.label(category);
  String get emoji => TopicCatalog.emojiFor(category);
  bool get optional => TopicCatalog.isOptional(category);
  double get ratio => total == 0 ? 0 : known / total;
}

@immutable
class TopicGroup {
  const TopicGroup(this.title, this.topics);
  final String title;
  final List<TopicSummary> topics;
}

/// The open topic map: every category in the active pack, grouped, with
/// mastery. Nothing is locked; grammar is flagged optional.
final topicGroupsProvider = Provider<List<TopicGroup>?>((ref) {
  final pack = ref.watch(activePackProvider).valueOrNull;
  final learning = ref.watch(learningProvider);
  if (pack == null) return null;
  TopicSummary summary(String cat) {
    final cards = pack.inCategory(cat);
    return TopicSummary(category: cat, known: learning.knownCount(cards), total: cards.length);
  }

  final present = pack.categories.toSet();
  final listed = TopicCatalog.groups.values.expand((g) => g).toSet();
  final others = pack.categories.where((c) => !listed.contains(c)).toList();
  return [
    for (final MapEntry(key: title, value: cats) in TopicCatalog.groups.entries)
      if (cats.any(present.contains)) TopicGroup(title, [for (final c in cats.where(present.contains)) summary(c)]),
    if (others.isNotEmpty) TopicGroup(TopicCatalog.otherGroup, [for (final c in others) summary(c)]),
  ];
});

// ---------------------------------------------------------------- lesson result (13)

/// What the last lesson achieved — shown on Lesson complete.
@immutable
class LessonResult {
  const LessonResult({
    this.cards = const [],
    this.newWords = 0,
    this.correct = 0,
    this.answered = 0,
    this.xpGained = 0,
    this.quizCorrect = 0,
    this.quizTotal = 0,
  });

  final List<Flashcard> cards;
  final int newWords;
  final int correct;
  final int answered;
  final int xpGained;
  final int quizCorrect;
  final int quizTotal;

  /// Share understood across flashcards and quiz.
  double get accuracy {
    final total = answered + quizTotal;
    return total == 0 ? 1 : (correct + quizCorrect) / total;
  }

  LessonResult withQuiz(int correct, int total) => LessonResult(
    cards: cards,
    newWords: newWords,
    correct: this.correct,
    answered: answered,
    xpGained: xpGained,
    quizCorrect: correct,
    quizTotal: total,
  );
}

class LessonResultNotifier extends Notifier<LessonResult?> {
  @override
  LessonResult? build() => null;

  void finishReview(LessonResult result) => state = result;

  void recordQuiz(int correct, int total, {List<Flashcard> cards = const []}) =>
      state = (state ?? LessonResult(cards: cards)).withQuiz(correct, total);
}

final lessonResultProvider = NotifierProvider<LessonResultNotifier, LessonResult?>(LessonResultNotifier.new);

/// Lesson complete celebrates a real ability, not a level number.
@immutable
class Celebration {
  const Celebration({required this.headline, this.milestone});
  final String headline;
  final MilestoneProgress? milestone;
}

final celebrationProvider = Provider<Celebration>((ref) {
  final result = ref.watch(lessonResultProvider);
  final milestones = ref.watch(milestonesProvider);
  if (result == null || result.cards.isEmpty || milestones.isEmpty) {
    return const Celebration(headline: 'Your memory just got stronger.');
  }
  // The milestone most of this lesson's words belong to.
  MilestoneProgress? best;
  var bestHits = 0;
  for (final m in milestones) {
    final hits = result.cards.where((c) => c.tags.contains(m.milestone.tag)).length;
    if (hits > bestHits) (best, bestHits) = (m, hits);
  }
  if (best == null) return const Celebration(headline: 'Your memory just got stronger.');
  final ability = best.milestone.title[0].toLowerCase() + best.milestone.title.substring(1);
  return Celebration(
    milestone: best,
    headline: best.done
        ? 'You can now $ability!'
        : "You're ${(best.ratio * 100).round()}% of the way to: ${best.milestone.title}.",
  );
});

// ---------------------------------------------------------------- review session (10/11)

@immutable
class ReviewState {
  const ReviewState({
    required this.items,
    required this.xpStart,
    this.index = 0,
    this.correct = 0,
    this.newLearned = 0,
    this.busy = false,
  });

  final List<QueueItem> items;
  final int xpStart;
  final int index;
  final int correct;
  final int newLearned;
  final bool busy;

  QueueItem? get current => index < items.length ? items[index] : null;
  bool get done => items.isNotEmpty && index >= items.length;
  bool get empty => items.isEmpty;
  double get progress => items.isEmpty ? 0 : index / items.length;

  ReviewState copyWith({int? index, int? correct, int? newLearned, bool? busy}) => ReviewState(
    items: items,
    xpStart: xpStart,
    index: index ?? this.index,
    correct: correct ?? this.correct,
    newLearned: newLearned ?? this.newLearned,
    busy: busy ?? this.busy,
  );
}

/// One flashcard session. [arg] is the queue filter: null (daily mix),
/// `cat:<Category>` or `tag:<tag>`. Items come from the voice-aware queue, so
/// with audio off only silent formats (or silent variants) are served.
class ReviewSessionNotifier extends AutoDisposeFamilyAsyncNotifier<ReviewState, String?> {
  static const maxItems = 20;

  @override
  Future<ReviewState> build(String? arg) async {
    final items = await ref.watch(sessionProvider(arg).future);
    return ReviewState(items: items.take(maxItems).toList(growable: false), xpStart: ref.read(learningProvider).xp);
  }

  /// "Got it" (right swipe) or "Again" (left swipe). Advances the session and,
  /// after the last card, publishes the [LessonResult].
  Future<void> answer({required bool gotIt}) async {
    final s = state.valueOrNull;
    final item = s?.current;
    if (s == null || item == null || s.busy) return;
    state = AsyncData(s.copyWith(busy: true));
    await ref.read(learningProvider.notifier).answer(item.card, gotIt: gotIt);
    final next = s.copyWith(
      index: s.index + 1,
      correct: s.correct + (gotIt ? 1 : 0),
      newLearned: s.newLearned + (gotIt && item.isNew ? 1 : 0),
      busy: false,
    );
    // Publish the result *before* the state flips to done: the screen
    // navigates on `done` and reads the result to pick quiz vs. complete.
    if (next.done) {
      ref
          .read(lessonResultProvider.notifier)
          .finishReview(
            LessonResult(
              cards: [for (final i in next.items) i.card],
              newWords: next.newLearned,
              correct: next.correct,
              answered: next.items.length,
              xpGained: ref.read(learningProvider).xp - next.xpStart,
            ),
          );
    }
    state = AsyncData(next);
  }
}

final reviewSessionProvider = AsyncNotifierProvider.autoDispose.family<ReviewSessionNotifier, ReviewState, String?>(
  ReviewSessionNotifier.new,
);

// ---------------------------------------------------------------- quick quiz (12)

/// Questions for a quiz. [arg]: null → the lesson just finished (or recent
/// words), `cat:<Category>` / `tag:<tag>` → that topic. Voice-aware.
final quizQuestionsProvider = Provider.autoDispose.family<List<QuizQuestion>, String?>((ref, arg) {
  final pack = ref.watch(activePackProvider).valueOrNull;
  if (pack == null) return const [];
  final learning = ref.read(learningProvider);
  bool seen(Flashcard c) => !(learning.states[c.key]?.isNew ?? true);

  List<Flashcard> pick(Iterable<Flashcard> source) {
    final sorted = source.where((c) => !c.isGrammar).toList()..sort((a, b) => a.freqRank.compareTo(b.freqRank));
    final seenFirst = [...sorted.where(seen), ...sorted.where((c) => !seen(c))];
    return seenFirst.take(6).toList();
  }

  final List<Flashcard> cards;
  if (arg == null) {
    final lesson = ref.read(lessonResultProvider)?.cards ?? const [];
    cards = lesson.isNotEmpty ? lesson.take(6).toList() : pick(pack.cards);
  } else if (arg.startsWith('cat:')) {
    cards = pick(pack.inCategory(arg.substring(4)));
  } else if (arg.startsWith('tag:')) {
    cards = pick(pack.withTag(arg.substring(4)));
  } else {
    cards = pick(pack.cards);
  }
  return const QuizBuilder().build(
    lessonCards: cards,
    pool: pack.cards.where((c) => !c.isGrammar).toList(),
    audioAvailable: ref.read(audioAvailableProvider),
    seed: cards.fold(7, (h, c) => h * 31 + c.id) & 0x7fffffff,
  );
});

@immutable
class QuizState {
  const QuizState({required this.questions, this.index = 0, this.correct = 0});
  final List<QuizQuestion> questions;
  final int index;
  final int correct;

  QuizQuestion? get current => index < questions.length ? questions[index] : null;
  bool get done => questions.isNotEmpty && index >= questions.length;
  double get progress => questions.isEmpty ? 0 : index / questions.length;
}

class QuizSessionNotifier extends AutoDisposeFamilyNotifier<QuizState, String?> {
  @override
  QuizState build(String? arg) => QuizState(questions: ref.watch(quizQuestionsProvider(arg)));

  /// Mistakes still count as practice — the quiz only feeds the celebration.
  void answer({required bool correct}) {
    final s = state;
    if (s.current == null) return;
    final next = QuizState(questions: s.questions, index: s.index + 1, correct: s.correct + (correct ? 1 : 0));
    if (next.done) {
      ref
          .read(lessonResultProvider.notifier)
          .recordQuiz(next.correct, next.questions.length, cards: [for (final q in next.questions) q.card]);
    }
    state = next;
  }
}

final quizSessionProvider = NotifierProvider.autoDispose.family<QuizSessionNotifier, QuizState, String?>(
  QuizSessionNotifier.new,
);

// ---------------------------------------------------------------- script (14)

@immutable
class ScriptSection {
  const ScriptSection(this.category, this.letters);
  final String category;
  final List<Flashcard> letters;
  String get label => TopicCatalog.label(category);
}

/// Letters to read and trace, grouped (vowels, consonants, chillu).
final scriptSectionsProvider = Provider<List<ScriptSection>?>((ref) {
  final pack = ref.watch(activePackProvider).valueOrNull;
  if (pack == null) return null;
  return [
    for (final cat in const ['Vowel', 'Consonant', 'Chillu'])
      if (pack.inCategory(cat).isNotEmpty) ScriptSection(cat, pack.inCategory(cat)),
  ];
});

/// Finds a script letter by card id in the active pack.
final scriptLetterProvider = Provider.family<Flashcard?, int>((ref, id) {
  final sections = ref.watch(scriptSectionsProvider);
  if (sections == null) return null;
  for (final s in sections) {
    for (final c in s.letters) {
      if (c.id == id) return c;
    }
  }
  return null;
});

/// The letter after [id] in script order (wraps), for "Next letter".
final nextScriptLetterProvider = Provider.family<Flashcard?, int>((ref, id) {
  final all = [...?ref.watch(scriptSectionsProvider)?.expand((s) => s.letters)];
  final i = all.indexWhere((c) => c.id == id);
  return i < 0 || all.isEmpty ? null : all[(i + 1) % all.length];
});

/// Tracing a letter counts as meeting (or reviewing, when due) that card.
class ScriptPracticeNotifier extends Notifier<int> {
  @override
  int build() => 0;

  Future<void> completeTrace(Flashcard card) async {
    final s = ref.read(learningProvider).states[card.key];
    final now = ref.read(clockProvider)();
    if (s == null || s.isNew || s.isDue(now)) {
      await ref.read(learningProvider.notifier).answer(card, gotIt: true);
    }
    state++;
  }
}

final scriptPracticeProvider = NotifierProvider<ScriptPracticeNotifier, int>(ScriptPracticeNotifier.new);
