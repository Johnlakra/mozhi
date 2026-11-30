// Flutter's accessibility guidelines on the key screens, voice OFF and
// offline: tap targets ≥ 48 dp (Android) / 44 pt (iOS), every tappable thing
// has a label, and rendered text meets WCAG AA contrast.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fonts.dart';
import '../helpers/test_app.dart';

Future<void> expectGuidelines(WidgetTester tester, String where) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: '$where: tap targets ≥ 48dp');
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline), reason: '$where: tap targets ≥ 44pt');
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: '$where: tappables are labelled');
  await expectLater(tester, meetsGuideline(textContrastGuideline), reason: '$where: text contrast');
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
    '/grow',
    '/grow/stats',
    '/speak',
    '/profile',
    '/voice',
    '/packs',
  ]) {
    testWidgets('$location meets the a11y guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpMozhi(tester, location: location);
      // A tall viewport, so text isn't sampled half under the nav bar's shadow
      // at the bottom edge (the guideline reads pixels, not tokens).
      tester.view.physicalSize = const Size(1170, 6000);
      await settle(tester);
      await expectGuidelines(tester, location);
      semantics.dispose();
    });
  }

  for (final location in [
    '/welcome',
    '/onboarding/language',
    '/onboarding/why',
    '/onboarding/goal',
    '/onboarding/account',
  ]) {
    testWidgets('onboarding $location meets the a11y guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpMozhi(tester, onboarded: false, location: location);
      tester.view.physicalSize = const Size(1170, 6000);
      await settle(tester);
      await expectGuidelines(tester, location);
      semantics.dispose();
    });
  }

  testWidgets('flashcard back (flipped) meets the a11y guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpMozhi(tester, location: '/review?cat=Greeting');
    await tapAndSettle(tester, find.byKey(const Key('flashcard')));
    await expectGuidelines(tester, 'card back');
    semantics.dispose();
  });

  testWidgets('voice on: listen buttons on the card are labelled, 48dp targets', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpMozhi(tester, location: '/review?cat=Greeting', voice: true);
    expect(find.bySemanticsLabel('Play pronunciation'), findsWidgets);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tapAndSettle(tester, find.byKey(const Key('flashcard')));
    expect(find.bySemanticsLabel('Play slowly'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
