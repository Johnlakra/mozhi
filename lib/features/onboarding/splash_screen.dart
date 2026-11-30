import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';

/// 01 · Splash — Kili pops in, then we move on (tap to skip the wait).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// How long the splash stays up (shorter when motion is reduced).
  static const hold = Duration(milliseconds: 1400);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer ??= Timer(AppMotion.reduced(context) ? const Duration(milliseconds: 300) : SplashScreen.hold, _continue);
  }

  void _continue() {
    _timer?.cancel();
    if (!mounted) return;
    context.go(ref.read(settingsProvider).onboarded ? '/home' : '/welcome');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _continue,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.warmGradient),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const KiliMascot(size: 160, mood: KiliMood.happy).popIn(context),
                const SizedBox(height: AppSpace.lg),
                Text('Mozhi', style: AppTypography.display(size: 44, color: AppColors.onAccent)),
                const ScriptText('മൊഴി', size: 22, color: AppColors.onAccentMuted),
                const SizedBox(height: AppSpace.sm),
                Text(
                  'Learn to be understood.',
                  style: AppTypography.ui(color: AppColors.onAccent),
                ).fadeSlideIn(context, slide: 0.3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
