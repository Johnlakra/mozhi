import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/pack_repository.dart';
import 'packs_providers.dart';

/// 20 · Language store — every pack in the index (remote, or the bundled copy
/// offline) with words, size, audio and licence; per-language progress for the
/// ones on this device; and custom / Anki import.
class PacksScreen extends ConsumerWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(storeListingsProvider);
    final repo = ref.read(learningRepositoryProvider);
    final installed = {
      for (final l in listings)
        if (l.isBundled || repo.packMeta(l.id) != null) l.id,
    };
    final active = ref.watch(settingsProvider.select((s) => s.packId));
    final source = ref.watch(packIndexProvider).valueOrNull?.source;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Languages'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(packControllerProvider).refreshIndex(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          for (final p in listings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
              child: PackTile(
                listing: p,
                active: p.id == active,
                installed: installed.contains(p.id),
                onTap: () => context.push('/packs/${p.id}'),
              ),
            ),
          if (source == PackIndexSource.cached || source == PackIndexSource.bundled && listings.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: Text(
                source == PackIndexSource.cached
                    ? 'Showing the list Kili saved last time — packs on your device work offline.'
                    : 'Packs on your device work offline.',
                textAlign: TextAlign.center,
                style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
              ),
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

class PackTile extends ConsumerWidget {
  const PackTile({super.key, required this.listing, required this.active, required this.onTap, this.installed = false});
  final PackListing listing;
  final bool active;
  final bool installed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onDevice = installed || listing.isBundled;
    final progress = onDevice ? ref.watch(packProgressProvider(listing.id)) : null;
    final download = ref.watch(downloadsProvider.select((d) => d[listing.id]));
    final facts = [
      '${listing.words} words',
      if (listing.sizeBytes > 0) listing.sizeLabel,
      listing.hasAudio ? 'audio clips' : 'voice on device',
      if (listing.license.isNotEmpty) listing.license,
    ].join(' · ');
    return MozhiCard(
      key: Key('pack-${listing.id}'),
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
                Text(listing.title ?? listing.name, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
                Text(facts, style: AppTypography.ui(size: 12, color: AppColors.ink3)),
                if (progress != null && progress.started)
                  Text(
                    '${progress.known} known · ${progress.due} to review',
                    style: AppTypography.ui(size: 12, weight: FontWeight.w600, color: AppColors.tealDeep),
                  ),
                if (download != null && download.busy) ...[
                  const SizedBox(height: 6),
                  MozhiBar(value: download.fraction ?? 0),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          if (active)
            const MozhiPill('Learning', bg: AppColors.mint, fg: AppColors.tealDeep)
          else if (onDevice)
            const MozhiPill('On device')
          else if (listing.isDownloadable)
            const MozhiPill('Get', variant: MozhiPillVariant.ghost, icon: Icons.download_rounded)
          else
            const MozhiPill('Soon', variant: MozhiPillVariant.ghost),
        ],
      ),
    );
  }
}
