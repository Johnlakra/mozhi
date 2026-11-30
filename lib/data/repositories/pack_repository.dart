import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/language_pack.dart';
import '../models/pack_index.dart';
import '../srs/fsrs.dart';
import 'learning_repository.dart';
import 'pack_files.dart';
import 'pack_validator.dart';

export '../models/pack_index.dart';

/// Why a pack operation failed — each maps to friendly, non-blaming copy.
enum PackErrorKind { unavailable, offline, network, checksum, invalid, tooLarge, cancelled, builtIn }

class PackException implements Exception {
  const PackException(this.kind, [this.detail = '']);
  final PackErrorKind kind;
  final String detail;

  /// Learner-facing message (encouraging, never a harsh error).
  String get message => switch (kind) {
    PackErrorKind.unavailable => 'This pack is not available to download yet.',
    PackErrorKind.offline => "You're offline. Connect to the internet and try again — everything else still works.",
    PackErrorKind.network => "The download didn't finish. Check your connection and try again.",
    PackErrorKind.checksum => "The download didn't arrive intact, so Kili set it aside. Please try again.",
    PackErrorKind.invalid => "This pack file isn't in the right shape, so it wasn't added.",
    PackErrorKind.tooLarge => 'This pack is too large to download.',
    PackErrorKind.cancelled => 'Download paused.',
    PackErrorKind.builtIn => 'Malayalam comes with Mozhi and stays on your device.',
  };

  @override
  String toString() => 'PackException($kind${detail.isEmpty ? '' : ': $detail'})';
}

/// Pause handle for a pack download. Network-free, so `lib/data` never
/// depends on an HTTP client; the [PackDownloader] maps it onto its transport.
class PackCancelToken {
  final _cancelled = Completer<void>();

  bool get isCancelled => _cancelled.isCompleted;

  /// Completes when [cancel] is called.
  Future<void> get whenCancelled => _cancelled.future;

  void cancel() {
    if (!_cancelled.isCompleted) _cancelled.complete();
  }
}

/// The network side of the pack store, injected into [PackRepository] so the
/// data layer has no network imports (voice/network-free core). The app uses
/// `DioPackDownloader` (lib/core/services/packs/pack_downloader.dart); without
/// one the repository is offline-only ([OfflinePackDownloader]).
abstract interface class PackDownloader {
  /// Any network right now? Never throws (errors count as offline).
  Future<bool> isOnline();

  /// GETs [url] as text within [timeout]. Throws on any failure.
  Future<String> fetchText(String url, {required Duration timeout});

  /// GETs [url] as bytes with progress (received, total — total may be ≤ 0
  /// when unknown). Throws a [PackException]: `cancelled` when [cancelToken]
  /// fires, `tooLarge` past [maxBytes], `network` for transport errors.
  Future<List<int>> fetchBytes(
    String url, {
    required int maxBytes,
    void Function(int received, int total)? onProgress,
    PackCancelToken? cancelToken,
  });
}

/// No network at all: the bundled index and asset-sourced packs still work.
class OfflinePackDownloader implements PackDownloader {
  const OfflinePackDownloader();

  @override
  Future<bool> isOnline() async => false;

  @override
  Future<String> fetchText(String url, {required Duration timeout}) =>
      Future.error(const PackException(PackErrorKind.offline));

  @override
  Future<List<int>> fetchBytes(
    String url, {
    required int maxBytes,
    void Function(int received, int total)? onProgress,
    PackCancelToken? cancelToken,
  }) => Future.error(const PackException(PackErrorKind.offline));
}

/// Lists, downloads, verifies, caches, imports and removes language packs.
///
/// - **Index**: a remote JSON index at `--dart-define=PACK_INDEX_URL`, falling
///   back to the last fetched copy, then to `assets/packs/index.json` — so the
///   store always works offline.
/// - **Download**: the injected [PackDownloader] with progress + cancel, then sha256 (from the index) and
///   schema validation; the verified file is cached in the app-support dir and
///   imported into the [LearningRepository].
/// - **Progress**: importing a new version keeps FSRS state (see
///   [LearningRepository.importPack]); removing a pack archives its state so a
///   reinstall picks up where the learner left off.
///
/// Adding a language is a data change: a pack file plus an index entry.
class PackRepository {
  PackRepository({
    AssetBundle? bundle,
    this.store,
    this._downloader = const OfflinePackDownloader(),
    this._files,
    String? indexUrl,
  }) : _bundle = bundle ?? rootBundle,
       indexUrl = indexUrl ?? const String.fromEnvironment('PACK_INDEX_URL');

