import 'package:material_ui/material_ui.dart';

/// Motion tokens + the single reduced-motion switch.
///
/// Every animated widget asks [AppMotion.reduced] (or [AppMotion.of]) before
/// animating. The source of truth is `MediaQuery.disableAnimations`, which the
/// OS sets for "Reduce motion" / "Remove animations". An in-app
/// "reduce motion" setting only needs to override that MediaQuery flag (e.g.
/// in `MaterialApp.builder`) and every component follows.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 160);
  static const medium = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 900);
  static const idleLoop = Duration(milliseconds: 2400);

  static const curve = Curves.easeOutCubic;

  /// True when the user (or the OS) asked for reduced motion.
  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or [Duration.zero] when motion is reduced.
  static Duration of(BuildContext context, Duration duration) => reduced(context) ? Duration.zero : duration;
}
