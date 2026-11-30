import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../db/isar_models.dart';
import '../models/deck_progress.dart';
import '../models/exercise.dart';
import '../models/flashcard.dart';
import '../models/language_pack.dart';
import '../models/review_log.dart';
import '../srs/fsrs.dart';
import 'learning_repository.dart';

/// On-device [LearningRepository] backed by Isar (the maintained
/// `isar_community` fork). Fully offline.
class IsarLearningRepository implements LearningRepository {
  IsarLearningRepository(this.isar);

  final Isar isar;

  static const schemas = [FlashcardRecordSchema, ReviewLogRecordSchema, DeckProgressRecordSchema, SettingRecordSchema];

  /// Opens (or creates) the database. [directory] defaults to the app-support
  /// directory; tests pass a temp dir.
  static Future<IsarLearningRepository> open({String? directory, String name = 'mozhi'}) async {
    final existing = Isar.getInstance(name);
    if (existing != null) return IsarLearningRepository(existing);
    final dir = directory ?? (await getApplicationSupportDirectory()).path;
    final isar = await Isar.open(schemas, directory: dir, name: name, inspector: false);
    return IsarLearningRepository(isar);
  }

  Future<void> close() => isar.close();

  static const _packPrefix = 'pack:';

  // ---------------------------------------------------------------- packs

  @override
  Future<void> importPack(LanguagePack pack) async {
    final ids = [for (final c in pack.cards) fastHash(c.key)];
    await isar.writeTxn(() async {
      final existing = await isar.flashcards.getAll(ids);
      final records = <FlashcardRecord>[
        for (var i = 0; i < pack.cards.length; i++) _cardRecord(pack.cards[i], keepStateOf: existing[i]),
      ];
      await isar.flashcards.putAll(records);
      await isar.settings.put(
        SettingRecord()
          ..key = '$_packPrefix${pack.meta.id}'
          ..value = jsonEncode(pack.meta.toJson()),
      );
    });
  }

  @override
  Future<void> removePack(String packId) => isar.writeTxn(() async {
    await isar.flashcards.where().packIdEqualToAnyCardId(packId).deleteAll();
    await isar.settings.delete(fastHash('$_packPrefix$packId'));
  });