  final AssetBundle _bundle;

  /// Where imported cards live. Null → parse-only (no persistence).
  final LearningRepository? store;

  /// Remote index URL; empty = bundled index only.
  final String indexUrl;

  final PackDownloader _downloader;
  PackFiles? _files;
  PackFiles get files => _files ??= DiskPackFiles();

  static const bundledIndexAsset = 'assets/packs/index.json';
  static const maxDownloadBytes = 50 * 1024 * 1024;
  static const _indexFile = 'index.json';
  static const _indexTimeout = Duration(seconds: 6);

  final Map<String, LanguagePack> _loaded = {};
  PackIndex? _bundledIndex;
  PackIndex? _index;

  // ------------------------------------------------------------------ index

  /// The index shipped in the app (never empty: falls back to the built-in pack).
  Future<PackIndex> bundledIndex() async {
    final cached = _bundledIndex;
    if (cached != null) return cached;
    var packs = <PackListing>[];
    try {
      packs = PackIndex.parse(jsonDecode(await _bundle.loadString(bundledIndexAsset)));
    } catch (_) {
      // Fall through to the built-in listing.
    }
    if (!packs.any((p) => p.id == PackIndex.builtIn.id)) packs = [PackIndex.builtIn, ...packs];
    return _bundledIndex = PackIndex(packs, source: PackIndexSource.bundled);
  }

  /// The store listing: remote → last remote copy → bundled. Never throws;
  /// the network part is time-boxed and skipped entirely when offline.
  Future<PackIndex> index({bool refresh = false}) async {
    final cached = _index;
    if (cached != null && !refresh) return cached;
    final bundled = await bundledIndex();
    final base = indexUrl.isEmpty ? null : Uri.tryParse(indexUrl);
    if (base == null || !(base.isScheme('http') || base.isScheme('https'))) return _index = bundled;

    if (await _online()) {
      try {
        final text = await _downloader.fetchText(indexUrl, timeout: _indexTimeout).timeout(_indexTimeout);
        final remote = PackIndex.parse(jsonDecode(text), base: base);
        if (remote.isNotEmpty) {
          try {
            await files.write(_indexFile, utf8.encode(text));
          } catch (_) {}
          return _index = PackIndex(_merge(bundled.packs, remote), source: PackIndexSource.remote);
        }
      } catch (_) {
        // Server down, bad JSON, timeout → use the last good copy.
      }
    }
    try {
      final bytes = await files.read(_indexFile);
      if (bytes != null) {
        final remote = PackIndex.parse(jsonDecode(utf8.decode(bytes)), base: base);
        if (remote.isNotEmpty) return _index = PackIndex(_merge(bundled.packs, remote), source: PackIndexSource.cached);
      }
    } catch (_) {}
    return _index = bundled;
  }

  /// Shipped packs always win (they can't be replaced remotely); otherwise a
  /// remote entry overrides the bundled entry with the same id.
  static List<PackListing> _merge(List<PackListing> bundled, List<PackListing> remote) {
    final out = [...bundled.where((b) => b.isBundled)];
    final ids = out.map((p) => p.id).toSet();
    for (final r in remote) {
      if (ids.add(r.id)) out.add(r);
    }
    for (final b in bundled) {
      if (ids.add(b.id)) out.add(b);
    }
    return out;
  }

  Future<bool> _online() async {
    try {
      return await _downloader.isOnline();
    } catch (_) {
      return false;
    }
  }

  // ------------------------------------------------------------------ load

  /// Is [packId] learnable on this device right now?
  bool isInstalled(String packId) => store?.packMeta(packId) != null || _loaded.containsKey(packId);

