import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/flashcard.dart';
import 'roleplay_scripts.dart';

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
  const SpeakPracticeState({this.index = 0, this.said = 0});
  final int index;
  final int said;
}

/// 15 · Speak practice. Today: listen (optional) → say it → self-rate.
/// Phase 5 (@mozhi-speak-coach) adds record → ASR → encouraging score;
/// self-rating stays as the no-mic / voice-off path.
class SpeakPracticeNotifier extends Notifier<SpeakPracticeState> {
  static const dailyTarget = 5;

  @override
  SpeakPracticeState build() => const SpeakPracticeState();

  void skip() => state = SpeakPracticeState(index: state.index + 1, said: state.said);

  Future<void> markSaid() async {
    await ref.read(learningProvider.notifier).recordSpoken();
    state = SpeakPracticeState(index: state.index + 1, said: state.said + 1);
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
  const ChatLine({required this.mine, required this.ml, required this.en, this.model = true});
  final bool mine;
  final String ml;
  final String en;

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
  @override
  RoleplayState? build(String arg) {
    final s = scenarioById(arg);
    return s == null ? null : _start(s);
  }

  RoleplayState _start(RoleplayScenario s) => RoleplayState(
    scenario: s,
    log: [ChatLine(mine: false, ml: s.turns.first.ml, en: s.turns.first.en)],
  );

  Future<void> reply(ReplyOption option) async {
    final s = state;
    if (s == null || s.done) return;
    final turn = s.turn + 1;
    final log = [
      ...s.log,
      ChatLine(mine: true, ml: option.ml, en: option.en, model: option.model),
      if (turn < s.scenario.turns.length)
        ChatLine(mine: false, ml: s.scenario.turns[turn].ml, en: s.scenario.turns[turn].en),
    ];
    state = RoleplayState(scenario: s.scenario, log: log, turn: turn);
    if (turn >= s.scenario.turns.length) await ref.read(learningProvider.notifier).recordSpoken();
  }

  void restart() {
    final s = state;
    if (s != null) state = _start(s.scenario);
  }
}

final roleplayProvider = NotifierProvider.autoDispose.family<RoleplayNotifier, RoleplayState?, String>(
  RoleplayNotifier.new,
);
