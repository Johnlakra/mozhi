import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';

/// 🔊 button. Voice-optional by construction: renders NOTHING when audio is
/// unavailable (`audioAvailableProvider`),
/// and silently does nothing if no backend can play. Never blocks the screen.
class ListenButton extends ConsumerStatefulWidget {
  const ListenButton({
    super.key,
    required this.text,
    required this.locale,
    this.clipPath,
    this.slow = false,
    this.size = 46,
    this.filled = true,
  });

  final String text;
  final String locale;
  final String? clipPath;
  final bool slow;
  final double size;
  final bool filled;

  @override
  ConsumerState<ListenButton> createState() => _ListenButtonState();
}

class _ListenButtonState extends ConsumerState<ListenButton> {
  bool _playing = false;

  Future<void> _play() async {
    setState(() => _playing = true);
    final played = await ref
        .read(audioServiceProvider)
        .speak(SpeechRequest(text: widget.text, locale: widget.locale, clipPath: widget.clipPath, slow: widget.slow));
    if (!mounted) return;
    setState(() => _playing = false);
    if (!played) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No voice available right now — keep going, audio is optional.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(audioAvailableProvider)) return const SizedBox.shrink();
    // The visual can be small (38dp on the card back); the tap target is ≥ 48dp.
    final target = widget.size < 48 ? 48.0 : widget.size;
    return Semantics(
      button: true,
      label: widget.slow ? 'Play slowly' : 'Play pronunciation',
      excludeSemantics: true, // read "Play slowly", not "0.5×"
      onTap: _playing ? null : _play,
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTap: _playing ? null : _play,
        child: SizedBox.square(
          dimension: target,
          child: Center(
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                gradient: widget.filled ? AppColors.warmGradient : null,
                color: widget.filled ? null : AppColors.paper,
                border: widget.filled ? null : Border.all(color: AppColors.line),
                shape: BoxShape.circle,
                boxShadow: widget.filled ? AppShadows.soft : null,
              ),
              child: Center(
                child: widget.slow
                    ? Text(
                        '0.5×',
                        style: AppTypography.ui(size: 11, weight: FontWeight.w800, color: AppColors.ink2),
                      )
                    : Icon(
                        _playing ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                        color: widget.filled ? AppColors.onAccent : AppColors.orange,
                        size: widget.size * 0.46,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
