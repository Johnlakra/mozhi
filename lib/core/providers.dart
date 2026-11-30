import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/flashcard.dart';
import '../data/models/language_pack.dart';
import '../data/models/milestone.dart';
import '../data/repositories/pack_repository.dart';
import '../data/repositories/progress_store.dart';
import '../data/repositories/settings_store.dart';
import '../data/srs/fsrs.dart';
import '../data/srs/review_queue.dart';
import 'services/audio/audio_service.dart';
import 'services/audio/local_audio.dart';
import 'services/audio/remote_audio.dart';

/// Overridden in main() after SharedPreferences is ready.
final sharedPrefsProvider = Provider<SharedPreferences>((_) => throw UnimplementedError('override in main'));

final settingsStoreProvider = Provider((ref) => SettingsStore(ref.watch(sharedPrefsProvider)));
final progressStoreProvider = Provider((ref) => ProgressStore(ref.watch(sharedPrefsProvider)));
final packRepositoryProvider = Provider((_) => PackRepository());
final fsrsProvider = Provider((_) => Fsrs());
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

// ---------- settings ----------
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsStoreProvider).load();

  Future<void> update(AppSettings Function(AppSettings) change) async {
    state = change(state);
    await ref.read(settingsStoreProvider).save(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

// ---------- audio (optional layer) ----------
final audioServiceProvider = Provider<AudioResolver>((ref) {
  final resolver = AudioResolver(
    cached: CachedClipAudio(),
    device: DeviceTtsAudio(),
    sarvam: SarvamAudio(),
    bhashini: BhashiniAudio(),
    engine: ref.read(settingsProvider).engine,
  );
  ref.listen(settingsProvider.select((s) => s.engine), (_, next) => resolver.engine = next);
  ref.onDispose(resolver.dispose);
  return resolver;
});

/// UI reads this to decide whether to show 🔊 controls at all.
final voiceEnabledProvider = Provider<bool>((ref) => ref.watch(settingsProvider).voiceEnabled);

// ---------- content ----------
final activePackProvider = FutureProvider<LanguagePack>((ref) {
  final id = ref.watch(settingsProvider.select((s) => s.packId));
  return ref.watch(packRepositoryProvider).load(id);
});

// ---------- learning state ----------
class LearningState {
  const LearningState({required this.states, required this.xp, required this.streak, required this.today});
  final Map<String, MemoryState> states;
  final int xp;
  final int streak;
  final int today;

  int knownCount(Iterable<Flashcard> cards) =>
      cards.where((c) => (states[c.key]?.phase ?? CardPhase.fresh) == CardPhase.review).length;
}

class LearningNotifier extends Notifier<LearningState> {
  @override
  LearningState build() {
    final store = ref.read(progressStoreProvider);
    return LearningState(
      states: store.loadStates(),
      xp: store.xp,
      streak: store.streak,
      today: store.todayCount(ref.read(clockProvider)()),
    );
  }

  Future<void> rate(Flashcard card, Rating rating) async {
    final now = ref.read(clockProvider)();
    final fsrs = ref.read(fsrsProvider);
    final store = ref.read(progressStoreProvider);
    final next = fsrs.review(state.states[card.key] ?? const MemoryState(), rating, now);
    final states = {...state.states, card.key: next};
    await store.saveStates(states);
    await store.recordActivity(now, xpGained: rating == Rating.again ? 4 : 10);
    state = LearningState(states: states, xp: store.xp, streak: store.streak, today: store.todayCount(now));
  }

  Future<void> recordSpoken() async {
    final store = ref.read(progressStoreProvider);
    final now = ref.read(clockProvider)();
    await store.recordSpoken();
    await store.recordActivity(now, xpGained: 8);
    state = LearningState(states: state.states, xp: store.xp, streak: store.streak, today: store.todayCount(now));
  }
}

final learningProvider = NotifierProvider<LearningNotifier, LearningState>(LearningNotifier.new);

/// Today's session. [filter] is null (daily mix), `cat:<Category>` or `tag:<tag>`.
/// Voice-aware: excludes audio-required items when voice is off.
final sessionProvider = FutureProvider.autoDispose.family<List<QueueItem>, String?>((ref, filter) async {
  final pack = await ref.watch(activePackProvider.future);
  final learning = ref.read(learningProvider);
  final settings = ref.read(settingsProvider);
  final category = filter != null && filter.startsWith('cat:') ? filter.substring(4) : null;
  final tag = filter != null && filter.startsWith('tag:') ? filter.substring(4) : null;
  return const ReviewQueueBuilder().build(
    cards: pack.cards,
    states: learning.states,
    now: ref.read(clockProvider)(),
    newCardsPerDay: filter == null ? settings.goal.newWords : 15,
    audioEnabled: settings.voiceEnabled,
    onlyCategory: category,
    onlyTag: tag,
    excludeCategories: filter == null ? const {'Grammar'} : const {},
  );
});

// ---------- milestones ----------
class MilestoneProgress {
  const MilestoneProgress(this.milestone, this.known, this.total);
  final Milestone milestone;
  final int known;
  final int total;
  double get ratio => total == 0 ? 0 : known / total;
  bool get done => total > 0 && known >= total;
}

final milestonesProvider = Provider<List<MilestoneProgress>>((ref) {
  final pack = ref.watch(activePackProvider).valueOrNull;
  final learning = ref.watch(learningProvider);
  if (pack == null) return const [];
  return [
    for (final m in defaultMilestones)
      if (pack.withTag(m.tag).isNotEmpty)
        MilestoneProgress(m, learning.knownCount(pack.withTag(m.tag)), pack.withTag(m.tag).length),
  ];
});
