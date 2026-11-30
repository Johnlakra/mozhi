import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// Kili's expressions. `listening` is used on the Speak tab and for
/// listening exercises.
enum KiliMood {
  idle,
  happy,
  celebrate,
  listening;

  /// Kili reacts to progress: resting before anything is done, happy once
  /// practice has started, celebrating when the [ratio] (0..1) goal is met.
  static KiliMood forProgress(double ratio) => ratio >= 1
      ? KiliMood.celebrate
      : ratio > 0
      ? KiliMood.happy
      : KiliMood.idle;
}

/// One frame of Kili's animation, derived from the loop phase. Pure, so the
/// poses are unit-testable without pumping frames.
@immutable
class KiliPose {
  const KiliPose({
    this.dy = 0,
    this.tilt = 0,
    this.squash = 1,
    this.eyeOpen = 1,
    this.wing = 0,
    this.sparkle = 0,
    this.waves = 0,
    this.look = 0,
  });

  /// Vertical offset as a fraction of the size (negative = up).
  final double dy;

  /// Body rotation in radians.
  final double tilt;

  /// Vertical scale (squash on landing, stretch mid-hop).
  final double squash;

  /// 1 = eyes open, 0 = closed (blink).
  final double eyeOpen;

  /// Wing rotation in radians (negative = raised).
  final double wing;

  /// 0..1 twinkle of the celebration sparkles.
  final double sparkle;

  /// 0..1 strength of the "listening" sound waves.
  final double waves;

  /// Pupil offset towards the sound (listening).
  final double look;

  /// The rest pose, used when motion is reduced.
  static KiliPose still(KiliMood mood) => switch (mood) {
    KiliMood.celebrate => const KiliPose(wing: -0.35, sparkle: 0.6),
    KiliMood.listening => const KiliPose(waves: 0.7, look: 2, tilt: 0.06),
    _ => const KiliPose(),
  };

  /// Pose at loop phase [p] (0..1).
  static KiliPose at(KiliMood mood, double p) {
    final wave = math.sin(2 * math.pi * p);
    final hop = math.sin(math.pi * p).abs();
    switch (mood) {
      case KiliMood.idle:
        // Slow breathing bob; a quick blink near the end of each loop.
        return KiliPose(dy: -0.015 * (wave + 1) / 2, eyeOpen: _blink(p));
      case KiliMood.happy:
        // Little hops, squashing as the feet land.
        return KiliPose(dy: -0.06 * hop, squash: 1 + 0.04 * hop - 0.05 * (1 - hop) * (1 - hop), wing: -0.12 * hop);
      case KiliMood.celebrate:
        // Big hops, flapping and a wiggle; sparkles twinkle.
        final flap = math.sin(4 * math.pi * p).abs();
        return KiliPose(
          dy: -0.1 * hop,
          squash: 1 + 0.05 * hop - 0.06 * (1 - hop) * (1 - hop),
          tilt: 0.06 * wave,
          wing: -0.65 * flap,
          sparkle: (math.sin(2 * math.pi * p * 2) + 1) / 2,
        );
      case KiliMood.listening:
        // Head cocked towards the sound, waves pulsing outwards.
        return KiliPose(tilt: 0.05 + 0.04 * wave, look: 2, waves: p, eyeOpen: _blink((p + 0.5) % 1));
    }
  }

  static double _blink(double p) {
    const start = 0.9, end = 0.96;
    if (p < start || p > end) return 1;
    final t = (p - start) / (end - start); // 0..1 across the blink
    return (2 * t - 1).abs(); // 1 → 0 → 1
  }
}

/// Kili — a Kerala mynah, drawn in code (CustomPaint) so it needs no assets.
///
/// Each mood has its own loop: idle breathes and blinks, happy hops, celebrate
/// hops + flaps with sparkles, listening cocks its head with pulsing sound
/// waves. Changing [mood] restarts the loop with a little pop. All motion
/// stops (Kili holds a still pose) when motion is reduced or [animated] is
/// false.
///
/// Kili is decorative: it is excluded from the semantics tree unless a
/// [semanticLabel] is given (wrap it in a labelled control when tappable).
///
/// Rive was considered for Phase 7, but no designer-made .riv exists; this
/// painter keeps the same API, so a Rive asset can replace it later.
class KiliMascot extends StatefulWidget {
  const KiliMascot({super.key, this.size = 120, this.mood = KiliMood.idle, this.animated = true, this.semanticLabel});

  final double size;
  final KiliMood mood;
  final bool animated;

  /// Announces Kili to screen readers. Null (default) = decorative, hidden.
  final String? semanticLabel;

