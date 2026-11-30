import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'home_providers.dart';

/// 08 · Notifications — gentle nudges from Kili, never guilt trips.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nudges = ref.watch(nudgesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('From Kili')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          for (final n in nudges)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
              child: MozhiCard(
                onTap: () => context.push(n.route),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: AppColors.orangeTint, shape: BoxShape.circle),
                      child: Text(n.emoji, style: AppTypography.ui(size: 20)),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.title, style: AppTypography.ui(weight: FontWeight.w700)),
                          Text(n.body, style: AppTypography.ui(size: 12, color: AppColors.ink2)),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    MozhiPill(n.cta),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              const KiliMascot(size: 48, animated: false),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  'Daily reminders on your phone are coming soon. Until then, Kili waits here.',
                  style: AppTypography.ui(size: 12, color: AppColors.ink3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
