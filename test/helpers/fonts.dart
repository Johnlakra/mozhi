// Loads Mozhi's bundled fonts into the test engine, so layout uses the real
// Baloo Chettan 2 / Poppins metrics instead of the square "FlutterTest" font.
import 'dart:io';

import 'package:flutter/services.dart';

Future<void> loadAppFonts() async {
  const families = {
    'Baloo Chettan 2': [
      'BalooChettan2-Regular',
      'BalooChettan2-Medium',
      'BalooChettan2-SemiBold',
      'BalooChettan2-Bold',
      'BalooChettan2-ExtraBold',
    ],
    'Poppins': ['Poppins-Regular', 'Poppins-Medium', 'Poppins-SemiBold', 'Poppins-Bold', 'Poppins-ExtraBold'],
    'Noto Sans Devanagari': ['NotoSansDevanagari-Regular', 'NotoSansDevanagari-SemiBold', 'NotoSansDevanagari-Bold'],
    'Noto Sans Gurmukhi': ['NotoSansGurmukhi-Regular', 'NotoSansGurmukhi-SemiBold', 'NotoSansGurmukhi-Bold'],
  };
  for (final MapEntry(key: family, value: files) in families.entries) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$f.ttf').readAsBytesSync())));
    }
    await loader.load();
  }
  // Material icons, from the Flutter SDK cache (skipped if not found).
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (root != null && icons.existsSync()) {
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
  }
}
