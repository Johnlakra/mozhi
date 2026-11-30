import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/pack_repository.dart';
import 'packs_providers.dart';

/// 20 · Language store — packs with size + audio, and custom/Anki import.
/// Downloading remote packs arrives in Phase 6 (@mozhi-language-packs).
class PacksScreen extends ConsumerWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(storeListingsProvider);
    final active = ref.watch(settingsProvider.select((s) => s.packId));
    return Scaffold(
      appBar: AppBar(title: const Text('Languages')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          for (final p in listings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
              child: PackTile(listing: p, active: p.id == active, onTap: () => context.push('/packs/${p.id}')),
            ),
          const SizedBox(height: 6),
          MozhiCard(
            color: AppColors.lavenderWash,
            borderColor: AppColors.purpleLine,
            onTap: () => context.push('/packs/import'),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.file_open_rounded, color: AppColors.purpleDeep),
                const SizedBox(width: AppSpace.sm),
                Flexible(
                  child: Text(
                    'Import a deck (.json / Anki)',
                    style: AppTypography.ui(weight: FontWeight.w600, color: AppColors.purpleDeep),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Glyph tile used in the store and on the pack detail header.
class PackGlyph extends StatelessWidget {
  const PackGlyph({super.key, required this.listing, this.size = 46});
  final PackListing listing;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: listing.isBundled ? AppColors.warmGradient : null,
      color: listing.isBundled ? null : AppColors.lavender,
      borderRadius: BorderRadius.circular(AppRadii.sm),
    ),
    child: ScriptText(
      listing.glyph,
      size: size * 0.48,
      color: listing.isBundled ? AppColors.onAccent : AppColors.purpleDeep,
    ),
  );
}

class PackTile extends StatelessWidget {
  const PackTile({super.key, required this.listing, required this.active, required this.onTap});
  final PackListing listing;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MozhiCard(
    onTap: onTap,
    borderColor: active ? AppColors.orange : null,
    child: Row(
      children: [
        PackGlyph(listing: listing),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(listing.name, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
              Text(
                '${listing.words} words · ${listing.sizeMB < 1 ? '<1' : listing.sizeMB.toStringAsFixed(0)} MB'
                '${listing.hasAudio ? ' · audio' : ''}',
                style: AppTypography.ui(size: 12, color: AppColors.ink3),
              ),
            ],
          ),
        ),
        if (active)
          const MozhiPill('Learning', bg: AppColors.mint, fg: AppColors.tealDeep)
        else if (listing.isBundled)
          const MozhiPill('On device')
        else
          const MozhiPill('Get', variant: MozhiPillVariant.ghost, icon: Icons.download_rounded),
      ],
    ),
  );
}
