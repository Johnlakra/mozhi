import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/pack_repository.dart';

/// Language store. Bundled packs switch instantly; downloadable packs and
/// import arrive in Phase 6 (@mozhi-language-packs).
class PacksScreen extends ConsumerWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(settingsProvider.select((s) => s.packId));
    return Scaffold(
      appBar: AppBar(title: const Text('Languages')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          for (final p in packCatalog)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PackTile(listing: p, active: p.id == active),
            ),
          const SizedBox(height: 6),
          MozhiCard(
            borderColor: AppColors.purple.withValues(alpha: 0.4),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Deck import (.json / Anki) arrives with the language-packs phase.')),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.file_open_rounded, color: AppColors.purpleDeep),
                const SizedBox(width: 8),
                Text(
                  'Import a deck (.json / Anki)',
                  style: AppTypography.ui(weight: FontWeight.w600, color: AppColors.purpleDeep),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackTile extends ConsumerWidget {
  const _PackTile({required this.listing, required this.active});
  final PackListing listing;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MozhiCard(
    borderColor: active ? AppColors.orange : null,
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: listing.isBundled ? AppColors.warmGradient : null,
            color: listing.isBundled ? null : AppColors.lavender,
            borderRadius: BorderRadius.circular(12),
          ),
          child: ScriptText(
            listing.glyph,
            size: 22,
            color: listing.isBundled ? AppColors.onAccent : AppColors.purpleDeep,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(listing.name, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
              Text(
                '${listing.words} words · ${listing.sizeMB < 1 ? '<1' : listing.sizeMB.toStringAsFixed(0)} MB${listing.hasAudio ? ' · audio' : ''}',
                style: AppTypography.ui(size: 12, color: AppColors.ink3),
              ),
            ],
          ),
        ),
        if (active)
          const MozhiPill('Learning', bg: AppColors.mint, fg: AppColors.tealDeep)
        else if (listing.isBundled)
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: () => ref.read(settingsProvider.notifier).update((s) => s.copyWith(packId: listing.id)),
            child: const Text('Switch'),
          )
        else
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: () => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('${listing.name} download is coming in the language-packs phase.'))),
            child: const Text('Get'),
          ),
      ],
    ),
  );
}