  Future<LanguagePack> load(String packId) async {
    final cached = _loaded[packId];
    if (cached != null) return cached;
    final listing = (await bundledIndex()).byId(packId);
    final storedMeta = store?.packMeta(packId);

    if (listing != null && listing.isBundled) {
      final raw = await _bundle.loadString(listing.bundledAsset!);
      final pack = LanguagePack.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      return _loaded[packId] = await _persist(pack, storedMeta);
    }
    if (storedMeta != null) return _loaded[packId] = LanguagePack(meta: storedMeta, cards: store!.cards(packId));

    // A pack downloaded earlier whose cards aren't in the store (e.g. the DB
    // was reset): re-import from the verified file cache, offline.
    try {
      final bytes = await files.read(_packFile(packId));
      if (bytes != null) {
        final pack = PackValidator.parse(utf8.decode(bytes));
        if (pack.meta.id == packId) return _loaded[packId] = await _persist(_withoutClips(pack), null, force: true);
      }
    } catch (_) {}
    throw StateError(listing == null ? 'Unknown pack $packId' : 'Pack $packId is not downloaded yet');
  }

  // ------------------------------------------------------------------ download

  /// Downloads [listing], verifies its sha256 and schema, caches the file and
  /// imports it. [onProgress] gets (received, total) bytes. Cancelling
  /// [cancelToken] (pause) throws [PackException] `cancelled`; any failure
  /// throws a [PackException] and leaves the device unchanged.
  Future<LanguagePack> download(
    PackListing listing, {
    void Function(int received, int total)? onProgress,
    PackCancelToken? cancelToken,
  }) async {
    if (listing.isBundled) return load(listing.id);
    final url = listing.url;
    if (url == null) throw const PackException(PackErrorKind.unavailable);
    final expected = listing.sha256;
    if (expected == null) throw const PackException(PackErrorKind.invalid, 'index entry has no sha256');

    final List<int> bytes;
    if (url.startsWith('asset:')) {
      // A pack file shipped inside the app (the offline sample "server").
      try {
        final data = await _bundle.load(url.substring('asset:'.length));
        bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } catch (e) {
        throw PackException(PackErrorKind.unavailable, '$e');
      }
      if (cancelToken?.isCancelled ?? false) throw const PackException(PackErrorKind.cancelled);
      onProgress?.call(bytes.length, bytes.length);
    } else {
      final uri = Uri.tryParse(url);
      if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
        throw PackException(PackErrorKind.unavailable, 'unsupported url $url');
      }
      if (!await _online()) throw const PackException(PackErrorKind.offline);
      try {
        bytes = await _downloader.fetchBytes(
          url,
          maxBytes: maxDownloadBytes,
          cancelToken: cancelToken,
          onProgress: (received, total) => onProgress?.call(received, total > 0 ? total : listing.sizeBytes),
        );
      } on PackException {
        rethrow;
      } catch (e) {
        throw PackException(PackErrorKind.network, '$e');
      }
    }

    if (bytes.length > maxDownloadBytes) throw const PackException(PackErrorKind.tooLarge);
    if (sha256.convert(bytes).toString() != expected) throw const PackException(PackErrorKind.checksum);