  @override
  PackMeta? packMeta(String packId) {
    final raw = setting('$_packPrefix$packId');
    return raw == null ? null : PackMeta.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  List<PackMeta> installedPacks() => [
    for (final r in isar.settings.filter().keyStartsWith(_packPrefix).findAllSync())
      PackMeta.fromJson(jsonDecode(r.value) as Map<String, dynamic>),
  ];

  @override
  List<Flashcard> cards(String packId) =>
      isar.flashcards.where().packIdEqualToAnyCardId(packId).findAllSync().map(_toCard).toList(growable: false);

  @override
  List<Flashcard> cardsInCategory(String packId, String category) => isar.flashcards
      .where()
      .categoryEqualTo(category)
      .filter()
      .packIdEqualTo(packId)
      .sortByCardId()
      .findAllSync()
      .map(_toCard)
      .toList(growable: false);

  @override
  List<Flashcard> cardsWithTag(String packId, String tag) => isar.flashcards
      .where()
      .tagsElementEqualTo(tag)
      .filter()
      .packIdEqualTo(packId)
      .sortByCardId()
      .findAllSync()
      .map(_toCard)
      .toList(growable: false);

  // ---------------------------------------------------------------- memory state

  @override
  Map<String, MemoryState> memoryStates() => {
    for (final r in isar.flashcards.filter().not().phaseEqualTo(CardPhase.fresh).findAllSync()) r.key: _toState(r),
  };

  @override
  Future<void> saveMemoryState(String cardKey, MemoryState state) => isar.writeTxn(() async {
    final r = await isar.flashcards.get(fastHash(cardKey));
    if (r == null) throw StateError('Card $cardKey is not imported; import its pack first');
    await isar.flashcards.put(
      r
        ..phase = state.phase
        ..stability = state.stability
        ..srsDifficulty = state.difficulty
        ..due = state.due
        ..lastReview = state.lastReview
        ..reps = state.reps
        ..lapses = state.lapses,
    );
  });

  // ---------------------------------------------------------------- review log

  @override
  Future<ReviewLog> addReviewLog(ReviewLog log) async {
    final r = ReviewLogRecord()
      ..cardKey = log.cardKey
      ..packId = log.packId
      ..rating = log.rating
      ..reviewedAt = log.reviewedAt
      ..elapsedDays = log.elapsedDays
      ..scheduledDays = log.scheduledDays
      ..phaseBefore = log.phaseBefore
      ..phaseAfter = log.phaseAfter
      ..stabilityBefore = log.stabilityBefore
      ..stabilityAfter = log.stabilityAfter
      ..difficultyAfter = log.difficultyAfter;
    final id = await isar.writeTxn(() => isar.reviewLogs.put(r));
    return log.withId(id);
  }

  @override
  List<ReviewLog> reviewLogs({String? cardKey, String? packId}) {
    final List<ReviewLogRecord> records;
    if (cardKey != null) {
      records = isar.reviewLogs.where().cardKeyEqualTo(cardKey).findAllSync();
    } else if (packId != null) {
      records = isar.reviewLogs.where().packIdEqualTo(packId).findAllSync();
    } else {
      records = isar.reviewLogs.where().findAllSync();
    }
    return [
      for (final r in records)
        if (packId == null || r.packId == packId)
          ReviewLog(
            id: r.id,
            cardKey: r.cardKey,
            packId: r.packId,
            rating: r.rating,
            reviewedAt: r.reviewedAt,
            elapsedDays: r.elapsedDays,
            scheduledDays: r.scheduledDays,
            phaseBefore: r.phaseBefore,
            phaseAfter: r.phaseAfter,
            stabilityBefore: r.stabilityBefore,
            stabilityAfter: r.stabilityAfter,
            difficultyAfter: r.difficultyAfter,
          ),
    ];
  }

  // ---------------------------------------------------------------- deck progress

  @override
  DeckProgress deckProgress(String packId) {
    final r = isar.deckProgress.getSync(fastHash(packId));
    return r == null ? DeckProgress(packId: packId) : _toProgress(r);
  }

  @override
  List<DeckProgress> allDeckProgress() =>
      isar.deckProgress.where().findAllSync().map(_toProgress).toList(growable: false);

  @override
  Future<void> saveDeckProgress(DeckProgress p) => isar.writeTxn(
    () => isar.deckProgress.put(
      DeckProgressRecord()
        ..packId = p.packId
        ..xp = p.xp
        ..day = p.day
        ..todayCount = p.todayCount
        ..todayNew = p.todayNew
        ..totalReviews = p.totalReviews
        ..spokenCount = p.spokenCount,
    ),
  );

  // ---------------------------------------------------------------- settings

  @override
  String? setting(String key) => isar.settings.getSync(fastHash(key))?.value;

  @override
  Map<String, String> allSettings() => {for (final r in isar.settings.where().findAllSync()) r.key: r.value};

  @override
  Future<void> putSetting(String key, String? value) => putSettings({key: value});

  @override
  Future<void> putSettings(Map<String, String?> values) => isar.writeTxn(() async {
    for (final MapEntry(:key, :value) in values.entries) {
      if (value == null) {
        await isar.settings.delete(fastHash(key));
      } else {
        await isar.settings.put(
          SettingRecord()
            ..key = key
            ..value = value,
        );
      }
    }
  });

  // ---------------------------------------------------------------- mapping

  static FlashcardRecord _cardRecord(Flashcard c, {FlashcardRecord? keepStateOf}) {
    final r = FlashcardRecord()
      ..key = c.key
      ..packId = c.packId
      ..cardId = c.id
      ..category = c.category
      ..front = c.front
      ..roman = c.roman
      ..meaningsJson = jsonEncode(c.meanings)
      ..freqRank = c.freqRank
      ..note = c.note
      ..audioPath = c.audioPath
      ..audioMode = c.audioMode
      ..examplesJson = jsonEncode([for (final e in c.examples) e.toJson()])
      ..difficulty = c.difficulty
      ..tags = List.of(c.tags)
      ..silentVariant = c.silentVariant?.name;
    final old = keepStateOf;
    if (old != null) {
      r
        ..phase = old.phase
        ..stability = old.stability
        ..srsDifficulty = old.srsDifficulty
        ..due = old.due
        ..lastReview = old.lastReview
        ..reps = old.reps
        ..lapses = old.lapses;
    }
    return r;
  }

  static Flashcard _toCard(FlashcardRecord r) => Flashcard(
    id: r.cardId,
    packId: r.packId,
    category: r.category,
    front: r.front,
    roman: r.roman,
    meanings: (jsonDecode(r.meaningsJson) as Map).map((k, v) => MapEntry(k as String, v.toString())),
    freqRank: r.freqRank,
    note: r.note,
    audioPath: r.audioPath,
    audioMode: r.audioMode,
    examples: [
      for (final e in jsonDecode(r.examplesJson) as List) Example.fromJson((e as Map).cast<String, dynamic>()),
    ],
    difficulty: r.difficulty,
    tags: List.unmodifiable(r.tags),
    silentVariant: ExerciseType.values.asNameMap()[r.silentVariant],
  );

  static MemoryState _toState(FlashcardRecord r) => MemoryState(
    phase: r.phase,
    stability: r.stability,
    difficulty: r.srsDifficulty,
    due: r.due,
    lastReview: r.lastReview,
    reps: r.reps,
    lapses: r.lapses,
  );

  static DeckProgress _toProgress(DeckProgressRecord r) => DeckProgress(
    packId: r.packId,
    xp: r.xp,
    day: r.day,
    todayCount: r.todayCount,
    todayNew: r.todayNew,
    totalReviews: r.totalReviews,
    spokenCount: r.spokenCount,
  );
}
