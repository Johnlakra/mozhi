import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_bottom_nav.dart';
import '../../features/gallery/gallery_screen.dart';
import '../../features/grow/achievements_screen.dart';
import '../../features/grow/grow_screen.dart';
import '../../features/grow/stats_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/notifications_screen.dart';
import '../../features/learn/learn_screen.dart';
import '../../features/learn/lesson_complete_screen.dart';
import '../../features/learn/quiz_screen.dart';
import '../../features/learn/review_screen.dart';
import '../../features/learn/script_screen.dart';
import '../../features/onboarding/account_screen.dart';
import '../../features/onboarding/onboarding_steps.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/packs/import_screen.dart';
import '../../features/packs/pack_detail_screen.dart';
import '../../features/packs/packs_screen.dart';
import '../../features/profile/premium_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/voice_settings_screen.dart';
import '../../features/speak/roleplay_screen.dart';
import '../../features/speak/speak_screen.dart';
import '../providers.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// `?cat=` / `?tag=` → the queue filter string the learn providers take.
String? _filterOf(GoRouterState state) {
  final q = state.uri.queryParameters;
  if (q['cat'] != null) return 'cat:${q['cat']}';
  if (q['tag'] != null) return 'tag:${q['tag']}';
  return null;
}

GoRoute _full(String path, Widget Function(GoRouterState) build) =>
    GoRoute(path: path, parentNavigatorKey: _rootKey, builder: (_, state) => build(state));

/// Every screen in SPEC §2, matching the flows in SPEC §3. Navigation is
/// open: no route is guarded, nothing waits on audio or network.
final routerProvider = Provider<GoRouter>((ref) {
  final onboarded = ref.read(settingsProvider).onboarded;
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: onboarded ? '/home' : '/splash',
    routes: [
      // A · Onboarding: splash → welcome → language → why → goal → home.
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/onboarding/language', builder: (_, _) => const ChooseLanguageScreen()),
      GoRoute(path: '/onboarding/why', builder: (_, _) => const WhyScreen()),
      GoRoute(path: '/onboarding/goal', builder: (_, _) => const GoalScreen()),
      GoRoute(path: '/onboarding/account', builder: (_, _) => const AccountScreen()),

      // The 5-tab shell. Sub-pages open full-screen above it.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'notifications',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const NotificationsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/learn',
                builder: (_, _) => const LearnScreen(),
                routes: [
                  GoRoute(path: 'script', parentNavigatorKey: _rootKey, builder: (_, _) => const ScriptScreen()),
                  GoRoute(
                    path: 'script/:id',
                    parentNavigatorKey: _rootKey,
                    builder: (_, state) => TraceScreen(cardId: int.tryParse(state.pathParameters['id']!) ?? -1),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/speak',
                builder: (_, _) => const SpeakScreen(),
                routes: [
                  GoRoute(
                    path: 'roleplay/:id',
                    parentNavigatorKey: _rootKey,
                    builder: (_, state) => RoleplayScreen(scenarioId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/grow',
                builder: (_, _) => const GrowScreen(),
                routes: [
                  GoRoute(path: 'stats', parentNavigatorKey: _rootKey, builder: (_, _) => const StatsScreen()),
                  GoRoute(
                    path: 'achievements',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const AchievementsScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),

      // C · Daily learn: flashcards → quick quiz → lesson complete.
      _full('/review', (s) => ReviewScreen(filter: _filterOf(s))),
      _full('/quiz', (s) => QuizScreen(filter: _filterOf(s))),
      _full('/complete', (_) => const LessonCompleteScreen()),

      // F · Languages: store → detail → (download, Phase 6) → switch.
      _full('/packs', (_) => const PacksScreen()),
      _full('/packs/import', (_) => const ImportScreen()),
      _full('/packs/:id', (s) => PackDetailScreen(packId: s.pathParameters['id']!)),

      // G · You.
      _full('/voice', (_) => const VoiceSettingsScreen()),
      _full('/premium', (_) => const PremiumScreen()),

      // Design-system gallery (debug aid): every shared component + script samples.
      _full('/gallery', (_) => const GalleryScreen()),
    ],
  );
});

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: MozhiBottomNav(
        currentIndex: shell.currentIndex,
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
