import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum KiliMood { idle, happy, celebrate, listening }

/// Kili — a Kerala mynah, drawn in code so it needs no assets.
/// Phase 7 (@mozhi-polish-qa) swaps this for a Rive animation with the same API.
class KiliMascot extends StatefulWidget {
  const KiliMascot({super.key, this.size = 120, this.mood = KiliMood.idle});

  final double size;
  final KiliMood mood;

  @override
  State<KiliMascot> createState() => _KiliMascotState();
}

class _KiliMascotState extends State<KiliMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Kili the mynah',
      image: true,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_c.value);
          final bob = widget.mood == KiliMood.celebrate ? -10 * t : -4 * t;
          return Transform.translate(
            offset: Offset(0, bob),
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _KiliPainter(mood: widget.mood, t: t),
            ),
          );
        },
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
      ..color = const Color(0xFFF0943E)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(84, 170), const Offset(78, 190), p);
    canvas.drawLine(const Offset(116, 170), const Offset(122, 190), p);
    p.style = PaintingStyle.fill;

    // tuft
    p.color = const Color(0xFF352B44);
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
      colors: [Color(0xFF6A5B7E), Color(0xFF352B44)],
    ).createShader(body);
    canvas.drawOval(body, p);
    p.shader = null;

    // belly
    p.color = const Color(0x808A7B9C);
    canvas.drawOval(Rect.fromCenter(center: const Offset(100, 126), width: 82, height: 96), p);

    // wing (flaps when celebrating)
    final flap = mood == KiliMood.celebrate ? -0.5 * t : 0.0;
    canvas.save();
    canvas.translate(52, 110);
    canvas.rotate(flap);
    p.color = const Color(0xFF2B2338);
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
    p.color = const Color(0x8CF2795E);
    canvas.drawCircle(const Offset(70, 118), 11, p);
    canvas.drawCircle(const Offset(130, 118), 11, p);

    // yellow eye patches — the mynah's signature
    p.color = const Color(0xFFF6C94A);
    canvas.drawOval(Rect.fromCenter(center: const Offset(76, 86), width: 30, height: 26), p);
    canvas.drawOval(Rect.fromCenter(center: const Offset(124, 86), width: 30, height: 26), p);

    // eyes
    final happy = mood == KiliMood.happy || mood == KiliMood.celebrate;
    if (happy) {
      final arc = Paint()
        ..color = const Color(0xFF2B2338)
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
      p.color = Colors.white;
      canvas.drawCircle(const Offset(80, 90), 9.5, p);
      canvas.drawCircle(const Offset(120, 90), 9.5, p);
      p.color = const Color(0xFF2B2338);
      final look = mood == KiliMood.listening ? 2.0 : 0.0;
      canvas.drawCircle(Offset(82 + look, 92), 4.6, p);
      canvas.drawCircle(Offset(118 + look, 92), 4.6, p);
      p.color = Colors.white;
      canvas.drawCircle(Offset(83.6 + look, 90.4), 1.7, p);
      canvas.drawCircle(Offset(119.6 + look, 90.4), 1.7, p);
    }

    // beak (opens a little when happy — "talking")
    p.color = const Color(0xFFF0943E);
    final open = happy ? 4.0 : 0.0;
    canvas.drawPath(
      Path()
        ..moveTo(91, 102)
        ..quadraticBezierTo(100, 93, 109, 102)
        ..quadraticBezierTo(100, 108 + open, 91, 102),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _KiliPainter old) => old.t != t || old.mood != mood;
}
