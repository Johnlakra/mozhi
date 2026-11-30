import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';
import 'data/repositories/isar_learning_repository.dart';
import 'data/repositories/learning_repository.dart';
import 'data/repositories/legacy_prefs_migration.dart';
import 'data/repositories/memory_learning_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Every font (Baloo Chettan 2, Poppins, Noto Sans Devanagari/Gurmukhi) is
  // bundled in assets/fonts — never hit the network for fonts.
  GoogleFonts.config.allowRuntimeFetching = false;
  _registerFontLicenses();
  final repo = await _openStore();
  runApp(ProviderScope(overrides: [learningRepositoryProvider.overrideWithValue(repo)], child: const MozhiApp()));
}

/// Opens the on-device Isar store. If the native DB can't load, the app still
/// runs (progress just isn't kept across launches) rather than failing to start.
Future<LearningRepository> _openStore() async {
  LearningRepository repo;
  try {
    repo = await IsarLearningRepository.open();
  } catch (e, st) {
    debugPrint('Mozhi: Isar unavailable, using in-memory store: $e\n$st');
    repo = InMemoryLearningRepository();
  }
  try {
    await migrateLegacyPrefs(await SharedPreferences.getInstance(), repo);
  } catch (e) {
    debugPrint('Mozhi: legacy prefs migration skipped: $e');
  }
  return repo;
}

/// The bundled fonts are SIL OFL 1.1; surface their licences in the
/// in-app licence page.
void _registerFontLicenses() {
  const files = {
    'Baloo Chettan 2': 'assets/fonts/OFL-BalooChettan2.txt',
    'Poppins': 'assets/fonts/OFL-Poppins.txt',
    'Noto Sans': 'assets/fonts/OFL-NotoSans.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: family, value: path) in files.entries) {
      yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString(path));
    }
  });
}
