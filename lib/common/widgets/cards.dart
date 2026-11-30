import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Rounded surface card (white, hairline border, soft shadow).
/// Pass [gradient] to turn it into a hero card — or use [GradientCard].
class MozhiCard extends StatelessWidget {
  const MozhiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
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
    final shape = BorderRadius.circular(radius);
    final content = Padding(padding: padding, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? (color ?? AppColors.paper) : null,
        borderRadius: shape,
        border: gradient == null ? Border.all(color: borderColor ?? AppColors.line) : null,
        boxShadow: lifted || gradient != null ? AppShadows.lifted : AppShadows.soft,
      ),
      child: onTap == null
          ? content
          : Material(
              type: MaterialType.transparency,
              child: InkWell(borderRadius: shape, onTap: onTap, child: content),
            ),
    );
  }
}

/// Soft-gradient hero card (warm orange → coral by default), the signature
/// Mozhi surface. Content on it should use `AppColors.onAccent`.
///
/// [decoration] (e.g. a [KiliMascot] or a big glyph) is painted in the
/// bottom-right corner behind the content.
class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.gradient = AppColors.warmGradient,
    this.padding = const EdgeInsets.all(AppSpace.xl - 4),
    this.radius = AppRadii.xl,
    this.onTap,
    this.decoration,
  });

  final Widget child;
  final Gradient gradient;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Widget? decoration;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    Widget content = Padding(padding: padding, child: child);
    if (decoration != null) {
      content = Stack(
        children: [
          Positioned(right: -8, bottom: -8, child: ExcludeSemantics(child: decoration!)),
          content,
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient, borderRadius: shape, boxShadow: AppShadows.soft),
      child: ClipRRect(
        borderRadius: shape,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(onTap: onTap, borderRadius: shape, child: content),
        ),
      ),
    );
  }
}
