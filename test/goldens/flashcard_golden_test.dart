// Golden images of the two flashcard faces (front: script; back: meaning,
// romanisation, glosses, note, examples), with the real bundled fonts and
// voice OFF (so no listen buttons). Regenerate after an intentional design
// change with: flutter test --update-goldens test/goldens
//
// Goldens are rendered by the host engine; they are tagged so a different
// host OS can skip them (`flutter test -x golden`).
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fonts.dart';
import '../helpers/test_app.dart';

void main() {
  setUpOffline();
  setUpAll(loadAppFonts);

  Future<void> pumpCard(WidgetTester tester) async {
    await pumpMozhi(tester, location: '/review?cat=Greeting');
    tester.view.physicalSize = const Size(1170, 2532);
    await settle(tester);
  }

  testWidgets('flashcard front', (tester) async {
    await pumpCard(tester);
    await expectLater(find.byKey(const Key('flashcard')), matchesGoldenFile('flashcard_front.png'));
  });

  testWidgets('flashcard back', (tester) async {
    await pumpCard(tester);
    await tapAndSettle(tester, find.byKey(const Key('flashcard')));
    await expectLater(find.byKey(const Key('flashcard')), matchesGoldenFile('flashcard_back.png'));
  });
}
