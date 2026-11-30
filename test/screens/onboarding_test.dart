// Flow: Splash → Welcome → Choose language → Why + interests → Goal → Home.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/data/repositories/settings_store.dart';
import 'package:mozhi/features/home/home_screen.dart';
import 'package:mozhi/features/onboarding/onboarding_steps.dart';
import 'package:mozhi/features/onboarding/welcome_screen.dart';

import '../helpers/test_app.dart';

void main() {
  setUpOffline();

  testWidgets('onboarding is walkable end to end and saves the answers (voice off, offline)', (tester) async {
    final container = await pumpMozhi(tester, onboarded: false);

    // Splash hands over to Welcome on its own.
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Meera');
    await tapAndSettle(tester, find.text('Get started'));

    // Choose language: Malayalam is ready; others are friendly "later".
    expect(find.byType(ChooseLanguageScreen), findsOneWidget);
    await tapAndSettle(tester, find.text('Hindi'));
    expect(find.textContaining('Hindi is on its way'), findsOneWidget);
    await tapAndSettle(tester, find.text('Continue'));

    // Why + interests.
    expect(find.byType(WhyScreen), findsOneWidget);
    await tapAndSettle(tester, find.text('Family & love'));
    await tapAndSettle(tester, find.text('Music'));
    await tapAndSettle(tester, find.text('Continue'));

    // Daily goal.
    expect(find.byType(GoalScreen), findsOneWidget);
    await tapAndSettle(tester, find.text('Serious'));
    await tapAndSettle(tester, find.text('Start learning'));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Meera 👋'), findsOneWidget);
    final s = container.read(settingsProvider);
    expect(s.onboarded, isTrue);
    expect(s.goal, DailyGoal.serious);
    expect(s.reason, 'family');
    expect(s.interests, containsAll(['food', 'music']));
    expect(s.packId, 'ml-core');
  });

  testWidgets('sign-in is optional: guest path continues to choose language', (tester) async {
    await pumpMozhi(tester, onboarded: false);
    await tapAndSettle(tester, find.text('Already learning? Sign in'));
    expect(find.text('Your words stay with you'), findsOneWidget);
    await tapAndSettle(tester, find.text('Continue as guest'));
    expect(find.byType(ChooseLanguageScreen), findsOneWidget);
  });
}
