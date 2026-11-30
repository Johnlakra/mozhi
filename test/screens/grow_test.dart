// E · Grow — milestone map (soft locks), progress & stats, achievements.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/features/grow/achievements_screen.dart';
import 'package:mozhi/features/grow/grow_providers.dart';
import 'package:mozhi/features/grow/stats_screen.dart';
import 'package:mozhi/features/learn/review_screen.dart';

import '../helpers/test_app.dart';

void main() {
  setUpOffline();

  testWidgets('milestone map lists real abilities and every stop is jumpable', (tester) async {
    await pumpMozhi(tester, location: '/grow');
    expect(find.text('Your journey'), findsOneWidget);
    expect(find.text('0 of 8 abilities unlocked'), findsOneWidget);
    expect(find.text('Greet & introduce yourself'), findsOneWidget);
    expect(find.text('Jump in any time'), findsWidgets);

    // A later, "soft-locked" stop still opens its words.
    await tester.scrollUntilVisible(find.text('Have a basic chat'), 200);
    await tapAndSettle(tester, find.text('Have a basic chat'));
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(find.byKey(const Key('flashcard')), findsOneWidget);
  });

  testWidgets('stats screen shows retention, due, forecast, heatmap and mastery', (tester) async {
    final container = await pumpMozhi(tester, location: '/grow');
    // Learn two words so the numbers move.
    final pack = loadMlCore();
    await container.read(learningProvider.notifier).answer(pack.cards.first, gotIt: true);
    await container.read(learningProvider.notifier).answer(pack.cards[1], gotIt: false);
    await settle(tester);

    await tapAndSettle(tester, find.text('words known · stats'));
    expect(find.byType(StatsScreen), findsOneWidget);
    expect(find.text('remembered'), findsOneWidget);
    expect(find.text('due now'), findsOneWidget);
    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Practice heatmap'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mastery by topic'), 200);
    expect(find.text('Mastery by topic'), findsOneWidget);

    final stats = container.read(statsProvider)!;
    expect(stats.known, 1);
    expect(stats.learning, 1);
    expect(stats.totalReviews, 2);
    expect(container.read(activityByDayProvider).values.single, 2);
  });

  testWidgets('achievements grid shows badges; first word unlocks after one card', (tester) async {
    final container = await pumpMozhi(tester, location: '/grow/achievements');
    expect(find.byType(AchievementsScreen), findsOneWidget);
    expect(find.text('First word'), findsOneWidget);
    expect(find.text('Unlocked'), findsNothing);

    await container.read(learningProvider.notifier).answer(loadMlCore().cards.first, gotIt: true);
    await settle(tester);
    expect(find.text('Unlocked'), findsOneWidget);
  });
}
