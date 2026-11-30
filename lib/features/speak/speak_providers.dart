import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/flashcard.dart';
import 'roleplay_scripts.dart';
import 'speech_providers.dart';

/// Phrases worth saying out loud, most useful first.
final speakPhrasesProvider = Provider<List<Flashcard>>((ref) {
  final pack = ref.watch(activePackProvider).valueOrNull;
  if (pack == null) return const [];
  const categories = {'Sentence', 'Greeting', 'Shopping', 'Travel', 'Question'};
  return pack.cards.where((c) => categories.contains(c.category)).toList()
    ..sort((a, b) => a.freqRank.compareTo(b.freqRank));
});

@immutable
class SpeakPracticeState {
  const SpeakPracticeState({this.index = 0, this.said = 0, this.counted = false});
  final int index;
  final int said;

  /// The current phrase already counted (a scored attempt), so "Next" won't
  /// count it twice.
  final bool counted;
}

/// 15 · Speak practice: listen (optional) → say it → an encouraging score
/// when a recogniser is available, or self-rate ("I said it!") — the no-mic /
/// voice-off path, which counts exactly the same toward streak and XP.
class SpeakPracticeNotifier extends Notifier<SpeakPracticeState> {
  static const dailyTarget = 5;
  static const attemptKey = 'practice';

  @override
  SpeakPracticeState build() {
    // Any heard attempt — whatever the score — is practice that counts.
    ref.listen(speechAttemptProvider(attemptKey), (prev, next) {
      if (next.phase == AttemptPhase.scored && prev?.phase != AttemptPhase.scored) unawaited(_countCurrent());
    });
    return const SpeakPracticeState();
  }

  Future<void> _countCurrent() async {
    if (state.counted) return;
    state = SpeakPracticeState(index: state.index, said: state.said + 1, counted: true);
    await ref.read(learningProvider.notifier).recordSpoken();
  }

  void _advance() {
    ref.read(speechAttemptProvider(attemptKey).notifier).reset();
    state = SpeakPracticeState(index: state.index + 1, said: state.said);
  }

  void skip() => _advance();

  /// "I said it!" (self-rate) or "Next" after a scored attempt.
  Future<void> markSaid() async {
    await _countCurrent();
    _advance();
  }
}

final speakPracticeProvider = NotifierProvider<SpeakPracticeNotifier, SpeakPracticeState>(SpeakPracticeNotifier.new);

final currentPhraseProvider = Provider<Flashcard?>((ref) {
  final phrases = ref.watch(speakPhrasesProvider);
  final i = ref.watch(speakPracticeProvider.select((s) => s.index));
  return phrases.isEmpty ? null : phrases[i % phrases.length];
});

@immutable
class ChatLine {
  const ChatLine({required this.mine, required this.ml, required this.en, this.model = true, this.score});
  final bool mine;
  final String ml;
  final String en;

  /// Set when the learner *said* this reply (0–100).
  final int? score;

  /// For the learner's lines: was it the most natural reply?
  final bool model;
}

@immutable
class RoleplayState {
  const RoleplayState({required this.scenario, required this.log, this.turn = 0});
  final RoleplayScenario scenario;
  final List<ChatLine> log;
  final int turn;

  bool get done => turn >= scenario.turns.length;
  RoleplayTurn? get current => done ? null : scenario.turns[turn];
}

/// 16 · Conversation role-play. Pick a reply (speaking it is encouraged,
/// never required). Every reply moves the chat on.
class RoleplayNotifier extends AutoDisposeFamilyNotifier<RoleplayState?, String> {
  /// A spoken reply this close to an option moves the chat on.
  static const acceptAt = 40;

  static String attemptKey(String scenarioId) => 'roleplay:$scenarioId';

  @override
  RoleplayState? build(String arg) {
    final s = scenarioById(arg);
    if (s == null) return null;
    // Pick-OR-speak: a heard reply that matches an option is played as if
    // tapped (with its score). Otherwise the options stay — nothing blocks.
    ref.listen(speechAttemptProvider(attemptKey(arg)), (prev, next) {
      final result = next.result;
      final turn = state?.current;
      if (next.phase != AttemptPhase.scored || prev?.phase == AttemptPhase.scored) return;
      if (result == null || turn == null || result.percent < acceptAt) return;
      if (next.bestIndex >= turn.replies.length) return;
      unawaited(reply(turn.replies[next.bestIndex], score: result.percent));
    });
    return _start(s);
  }

  /// The current turn's replies as things the learner might say.
  List<SpeechTarget> get targets => [
    for (final o in state?.current?.replies ?? const <ReplyOption>[]) SpeechTarget(o.ml),
  ];

  RoleplayState _start(RoleplayScenario s) => RoleplayState(
    scenario: s,
    log: [ChatLine(mine: false, ml: s.turns.first.ml, en: s.turns.first.en)],
  );

  Future<void> reply(ReplyOption option, {int? score}) async {
    final s = state;
    if (s == null || s.done) return;
    ref.read(speechAttemptProvider(attemptKey(arg)).notifier).reset();
    final turn = s.turn + 1;
    final log = [
      ...s.log,
      ChatLine(mine: true, ml: option.ml, en: option.en, model: option.model, score: score),
      if (turn < s.scenario.turns.length)
        ChatLine(mine: false, ml: s.scenario.turns[turn].ml, en: s.scenario.turns[turn].en),
    ];
    state = RoleplayState(scenario: s.scenario, log: log, turn: turn);
    if (turn >= s.scenario.turns.length) await ref.read(learningProvider.notifier).recordSpoken();
  }

  void restart() {
    final s = state;
    ref.read(speechAttemptProvider(attemptKey(arg)).notifier).reset();
    if (s != null) state = _start(s.scenario);
  }
}

final roleplayProvider = NotifierProvider.autoDispose.family<RoleplayNotifier, RoleplayState?, String>(
  RoleplayNotifier.new,
);
