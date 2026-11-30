import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';

enum MozhiButtonVariant {
  /// Warm gradient, white label — the main call to action.
  primary,

  /// Purple gradient — a secondary but still prominent action.
  secondary,

  /// White with a hairline border — the quiet option.
  ghost,
}

/// Mozhi's rounded button. Grows vertically with large text instead of
/// clipping; squishes slightly on press (skipped under reduced motion).
class MozhiButton extends StatelessWidget {
  const MozhiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = MozhiButtonVariant.primary,
    this.expand = true,
    this.dense = false,
  });

  const MozhiButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.dense = false,
  }) : variant = MozhiButtonVariant.ghost;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final IconData? icon;
  final MozhiButtonVariant variant;

  /// Fill the available width.
  final bool expand;

  /// Smaller (40 dp) variant for inline actions.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (Gradient? gradient, Color? fill, Color fg, Border? border, List<BoxShadow>? shadow) = switch (variant) {
      MozhiButtonVariant.primary => (AppColors.warmGradient, null, AppColors.onAccent, null, AppShadows.glow),
      MozhiButtonVariant.secondary => (AppColors.dreamGradient, null, AppColors.onAccent, null, AppShadows.soft),
      MozhiButtonVariant.ghost => (null, AppColors.paper, AppColors.ink, Border.all(color: AppColors.line), null),
    };
    final radius = BorderRadius.circular(AppRadii.md);
    final labelRow = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, color: fg, size: dense ? 18 : 20), const SizedBox(width: AppSpace.sm)],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.ui(size: dense ? 14 : 15, weight: FontWeight.w700, color: fg),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: _Squish(
          enabled: enabled,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: gradient,
              color: fill,
              border: border,
              borderRadius: radius,
              boxShadow: enabled ? shadow : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onPressed,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: dense ? 40 : 52),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: dense ? AppSpace.lg : AppSpace.xl, vertical: AppSpace.sm),
                    child: Center(widthFactor: 1, heightFactor: 1, child: labelRow),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum MozhiPillVariant {
  /// Warm gradient, white label.
  primary,

  /// Hairline outline on white.
  ghost,

  /// Lavender tint, deep-purple label — the default tag look.
  soft,
}

/// Small fully-rounded label / tag. Tappable when [onTap] is given.
/// [bg] / [fg] override the variant colours for one-off semantic tags.
class MozhiPill extends StatelessWidget {
  const MozhiPill(
    this.label, {
    super.key,
    this.variant = MozhiPillVariant.soft,
    this.icon,
    this.onTap,
    this.bg,
    this.fg,
  });

  final String label;
  final MozhiPillVariant variant;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color? bg;
  final Color? fg;

  @override
  Widget build(BuildContext context) {
    final (Gradient? gradient, Color? fill, Color color, Border? border) = switch (variant) {
      MozhiPillVariant.primary => (bg == null ? AppColors.warmGradient : null, bg, fg ?? AppColors.onAccent, null),
      MozhiPillVariant.ghost => (null, bg ?? AppColors.paper, fg ?? AppColors.ink2, Border.all(color: AppColors.line)),
      MozhiPillVariant.soft => (null, bg ?? AppColors.lavender, fg ?? AppColors.purpleDeep, null),
    };
    final radius = BorderRadius.circular(AppRadii.pill);
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: AppSpace.xs)],
          Flexible(
            child: Text(
              label,
              style: AppTypography.ui(size: 11, weight: FontWeight.w700, color: color),
            ),
          ),
        ],
      ),
    );
    final pill = DecoratedBox(
      decoration: BoxDecoration(gradient: gradient, color: fill, border: border, borderRadius: radius),
      child: body,
    );
    if (onTap == null) return pill;
    // Tappable pills keep their small look but get a 48dp tap target (a11y).
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(widthFactor: 1, heightFactor: 1, child: pill),
          ),
        ),
      ),
    );
  }
}

/// Selectable rounded chip (interests, filters, answer options).
/// Named `MozhiChip` so it never clashes with Material's `Chip`.
class MozhiChip extends StatelessWidget {
  const MozhiChip({super.key, required this.label, this.selected = false, this.onTap, this.icon, this.emoji});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Optional leading emoji (e.g. interests: "🍛 Food").
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.pill);
    final fg = selected ? AppColors.orangeDeep : AppColors.ink2;
    final chip = AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.fast),
      curve: AppMotion.curve,
      decoration: BoxDecoration(
        color: selected ? AppColors.orangeTint : AppColors.paper,
        borderRadius: radius,
        border: Border.all(color: selected ? AppColors.orange : AppColors.line, width: selected ? 1.6 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null) ...[ExcludeSemantics(child: Text(emoji!)), const SizedBox(width: 6)],
            if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
            Flexible(
              child: Text(
                label,
                style: AppTypography.ui(size: 13, weight: FontWeight.w600, color: fg),
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check_rounded, size: 16, color: AppColors.orangeDeep),
            ],
          ],
        ),
      ),
    );
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          // The chip stays compact; its tap target is at least 48dp (a11y).
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Center(widthFactor: 1, heightFactor: 1, child: chip),
          ),
        ),
      ),
    );
  }
}

/// Scales its child to 0.97 while pressed. No-op when motion is reduced or
/// the control is disabled. Uses a [Listener] so the inner InkWell still
/// receives the tap.
class _Squish extends StatefulWidget {
  const _Squish({required this.child, required this.enabled});
  final Widget child;
  final bool enabled;

  @override
  State<_Squish> createState() => _SquishState();
}

class _SquishState extends State<_Squish> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AppMotion.reduced(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}
