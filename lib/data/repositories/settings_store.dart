import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/audio/audio_service.dart';

enum DailyGoal {
  casual(5, '🌱', 'Casual', '5 min · ~5 new words'),
  regular(10, '🔥', 'Regular', '10 min · ~10 new words'),
  serious(20, '🚀', 'Serious', '20 min · ~20 new words');

  const DailyGoal(this.newWords, this.emoji, this.label, this.blurb);
  final int newWords;
  final String emoji;
  final String label;
  final String blurb;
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
  }) =>
      AppSettings(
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

class SettingsStore {
  SettingsStore(this._p);
  final SharedPreferences _p;

  AppSettings load() => AppSettings(
        onboarded: _p.getBool('s.onboarded') ?? false,
        packId: _p.getString('s.pack') ?? 'ml-core',
        baseLang: _p.getString('s.base') ?? 'en',
        goal: DailyGoal.values.asNameMap()[_p.getString('s.goal')] ?? DailyGoal.regular,
        engine: AudioEngine.values.asNameMap()[_p.getString('s.engine')] ?? AudioEngine.auto,
        interests: (_p.getStringList('s.interests') ?? const []).toSet(),
        reason: _p.getString('s.reason'),
        name: _p.getString('s.name') ?? 'Learner',
      );

  Future<void> save(AppSettings s) async {
    await _p.setBool('s.onboarded', s.onboarded);
    await _p.setString('s.pack', s.packId);
    await _p.setString('s.base', s.baseLang);
    await _p.setString('s.goal', s.goal.name);
    await _p.setString('s.engine', s.engine.name);
    await _p.setStringList('s.interests', s.interests.toList());
    if (s.reason != null) await _p.setString('s.reason', s.reason!);
    await _p.setString('s.name', s.name);
  }
}
