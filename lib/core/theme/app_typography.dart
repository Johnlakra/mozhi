import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Scripts Mozhi renders. Each maps to a font family that shapes it correctly.
enum Script { latin, malayalam, devanagari, gurmukhi, tamil }

abstract final class AppTypography {
  /// Display face + Malayalam: rounded, warm.
  static TextStyle display({double size = 28, FontWeight weight = FontWeight.w700, Color color = AppColors.plum}) =>
      GoogleFonts.balooChettan2(fontSize: size, fontWeight: weight, color: color, height: 1.12);

  /// UI body face.
  static TextStyle ui({double size = 14, FontWeight weight = FontWeight.w500, Color color = AppColors.ink}) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color, height: 1.45);

  /// Picks the right family for a script so conjuncts and matras shape properly.
  static TextStyle forScript(
    Script script, {
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
  }) {
    switch (script) {
      case Script.malayalam:
        return GoogleFonts.balooChettan2(fontSize: size, fontWeight: weight, color: color, height: 1.25);
      case Script.devanagari:
        return GoogleFonts.notoSansDevanagari(fontSize: size, fontWeight: weight, color: color, height: 1.35);
      case Script.gurmukhi:
        return GoogleFonts.notoSansGurmukhi(fontSize: size, fontWeight: weight, color: color, height: 1.35);
      case Script.tamil:
        return GoogleFonts.notoSansTamil(fontSize: size, fontWeight: weight, color: color, height: 1.3);
      case Script.latin:
        return GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color, height: 1.4);
    }
  }

  /// Detects the dominant script of a string from its Unicode block.
  static Script detect(String text) {
    for (final rune in text.runes) {
      if (rune >= 0x0D00 && rune <= 0x0D7F) return Script.malayalam;
      if (rune >= 0x0900 && rune <= 0x097F) return Script.devanagari;
      if (rune >= 0x0A00 && rune <= 0x0A7F) return Script.gurmukhi;
      if (rune >= 0x0B80 && rune <= 0x0BFF) return Script.tamil;
    }
    return Script.latin;
  }

  static TextTheme textTheme() => TextTheme(
        displayLarge: display(size: 40),
        displayMedium: display(size: 32),
        headlineMedium: display(size: 24),
        titleLarge: display(size: 20),
        titleMedium: ui(size: 16, weight: FontWeight.w700),
        bodyLarge: ui(size: 16),
        bodyMedium: ui(size: 14),
        bodySmall: ui(size: 12, color: AppColors.ink2),
        labelLarge: ui(size: 15, weight: FontWeight.w700),
        labelSmall: ui(size: 11, weight: FontWeight.w700, color: AppColors.ink3),
      );
}
