import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/mozhi_widgets.dart';
import '../../../core/services/haptics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Finger tracing over a faded letter. Pure visual/motor practice: no audio,
/// no network. "Traced" is deliberately generous — a learner who has drawn
/// roughly the letter's size worth of ink is done; the point is the motion,
/// not pixel accuracy.
class TracingPad extends StatefulWidget {
  const TracingPad({super.key, required this.glyph, this.onTraced, this.size = 260});

  final String glyph;

  /// Called once when enough has been drawn.
  final VoidCallback? onTraced;
  final double size;

  @override
  State<TracingPad> createState() => _TracingPadState();
}

class _TracingPadState extends State<TracingPad> {
  final List<List<Offset>> _strokes = [];
  double _ink = 0;
  bool _reported = false;

  void _add(Offset p) {
    final stroke = _strokes.last;
    if (stroke.isNotEmpty) _ink += (p - stroke.last).distance;
    setState(() => stroke.add(p));
    if (!_reported && _ink >= widget.size * 1.1) {
      _reported = true;
      Haptics.of(context).light();
      widget.onTraced?.call();
    }
  }

  void _clear() => setState(() {
    _strokes.clear();
    _ink = 0;
  });

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return Semantics(
      label: 'Tracing area for ${widget.glyph}. Draw over the letter with your finger.',
      child: MozhiCard(
        lifted: true,
        radius: AppRadii.xl,
        padding: EdgeInsets.zero,
        child: SizedBox.square(
          dimension: s,
          child: Stack(
            children: [
              Positioned.fill(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ScriptText(
                      widget.glyph,
                      size: s * 0.62,
                      color: AppColors.track,
                      weight: FontWeight.w700,
                      align: TextAlign.center,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Semantics(
                  label: 'Tracing area for ${widget.glyph}',
                  hint: 'Draw the letter with your finger. Tracing is optional.',
                  child: GestureDetector(
                    onPanStart: (d) {
                      _strokes.add([]);
                      _add(d.localPosition);
                    },
                    onPanUpdate: (d) => _add(d.localPosition),
                    child: CustomPaint(painter: _InkPainter(_strokes, _strokes.length)),
                  ),
                ),
              ),
              if (_strokes.isEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: AppSpace.md,
                  child: IgnorePointer(
                    child: Text(
                      'Trace the letter with your finger',
                      textAlign: TextAlign.center,
                      style: AppTypography.ui(size: 12, color: AppColors.ink3),
                    ),
                  ),
                ),
              Positioned(
                top: AppSpace.xs,
                right: AppSpace.xs,
                child: IconButton(
                  tooltip: 'Clear',
                  onPressed: _strokes.isEmpty ? null : _clear,
                  icon: const Icon(Icons.refresh_rounded, color: AppColors.ink3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.strokes, this.count);
  final List<List<Offset>> strokes;

  /// Strokes are mutated in place; repaint on every pan event.
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.orange
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, 7, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final p in s.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _InkPainter oldDelegate) => true;
}
