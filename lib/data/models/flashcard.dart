import 'package:flutter/foundation.dart';

import 'exercise.dart';

/// How much an exercise depends on audio. This is what keeps voice optional:
/// the review queue never serves a [needs] item when audio is unavailable.
enum AudioMode {
  /// The exercise cannot work without audio (e.g. "type what you hear").
  needs,

  /// Audio helps, but the card is fully usable silently (most flashcards).
  enhances,

  /// No audio involved (e.g. script tracing).
  ignores;

  static AudioMode parse(String? value) => switch (value) {
    'needs' => AudioMode.needs,
    'ignores' => AudioMode.ignores,
    _ => AudioMode.enhances,
  };
}

@immutable
class Example {
  const Example({required this.target, required this.en});

  final String target;
  final String en;

  factory Example.fromJson(Map<String, dynamic> json) =>
      Example(target: (json['ml'] ?? json['target'] ?? '') as String, en: (json['en'] ?? '') as String);

  Map<String, dynamic> toJson() => {'target': target, 'en': en};
}

/// One learnable item from a language pack.
@immutable
class Flashcard {
  const Flashcard({
    required this.id,
    required this.packId,
    required this.category,
    required this.front,
    required this.roman,
    required this.meanings,
    this.freqRank = 9999,
    this.note = '',
    this.audioPath,
    this.audioMode = AudioMode.enhances,
    this.examples = const [],
    this.difficulty = 1,
    this.tags = const [],
    this.silentVariant,
  });

  final int id;
  final String packId;
  final String category;

  /// Target-language text shown on the card front (e.g. Malayalam script).
  final String front;

  /// Romanized pronunciation aid.
  final String roman;

  /// Meaning per base language code: {'en': ..., 'hi': ..., 'pa': ...}.
  final Map<String, String> meanings;

  /// Lower = more useful. New cards are introduced in this order.
  final int freqRank;
  final String note;

  /// Bundled clip path, if the pack ships one. Null → fall back to TTS.
  final String? audioPath;
  final AudioMode audioMode;
  final List<Example> examples;
  final int difficulty;
  final List<String> tags;

  /// For `needs`-audio cards: the reading/recall exercise to serve instead when
  /// voice is off (pack field `silentVariant`, e.g. `"reading"`). Null means the
  /// card has no silent form and is skipped while audio is unavailable.
  final ExerciseType? silentVariant;

  /// Stable key across packs.
  String get key => '$packId:$id';

  String meaning(String lang) => meanings[lang] ?? meanings['en'] ?? '';

  bool get isGrammar => category.toLowerCase() == 'grammar';

  factory Flashcard.fromJson(Map<String, dynamic> json, {required String packId}) {
    final rawMeanings = (json['meanings'] as Map?)?.cast<String, dynamic>() ?? const {};
    return Flashcard(
      id: (json['id'] as num).toInt(),
      packId: packId,
      category: (json['category'] ?? 'General') as String,
      front: json['front'] as String,
      roman: (json['roman'] ?? '') as String,
      meanings: rawMeanings.map((k, v) => MapEntry(k, v.toString())),
      freqRank: (json['freqRank'] as num?)?.toInt() ?? 9999,
      note: (json['note'] ?? '') as String,
      audioPath: json['audio'] as String?,
      audioMode: AudioMode.parse(json['audioMode'] as String?),
      examples: ((json['examples'] as List?) ?? const [])
          .map((e) => Example.fromJson((e as Map).cast<String, dynamic>()))
          .toList(growable: false),
      difficulty: (json['difficulty'] as num?)?.toInt() ?? 1,
      tags: ((json['tags'] as List?) ?? const []).map((e) => e.toString()).toList(growable: false),
      silentVariant: ExerciseType.parseSilent(json['silentVariant'] as String?),
    );
  }

  Flashcard _with({String? packId, String? audioPath, required AudioMode audioMode, ExerciseType? silentVariant}) =>
      Flashcard(
        id: id,
        packId: packId ?? this.packId,
        category: category,
        front: front,
        roman: roman,
        meanings: meanings,
        freqRank: freqRank,
        note: note,
        audioPath: audioPath,
        audioMode: audioMode,
        examples: examples,
        difficulty: difficulty,
        tags: tags,
        silentVariant: silentVariant,
      );

  /// The same card with no clip path (its pack ships no clips on this device).
  /// The audio mode is kept: the voice-aware queue still swaps `needs` cards.
  Flashcard withoutClip() => _with(audioMode: audioMode, silentVariant: silentVariant);

  /// A learner-imported card: no clips, so audio only *enhances* it via the
  /// on-device voice — never `needs`, so it is always learnable silently.
  Flashcard asImported({String? packId}) => _with(packId: packId, audioMode: AudioMode.enhances);

  /// Pack-schema JSON (inverse of [Flashcard.fromJson]; `packId` lives on the pack).
  Map<String, dynamic> toJson() => {
    'id': id,
    'freqRank': freqRank,
    'category': category,
    'front': front,
    'roman': roman,
    'meanings': meanings,
    if (note.isNotEmpty) 'note': note,
    if (audioPath != null) 'audio': audioPath,
    'audioMode': audioMode.name,
    if (examples.isNotEmpty) 'examples': [for (final e in examples) e.toJson()],
    'difficulty': difficulty,
    'tags': tags,
    if (silentVariant != null) 'silentVariant': silentVariant!.name,
  };

  @override
  bool operator ==(Object other) => other is Flashcard && other.key == key;

  @override
  int get hashCode => key.hashCode;
}
