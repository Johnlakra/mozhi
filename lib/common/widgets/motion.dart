import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_motion.dart';

/// Reduced-motion-aware entrance effects. Use these instead of calling
/// flutter_animate directly in screens: when motion is reduced the widget is
/// returned as-is (no fade, slide or bounce).
extension MozhiMotion on Widget {
  /// Fade in while sliding up by [slide] (fraction of the widget's height).
  Widget fadeSlideIn(BuildContext context, {Duration duration = AppMotion.medium, double slide = 0.08}) {
    if (AppMotion.reduced(context)) return this;
    final a = animate().fadeIn(duration: duration, curve: AppMotion.curve);
    return slide == 0 ? a : a.slideY(begin: slide, duration: duration, curve: AppMotion.curve);
  }

  /// Springy scale-in, for mascots and celebrations.
  Widget popIn(BuildContext context, {Duration duration = const Duration(milliseconds: 600)}) {
    if (AppMotion.reduced(context)) return this;
    return animate().scale(duration: duration, curve: Curves.elasticOut);
  }
}
