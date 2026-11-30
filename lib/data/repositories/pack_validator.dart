import 'dart:convert';

import '../models/language_pack.dart';

/// Schema check for Mozhi packs (SPEC §6) before anything touches storage.
///
/// Collects readable problems instead of throwing on the first bad field, so
/// the import screen can say *what* is wrong. Unknown fields are ignored
/// (packs may carry extra data for newer app versions).
abstract final class PackValidator {
  static const maxCards = 20000;
  static final _idPattern = RegExp(r'^[a-z0-9][a-z0-9._-]{0,63}$');
  static const _audioModes = {'needs', 'enhances', 'ignores'};
  static const _silent = {'reading', 'recall', 'mcq', 'trace'};

  /// Problems with [decoded] (a JSON-decoded value); empty means valid.
  static List<String> problems(Object? decoded) {
    final out = <String>[];
    if (decoded is! Map) return const ['expected an object like {"pack": {…}, "cards": […]}'];
    final meta = decoded['pack'];
    final cards = decoded['cards'];
    if (meta is! Map) out.add('missing the "pack" section');
    if (cards is! List) out.add('missing the "cards" list');
    if (out.isNotEmpty) return out;
    meta as Map;
    cards as List;

    final id = meta['id'];
    if (id is! String || !_idPattern.hasMatch(id)) {
      out.add('pack.id must be lower-case letters, digits, "-", "_" or "." (got ${jsonEncode(id)})');
    }
    for (final k in const ['name', 'targetLang']) {
      if (meta[k] is! String || (meta[k] as String).trim().isEmpty) out.add('pack.$k is required');
    }
    if (meta['version'] != null && meta['version'] is! String) out.add('pack.version must be text like "1.0.0"');
    if (meta['baseLangs'] != null && meta['baseLangs'] is! List) out.add('pack.baseLangs must be a list');
    if (meta['cardCount'] != null && meta['cardCount'] is! num) out.add('pack.cardCount must be a number');
    if (cards.isEmpty) out.add('the pack has no cards');
    if (cards.length > maxCards) out.add('too many cards (${cards.length} > $maxCards)');

    final ids = <int>{};
    for (var i = 0; i < cards.length && out.length < 12; i++) {
      final c = cards[i];
      final where = 'card ${i + 1}';
      if (c is! Map) {
        out.add('$where is not an object');
        continue;
      }
      final cid = c['id'];
      if (cid is! num || cid != cid.toInt() || cid < 0) {
        out.add('$where needs a whole-number "id"');
      } else if (!ids.add(cid.toInt())) {
        out.add('$where repeats id $cid');
      }
      if (c['front'] is! String || (c['front'] as String).trim().isEmpty) out.add('$where needs a "front"');
      final m = c['meanings'];
      if (m is! Map || !m.values.any((v) => v is String && v.trim().isNotEmpty)) {
        out.add('$where needs at least one meaning, e.g. "meanings": {"en": "hello"}');
      }
      final mode = c['audioMode'];
      if (mode != null && !_audioModes.contains(mode)) out.add('$where has unknown audioMode ${jsonEncode(mode)}');
      final sv = c['silentVariant'];
      if (sv != null && !_silent.contains(sv)) out.add('$where has unknown silentVariant ${jsonEncode(sv)}');
      for (final k in const ['freqRank', 'difficulty']) {
        if (c[k] != null && c[k] is! num) out.add('$where: "$k" must be a number');
      }
      for (final k in const ['category', 'roman', 'note']) {
        if (c[k] != null && c[k] is! String) out.add('$where: "$k" must be text');
      }
      if (c['tags'] != null && c['tags'] is! List) out.add('$where: "tags" must be a list');
      final ex = c['examples'];
      if (ex != null && (ex is! List || ex.any((e) => e is! Map))) {
        out.add('$where: "examples" must be a list of objects');
      }
      final audio = c['audio'];
      if (audio != null && (audio is! String || audio.contains('..') || audio.startsWith('/'))) {
        out.add('$where: "audio" must be a relative clip path');
      }
    }
    return out;
  }

  /// Decodes, validates and parses [text]. Throws [FormatException] with a
  /// short, readable message on any problem.
  static LanguagePack parse(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      throw const FormatException('the file is not valid JSON');
    }
    final found = problems(decoded);
    if (found.isNotEmpty) {
      final more = found.length > 3 ? ' (+${found.length - 3} more)' : '';
      throw FormatException('${found.take(3).join('; ')}$more');
    }
    try {
      return LanguagePack.fromJson((decoded as Map).cast<String, dynamic>());
    } on TypeError catch (e) {
      throw FormatException('malformed Mozhi pack: $e');
    }
  }
}
