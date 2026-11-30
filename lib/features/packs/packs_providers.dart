import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/language_pack.dart';
import '../../data/repositories/pack_repository.dart';

/// Store listing: the catalog plus any pack imported onto this device.
final storeListingsProvider = Provider<List<PackListing>>((ref) {
  ref.watch(settingsProvider.select((s) => s.packId)); // refresh after import + switch
  final installed = ref.read(learningRepositoryProvider).installedPacks();
  final known = packCatalog.map((p) => p.id).toSet();
  return [
    ...packCatalog,
    for (final m in installed)
      if (!known.contains(m.id)) _listingFor(m),
  ];
});

PackListing _listingFor(PackMeta m) => PackListing(
  id: m.id,
  name: m.name,
  targetLang: m.targetLang,
  glyph: m.name.isEmpty ? '?' : String.fromCharCode(m.name.runes.first),
  words: m.cardCount,
  sizeMB: m.sizeMB,
  hasAudio: m.audioIncluded,
);

@immutable
class PackDetail {
  const PackDetail({required this.listing, required this.installed, required this.active, this.meta});
  final PackListing listing;
  final PackMeta? meta;

  /// On this device (bundled or imported) — learnable offline right now.
  final bool installed;
  final bool active;

  bool get canSwitch => installed && !active;

  /// Remote packs download in Phase 6 (@mozhi-language-packs).
  bool get downloadable => !installed;
  int get words => meta?.cardCount ?? listing.words;
  String get license => meta?.license.isNotEmpty == true ? meta!.license : 'Listed on download';
}

final packDetailProvider = FutureProvider.autoDispose.family<PackDetail?, String>((ref, id) async {
  final listing = ref.watch(storeListingsProvider).where((p) => p.id == id).firstOrNull;
  if (listing == null) return null;
  final active = ref.watch(settingsProvider.select((s) => s.packId)) == id;
  var meta = ref.read(learningRepositoryProvider).packMeta(id);
  if (meta == null && listing.isBundled) {
    try {
      meta = (await ref.read(packRepositoryProvider).load(id)).meta;
    } catch (_) {
      // Shown with catalog data only.
    }
  }
  return PackDetail(listing: listing, meta: meta, installed: listing.isBundled || meta != null, active: active);
});

/// Store actions. Switching is instant and offline; downloading is Phase 6.
class PackController {
  PackController(this._ref);
  final Ref _ref;

  Future<void> switchTo(String packId) =>
      _ref.read(settingsProvider.notifier).update((s) => s.copyWith(packId: packId));

  /// Imports a Mozhi pack from JSON text. Throws [FormatException] with a
  /// readable message on bad input. Imported decks use on-device TTS.
  Future<LanguagePack> importJson(String text) async {
    final pack = await _ref.read(packRepositoryProvider).import(text);
    _ref.invalidate(storeListingsProvider);
    return pack;
  }
}

final packControllerProvider = Provider(PackController.new);
