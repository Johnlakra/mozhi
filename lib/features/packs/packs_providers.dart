import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models/language_pack.dart';
import '../../data/repositories/deck_import.dart';
import '../../data/repositories/pack_repository.dart';
import '../../data/srs/fsrs.dart';

/// Bumped whenever a pack is installed, imported or removed, so listings and
/// per-language progress re-read the store.
final packsRevisionProvider = StateProvider<int>((_) => 0);

/// The store index: remote (`PACK_INDEX_URL`) → last remote copy → bundled.
/// Never fails; until it answers, the store shows the built-in pack.
final packIndexProvider = FutureProvider<PackIndex>((ref) => ref.watch(packRepositoryProvider).index());

/// Store listing: the index plus any deck imported onto this device.
final storeListingsProvider = Provider<List<PackListing>>((ref) {
  ref.watch(packsRevisionProvider);
  ref.watch(settingsProvider.select((s) => s.packId));
  final index = ref.watch(packIndexProvider).valueOrNull?.packs ?? const [PackIndex.builtIn];
  final installed = ref.read(learningRepositoryProvider).installedPacks();
  final known = index.map((p) => p.id).toSet();
  return [
    ...index,
    for (final m in installed)
      if (!known.contains(m.id)) _listingFor(m),
  ];
});

/// The index shipped in the app (asset only — never touches the network).
final bundledIndexProvider = FutureProvider<PackIndex>((ref) => ref.watch(packRepositoryProvider).bundledIndex());

/// Packs learnable on this device right now (bundled, downloaded, imported).
/// Built from local data only, so Home's language switch never waits on — or
/// triggers — a network request.
final installedListingsProvider = Provider<List<PackListing>>((ref) {
  ref.watch(packsRevisionProvider);
  ref.watch(settingsProvider.select((s) => s.packId));
  final repo = ref.read(learningRepositoryProvider);
  final local = ref.watch(bundledIndexProvider).valueOrNull?.packs ?? const [PackIndex.builtIn];
  final known = <String>{};
  return [
    for (final l in local)
      if (l.isBundled || repo.packMeta(l.id) != null)
        if (known.add(l.id)) l,
    for (final m in repo.installedPacks())
      if (known.add(m.id)) _listingFor(m),
  ];
});

const _glyphs = {'ml': 'മ', 'hi': 'ह', 'ta': 'த', 'te': 'త', 'kn': 'ಕ', 'bn': 'ব', 'pa': 'ਪ', 'gu': 'ગ', 'mr': 'म'};

PackListing _listingFor(PackMeta m) => PackListing(
  id: m.id,
  name: m.name,
  targetLang: m.targetLang,
  glyph: _glyphs[m.targetLang] ?? (m.name.isEmpty ? '?' : String.fromCharCode(m.name.runes.first)),
  words: m.cardCount,
  sizeBytes: (m.sizeMB * 1024 * 1024).round(),
  version: m.version,
  license: m.license,
  attribution: m.attribution,
  hasAudio: m.audioIncluded,
  custom: true,
);

// ---------------------------------------------------------------- progress

/// Progress in one language — each deck keeps its own FSRS state.
@immutable
class PackProgress {
  const PackProgress({required this.known, required this.learning, required this.due, required this.xp});
  final int known;
  final int learning;
  final int due;
  final int xp;
  bool get started => known + learning > 0;
}

final packProgressProvider = Provider.family<PackProgress, String>((ref, packId) {
  ref.watch(packsRevisionProvider);
  final states = ref.watch(learningProvider).states;
  final repo = ref.read(learningRepositoryProvider);
  final now = ref.read(clockProvider)();
  var known = 0, learning = 0, due = 0;
  for (final c in repo.cards(packId)) {
    final s = states[c.key];
    if (s == null || s.phase == CardPhase.fresh) continue;
    if (s.phase == CardPhase.review) {
      known++;
    } else {
      learning++;
    }
    if (s.isDue(now)) due++;
  }
  return PackProgress(known: known, learning: learning, due: due, xp: repo.deckProgress(packId).xp);
});

// ---------------------------------------------------------------- detail

@immutable
class PackDetail {
  const PackDetail({required this.listing, required this.installed, required this.active, this.meta});
  final PackListing listing;
  final PackMeta? meta;

  /// On this device (bundled, downloaded or imported) — learnable offline now.
  final bool installed;
  final bool active;

  bool get canSwitch => installed && !active;
  bool get downloadable => !installed && listing.isDownloadable;
  bool get comingSoon => !installed && listing.comingSoon;

  /// Downloaded and imported packs can be removed; bundled ones can't.
  bool get removable => installed && !listing.isBundled;

  /// The index lists a different version than the one installed.
  bool get updateAvailable =>
      installed &&
      listing.isDownloadable &&
      listing.version != null &&
      meta != null &&
      listing.version != meta!.version;

  int get words => meta?.cardCount ?? listing.words;
  String get title => meta?.name ?? listing.title ?? listing.name;
  String get license {
    final l = meta?.license.isNotEmpty == true ? meta!.license : listing.license;
    return l.isEmpty ? 'Listed on download' : l;
  }

  String get attribution => meta?.attribution.isNotEmpty == true ? meta!.attribution : listing.attribution;
}

final packDetailProvider = FutureProvider.autoDispose.family<PackDetail?, String>((ref, id) async {
  final listing = ref.watch(storeListingsProvider).where((p) => p.id == id).firstOrNull;
  if (listing == null) return null;
  ref.watch(packsRevisionProvider);
  final active = ref.watch(settingsProvider.select((s) => s.packId)) == id;
  var meta = ref.read(learningRepositoryProvider).packMeta(id);
  if (meta == null && listing.isBundled) {
    try {
      meta = (await ref.read(packRepositoryProvider).load(id)).meta;
    } catch (_) {
      // Shown with index data only.
    }
  }
  return PackDetail(listing: listing, meta: meta, installed: listing.isBundled || meta != null, active: active);
});

