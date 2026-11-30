// 07 Dashboard + 08 Notifications, voice off and offline.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/features/home/notifications_screen.dart';
import 'package:mozhi/features/learn/review_screen.dart';

import '../helpers/test_app.dart';

void main() {
  setUpOffline();

  testWidgets('dashboard shows streak, goal ring, milestone, words known, speak nudge and week', (tester) async {
    await pumpMozhi(tester);

    expect(find.text('Asha 👋'), findsOneWidget);
    expect(find.byType(StreakBadge), findsOneWidget);
    expect(find.byType(ProgressRing), findsOneWidget);
    expect(find.text('0/10'), findsOneWidget); // regular goal = 10/day
    expect(find.text('Next milestone'), findsOneWidget);
    expect(find.text('of 247 words known'), findsOneWidget);
    expect(find.text('SPEAK TODAY'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    // Voice off → no listen / mic controls anywhere.
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    expect(find.byIcon(Icons.mic_rounded), findsNothing);
  });

  testWidgets('goal hero opens the daily review; bell opens notifications', (tester) async {
    await pumpMozhi(tester);
    await tapAndSettle(tester, find.byIcon(Icons.notifications_none_rounded));
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Say something today'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Back'));

    await tapAndSettle(tester, find.byType(GradientCard));
    expect(find.byType(ReviewScreen), findsOneWidget);
  });

  testWidgets('Speak today tile jumps to the Speak tab (never gated)', (tester) async {
    await pumpMozhi(tester);
    await tapAndSettle(tester, find.text('SPEAK TODAY'));
    expect(find.text('Say this out loud'), findsOneWidget);
  });
}
