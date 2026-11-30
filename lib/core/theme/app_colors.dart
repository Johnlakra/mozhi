import 'package:flutter/material.dart';

/// Mozhi design tokens. Use these everywhere — never raw hex in widgets.
abstract final class AppColors {
  // brand
  static const orange = Color(0xFFF4863E);
  static const orangeDeep = Color(0xFFE06A2A);
  static const coral = Color(0xFFF2654E);
  static const peach = Color(0xFFFBD3B4);
  static const purple = Color(0xFF9A7CC6);
  static const purpleDeep = Color(0xFF6B4CA0);
  static const lavender = Color(0xFFECE4F6);
  static const teal = Color(0xFF2E8F86);
  static const tealDeep = Color(0xFF1F6E66);
  static const mint = Color(0xFFCFE8E0);
  static const yellow = Color(0xFFF6C944);

  // neutrals
  static const cream = Color(0xFFFBF4EC);
  static const sand = Color(0xFFF6ECE0);
  static const paper = Color(0xFFFFFFFF);
  static const line = Color(0xFFEADFD3);
  static const ink = Color(0xFF3A2B3D);
  static const ink2 = Color(0xFF6B5C6E);
  static const ink3 = Color(0xFF978A9A);
  static const plum = Color(0xFF4A2C44);

  // semantic (kept separate from the accent)
  static const ok = Color(0xFF2E9E6B);
  static const warn = Color(0xFFE2912B);
  static const crit = Color(0xFFE0584A);

  // gradients
  static const warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orange, coral],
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
}

abstract final class AppRadii {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
}

abstract final class AppShadows {
  static const soft = [
    BoxShadow(
      color: Color(0x33402A3C),
      blurRadius: 24,
      offset: Offset(0, 10),
      spreadRadius: -12,
    ),
  ];
  static const lifted = [
    BoxShadow(
      color: Color(0x55402A3C),
      blurRadius: 40,
      offset: Offset(0, 24),
      spreadRadius: -18,
    ),
  ];
}
