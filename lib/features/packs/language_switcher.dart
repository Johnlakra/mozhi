import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'packs_providers.dart';
import 'packs_screen.dart';

/// Compact "which language am I learning" chip. Tapping opens a sheet of the
/// packs on this device (each with its own progress) to switch instantly —
/// Home, Learn and Review follow the active pack. Works offline.
class LanguageSwitchChip extends ConsumerWidget {
  const LanguageSwitchChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeId = ref.watch(settingsProvider.select((s) => s.packId));
    final installed = ref.watch(installedListingsProvider);
    final listing = installed.where((l) => l.id == activeId).firstOrNull ?? installed.first;
    return Semantics(
      button: true,
      label: 'Learning ${listing.name}. Switch language',
      child: InkWell(
        key: const Key('language-switch'),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: () => showLanguageSheet(context),
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PackGlyph(listing: listing, size: 26),
              const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.ink3),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showLanguageSheet(BuildContext context) =>
    showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (_) => const _LanguageSheet());

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final installed = ref.watch(installedListingsProvider);
    final active = ref.watch(settingsProvider.select((s) => s.packId));
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, 0, AppSpace.xl - 4, AppSpace.lg),
        children: [
          Text('Your languages', style: AppTypography.display(size: 20)),
          const SizedBox(height: AppSpace.md),
          for (final l in installed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: PackTile(
                listing: l,
                active: l.id == active,
                installed: true,
                onTap: () async {
                  Navigator.of(context).pop();
                  if (l.id != active) await ref.read(packControllerProvider).switchTo(l.id);
                },
              ),
            ),
          MozhiButton.ghost(
            label: 'Add a language',
            icon: Icons.add_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              context.push('/packs');
            },
          ),
        ],
      ),
    );
  }
}
