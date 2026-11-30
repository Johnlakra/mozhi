import 'package:shared_preferences/shared_preferences.dart';

import 'learning_repository.dart';

/// One-time move of the scaffold's shared_preferences settings (phases 0–1)
/// into the `Setting` collection, so existing installs skip onboarding again.
/// FSRS states from the scaffold are not migrated (dev builds only).
Future<void> migrateLegacyPrefs(SharedPreferences prefs, LearningRepository repo) async {
  const doneKey = 'migrated.prefs.v1';
  if (repo.setting(doneKey) != null) return;
  final values = <String, String?>{doneKey: 'true'};
  if (repo.setting('s.onboarded') == null && prefs.getBool('s.onboarded') != null) {
    values.addAll({
      's.onboarded': '${prefs.getBool('s.onboarded')}',
      's.pack': prefs.getString('s.pack'),
      's.base': prefs.getString('s.base'),
      's.goal': prefs.getString('s.goal'),
      's.engine': prefs.getString('s.engine'),
      's.interests': (prefs.getStringList('s.interests') ?? const []).join('\u001f'),
      's.reason': prefs.getString('s.reason'),
      's.name': prefs.getString('s.name'),
    });
  }
  await repo.putSettings(values);
}
