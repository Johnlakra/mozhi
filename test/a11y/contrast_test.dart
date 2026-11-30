// WCAG 2.1 AA contrast for the design tokens Mozhi actually pairs for text.
// Normal text needs 4.5:1; large/bold text (bold ≥ 14 dp or ≥ 18 dp, the
// thresholds Flutter's textContrastGuideline uses) needs 3:1. Gradients are
// checked at every stop.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/core/theme/app_colors.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final (hi, lo) = la > lb ? (la, lb) : (lb, la);
  return (hi + 0.05) / (lo + 0.05);
}

/// Composites a translucent foreground over an opaque background.
Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

void main() {
  const surfaces = {
    'paper': AppColors.paper,
    'cream': AppColors.cream,
    'sand': AppColors.sand,
    'butter': AppColors.butter,
    'orangeTint': AppColors.orangeTint,
    'tealTint': AppColors.tealTint,
    'lavenderWash': AppColors.lavenderWash,
    'lavender': AppColors.lavender,
    'okTint': AppColors.okTint,
    'warnTint': AppColors.warnTint,
    'critTint': AppColors.critTint,
  };

  group('normal text ≥ 4.5:1', () {
    final pairs = <String, (Color, Color)>{
      for (final MapEntry(:key, :value) in surfaces.entries) ...{
        'ink on $key': (AppColors.ink, value),
        'ink2 on $key': (AppColors.ink2, value),
        'ink3 on $key': (AppColors.ink3, value),
        'plum on $key': (AppColors.plum, value),
      },
      // the calm gradient behind review / lesson complete
      for (final (i, stop) in AppColors.calmGradient.colors.indexed) ...{
        'ink2 on calm[$i]': (AppColors.ink2, stop),
        'ink3 on calm[$i]': (AppColors.ink3, stop),
      },
      'ink on mint': (AppColors.ink, AppColors.mint),
      'ink2 on mint': (AppColors.ink2, AppColors.mint),
      'orangeDeep on paper': (AppColors.orangeDeep, AppColors.paper),
      'orangeDeep on cream': (AppColors.orangeDeep, AppColors.cream),
      'orangeDeep on butter ("New word")': (AppColors.orangeDeep, AppColors.butter),
      'orangeDeep on orangeTint (selected chip)': (AppColors.orangeDeep, AppColors.orangeTint),
      'tealDeep on paper': (AppColors.tealDeep, AppColors.paper),
      'tealDeep on mint ("Reading version", Speak today)': (AppColors.tealDeep, AppColors.mint),
      'tealDeep on tealTint': (AppColors.tealDeep, AppColors.tealTint),
      'purpleDeep on lavender (default pill)': (AppColors.purpleDeep, AppColors.lavender),
      'purpleDeep on paper': (AppColors.purpleDeep, AppColors.paper),
      // semantic colours used as text
      'ok on paper ("You can do this!")': (AppColors.ok, AppColors.paper),
      'ok on okTint': (AppColors.ok, AppColors.okTint),
      'warnDeep on paper': (AppColors.warnDeep, AppColors.paper),
      'warnDeep on warnTint': (AppColors.warnDeep, AppColors.warnTint),
      'crit on paper (form errors)': (AppColors.crit, AppColors.paper),
      'crit on critTint': (AppColors.crit, AppColors.critTint),
      // white labels on solid fills
      'white on tealDeep ("Got it" / "Start" pills)': (AppColors.onAccent, AppColors.tealDeep),
      'white on warnDeep ("Again" pill)': (AppColors.onAccent, AppColors.warnDeep),
      'white on purpleDeep': (AppColors.onAccent, AppColors.purpleDeep),
      'white on plum': (AppColors.onAccent, AppColors.plum),
      // streak badge / achievements header on the sun gradient
      for (final (i, stop) in AppColors.sunGradient.colors.indexed) 'plum on sun[$i]': (AppColors.plum, stop),
    };
    for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
      test(name, () => expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: name));
    }
  });

  group('large / bold text ≥ 3:1 (button labels, headings on accent surfaces)', () {
    final pairs = <String, (Color, Color)>{
      for (final (i, stop) in AppColors.warmGradient.colors.indexed)
        'white on warm[$i] (primary button)': (AppColors.onAccent, stop),
      for (final (i, stop) in AppColors.dreamGradient.colors.indexed)
        'white on dream[$i] (secondary button)': (AppColors.onAccent, stop),
      for (final (i, stop) in AppColors.growGradient.colors.indexed) 'white on grow[$i]': (AppColors.onAccent, stop),
      for (final (i, stop) in AppColors.warmGradient.colors.indexed)
        'muted white on warm[$i]': (over(AppColors.onAccentMuted, stop), stop),
      'ink3 on mint': (AppColors.ink3, AppColors.mint),
    };
    for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
      test(name, () => expect(contrast(fg, bg), greaterThanOrEqualTo(3.0), reason: name));
    }
  });

  test('non-text UI: answer-state borders and the focus colour stay ≥ 3:1 on paper', () {
    expect(contrast(AppColors.ok, AppColors.paper), greaterThanOrEqualTo(3));
    expect(contrast(AppColors.orangeDeep, AppColors.paper), greaterThanOrEqualTo(3));
    expect(contrast(AppColors.tealDeep, AppColors.paper), greaterThanOrEqualTo(3));
  });

  test('sanity: the contrast formula matches WCAG reference values', () {
    expect(contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)), closeTo(21, 0.01));
    expect(contrast(const Color(0xFF777777), const Color(0xFFFFFFFF)), closeTo(4.48, 0.01));
  });
}
