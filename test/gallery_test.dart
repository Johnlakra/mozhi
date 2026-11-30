// Design-system gallery: every shared component renders, Malayalam uses
// Baloo Chettan 2 (bundled, offline), and reduced motion stops all animation.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/core/theme/app_theme.dart';
import 'package:mozhi/core/theme/app_typography.dart';
import 'package:mozhi/features/gallery/gallery_screen.dart';

Future<void> _pumpGallery(WidgetTester tester, {bool reduceMotion = false, double textScale = 1}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: reduceMotion, textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const GalleryScreen(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('gallery renders every design-system component', (tester) async {
    await _pumpGallery(tester);

    final expected = <Type, Matcher>{
      KiliMascot: findsNWidgets(5), // 4 moods + the hero-card decoration
      GradientCard: findsNWidgets(3),
      MozhiCard: findsWidgets,
      MozhiButton: findsNWidgets(6),
      MozhiPill: findsWidgets,
      MozhiChip: findsNWidgets(3),
      ProgressRing: findsNWidgets(3),
      MozhiBar: findsNWidgets(2),
      StatTile: findsNWidgets(2),
      SectionHeader: findsOneWidget,
      SectionLabel: findsWidgets,
      StreakBadge: findsNWidgets(3),
      MozhiBottomNav: findsOneWidget,
      ScriptText: findsWidgets,
    };
    expected.forEach((type, matcher) => expect(find.byType(type), matcher, reason: '$type'));

    for (final mood in KiliMood.values) {
      expect(find.byWidgetPredicate((w) => w is KiliMascot && w.mood == mood), findsWidgets, reason: '$mood');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Malayalam ScriptText renders in Baloo Chettan 2; glosses in Noto', (tester) async {
    await _pumpGallery(tester);

    TextStyle styleOf(String text) => tester.widgetList<Text>(find.text(text)).first.style!;

    for (final sample in GalleryScreen.malayalamSamples) {
      expect(styleOf(sample).fontFamily, AppFonts.display, reason: sample);
      expect(styleOf(sample).fontFamily, 'Baloo Chettan 2');
    }
    expect(styleOf('नमस्ते — Hindi gloss (Noto Sans Devanagari)').fontFamily, AppFonts.devanagari);
    expect(styleOf('ਸਤ ਸ੍ਰੀ ਅਕਾਲ — Punjabi gloss (Noto Sans Gurmukhi)').fontFamily, AppFonts.gurmukhi);
    expect(styleOf('Hello — Latin (Poppins)').fontFamily, AppFonts.ui);
    // Every style falls back through the other bundled families.
    expect(styleOf('മൊഴി').fontFamilyFallback, containsAll([AppFonts.ui, AppFonts.devanagari, AppFonts.gurmukhi]));
  });

  test('all font families are bundled (offline first launch)', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
    final families = manifest.map((e) => (e as Map<String, dynamic>)['family']).toSet();
    expect(families, containsAll([AppFonts.display, AppFonts.ui, AppFonts.devanagari, AppFonts.gurmukhi]));
    final bytes = await rootBundle.load('assets/fonts/BalooChettan2-Bold.ttf');
    expect(bytes.lengthInBytes, greaterThan(10000));
  });

  test('script detection picks the right family', () {
    expect(AppTypography.detect('മൊഴി'), Script.malayalam);
    expect(AppTypography.detect('नमस्ते'), Script.devanagari);
    expect(AppTypography.detect('ਸਤ ਸ੍ਰੀ'), Script.gurmukhi);
    expect(AppTypography.detect('hello'), Script.latin);
    expect(AppTypography.familyFor(Script.malayalam), 'Baloo Chettan 2');
  });

  testWidgets('reduced motion: nothing animates and the gallery settles', (tester) async {
    await _pumpGallery(tester, reduceMotion: true);
    expect(find.text('Reduced motion on'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    // Would time out if Kili (or anything else) kept looping.
    await tester.pumpAndSettle();
    final rings = tester.widgetList<ProgressRing>(find.byType(ProgressRing));
    expect(rings, isNotEmpty);
  });

  testWidgets('with motion allowed, Kili idles (animation running)', (tester) async {
    await _pumpGallery(tester);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('large text (2x) renders the gallery without overflow', (tester) async {
    await _pumpGallery(tester, reduceMotion: true, textScale: 2);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('MozhiBottomNav reports taps and marks the selected item', (tester) async {
    await _pumpGallery(tester, reduceMotion: true);
    final nav = find.byKey(const Key('gallery-bottom-nav'));
    await tester.tap(find.descendant(of: nav, matching: find.text('Speak')));
    await tester.pumpAndSettle();
    expect(tester.widget<MozhiBottomNav>(nav).currentIndex, 2);
  });

  testWidgets('MozhiBar fills to its value', (tester) async {
    await _pumpGallery(tester, reduceMotion: true);
    final bar = find.byType(MozhiBar).first;
    final fill = find.descendant(
      of: bar,
      matching: find.byWidgetPredicate((w) => w is DecoratedBox && (w.decoration as BoxDecoration).gradient != null),
    );
    final barSize = tester.getSize(bar);
    final fillSize = tester.getSize(fill);
    expect(fillSize.height, barSize.height);
    expect(fillSize.width, moreOrLessEquals(barSize.width * 0.4, epsilon: 0.5));
  });
}
