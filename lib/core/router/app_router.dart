import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/grow/grow_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/learn/learn_screen.dart';
import '../../features/learn/review_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/packs/packs_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/speak/speak_screen.dart';
import '../providers.dart';
import '../theme/app_colors.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final onboarded = ref.read(settingsProvider).onboarded;
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: onboarded ? '/home' : '/welcome',
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/learn', builder: (_, _) => const LearnScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/speak', builder: (_, _) => const SpeakScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/grow', builder: (_, _) => const GrowScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/review',
        parentNavigatorKey: _rootKey,
        builder: (_, state) {
          final q = state.uri.queryParameters;
          final filter = q['cat'] != null ? 'cat:${q['cat']}' : (q['tag'] != null ? 'tag:${q['tag']}' : null);
          return ReviewScreen(filter: filter);
        },
      ),
      GoRoute(path: '/packs', parentNavigatorKey: _rootKey, builder: (_, _) => const PacksScreen()),
      GoRoute(path: '/voice', parentNavigatorKey: _rootKey, builder: (_, _) => const VoiceSettingsScreen()),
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                gradient: AppColors.warmGradient,
                shape: BoxShape.circle,
                boxShadow: AppShadows.soft,
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white),
            ),
            label: 'Speak',
          ),
          const NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag_rounded),
            label: 'Grow',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'You',
          ),
        ],
      ),
    );
  }
}
