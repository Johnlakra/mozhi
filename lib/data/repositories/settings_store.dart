import '../../core/services/audio/audio_service.dart' show AudioEngine;
import 'learning_repository.dart';

enum DailyGoal {
  casual(5, '🌱', 'Casual', '5 min · ~5 new words'),
  regular(10, '🔥', 'Regular', '10 min · ~10 new words'),
  serious(20, '🚀', 'Serious', '20 min · ~20 new words');

  const DailyGoal(this.newWords, this.emoji, this.label, this.blurb);
  final int newWords;
  final String emoji;
  final String label;
  final String blurb;

  /// The daily new-card budget the review queue uses for this goal.
  int get newCardsPerDay => newWords;
}

class AppSettings {
  const AppSettings({
    this.onboarded = false,
    this.packId = 'ml-core',
    this.baseLang = 'en',
    this.goal = DailyGoal.regular,
    this.voiceOn = true,
    this.engine = AudioEngine.auto,
    this.interests = const {},
    this.reason,
    this.name = 'Learner',
    this.reduceMotion = false,
    this.haptics = true,
  });

  final bool onboarded;
  final String packId;

  /// Language meanings are primarily shown in (en/hi/pa).
  final String baseLang;
  final DailyGoal goal;

  /// Master voice switch. Kept separate from [engine] so turning voice off and
  /// on again remembers the learner's engine choice.
  final bool voiceOn;

  /// Engine picker choice. [AudioEngine.off] is still honoured (legacy).
  final AudioEngine engine;
  final Set<String> interests;
  final String? reason;
  final String name;

  /// In-app "Reduce motion": forces `MediaQuery.disableAnimations` on top of
  /// the OS setting (either one turns motion off).
  final bool reduceMotion;

  /// Haptic feedback on answers, milestones and lesson complete.
  final bool haptics;

  bool get voiceEnabled => voiceOn && engine != AudioEngine.off;

  AppSettings copyWith({
    bool? onboarded,
    String? packId,
    String? baseLang,
    DailyGoal? goal,
    bool? voiceOn,
    AudioEngine? engine,
    Set<String>? interests,
    String? reason,
    String? name,
    bool? reduceMotion,
    bool? haptics,
  }) => AppSettings(
    onboarded: onboarded ?? this.onboarded,
    packId: packId ?? this.packId,
    baseLang: baseLang ?? this.baseLang,
    goal: goal ?? this.goal,
    voiceOn: voiceOn ?? this.voiceOn,
    engine: engine ?? this.engine,
    interests: interests ?? this.interests,
    reason: reason ?? this.reason,
    name: name ?? this.name,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    haptics: haptics ?? this.haptics,
  );
}

/// App settings, persisted in the `Setting` collection of the
/// [LearningRepository]. Keys are kept from the scaffold's prefs store.
class SettingsStore {
  SettingsStore(this._repo);
  final LearningRepository _repo;

  static const _sep = '\u001f';

  AppSettings load() {
    String? get(String k) => _repo.setting(k);
    final interests = get('s.interests');
    final engine = AudioEngine.values.asNameMap()[get('s.engine')] ?? AudioEngine.auto;
    final voice = get('s.voice');
    return AppSettings(
      onboarded: get('s.onboarded') == 'true',
      packId: get('s.pack') ?? 'ml-core',
      baseLang: get('s.base') ?? 'en',
      goal: DailyGoal.values.asNameMap()[get('s.goal')] ?? DailyGoal.regular,
      // Before Phase 4 "off" was stored as the engine; map it to the switch.
      voiceOn: voice == null ? engine != AudioEngine.off : voice == 'true',
      engine: engine == AudioEngine.off ? AudioEngine.auto : engine,
      interests: interests == null || interests.isEmpty ? const {} : interests.split(_sep).toSet(),
      reason: get('s.reason'),
      name: get('s.name') ?? 'Learner',
      reduceMotion: get('s.motion') == 'reduced',
      haptics: get('s.haptics') != 'false',
    );
  }

  Future<void> save(AppSettings s) => _repo.putSettings({
    's.onboarded': '${s.onboarded}',
    's.pack': s.packId,
    's.base': s.baseLang,
    's.goal': s.goal.name,
    's.voice': '${s.voiceEnabled}',
    's.engine': s.engine.name,
    's.interests': s.interests.join(_sep),
    's.reason': s.reason,
    's.name': s.name,
    's.motion': s.reduceMotion ? 'reduced' : 'full',
    's.haptics': '${s.haptics}',
  });
}
