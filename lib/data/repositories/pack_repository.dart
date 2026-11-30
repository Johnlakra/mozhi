import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/language_pack.dart';
import 'learning_repository.dart';

/// Catalog entry for the language store. Bundled packs ship in assets;
/// downloadable ones get a remote URL in Phase 6 (@mozhi-language-packs).
class PackListing {
  const PackListing({
    required this.id,
    required this.name,
    required this.targetLang,
    required this.glyph,
    required this.words,
    required this.sizeMB,
    this.bundledAsset,
    this.remoteUrl,
    this.hasAudio = false,
  });

  final String id;
  final String name;
  final String targetLang;
  final String glyph;
  final int words;
  final double sizeMB;
  final String? bundledAsset;
  final String? remoteUrl;
  final bool hasAudio;

  bool get isBundled => bundledAsset != null;
}

const packCatalog = <PackListing>[
  PackListing(
    id: 'ml-core',
    name: 'Malayalam',
    targetLang: 'ml',
    glyph: 'മ',
    words: 247,
    sizeMB: 0.3,
    bundledAsset: 'assets/packs/ml-core.json',
  ),
  PackListing(id: 'hi-core', name: 'Hindi', targetLang: 'hi', glyph: 'ह', words: 1000, sizeMB: 14, hasAudio: true),
  PackListing(id: 'ta-core', name: 'Tamil', targetLang: 'ta', glyph: 'த', words: 1000, sizeMB: 16, hasAudio: true),
  PackListing(id: 'es-core', name: 'Spanish', targetLang: 'es', glyph: 'Ñ', words: 1000, sizeMB: 11),
  PackListing(id: 'fr-core', name: 'French', targetLang: 'fr', glyph: 'Ç', words: 1000, sizeMB: 11),
];

/// Loads packs and imports them into the learner's [LearningRepository].
///
/// Bundled packs are read from assets and (re-)imported whenever the stored
/// copy is missing or has a different version; card content is refreshed while
/// FSRS progress is preserved. Packs that only exist in the store (imported or,
/// from Phase 6, downloaded) load straight from it — fully offline.
class PackRepository {
  PackRepository({AssetBundle? bundle, this.store}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Where imported cards live. Null → parse-only (no persistence).
  final LearningRepository? store;
  final Map<String, LanguagePack> _loaded = {};

  List<PackListing> get catalog => packCatalog;

  Future<LanguagePack> load(String packId) async {
    final cached = _loaded[packId];
    if (cached != null) return cached;
    final listing = packCatalog.where((p) => p.id == packId).firstOrNull;
    final storedMeta = store?.packMeta(packId);

    if (listing == null || !listing.isBundled) {
      if (storedMeta != null) return _loaded[packId] = LanguagePack(meta: storedMeta, cards: store!.cards(packId));
      throw StateError(listing == null ? 'Unknown pack $packId' : 'Pack $packId is not downloaded yet');
    }

    final raw = await _bundle.loadString(listing.bundledAsset!);
    final pack = LanguagePack.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return _loaded[packId] = await _persist(pack, storedMeta);
  }

  /// Parse a pack from JSON text (import path) and store it.
  /// Throws [FormatException] on bad input.
  Future<LanguagePack> import(String jsonText) async {
    final pack = parse(jsonText);
    return _loaded[pack.meta.id] = await _persist(pack, null, force: true);
  }

  /// Parse a pack from JSON text without storing it. Throws [FormatException] on bad input.
  LanguagePack parse(String jsonText) {
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map<String, dynamic> || decoded['pack'] is! Map || decoded['cards'] is! List) {
      throw const FormatException('Not a Mozhi pack: expected {pack:{…}, cards:[…]}');
    }
    try {
      return LanguagePack.fromJson(decoded);
    } on TypeError catch (e) {
      throw FormatException('Malformed Mozhi pack: $e');
    }
  }

  Future<LanguagePack> _persist(LanguagePack pack, PackMeta? storedMeta, {bool force = false}) async {
    final s = store;
    if (s == null) return pack;
    if (force || storedMeta == null || storedMeta.version != pack.meta.version || s.cards(pack.meta.id).isEmpty) {
      await s.importPack(pack);
    }
    return LanguagePack(meta: pack.meta, cards: s.cards(pack.meta.id));
  }
}
