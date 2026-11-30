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
    this.engine = AudioEngine.auto,
    this.interests = const {},
    this.reason,
    this.name = 'Learner',
  });

  final bool onboarded;
  final String packId;

  /// Language meanings are primarily shown in (en/hi/pa).
  final String baseLang;
  final DailyGoal goal;
  final AudioEngine engine;
  final Set<String> interests;
  final String? reason;
  final String name;

  bool get voiceEnabled => engine != AudioEngine.off;

  AppSettings copyWith({
    bool? onboarded,
    String? packId,
    String? baseLang,
    DailyGoal? goal,
    AudioEngine? engine,
    Set<String>? interests,
    String? reason,
    String? name,
  }) => AppSettings(
    onboarded: onboarded ?? this.onboarded,
    packId: packId ?? this.packId,
    baseLang: baseLang ?? this.baseLang,
    goal: goal ?? this.goal,
    engine: engine ?? this.engine,
    interests: interests ?? this.interests,
    reason: reason ?? this.reason,
    name: name ?? this.name,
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
    return AppSettings(
      onboarded: get('s.onboarded') == 'true',
      packId: get('s.pack') ?? 'ml-core',
      baseLang: get('s.base') ?? 'en',
      goal: DailyGoal.values.asNameMap()[get('s.goal')] ?? DailyGoal.regular,
      engine: AudioEngine.values.asNameMap()[get('s.engine')] ?? AudioEngine.auto,
      interests: interests == null || interests.isEmpty ? const {} : interests.split(_sep).toSet(),
      reason: get('s.reason'),
      name: get('s.name') ?? 'Learner',
    );
  }

  Future<void> save(AppSettings s) => _repo.putSettings({
    's.onboarded': '${s.onboarded}',
    's.pack': s.packId,
    's.base': s.baseLang,
    's.goal': s.goal.name,
    's.engine': s.engine.name,
    's.interests': s.interests.join(_sep),
    's.reason': s.reason,
    's.name': s.name,
  });
}
