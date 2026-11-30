import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Scripts Mozhi renders. Each maps to a font family that shapes it correctly.
enum Script { latin, malayalam, devanagari, gurmukhi, tamil }

/// Font families. All of them are bundled in `assets/fonts/` (OFL, from
/// github.com/google/fonts) and declared in `pubspec.yaml`, so the app renders
/// correctly offline on first launch — nothing is fetched at runtime.
abstract final class AppFonts {
  /// Display face and the Malayalam face (Baloo Chettan 2 covers Latin + Malayalam).
  static const display = 'Baloo Chettan 2';

  /// UI body face.
  static const ui = 'Poppins';

  /// Hindi glosses.
  static const devanagari = 'Noto Sans Devanagari';

  /// Punjabi glosses.
  static const gurmukhi = 'Noto Sans Gurmukhi';

  /// Fallback chain appended to every style, so a mixed-script string (e.g. a
  /// Malayalam word inside an English sentence) still shapes with a real font.
  /// After these, the platform's own fonts take over (e.g. Tamil).
  static const fallback = [display, ui, devanagari, gurmukhi];

  static List<String> fallbackFor(String primary) => [
    for (final f in fallback)
      if (f != primary) f,
  ];
}

abstract final class AppTypography {
  /// Line height for Malayalam runs (see test/a11y/large_text_2x_test.dart).
  static const malayalamLineHeight = 1.5;

  /// Display face + Malayalam: rounded, warm.
  static TextStyle display({double size = 28, FontWeight weight = FontWeight.w700, Color color = AppColors.plum}) =>
      _style(AppFonts.display, size, weight, color, 1.12);

  /// UI body face.
  static TextStyle ui({double size = 14, FontWeight weight = FontWeight.w500, Color color = AppColors.ink}) =>
      _style(AppFonts.ui, size, weight, color, 1.45);

  /// Picks the right family for a script so conjuncts and matras shape properly.
  ///
  /// Line heights are generous for Indic scripts so stacked vowel signs are
  /// never clipped, and the extra leading is split evenly above and below.
  static TextStyle forScript(
    Script script, {
    double size = 16,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
  }) {
    switch (script) {
      case Script.malayalam:
        // ≥ Baloo Chettan 2's own ascent + descent (1.47 em): stacked vowel
        // signs and conjuncts always fit inside the line box, at any scale.
        return _style(AppFonts.display, size, weight, color, malayalamLineHeight);
      case Script.devanagari:
        return _style(AppFonts.devanagari, size, weight, color, 1.4);
      case Script.gurmukhi:
        return _style(AppFonts.gurmukhi, size, weight, color, 1.4);
      case Script.tamil:
        // Not bundled yet: Poppins for any Latin, then the platform Tamil font.
        return _style(AppFonts.ui, size, weight, color, 1.4);
      case Script.latin:
        return _style(AppFonts.ui, size, weight, color, 1.4);
    }
  }

  /// The family [forScript] uses for [script].
  static String familyFor(Script script) => switch (script) {
    Script.malayalam => AppFonts.display,
    Script.devanagari => AppFonts.devanagari,
    Script.gurmukhi => AppFonts.gurmukhi,
    Script.tamil || Script.latin => AppFonts.ui,
  };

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

  static TextStyle _style(String family, double size, FontWeight weight, Color color, double height) => TextStyle(
    fontFamily: family,
    fontFamilyFallback: AppFonts.fallbackFor(family),
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static TextTheme textTheme() => TextTheme(
    displayLarge: display(size: 40),
    displayMedium: display(size: 32),
    displaySmall: display(size: 28),
    headlineMedium: display(size: 24),
    headlineSmall: display(size: 22),
    titleLarge: display(size: 20),
    titleMedium: ui(size: 16, weight: FontWeight.w700),
    titleSmall: ui(size: 14, weight: FontWeight.w700),
    bodyLarge: ui(size: 16),
    bodyMedium: ui(size: 14),
    bodySmall: ui(size: 12, color: AppColors.ink2),
    labelLarge: ui(size: 15, weight: FontWeight.w700),
    labelMedium: ui(size: 13, weight: FontWeight.w600),
    labelSmall: ui(size: 11, weight: FontWeight.w700, color: AppColors.ink3),
  );
}
