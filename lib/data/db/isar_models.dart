// Isar collections for the learning engine. These are storage records only;
// the rest of the app works with the immutable domain models in
// `lib/data/models/` and never imports this file.
//
// Regenerate `isar_models.g.dart` after editing:
//   dart run build_runner build --delete-conflicting-outputs
import 'package:isar_community/isar.dart';

import '../models/flashcard.dart';
import '../srs/fsrs.dart';

part 'isar_models.g.dart';

/// FNV-1a 64-bit — Isar's recommended way to derive an [Id] from a string key.
int fastHash(String string) {
  var hash = 0xcbf29ce484222325;
  var i = 0;
  while (i < string.length) {
    final codeUnit = string.codeUnitAt(i++);
    hash ^= codeUnit >> 8;
    hash *= 0x100000001b3;
    hash ^= codeUnit & 0xFF;
    hash *= 0x100000001b3;
  }
  return hash;
}

/// One pack card plus its FSRS memory state (collection `Flashcard`).
@Collection(accessor: 'flashcards')
@Name('Flashcard')
class FlashcardRecord {
  Id get isarId => fastHash(key);

  /// `packId:cardId` — see [Flashcard.key].
  late String key;

  @Index(composite: [CompositeIndex('cardId')])
  late String packId;
  late int cardId;

  @Index()
  late String category;
  late String front;
  String roman = '';

  /// `{"en": "...", "hi": "..."}` — Isar has no map type.
  String meaningsJson = '{}';
  int freqRank = 9999;
  String note = '';
  String? audioPath;

  @Enumerated(EnumType.name)
  AudioMode audioMode = AudioMode.enhances;

  /// `[{"target": "...", "en": "..."}]`
  String examplesJson = '[]';
  int difficulty = 1;

  @Index(type: IndexType.value)
  List<String> tags = [];

  /// [ExerciseType] name, if the card declares a silent variant.
  String? silentVariant;

  // ---- FSRS memory state ----
  @Enumerated(EnumType.name)
  CardPhase phase = CardPhase.fresh;
  double stability = 0;
  double srsDifficulty = 0;

  @Index()
  DateTime? due;
  DateTime? lastReview;
  int reps = 0;
  int lapses = 0;
}

/// Append-only review history (collection `ReviewLog`).
@Collection(accessor: 'reviewLogs')
@Name('ReviewLog')
class ReviewLogRecord {
  Id id = Isar.autoIncrement;

  @Index()
  late String cardKey;

  @Index()
  late String packId;

  @Enumerated(EnumType.name)
  Rating rating = Rating.good;

  @Index()
  late DateTime reviewedAt;
  double elapsedDays = 0;
  double scheduledDays = 0;

  @Enumerated(EnumType.name)
  CardPhase phaseBefore = CardPhase.fresh;

  @Enumerated(EnumType.name)
  CardPhase phaseAfter = CardPhase.fresh;
  double stabilityBefore = 0;
  double stabilityAfter = 0;
  double difficultyAfter = 0;
}

/// Per-pack counters (collection `DeckProgress`).
@Collection(accessor: 'deckProgress')
@Name('DeckProgress')
class DeckProgressRecord {
  Id get isarId => fastHash(packId);

  late String packId;
  int xp = 0;
  String? day;
  int todayCount = 0;
  int todayNew = 0;
  int totalReviews = 0;
  int spokenCount = 0;
}

/// Key/value settings and small app state (collection `Setting`).
@Collection(accessor: 'settings')
@Name('Setting')
class SettingRecord {
  Id get isarId => fastHash(key);

  late String key;
  late String value;
}
