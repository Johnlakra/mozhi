import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/services/haptics.dart';
import 'core/theme/app_theme.dart';

class MozhiApp extends ConsumerWidget {
  const MozhiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Probe voice availability in the background from launch (a no-op while
    // voice is off) so 🔊 controls and the first session see a settled answer.
    ref.listen(audioAvailableProvider, (_, _) {});
    final reduceMotion = ref.watch(settingsProvider.select((s) => s.reduceMotion));
    final haptics = ref.watch(settingsProvider.select((s) => s.haptics));
    return MaterialApp.router(
      title: 'Mozhi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => HapticsScope(
        haptics: Haptics(enabled: haptics),
        child: applyReduceMotion(context, reduce: reduceMotion, child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}

/// The in-app "Reduce motion" switch: ORs it into `MediaQuery.disableAnimations`
/// so every `AppMotion` consumer (and Flutter's own transitions) follows. The
/// OS setting still wins when the in-app switch is off.
@visibleForTesting
Widget applyReduceMotion(BuildContext context, {required bool reduce, required Widget child}) {
  final mq = MediaQuery.of(context);
  if (!reduce || mq.disableAnimations) return child;
  return MediaQuery(data: mq.copyWith(disableAnimations: true), child: child);
}
