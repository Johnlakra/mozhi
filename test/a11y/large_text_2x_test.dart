// Large text: key screens at 2x text scale, with the real bundled fonts.
// - No layout overflow anywhere.
// - Every Malayalam run is laid out with a line height at least the font's
//   own ascent + descent (Baloo Chettan 2: 1.47 em), so stacked vowel signs
//   and conjuncts sit inside their line box and are never clipped or
//   overlapped by the next line.
// - Malayalam is never truncated with an ellipsis on these screens.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fonts.dart';
import '../helpers/test_app.dart';

/// Baloo Chettan 2's natural line height (hhea ascent + descent) per em.
const balooNaturalHeight = 1.47;

final _malayalam = RegExp('[ഀ-ൿ]');

/// The effective line-height multiplier of [p]'s text, per leaf span.
Iterable<(String, double?)> _malayalamRuns(RenderParagraph p) sync* {
  final out = <(String, double?)>[];
  void walk(InlineSpan span, TextStyle? inherited) {
    final style = inherited?.merge(span.style) ?? span.style;
    if (span is TextSpan) {
      final t = span.text;
      if (t != null && _malayalam.hasMatch(t)) out.add((t, style?.height));
      for (final c in span.children ?? const <InlineSpan>[]) {
        walk(c, style);
      }
    }
  }

  walk(p.text, null);
  yield* out;
}

void main() {
  setUpOffline();
  setUpAll(loadAppFonts);

  for (final location in [
    '/home',
    '/learn',
    '/learn/script',
    '/review?cat=Greeting',
    '/quiz?cat=Greeting',
    '/complete',
    '/speak',
    '/speak/roleplay/tea',
    '/grow',
    '/profile',
    '/voice',
    '/packs',
    '/packs/ml-core',
    '/grow/stats',
    '/grow/achievements',
  ]) {
    testWidgets('$location at 2x text: no overflow, Malayalam never clipped', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpMozhi(tester, location: location);
      expect(tester.takeException(), isNull, reason: 'layout overflow at 2x on $location');

      var runs = 0;
      for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
        for (final (text, height) in _malayalamRuns(p)) {
          runs++;
          expect(
            height ?? balooNaturalHeight,
            greaterThanOrEqualTo(balooNaturalHeight),
            reason: '"$text" on $location has line height $height < $balooNaturalHeight: vowel signs may clip',
          );
        }
        if (_malayalam.hasMatch(p.text.toPlainText())) {
          expect(p.didExceedMaxLines, isFalse, reason: 'Malayalam truncated on $location: ${p.text.toPlainText()}');
        }
      }
      if (location.startsWith('/review') || location.startsWith('/quiz') || location == '/complete') {
        expect(runs, greaterThan(0), reason: 'expected Malayalam on $location');
      }
    });
  }

  for (final location in ['/welcome', '/onboarding/language', '/onboarding/why', '/onboarding/goal']) {
    testWidgets('onboarding $location at 2x text: no overflow', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpMozhi(tester, onboarded: false, location: location);
      expect(tester.takeException(), isNull);
      for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
        for (final (text, height) in _malayalamRuns(p)) {
          expect(
            height ?? balooNaturalHeight,
            greaterThanOrEqualTo(balooNaturalHeight),
            reason: '"$text" on $location',
          );
        }
      }
    });
  }

  testWidgets('flashcard back at 2x text: meaning, romanisation and examples fit (scrolls, no overflow)', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpMozhi(tester, location: '/review?cat=Greeting');
    await tapAndSettle(tester, find.byKey(const Key('flashcard')));
    expect(tester.takeException(), isNull);
    expect(find.text('Got it'), findsOneWidget);
  });
}
