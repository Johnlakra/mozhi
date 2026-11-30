import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Renders text in the right font for its script (Malayalam → Baloo Chettan 2,
/// Hindi → Noto Devanagari, Punjabi → Noto Gurmukhi, else Poppins).
class ScriptText extends StatelessWidget {
  const ScriptText(
    this.text, {
    super.key,
    this.size = 16,
    this.weight = FontWeight.w600,
    this.color = AppColors.ink,
    this.align,
    this.maxLines,
  });

  final String text;
  final double size;
  final FontWeight weight;
  final Color color;
  final TextAlign? align;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: align,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: AppTypography.forScript(AppTypography.detect(text), size: size, weight: weight, color: color),
      );
}

/// Rounded surface card. [gradient] makes it a hero card.
class MozhiCard extends StatelessWidget {
  const MozhiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.color,
    this.borderColor,
    this.radius = AppRadii.lg,
    this.onTap,
    this.lifted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? (color ?? AppColors.paper) : null,
        borderRadius: BorderRadius.circular(radius),
        border: gradient == null ? Border.all(color: borderColor ?? AppColors.line) : null,
        boxShadow: lifted || gradient != null ? AppShadows.lifted : AppShadows.soft,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: box),
    );
  }
}

/// Circular progress ring (goal / mastery).
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 72,
    this.stroke = 8,
    this.color = AppColors.orange,
    this.track = const Color(0x33FFFFFF),
    this.center,
  });

  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Color track;
  final Widget? center;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(v, stroke, color, track),
            child: Center(child: center),
          ),
        ),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.color, this.track);
  final double v, stroke;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, p..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v || o.color != color;
}

/// Thin rounded progress bar.
class MozhiBar extends StatelessWidget {
  const MozhiBar({super.key, required this.value, this.height = 8, this.gradient = AppColors.warmGradient});
  final double value;
  final double height;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Stack(children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFFEEE3D6))),
            FractionallySizedBox(
              widthFactor: value.clamp(0, 1),
              child: DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
            ),
          ]),
        ),
      );
}

/// Small rounded label.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.bg = AppColors.lavender, this.fg = AppColors.purpleDeep});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          child: Text(label, style: AppTypography.ui(size: 11, weight: FontWeight.w700, color: fg)),
        ),
      );
}

/// 🔊 button. Voice-optional by construction: renders NOTHING when voice is off,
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
    final played = await ref.read(audioServiceProvider).speak(
          SpeechRequest(text: widget.text, locale: widget.locale, clipPath: widget.clipPath, slow: widget.slow),
        );
    if (!mounted) return;
    setState(() => _playing = false);
    if (!played) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No voice available right now — keep going, audio is optional.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(voiceEnabledProvider)) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: widget.slow ? 'Play slowly' : 'Play pronunciation',
      child: GestureDetector(
        onTap: _playing ? null : _play,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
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
                ? Text('0.5×', style: AppTypography.ui(size: 11, weight: FontWeight.w800, color: AppColors.ink2))
                : Icon(
                    _playing ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                    color: widget.filled ? Colors.white : AppColors.orange,
                    size: widget.size * 0.46,
                  ),
          ),
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text.toUpperCase(), style: AppTypography.ui(size: 11, weight: FontWeight.w700, color: AppColors.ink3).copyWith(letterSpacing: 1.1)),
      );
}
