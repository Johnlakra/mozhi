import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// 🎤 control. Presentation only: the screen decides whether to show it
/// (the Speak feature shows it only when a speech recogniser is usable), so
/// shared widgets never depend on speech code. A screen without it always
/// keeps its self-rate path.
class MicButton extends StatelessWidget {
  const MicButton({super.key, required this.onPressed, this.listening = false, this.busy = false, this.size = 72});

  final VoidCallback? onPressed;
  final bool listening;

  /// Getting ready / recognising: shows a spinner, ignores taps.
  final bool busy;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: listening ? 'Stop recording' : 'Record yourself',
      child: GestureDetector(
        onTap: busy ? null : onPressed,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: listening ? AppColors.warmGradient : AppColors.growGradient,
            shape: BoxShape.circle,
            boxShadow: AppShadows.lifted,
          ),
          child: busy
              ? Padding(
                  padding: EdgeInsets.all(size * 0.3),
                  child: const CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.onAccent),
                )
              : Icon(listening ? Icons.stop_rounded : Icons.mic_rounded, color: AppColors.onAccent, size: size * 0.44),
        ),
      ),
    );
  }
}
