import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';

class MozhiNavItem {
  const MozhiNavItem({required this.icon, required this.activeIcon, required this.label, this.accent = false});

  final IconData icon;
  final IconData activeIcon;
  final String label;

  /// Rendered as the raised gradient button in the centre (Speak).
  final bool accent;
}

/// Mozhi's bottom navigation: rounded white bar with a raised warm-gradient
/// Speak button in the centre ("speak from day one" — always one tap away).
///
/// Dumb widget: the router owns [currentIndex] and handles [onTap].
class MozhiBottomNav extends StatelessWidget {
  const MozhiBottomNav({super.key, required this.currentIndex, required this.onTap, this.items = defaultItems});

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<MozhiNavItem> items;

  static const defaultItems = [
    MozhiNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    MozhiNavItem(icon: Icons.style_outlined, activeIcon: Icons.style_rounded, label: 'Learn'),
    MozhiNavItem(icon: Icons.mic_none_rounded, activeIcon: Icons.mic_rounded, label: 'Speak', accent: true),
    MozhiNavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag_rounded, label: 'Grow'),
    MozhiNavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
        boxShadow: AppShadows.lifted,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.sm, AppSpace.sm, AppSpace.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(item: items[i], selected: i == currentIndex, onTap: () => onTap(i)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final MozhiNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.fast);
    final color = selected ? AppColors.orangeDeep : AppColors.ink3;
    final Widget icon = item.accent
        ? AnimatedContainer(
            duration: duration,
            curve: AppMotion.curve,
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.warmGradient,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.paper, width: 3),
              boxShadow: selected ? AppShadows.glow : AppShadows.soft,
            ),
            child: Icon(selected ? item.activeIcon : item.icon, color: AppColors.onAccent, size: 26),
          )
        : AnimatedContainer(
            duration: duration,
            curve: AppMotion.curve,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: selected ? AppColors.peach.withValues(alpha: 0.6) : AppColors.peach.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Icon(selected ? item.activeIcon : item.icon, color: color, size: 24),
          );

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 5), // keeps the label clear of the selection pill
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.ui(size: 11, weight: selected ? FontWeight.w700 : FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
