import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Mozhi's haptic vocabulary, so every screen "feels" the same:
/// - [selection] — picking an option / a near miss (never a harsh buzz),
/// - [light] — a correct answer,
/// - [medium] — a milestone (an ability unlocked),
/// - [success] — a lesson complete.
///
/// Honours the learner's Haptics setting via [HapticsScope] (installed in
/// `MaterialApp.builder`). Haptics are not motion, so reduce-motion leaves
/// them on; only the Haptics switch turns them off. Never throws.
class Haptics {
  const Haptics({this.enabled = true});

  final bool enabled;

  /// The app's haptics. Reads the scope without subscribing, so it is safe in
  /// callbacks and initState. Without a scope (isolated widget tests) haptics
  /// are on.
  static Haptics of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HapticsScope>()?.haptics ?? const Haptics();

  Future<void> selection() => _run(HapticFeedback.selectionClick);
  Future<void> light() => _run(HapticFeedback.lightImpact);
  Future<void> medium() => _run(HapticFeedback.mediumImpact);
  Future<void> success() => _run(HapticFeedback.successNotification);

  Future<void> _run(Future<void> Function() fire) async {
    if (!enabled) return;
    try {
      await fire();
    } catch (_) {
      // A device without a vibrator is fine.
    }
  }
}

/// Provides [Haptics] to the tree (see [Haptics.of]).
class HapticsScope extends InheritedWidget {
  const HapticsScope({super.key, required this.haptics, required super.child});

  final Haptics haptics;

  @override
  bool updateShouldNotify(HapticsScope oldWidget) => oldWidget.haptics.enabled != haptics.enabled;
}
