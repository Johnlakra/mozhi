import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// Circular progress ring (daily goal / mastery). Animates in from zero
/// unless motion is reduced. [center] is drawn inside the ring.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 72,
    this.stroke = 8,
    this.color = AppColors.orange,
    this.track = AppColors.onAccentTrack,
    this.center,
    this.semanticsLabel,
  });

  /// 0..1 (clamped).
  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Color track;
  final Widget? center;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      value: '${(target * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.curve,
        builder: (_, v, child) => SizedBox.square(
          dimension: size,
          child: CustomPaint(painter: _RingPainter(v, stroke, color, track), child: child),
        ),
        child: Center(child: center),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.color, this.track);
  final double v, stroke;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    if (v > 0) canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, p..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) =>
      o.v != v || o.color != color || o.track != track || o.stroke != stroke;
}

/// Thin rounded progress bar.
class MozhiBar extends StatelessWidget {
  const MozhiBar({
    super.key,
    required this.value,
    this.height = 8,
    this.gradient = AppColors.warmGradient,
    this.track = AppColors.track,
  });

  /// 0..1 (clamped).
  final double value;
  final double height;
  final Gradient gradient;
  final Color track;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: track)),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: v),
                duration: AppMotion.of(context, AppMotion.medium),
                curve: AppMotion.curve,
                builder: (_, w, _) => FractionallySizedBox(
                  widthFactor: w,
                  heightFactor: 1,
                  alignment: AlignmentDirectional.centerStart,
                  child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
