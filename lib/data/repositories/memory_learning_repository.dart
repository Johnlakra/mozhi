import '../models/deck_progress.dart';
import '../models/flashcard.dart';
import '../models/language_pack.dart';
import '../models/review_log.dart';
import '../srs/fsrs.dart';
import 'learning_repository.dart';

/// Pure-Dart [LearningRepository] for tests, widget previews and any platform
/// where the native DB can't load. Same semantics as the Isar store.
class InMemoryLearningRepository implements LearningRepository {
  InMemoryLearningRepository({Map<String, String>? settings}) {
    if (settings != null) _settings.addAll(settings);
  }

  final Map<String, PackMeta> _packs = {};
  final Map<String, Map<int, Flashcard>> _cards = {};
  final Map<String, MemoryState> _states = {};
  final Set<String> _keys = {};
  final List<ReviewLog> _logs = [];
  final Map<String, DeckProgress> _progress = {};
  final Map<String, String> _settings = {};

  @override
  Future<void> importPack(LanguagePack pack) async {
    _packs[pack.meta.id] = pack.meta;
    final byId = _cards.putIfAbsent(pack.meta.id, () => {});
    for (final c in pack.cards) {
      byId[c.id] = c;
      _keys.add(c.key);
    }
  }

  @override
  Future<void> removePack(String packId) async {
    _packs.remove(packId);
    for (final c in _cards.remove(packId)?.values ?? const <Flashcard>[]) {
      _keys.remove(c.key);
      _states.remove(c.key);
    }
  }

  @override
  PackMeta? packMeta(String packId) => _packs[packId];

  @override
  List<PackMeta> installedPacks() => _packs.values.toList(growable: false);

  @override
  List<Flashcard> cards(String packId) {
    final list = (_cards[packId]?.values ?? const <Flashcard>[]).toList();
    list.sort((a, b) => a.id.compareTo(b.id));
    return List.unmodifiable(list);
  }

  @override
  List<Flashcard> cardsInCategory(String packId, String category) =>
      cards(packId).where((c) => c.category == category).toList(growable: false);

  @override
  List<Flashcard> cardsWithTag(String packId, String tag) =>
      cards(packId).where((c) => c.tags.contains(tag)).toList(growable: false);

  @override
  Map<String, MemoryState> memoryStates() => Map.unmodifiable(_states);

  @override
  Future<void> saveMemoryState(String cardKey, MemoryState state) async {
    if (!_keys.contains(cardKey)) throw StateError('Card $cardKey is not imported; import its pack first');
    _states[cardKey] = state;
  }

  @override
  Future<ReviewLog> addReviewLog(ReviewLog log) async {
    final saved = log.withId(_logs.length + 1);
    _logs.add(saved);
    return saved;
  }

  @override
  List<ReviewLog> reviewLogs({String? cardKey, String? packId}) => _logs
      .where((l) => (cardKey == null || l.cardKey == cardKey) && (packId == null || l.packId == packId))
      .toList(growable: false);

  @override
  DeckProgress deckProgress(String packId) => _progress[packId] ?? DeckProgress(packId: packId);

  @override
  List<DeckProgress> allDeckProgress() => _progress.values.toList(growable: false);

  @override
  Future<void> saveDeckProgress(DeckProgress progress) async => _progress[progress.packId] = progress;

  @override
  String? setting(String key) => _settings[key];

  @override
  Map<String, String> allSettings() => Map.unmodifiable(_settings);

  @override
  Future<void> putSetting(String key, String? value) => putSettings({key: value});

  @override
  Future<void> putSettings(Map<String, String?> values) async {
    for (final MapEntry(:key, :value) in values.entries) {
      if (value == null) {
        _settings.remove(key);
      } else {
        _settings[key] = value;
      }
    }
  }
}
