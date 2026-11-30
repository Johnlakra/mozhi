import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// Kili's expressions. `listening` is used on the Speak tab.
enum KiliMood { idle, happy, celebrate, listening }

/// Kili — a Kerala mynah, drawn in code (CustomPaint) so it needs no assets.
///
/// Gently bobs while idle; flaps and sparkles when celebrating. All motion
/// stops (Kili is drawn at rest) when motion is reduced or [animated] is false.
/// Phase 7 (@mozhi-polish-qa) swaps this for a Rive animation with the same API.
class KiliMascot extends StatefulWidget {
  const KiliMascot({super.key, this.size = 120, this.mood = KiliMood.idle, this.animated = true, this.semanticLabel});

  final double size;
  final KiliMood mood;
  final bool animated;

  /// Overrides the default accessibility description.
  final String? semanticLabel;

  @override
  State<KiliMascot> createState() => _KiliMascotState();
}

class _KiliMascotState extends State<KiliMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppMotion.idleLoop);

  bool get _shouldAnimate => widget.animated && !AppMotion.reduced(context);

  void _sync() {
    if (!_shouldAnimate) {
      _c.stop();
      if (_c.value != 0) _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant KiliMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated) _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String get _label => switch (widget.mood) {
    KiliMood.idle => 'Kili the mynah',
    KiliMood.happy => 'Kili the mynah, smiling',
    KiliMood.celebrate => 'Kili the mynah, celebrating',
    KiliMood.listening => 'Kili the mynah, listening',
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel ?? _label,
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = Curves.easeInOut.transform(_c.value);
            final bob = (widget.mood == KiliMood.celebrate ? -0.05 : -0.02) * widget.size * t;
            return Transform.translate(
              offset: Offset(0, bob),
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: _KiliPainter(mood: widget.mood, t: t),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KiliPainter extends CustomPainter {
  _KiliPainter({required this.mood, required this.t});
  final KiliMood mood;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 200;
    canvas.scale(s);
    final p = Paint()..isAntiAlias = true;

    // feet
    p
      ..color = AppColors.kiliBeak
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(84, 170), const Offset(78, 190), p);
    canvas.drawLine(const Offset(116, 170), const Offset(122, 190), p);
    p.style = PaintingStyle.fill;

    // tuft
    p.color = AppColors.kiliBody;
    canvas.drawPath(
      Path()
        ..moveTo(100, 26)
        ..quadraticBezierTo(108, 38, 98, 48)
        ..quadraticBezierTo(88, 42, 100, 26),
      p,
    );

    // body
    final body = Rect.fromCenter(center: const Offset(100, 112), width: 128, height: 136);
    p.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.kiliBodyTop, AppColors.kiliBody],
    ).createShader(body);
    canvas.drawOval(body, p);
    p.shader = null;

    // belly
    p.color = AppColors.kiliBelly;
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 126), width: 82, height: 96), p);

    // wing (flaps when celebrating)
    final flap = mood == KiliMood.celebrate ? -0.5 * t : 0.0;
    canvas.save();
    canvas.translate(52, 110);
    canvas.rotate(flap);
    p.color = AppColors.kiliWing;
    canvas.drawPath(
      Path()
        ..moveTo(-10, -10)
        ..quadraticBezierTo(-25, 18, -3, 42)
        ..quadraticBezierTo(12, 33, 16, 10)
        ..close(),
      p,
    );
    canvas.restore();

    // cheeks
    p.color = AppColors.kiliCheek;
    canvas.drawCircle(const Offset(70, 118), 11, p);
    canvas.drawCircle(const Offset(130, 118), 11, p);

    // yellow eye patches — the mynah's signature
    p.color = AppColors.kiliPatch;
    canvas.drawOval(Rect.fromCenter(center: const Offset(76, 86), width: 30, height: 26), p);
    canvas.drawOval(Rect.fromCenter(center: const Offset(124, 86), width: 30, height: 26), p);

    // eyes
    final happy = mood == KiliMood.happy || mood == KiliMood.celebrate;
    if (happy) {
      final arc = Paint()
        ..color = AppColors.kiliWing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(80, 92), width: 16, height: 14),
        math.pi,
        math.pi,
        false,
        arc,
      );
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(120, 92), width: 16, height: 14),
        math.pi,
        math.pi,
        false,
        arc,
      );
    } else {
      p.color = AppColors.paper;
      canvas.drawCircle(const Offset(80, 90), 9.5, p);
      canvas.drawCircle(const Offset(120, 90), 9.5, p);
      p.color = AppColors.kiliWing;
      final look = mood == KiliMood.listening ? 2.0 : 0.0;
      canvas.drawCircle(Offset(82 + look, 92), 4.6, p);
      canvas.drawCircle(Offset(118 + look, 92), 4.6, p);
      p.color = AppColors.paper;
      canvas.drawCircle(Offset(83.6 + look, 90.4), 1.7, p);
      canvas.drawCircle(Offset(119.6 + look, 90.4), 1.7, p);
    }

    // beak (opens a little when happy — "talking")
    p.color = AppColors.kiliBeak;
    final open = happy ? 4.0 : 0.0;
    canvas.drawPath(
      Path()
        ..moveTo(91, 102)
        ..quadraticBezierTo(100, 93, 109, 102)
        ..quadraticBezierTo(100, 108 + open, 91, 102),
      p,
    );
    if (mood == KiliMood.celebrate) {
      p.color = AppColors.yellow;
      _star(canvas, p, const Offset(30, 40), 9 + 3 * t);
      _star(canvas, p, const Offset(172, 56), 7 + 3 * (1 - t));
      p.color = AppColors.coral;
      _star(canvas, p, const Offset(166, 150), 6 + 2 * t);
    }
  }

  void _star(Canvas canvas, Paint p, Offset c, double r) {
    final path = Path();
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4 - math.pi / 2;
      final rr = k.isEven ? r : r * 0.4;
      final pt = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      k == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(path..close(), p);
  }

  @override
  bool shouldRepaint(covariant _KiliPainter old) => old.t != t || old.mood != mood;
}
