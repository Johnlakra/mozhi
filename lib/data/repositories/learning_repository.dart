import '../models/deck_progress.dart';
import '../models/flashcard.dart';
import '../models/language_pack.dart';
import '../models/review_log.dart';
import '../srs/fsrs.dart';

/// Everything the learning engine persists: imported cards (with their FSRS
/// memory state), the review log, per-deck progress, and key/value settings.
///
/// Reads are synchronous (served from the local DB or memory) so notifiers can
/// build state without loading spinners; writes are async. Two implementations:
/// - `IsarLearningRepository` — the app's on-device store (Isar).
/// - `InMemoryLearningRepository` — tests and previews; no native code.
///
/// Nothing here touches the network, audio or the microphone.
abstract interface class LearningRepository {
  // ---- packs & cards ----

  /// Upserts every card in [pack] and records its metadata. Card *content* is
  /// replaced, but existing FSRS memory state is preserved, so re-importing a
  /// newer pack version never wipes the learner's progress.
  Future<void> importPack(LanguagePack pack);

  /// Deletes a pack's cards (with their FSRS state) and metadata. Review logs
  /// and deck progress are kept. Callers archive state first if it should
  /// survive a reinstall (see `PackRepository.remove`).
  Future<void> removePack(String packId);

  /// Metadata of an imported pack, or null if it was never imported.
  PackMeta? packMeta(String packId);

  List<PackMeta> installedPacks();

  /// All cards of a pack in authoring (`id`) order.
  List<Flashcard> cards(String packId);
  List<Flashcard> cardsInCategory(String packId, String category);
  List<Flashcard> cardsWithTag(String packId, String tag);

  // ---- memory state ----

  /// FSRS state of every card that has been seen at least once, keyed by
  /// [Flashcard.key]. Unseen cards are absent (treat as `MemoryState()`).
  Map<String, MemoryState> memoryStates();

  Future<void> saveMemoryState(String cardKey, MemoryState state);

  // ---- review log ----

  Future<ReviewLog> addReviewLog(ReviewLog log);
  List<ReviewLog> reviewLogs({String? cardKey, String? packId});

  // ---- deck progress ----

  DeckProgress deckProgress(String packId);
  List<DeckProgress> allDeckProgress();
  Future<void> saveDeckProgress(DeckProgress progress);

  // ---- settings ----

  String? setting(String key);
  Map<String, String> allSettings();

  /// A null [value] deletes the key.
  Future<void> putSetting(String key, String? value);

  /// Writes several settings atomically (one transaction where supported).
  Future<void> putSettings(Map<String, String?> values);
}
