import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/flashcard.dart';
import '../data/models/language_pack.dart';
import '../data/models/milestone.dart';
import '../data/repositories/learning_repository.dart';
import '../data/repositories/pack_repository.dart';
import '../data/repositories/progress_store.dart';
import '../data/repositories/settings_store.dart';
import '../data/srs/fsrs.dart';
import '../data/srs/review_queue.dart';
import 'services/audio/audio_factory.dart';
import 'services/audio/audio_service.dart';
import 'services/packs/pack_downloader.dart';

/// The on-device store (Isar in the app, in-memory in tests). Overridden in
/// main() once the database is open.
final learningRepositoryProvider = Provider<LearningRepository>(
  (_) => throw UnimplementedError('override learningRepositoryProvider in main'),
);

final fsrsProvider = Provider((_) => Fsrs());
final settingsStoreProvider = Provider((ref) => SettingsStore(ref.watch(learningRepositoryProvider)));
final progressStoreProvider = Provider(
  (ref) => ProgressStore(ref.watch(learningRepositoryProvider), fsrs: ref.watch(fsrsProvider)),
);

/// Network side of the pack store (index refresh + downloads only). Kept out
/// of `lib/data` so the offline core has no network imports.
final packDownloaderProvider = Provider<PackDownloader>((_) => DioPackDownloader());
final packRepositoryProvider = Provider(
  (ref) => PackRepository(store: ref.watch(learningRepositoryProvider), downloader: ref.watch(packDownloaderProvider)),
);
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
/// The engine set behind the fallback chain. Tests override this with silent
/// or fake backends; the app gets the real ones (cached clip → device TTS →
/// Sarvam → Bhashini).
final audioEnginesProvider = Provider<AudioResolver>((ref) {
  final resolver = createAudioResolver(engine: AudioEngine.off);
  ref.onDispose(resolver.dispose);
  return resolver;
});

/// The engine actually in use: the picker's choice, or [AudioEngine.off]
/// when the master voice switch is off.
final activeAudioEngineProvider = Provider<AudioEngine>((ref) {
  final s = ref.watch(settingsProvider);
  return s.voiceEnabled ? s.engine : AudioEngine.off;
});

/// The one [AudioService] the UI talks to. Changing the engine picker or the
/// master switch swaps the chain live (OFF = silent: nothing is ever called).
final audioServiceProvider = Provider<AudioResolver>((ref) {
  final resolver = ref.watch(audioEnginesProvider);
  resolver.engine = ref.watch(activeAudioEngineProvider);
  return resolver;
});

/// The learner's master voice switch (Settings → Voice & Audio).
final voiceEnabledProvider = Provider<bool>((ref) => ref.watch(settingsProvider).voiceEnabled);

/// Bumps whenever connectivity changes, so availability is re-probed.
final audioNetworkChangesProvider = StreamProvider<int>((ref) {
  var n = 0;
  return ref.watch(audioServiceProvider).availabilityChanges.map((_) => ++n);
});

/// Can any engine in the active chain speak the active pack's language right
/// now? Runs in the background (each backend check is time-boxed), never
/// throws, and re-runs when the engine, pack or connectivity changes.
final audioProbeProvider = FutureProvider<bool>((ref) async {
  final engine = ref.watch(activeAudioEngineProvider);
  if (engine == AudioEngine.off) return false;
  final resolver = ref.watch(audioServiceProvider);
  ref.watch(audioNetworkChangesProvider);
  final locale = ref.watch(activePackProvider.select((p) => p.valueOrNull?.meta.ttsLocale)) ?? 'ml-IN';
  return resolver.isAvailableWith(engine, locale);
});

/// Whether audio can be offered *right now*. Every 🔊 / 🎤 control and the
/// review queue read this — never the raw setting — so a control hides (and
/// `needs`-audio cards swap to their silent variants) whenever voice is off or
/// no backend is usable. Never blocks: until the background probe answers it
/// reports false (silent is always the safe default).
final audioAvailableProvider = Provider<bool>((ref) {
  if (!ref.watch(voiceEnabledProvider)) return false;
  return ref.watch(audioProbeProvider).valueOrNull ?? false;
});

/// For one-shot decisions (building a review session): the probe's answer,
/// waiting at most [wait] for it. Silent (false) if voice is off, the probe is
/// slow, or anything goes wrong — so a session never waits on audio.
Future<bool> audioAvailableSoon(Ref ref, {Duration wait = const Duration(milliseconds: 1500)}) async {
  if (!ref.read(voiceEnabledProvider)) return false;
  try {
    final ok = await ref.read(audioProbeProvider.future).timeout(wait);
    return ok && ref.read(voiceEnabledProvider);
  } catch (_) {
    return false;
  }
}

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

  /// Two-button UI: "Got it" → good, "Again" → again.
  Future<void> answer(Flashcard card, {required bool gotIt}) => rate(card, Rating.fromGotIt(gotIt));

  Future<void> rate(Flashcard card, Rating rating) async {
    final now = ref.read(clockProvider)();
    final store = ref.read(progressStoreProvider);
    final next = await store.review(card, rating, now, current: state.states[card.key]);
    final states = {...state.states, card.key: next};
    state = LearningState(states: states, xp: store.xp, streak: store.streak, today: store.todayCount(now));
  }

  Future<void> recordSpoken() async {
    final store = ref.read(progressStoreProvider);
    final now = ref.read(clockProvider)();
    await store.recordSpoken(now, packId: ref.read(settingsProvider).packId);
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
  final now = ref.read(clockProvider)();
  final dailyMix = filter == null;
  return const ReviewQueueBuilder().build(
    cards: pack.cards,
    states: learning.states,
    now: now,
    // Daily mix: the goal's budget minus what was already introduced today.
    // Topic practice is opt-in, so it gets its own fixed batch (never a gate).
    newCardsPerDay: dailyMix ? settings.goal.newCardsPerDay : 15,
    newCardsSeenToday: dailyMix ? ref.read(progressStoreProvider).newCardsSeenToday(pack.meta.id, now) : 0,
    audioEnabled: await audioAvailableSoon(ref),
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