  /// Loop length per mood.
  static Duration periodFor(KiliMood mood) => switch (mood) {
    KiliMood.idle => const Duration(milliseconds: 3200),
    KiliMood.happy => const Duration(milliseconds: 1100),
    KiliMood.celebrate => const Duration(milliseconds: 900),
    KiliMood.listening => const Duration(milliseconds: 1600),
  };

  @override
  State<KiliMascot> createState() => _KiliMascotState();
}

class _KiliMascotState extends State<KiliMascot> with TickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: KiliMascot.periodFor(widget.mood));

  /// A short pop when the mood changes (Kili "reacts").
  late final AnimationController _react = AnimationController(vsync: this, duration: AppMotion.medium, value: 1);

  bool get _shouldAnimate => widget.animated && !AppMotion.reduced(context);

  void _sync() {
    if (!_shouldAnimate) {
      _loop.stop();
      _react.value = 1;
    } else if (!_loop.isAnimating) {
      _loop.repeat();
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
    if (oldWidget.mood != widget.mood) {
      _loop.duration = KiliMascot.periodFor(widget.mood);
      if (_shouldAnimate) {
        _loop.repeat();
        _react.forward(from: 0);
      }
    }
    if (oldWidget.animated != widget.animated || oldWidget.mood != widget.mood) _sync();
  }

  @override
  void dispose() {
    _loop.dispose();
    _react.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = !_shouldAnimate;
    final body = SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_loop, _react]),
        builder: (context, _) {
          final pose = still ? KiliPose.still(widget.mood) : KiliPose.at(widget.mood, _loop.value);
          final pop = still ? 1.0 : 0.9 + 0.1 * Curves.elasticOut.transform(_react.value);
          return Transform.translate(
            offset: Offset(0, pose.dy * widget.size),
            child: Transform.rotate(
              angle: pose.tilt,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(pop * (2 - pose.squash), pop * pose.squash, 1),
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: _KiliPainter(mood: widget.mood, pose: pose),
                ),
              ),
            ),
          );
        },
      ),
    );
    final label = widget.semanticLabel;
    if (label == null) return ExcludeSemantics(child: body);
    return Semantics(label: label, image: true, excludeSemantics: true, child: body);
  }
}

class _KiliPainter extends CustomPainter {
  _KiliPainter({required this.mood, required this.pose});
  final KiliMood mood;
  final KiliPose pose;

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

    // wing (raised / flapping when happy or celebrating)
    canvas.save();
    canvas.translate(52, 110);
    canvas.rotate(pose.wing);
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
    } else if (pose.eyeOpen < 0.25) {
      // mid-blink: a closed lid line
      final lid = Paint()
        ..color = AppColors.kiliWing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(72, 91), const Offset(88, 91), lid);
      canvas.drawLine(const Offset(112, 91), const Offset(128, 91), lid);
    } else {
      final open = pose.eyeOpen;
      final look = pose.look;
      for (final cx in const [80.0, 120.0]) {
        canvas.save();
        canvas.translate(cx, 91);
        canvas.scale(1, open);
        canvas.translate(-cx, -91);
        p.color = AppColors.paper;
        canvas.drawCircle(Offset(cx, 90), 9.5, p);
        p.color = AppColors.kiliWing;
        canvas.drawCircle(Offset(cx + 2 * (cx < 100 ? 1 : -1) + look, 92), 4.6, p);
        p.color = AppColors.paper;
        canvas.drawCircle(Offset(cx + 3.6 * (cx < 100 ? 1 : -0.1) + look, 90.4), 1.7, p);
        canvas.restore();
      }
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
      final t = pose.sparkle;
      p.color = AppColors.yellow;
      _star(canvas, p, const Offset(30, 40), 7 + 5 * t);
      _star(canvas, p, const Offset(172, 56), 6 + 5 * (1 - t));
      p.color = AppColors.coral;
      _star(canvas, p, const Offset(166, 150), 5 + 3 * t);
      p.color = AppColors.purple;
      _star(canvas, p, const Offset(26, 132), 4 + 3 * (1 - t));
    }
    if (mood == KiliMood.listening) {
      // sound waves by Kili's ear, pulsing outwards
      final w = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (var k = 0; k < 3; k++) {
        final phase = (pose.waves + k / 3) % 1;
        final r = 24 + 20 * phase;
        w.color = AppColors.teal.withValues(alpha: (1 - phase) * 0.85);
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(148, 92), radius: r),
          -math.pi * 0.22,
          math.pi * 0.44,
          false,
          w,
        );
      }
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
  bool shouldRepaint(covariant _KiliPainter old) => old.pose != pose || old.mood != mood;
}
