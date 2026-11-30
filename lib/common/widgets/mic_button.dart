import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// 🎤 control. Voice-optional by construction: renders NOTHING when audio is
/// unavailable (`audioAvailableProvider`), so a speaking screen always falls
/// back to its self-rate path. The recording itself is owned by Phase 5
/// (@mozhi-speak-coach); this widget only shows state and reports taps.
class MicButton extends ConsumerWidget {
  const MicButton({super.key, required this.onPressed, this.listening = false, this.size = 72});

  final VoidCallback? onPressed;
  final bool listening;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(audioAvailableProvider)) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: listening ? 'Stop recording' : 'Record yourself',
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: listening ? AppColors.warmGradient : AppColors.growGradient,
            shape: BoxShape.circle,
            boxShadow: AppShadows.lifted,
          ),
          child: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded, color: AppColors.onAccent, size: size * 0.44),
        ),
      ),
    );
  }
}
