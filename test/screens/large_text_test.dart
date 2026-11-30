// Key screens render without overflow at 1.5x text (a11y; Phase 7 goes further).
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  setUpOffline();

  for (final location in [
    '/home',
    '/learn',
    '/review?cat=Greeting',
    '/quiz?cat=Greeting',
    '/complete',
    '/speak',
    '/grow',
    '/grow/stats',
    '/grow/achievements',
    '/packs',
    '/profile',
  ]) {
    testWidgets('$location fits at 1.5x text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpMozhi(tester, location: location);
      expect(tester.takeException(), isNull);
    });
  }
}