// ---------------------------------------------------------------- downloads

enum DownloadPhase { idle, downloading, paused, failed, done }

@immutable
class DownloadState {
  const DownloadState(this.phase, {this.received = 0, this.total = 0, this.message});
  final DownloadPhase phase;
  final int received;
  final int total;
  final String? message;

  /// 0…1, or null while the size is unknown.
  double? get fraction => total > 0 ? (received / total).clamp(0, 1).toDouble() : null;
  bool get busy => phase == DownloadPhase.downloading;
}

/// Download progress per pack id. Pause cancels the transfer; resume starts
/// it again (packs are small, so a restart costs little).
class DownloadsNotifier extends Notifier<Map<String, DownloadState>> {
  final Map<String, CancelToken> _tokens = {};

  @override
  Map<String, DownloadState> build() => const {};

  void _set(String id, DownloadState s) => state = {...state, id: s};

  /// Downloads, verifies and installs [listing]. Returns true on success;
  /// failures are reported in the state (never thrown).
  Future<bool> start(PackListing listing) async {
    if (state[listing.id]?.busy ?? false) return false;
    final token = CancelToken();
    _tokens[listing.id] = token;
    _set(listing.id, DownloadState(DownloadPhase.downloading, total: listing.sizeBytes));
    try {
      await ref
          .read(packRepositoryProvider)
          .download(
            listing,
            cancelToken: token,
            onProgress: (received, total) =>
                _set(listing.id, DownloadState(DownloadPhase.downloading, received: received, total: total)),
          );
      _set(listing.id, const DownloadState(DownloadPhase.done));
      ref.read(packsRevisionProvider.notifier).state++;
      ref.invalidate(learningProvider); // a reinstall may restore archived progress
      if (ref.read(settingsProvider).packId == listing.id) ref.invalidate(activePackProvider);
      return true;
    } on PackException catch (e) {
      final prev = state[listing.id];
      _set(
        listing.id,
        e.kind == PackErrorKind.cancelled
            ? DownloadState(DownloadPhase.paused, received: prev?.received ?? 0, total: prev?.total ?? 0)
            : DownloadState(DownloadPhase.failed, message: e.message),
      );
    } catch (_) {
      _set(listing.id, const DownloadState(DownloadPhase.failed, message: "Something went wrong. Let's try again."));
    } finally {
      _tokens.remove(listing.id);
    }
    return false;
  }

  void pause(String id) => _tokens[id]?.cancel('paused');

  void clear(String id) => state = {...state}..remove(id);
}

final downloadsProvider = NotifierProvider<DownloadsNotifier, Map<String, DownloadState>>(DownloadsNotifier.new);

// ---------------------------------------------------------------- actions

/// Store actions. Switching is instant and offline.
class PackController {
  PackController(this._ref);
  final Ref _ref;

  /// Makes [packId] the active language: Home, Learn and Review follow it.
  /// Each pack keeps its own FSRS state, so switching never touches progress.
  Future<void> switchTo(String packId) =>
      _ref.read(settingsProvider.notifier).update((s) => s.copyWith(packId: packId));

  /// Imports a Mozhi pack from JSON text. Throws [FormatException] with a
  /// readable message on bad input. Imported decks use on-device TTS.
  Future<LanguagePack> importJson(String text) async {
    final pack = await _ref.read(packRepositoryProvider).import(text);
    _changed();
    return pack;
  }

  /// Imports an Anki / CSV table with the learner's field [mapping].
  Future<LanguagePack> importTable(
    DelimitedTable table,
    FieldMapping mapping, {
    required String name,
    required String targetLang,
  }) async {
    final repo = _ref.read(packRepositoryProvider);
    final trimmed = name.trim().isEmpty ? 'My deck' : name.trim();
    final pack = buildImportedPack(
      table,
      mapping,
      id: repo.customIdFor(trimmed),
      name: trimmed,
      targetLang: targetLang,
      baseLang: 'en',
    );
    final stored = await repo.importPack(pack);
    _changed();
    return stored;
  }

  /// Removes a downloaded / imported pack (bundled Malayalam stays). If it was
  /// the active language, Malayalam becomes active first.
  Future<void> remove(String packId) async {
    if (_ref.read(settingsProvider).packId == packId) await switchTo(PackIndex.builtIn.id);
    await _ref.read(packRepositoryProvider).remove(packId);
    _ref.read(downloadsProvider.notifier).clear(packId);
    _changed();
  }

  /// Re-fetches the store index (remote when configured and online).
  Future<void> refreshIndex() async {
    await _ref.read(packRepositoryProvider).index(refresh: true);
    _ref.invalidate(packIndexProvider);
  }

  void _changed() {
    _ref.read(packsRevisionProvider.notifier).state++;
    _ref.invalidate(learningProvider);
  }
}

final packControllerProvider = Provider(PackController.new);

/// Languages offered for an imported deck (code → name).
const importLanguages = {
  'ml': 'Malayalam',
  'hi': 'Hindi',
  'ta': 'Tamil',
  'te': 'Telugu',
  'kn': 'Kannada',
  'bn': 'Bengali',
  'pa': 'Punjabi',
  'gu': 'Gujarati',
  'mr': 'Marathi',
  'es': 'Spanish',
  'fr': 'French',
  'de': 'German',
  'en': 'English',
};
