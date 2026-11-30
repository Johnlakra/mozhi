import 'package:flutter/foundation.dart';

import 'flashcard.dart';

@immutable
class PackMeta {
  const PackMeta({
    required this.id,
    required this.name,
    required this.targetLang,
    required this.script,
    required this.baseLangs,
    required this.version,
    required this.cardCount,
    this.sizeMB = 0,
    this.audioIncluded = false,
    this.license = '',
  });

  final String id;
  final String name;

  /// BCP-47-ish language code of what's being learned, e.g. "ml".
  final String targetLang;
  final String script;
  final List<String> baseLangs;
  final String version;
  final int cardCount;
  final double sizeMB;
  final bool audioIncluded;
  final String license;

  /// Locale code for TTS engines (Sarvam / flutter_tts), e.g. "ml-IN".
  String get ttsLocale => switch (targetLang) {
    'ml' => 'ml-IN',
    'hi' => 'hi-IN',
    'pa' => 'pa-IN',
    'ta' => 'ta-IN',
    'te' => 'te-IN',
    'kn' => 'kn-IN',
    'bn' => 'bn-IN',
    'mr' => 'mr-IN',
    'gu' => 'gu-IN',
    'es' => 'es-ES',
    'fr' => 'fr-FR',
    _ => targetLang,
  };

  factory PackMeta.fromJson(Map<String, dynamic> json) => PackMeta(
    id: json['id'] as String,
    name: json['name'] as String,
    targetLang: json['targetLang'] as String,
    script: (json['script'] ?? '') as String,
    baseLangs: ((json['baseLangs'] as List?) ?? const ['en']).map((e) => e.toString()).toList(),
    version: (json['version'] ?? '1.0.0') as String,
    cardCount: (json['cardCount'] as num?)?.toInt() ?? 0,
    sizeMB: (json['sizeMB'] as num?)?.toDouble() ?? 0,
    audioIncluded: (json['audioIncluded'] as bool?) ?? false,
    license: (json['license'] ?? '') as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'targetLang': targetLang,
    'script': script,
    'baseLangs': baseLangs,
    'version': version,
    'cardCount': cardCount,
    'sizeMB': sizeMB,
    'audioIncluded': audioIncluded,
    'license': license,
  };
}

@immutable
class LanguagePack {
  const LanguagePack({required this.meta, required this.cards});

  final PackMeta meta;
  final List<Flashcard> cards;

  factory LanguagePack.fromJson(Map<String, dynamic> json) {
    final meta = PackMeta.fromJson((json['pack'] as Map).cast<String, dynamic>());
    final cards = ((json['cards'] as List?) ?? const [])
        .map((c) => Flashcard.fromJson((c as Map).cast<String, dynamic>(), packId: meta.id))
        .toList(growable: false);
    return LanguagePack(meta: meta, cards: cards);
  }

  List<String> get categories {
    final seen = <String>{};
    return [
      for (final c in cards)
        if (seen.add(c.category)) c.category,
    ];
  }

  List<Flashcard> inCategory(String category) => cards.where((c) => c.category == category).toList(growable: false);

  List<Flashcard> withTag(String tag) => cards.where((c) => c.tags.contains(tag)).toList(growable: false);
}
