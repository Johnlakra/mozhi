import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_bottom_nav.dart';
import '../../features/gallery/gallery_screen.dart';
import '../../features/grow/grow_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/learn/learn_screen.dart';
import '../../features/learn/review_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/packs/packs_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/speak/speak_screen.dart';
import '../providers.dart';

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
      // Design-system gallery (debug aid): every shared component + script samples.
      GoRoute(path: '/gallery', parentNavigatorKey: _rootKey, builder: (_, _) => const GalleryScreen()),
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