    final LanguagePack pack;
    try {
      pack = PackValidator.parse(utf8.decode(bytes));
    } on FormatException catch (e) {
      throw PackException(PackErrorKind.invalid, e.message);
    }
    if (pack.meta.id != listing.id) {
      throw PackException(PackErrorKind.invalid, 'file is pack "${pack.meta.id}", index says "${listing.id}"');
    }
    try {
      await files.write(_packFile(listing.id), bytes);
    } catch (_) {
      // Caching is a convenience; the store copy is what the app learns from.
    }
    _loaded.remove(listing.id);
    return _loaded[listing.id] = await _persist(_withoutClips(pack), store?.packMeta(listing.id), force: true);
  }

  /// Clips for downloaded packs are not fetched yet, so drop clip paths (the
  /// resolver goes straight to on-device / online voices).
  static LanguagePack _withoutClips(LanguagePack p) =>
      LanguagePack(meta: p.meta.copyWith(audioIncluded: false), cards: [for (final c in p.cards) c.withoutClip()]);

  // ------------------------------------------------------------------ import

  /// Parses a learner's Mozhi-JSON deck and stores it. Throws
  /// [FormatException] on bad input (nothing is stored).
  Future<LanguagePack> import(String jsonText) async => importPack(PackValidator.parse(jsonText));

  /// Stores a learner-made deck (from JSON or an Anki/CSV table). Its cards
  /// have no clips and are `enhances` audio → on-device TTS, never `needs`.
  /// The id of a Mozhi store pack can't be reused (that would overwrite it).
  Future<LanguagePack> importPack(LanguagePack pack) async {
    final id = pack.meta.id;
    final reserved = (await bundledIndex()).byId(id) ?? _index?.byId(id);
    if (reserved != null) {
      throw FormatException('"$id" is the id of the ${reserved.name} pack in the store — give your deck its own id');
    }
    final imported = LanguagePack(
      meta: pack.meta.copyWith(
        cardCount: pack.cards.length,
        audioIncluded: false,
        license: pack.meta.license.isEmpty ? 'Your own deck' : null,
      ),
      cards: [for (final c in pack.cards) c.asImported(packId: id)],
    );
    _loaded.remove(id);
    return _loaded[id] = await _persist(imported, null, force: true);
  }

  /// Parse a pack from JSON text without storing it. Throws [FormatException] on bad input.
  LanguagePack parse(String jsonText) => PackValidator.parse(jsonText);

  /// A free id for a new custom deck named [name] (`my-<slug>`, `-2`, …).
  String customIdFor(String name) {
    var slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    if (slug.isEmpty) slug = 'deck';
    if (slug.length > 40) slug = slug.substring(0, 40);
    final base = 'my-$slug';
    var id = base;
    for (var n = 2; store?.packMeta(id) != null; n++) {
      id = '$base-$n';
    }
    return id;
  }

  // ------------------------------------------------------------------ remove

  /// Uninstalls a downloaded or imported pack: its cards and cached file go;
  /// its FSRS state is archived so reinstalling restores it. Review history
  /// and XP are kept. Bundled packs can't be removed.
  Future<void> remove(String packId) async {
    final listing = (await bundledIndex()).byId(packId);
    if (listing != null && listing.isBundled) throw const PackException(PackErrorKind.builtIn);
    final s = store;
    if (s != null) {
      await _archiveProgress(s, packId);
      await s.removePack(packId);
    }
    _loaded.remove(packId);
    await files.delete(_packFile(packId));
  }

  // ------------------------------------------------------------------ internals

  static String _packFile(String id) => '$id.json';
  static String _archiveKey(String id) => 'archive:pack:$id';

  Future<LanguagePack> _persist(LanguagePack pack, PackMeta? storedMeta, {bool force = false}) async {
    final s = store;
    if (s == null) return pack;
    if (force || storedMeta == null || storedMeta.version != pack.meta.version || s.cards(pack.meta.id).isEmpty) {
      await s.importPack(pack);
      await _restoreProgress(s, pack.meta.id);
    }
    return LanguagePack(meta: s.packMeta(pack.meta.id) ?? pack.meta, cards: s.cards(pack.meta.id));
  }

  static Future<void> _archiveProgress(LearningRepository s, String packId) async {
    final prefix = '$packId:';
    final states = {
      for (final e in s.memoryStates().entries)
        if (e.key.startsWith(prefix)) e.key: e.value.toJson(),
    };
    if (states.isNotEmpty) await s.putSetting(_archiveKey(packId), jsonEncode(states));
  }

  static Future<void> _restoreProgress(LearningRepository s, String packId) async {
    final raw = s.setting(_archiveKey(packId));
    if (raw == null) return;
    try {
      final saved = (jsonDecode(raw) as Map).cast<String, dynamic>();
      final keys = {for (final c in s.cards(packId)) c.key};
      final current = s.memoryStates();
      for (final MapEntry(:key, :value) in saved.entries) {
        if (keys.contains(key) && !current.containsKey(key)) {
          await s.saveMemoryState(key, MemoryState.fromJson((value as Map).cast<String, dynamic>()));
        }
      }
    } catch (_) {
      // A corrupt archive never blocks an install.
    }
    await s.putSetting(_archiveKey(packId), null);
  }
}
