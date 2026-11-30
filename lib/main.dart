import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Every font (Baloo Chettan 2, Poppins, Noto Sans Devanagari/Gurmukhi) is
  // bundled in assets/fonts — never hit the network for fonts.
  GoogleFonts.config.allowRuntimeFetching = false;
  _registerFontLicenses();
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(overrides: [sharedPrefsProvider.overrideWithValue(prefs)], child: const MozhiApp()));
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
