import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../models/language_pack.dart';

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

/// Loads packs. Today: bundled JSON assets. Phase 6 adds download + import.
class PackRepository {
  PackRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<String, LanguagePack> _loaded = {};

  List<PackListing> get catalog => packCatalog;

  Future<LanguagePack> load(String packId) async {
    final cached = _loaded[packId];
    if (cached != null) return cached;
    final listing = packCatalog.firstWhere(
      (p) => p.id == packId,
      orElse: () => throw StateError('Unknown pack $packId'),
    );
    if (!listing.isBundled) {
      throw StateError('Pack $packId is not downloaded yet');
    }
    final raw = await _bundle.loadString(listing.bundledAsset!);
    final pack = LanguagePack.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _loaded[packId] = pack;
    return pack;
  }

  /// Parse a pack from JSON text (import path). Throws [FormatException] on bad input.
  LanguagePack parse(String jsonText) {
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map<String, dynamic> || decoded['pack'] == null || decoded['cards'] is! List) {
      throw const FormatException('Not a Mozhi pack: expected {pack:{…}, cards:[…]}');
    }
    final pack = LanguagePack.fromJson(decoded);
    _loaded[pack.meta.id] = pack;
    return pack;
  }
}
