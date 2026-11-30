import 'package:material_ui/material_ui.dart';

/// Mozhi design tokens. Use these everywhere — never raw hex in widgets or
/// screens. If a screen needs a colour that is not here, add a token.
abstract final class AppColors {
  // brand
  static const orange = Color(0xFFF4863E);

  /// Orange for text/icons on light surfaces (AA ≥ 4.5:1 on paper, cream, butter).
  static const orangeDeep = Color(0xFFB04F1A);

  /// Start of the warm gradient: white bold labels stay ≥ 3:1 (AA large/bold).
  static const orangeBold = Color(0xFFE86C2E);
  static const coral = Color(0xFFF2654E);
  static const peach = Color(0xFFFBD3B4);
  static const purple = Color(0xFF9A7CC6);
  static const purpleDeep = Color(0xFF6B4CA0);
  static const lavender = Color(0xFFECE4F6);
  static const teal = Color(0xFF2E8F86);
  static const tealDeep = Color(0xFF1F6E66);
  static const mint = Color(0xFFCFE8E0);
  static const yellow = Color(0xFFF6C944);
  static const butter = Color(0xFFFDF1CC);

  // neutrals
  static const cream = Color(0xFFFBF4EC);
  static const sand = Color(0xFFF6ECE0);
  static const paper = Color(0xFFFFFFFF);
  static const line = Color(0xFFEADFD3);
  static const track = Color(0xFFEEE3D6);
  static const ink = Color(0xFF3A2B3D);
  static const ink2 = Color(0xFF6B5C6E);
  static const ink3 = Color(0xFF6F6273); // AA ≥ 4.5:1 on paper / cream / sand / tints
  static const plum = Color(0xFF4A2C44);

  // content on top of an accent / gradient surface
  static const onAccent = Color(0xFFFFFFFF);
  static const onAccentMuted = Color(0xF7FFFFFF);
  static const onAccentTrack = Color(0x33FFFFFF);
  static const onAccentGlass = Color(0x26FFFFFF);

  // soft tints for selected / highlighted surfaces
  static const orangeTint = Color(0xFFFFF8F2);
  static const tealTint = Color(0xFFF1F8F6);
  static const tealLine = Color(0xFFBFE0D6);
  static const lavenderWash = Color(0xFFFBF8FD);
  static const purpleLine = Color(0xFFE3D8F0);

  // semantic (kept separate from the accent)
  static const ok = Color(0xFF237F55);
  static const okTint = Color(0xFFF0FAF4);
  static const okLine = Color(0xFFBCE6CE);
  static const warn = Color(0xFFE2912B); // borders / icons only — use warnDeep for text
  static const warnDeep = Color(0xFF966016);
  static const warnTint = Color(0xFFFFF5E6);
  static const crit = Color(0xFFC4402F);
  static const critTint = Color(0xFFFDEEEC);

  // Kili the mynah (mascot palette)
  static const kiliBodyTop = Color(0xFF6A5B7E);
  static const kiliBody = Color(0xFF352B44);
  static const kiliWing = Color(0xFF2B2338);
  static const kiliBelly = Color(0x808A7B9C);
  static const kiliCheek = Color(0x8CF2795E);
  static const kiliPatch = Color(0xFFF6C94A);
  static const kiliBeak = Color(0xFFF0943E);

  // gradients
  static const warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orangeBold, coral],
  );
  static const calmGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFBE8D8), Color(0xFFF3E9F7)],
  );
  static const growGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [teal, tealDeep],
  );
  static const dreamGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [purple, purpleDeep],
  );
  static const sunGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [yellow, orange],
  );
  static const speakGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [paper, tealTint],
  );
}

/// Corner radii. Cards sit in the 20–24 band.
abstract final class AppRadii {
  static const sm = 12.0;
  static const md = 16.0;
  static const card = 20.0;
  static const lg = 22.0;
  static const xl = 24.0;
  static const pill = 999.0;
}

/// Spacing scale (4-pt grid).
abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppShadows {
  static const soft = [BoxShadow(color: Color(0x33402A3C), blurRadius: 24, offset: Offset(0, 10), spreadRadius: -12)];
  static const lifted = [BoxShadow(color: Color(0x40402A3C), blurRadius: 32, offset: Offset(0, 16), spreadRadius: -14)];
  static const glow = [BoxShadow(color: Color(0x66F2654E), blurRadius: 18, offset: Offset(0, 8), spreadRadius: -6)];
}
