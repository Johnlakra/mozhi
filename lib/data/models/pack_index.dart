import 'package:flutter/foundation.dart';

/// One entry in the language store, read from a pack index
/// (`assets/packs/index.json`, or a remote copy at `PACK_INDEX_URL`).
///
/// A listing is one of:
/// - **bundled** ([bundledAsset]) — ships inside the app, always installed;
/// - **downloadable** ([url] + [sha256]) — fetched, verified and cached;
///   `asset:` URLs point at a copy inside the app so the path works offline;
/// - **coming soon** — neither; shown in the store but not yet available.
@immutable
class PackListing {
  const PackListing({
    required this.id,
    required this.name,
    required this.targetLang,
    required this.glyph,
    required this.words,
    this.title,
    this.sizeBytes = 0,
    this.version,
    this.license = '',
    this.attribution = '',
    this.bundledAsset,
    this.url,
    this.sha256,
    this.hasAudio = false,
    this.custom = false,
  });

  final String id;

  /// Language name for the store ("Hindi").
  final String name;

  /// Pack title ("Hindi · Starter"), if different from [name].
  final String? title;
  final String targetLang;
  final String glyph;
  final int words;
  final int sizeBytes;
  final String? version;
  final String license;
  final String attribution;
  final String? bundledAsset;
  final String? url;

  /// Lower-case hex sha256 of the file at [url]. Downloads are rejected
  /// unless the bytes match.
  final String? sha256;
  final bool hasAudio;

  /// A deck the learner imported on this device (not in any index).
  final bool custom;

  bool get isBundled => bundledAsset != null;
  bool get isDownloadable => !isBundled && url != null;
  bool get comingSoon => !isBundled && url == null && !custom;
  double get sizeMB => sizeBytes / (1024 * 1024);

  /// "92 KB", "1.4 MB", or "–" when unknown.
  String get sizeLabel {
    if (sizeBytes <= 0) return '–';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).ceil()} KB';
    return '${sizeMB.toStringAsFixed(1)} MB';
  }

  /// Parses an index entry. Relative http(s) [url]s resolve against [base]
  /// (the index's own URL). Throws [FormatException] on a malformed entry.
  factory PackListing.fromJson(Map<String, dynamic> json, {Uri? base}) {
    String req(String k) {
      final v = json[k];
      if (v is! String || v.trim().isEmpty) throw FormatException('Pack index entry is missing "$k"');
      return v;
    }

    String? opt(String k) => json[k] is String && (json[k] as String).isNotEmpty ? json[k] as String : null;
    var url = opt('url');
    if (url != null && base != null && !url.startsWith('asset:') && !Uri.parse(url).hasScheme) {
      url = base.resolve(url).toString();
    }
    final sha = opt('sha256')?.toLowerCase();
    if (sha != null && !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha)) {
      throw FormatException('Pack index entry ${json['id']} has a malformed sha256');
    }
    final name = req('name');
    return PackListing(
      id: req('id'),
      name: name,
      title: opt('title'),
      targetLang: req('targetLang'),
      glyph: opt('glyph') ?? String.fromCharCode(name.runes.first),
      words: (json['words'] as num?)?.toInt() ?? 0,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      version: opt('version'),
      license: opt('license') ?? '',
      attribution: opt('attribution') ?? '',
      bundledAsset: opt('bundled'),
      url: url,
      sha256: sha,
      hasAudio: json['audioIncluded'] == true,
    );
  }
}

/// Where a [PackIndex] came from.
enum PackIndexSource {
  /// Fresh from `PACK_INDEX_URL`.
  remote,

  /// The last remote index we saw (offline or the server failed).
  cached,

  /// The copy shipped in the app.
  bundled,
}

@immutable
class PackIndex {
  const PackIndex(this.packs, {required this.source});

  final List<PackListing> packs;
  final PackIndexSource source;

  PackListing? byId(String id) => packs.where((p) => p.id == id).firstOrNull;

  /// Parses `{"version": 1, "packs": [ … ]}`. Malformed entries are skipped
  /// (one bad row never hides the whole store); a malformed document throws
  /// [FormatException].
  static List<PackListing> parse(Object? decoded, {Uri? base}) {
    if (decoded is! Map || decoded['packs'] is! List) {
      throw const FormatException('Not a pack index: expected {"packs": [ … ]}');
    }
    final out = <PackListing>[];
    final seen = <String>{};
    for (final e in decoded['packs'] as List) {
      if (e is! Map) continue;
      try {
        final l = PackListing.fromJson(e.cast<String, dynamic>(), base: base);
        if (seen.add(l.id)) out.add(l);
      } on FormatException {
        // skip the bad row
      } on TypeError {
        // skip the bad row
      }
    }
    return out;
  }

  /// The pack that always ships with the app — used if even the bundled index
  /// can't be read, so the store and onboarding are never empty.
  static const builtIn = PackListing(
    id: 'ml-core',
    name: 'Malayalam',
    title: 'Malayalam · Core',
    targetLang: 'ml',
    glyph: 'മ',
    words: 247,
    sizeBytes: 92422,
    license: 'CC-BY-SA-4.0',
    bundledAsset: 'assets/packs/ml-core.json',
  );
}
