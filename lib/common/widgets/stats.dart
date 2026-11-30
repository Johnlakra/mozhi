import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// A number with a label — "Words known 128", "Due 14", "XP 340".
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.tint = AppColors.orange,
    this.background = AppColors.paper,
    this.onTap,
  });

  final String value;
  final String label;
  final IconData? icon;

  /// Accent for the icon bubble.
  final Color tint;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadii.card);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      button: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: radius,
          border: Border.all(color: AppColors.line),
          boxShadow: AppShadows.soft,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    DecoratedBox(
                      decoration: BoxDecoration(color: tint.withValues(alpha: 0.14), shape: BoxShape.circle),
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: Icon(icon, size: 18, color: tint),
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                  ],
                  Text(value, style: AppTypography.display(size: 26, color: AppColors.plum)),
                  Text(label, style: AppTypography.ui(size: 12, color: AppColors.ink2)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Flame + day count. [activeToday] lights it up; otherwise it is a soft
/// "keep it going" reminder — never a guilt trip.
class StreakBadge extends StatelessWidget {
  const StreakBadge({super.key, required this.days, this.activeToday = true, this.compact = false});

  final int days;
  final bool activeToday;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = days == 1 ? '1 day' : '$days days';
    return Semantics(
      label: 'Streak: $label${activeToday ? '' : ', practise today to keep it going'}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: activeToday ? AppColors.sunGradient : null,
          color: activeToday ? null : AppColors.butter,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          boxShadow: activeToday ? AppShadows.soft : null,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12, vertical: compact ? 3 : 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: compact ? 16 : 20,
                color: activeToday ? AppColors.onAccent : AppColors.warn,
              ),
              const SizedBox(width: AppSpace.xs),
              Text(
                compact ? '$days' : label,
                style: AppTypography.ui(
                  size: compact ? 12 : 14,
                  weight: FontWeight.w800,
                  color: activeToday ? AppColors.onAccent : AppColors.plum,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section title with an optional trailing action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.subtitle, this.actionLabel, this.onAction});

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(title, style: AppTypography.display(size: 20))),
              if (subtitle != null) Text(subtitle!, style: AppTypography.ui(size: 12, color: AppColors.ink2)),
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
              minimumSize: const Size(48, 36),
            ),
            child: Text(actionLabel!),
          ),
      ],
    ),
  );
}

/// Small all-caps overline label above a group.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.sm),
    child: Text(
      text.toUpperCase(),
      style: AppTypography.ui(size: 11, weight: FontWeight.w700, color: AppColors.ink3).copyWith(letterSpacing: 1.1),
    ),
  );
}
