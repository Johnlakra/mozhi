import 'package:flutter/foundation.dart';

import '../models/flashcard.dart';
import '../models/language_pack.dart';

/// Importing decks the learner brings: Anki "Notes in Plain Text" exports
/// (`.txt`, tab-separated, with `#separator:` / `#columns:` / `#tags column:`
/// headers) and ordinary CSV / TSV files. Pure Dart, no plugins.
///
/// Imported decks never ship clips, so every card is `enhances` audio with no
/// clip path: on-device TTS reads it when voice is on, and it is fully
/// learnable with voice off. (`.apkg` is a zipped SQLite DB — export it from
/// Anki as "Notes in Plain Text" instead.)

/// A parsed table of rows. [headers] are real column names when the file had
/// a header row, otherwise "Column 1", "Column 2", …
@immutable
class DelimitedTable {
  const DelimitedTable({
    required this.headers,
    required this.rows,
    required this.delimiter,
    required this.hasHeader,
    this.tagsColumn,
  });

  final List<String> headers;
  final List<List<String>> rows;
  final String delimiter;
  final bool hasHeader;

  /// From Anki's `#tags column:N` header (0-based), if present.
  final int? tagsColumn;

  int get columnCount => headers.length;

  String cell(List<String> row, int? column) => column == null || column < 0 || column >= row.length ? '' : row[column];

  /// Up to [n] sample values for [column], for the mapping preview.
  List<String> samples(int column, [int n = 3]) =>
      rows.map((r) => cell(r, column)).where((v) => v.isNotEmpty).take(n).toList(growable: false);
}

/// Which column feeds which card field.
@immutable
class FieldMapping {
  const FieldMapping({required this.front, required this.back, this.roman, this.tags, this.note});

  final int front;
  final int back;
  final int? roman;
  final int? tags;
  final int? note;

  FieldMapping copyWith({
    int? front,
    int? back,
    int? Function()? roman,
    int? Function()? tags,
    int? Function()? note,
  }) => FieldMapping(
    front: front ?? this.front,
    back: back ?? this.back,
    roman: roman == null ? this.roman : roman(),
    tags: tags == null ? this.tags : tags(),
    note: note == null ? this.note : note(),
  );

  /// A sensible first guess: header names first ("Front", "Back", "Reading",
  /// "Tags"…), then content — the column with the most non-Latin script is the
  /// front, the next text column is the back.
  static FieldMapping guess(DelimitedTable t) {
    int? byName(List<String> names) {
      for (var i = 0; i < t.headers.length; i++) {
        final h = t.headers[i].toLowerCase().trim();
        if (names.contains(h)) return i;
      }
      return null;
    }

    final n = t.columnCount;
    var front = t.hasHeader ? byName(const ['front', 'word', 'term', 'target', 'expression', 'question']) : null;
    var back = t.hasHeader
        ? byName(const ['back', 'meaning', 'english', 'definition', 'translation', 'answer', 'gloss'])
        : null;
    var roman = t.hasHeader
        ? byName(const ['roman', 'romanization', 'romanisation', 'reading', 'transliteration', 'pronunciation'])
        : null;
    var tags = t.tagsColumn ?? (t.hasHeader ? byName(const ['tags', 'tag']) : null);
    final note = t.hasHeader ? byName(const ['note', 'notes', 'hint', 'extra']) : null;

    if (front == null) {
      var best = -1.0;
      for (var i = 0; i < n; i++) {
        if (i == back || i == tags) continue;
        final s = _nonLatinShare(t.samples(i, 20));
        if (s > best) (best, front) = (s, i);
      }
      if (best <= 0) front = null; // all Latin: fall back to column order
    }
    front ??= [for (var i = 0; i < n; i++) i].firstWhere((i) => i != back && i != tags, orElse: () => 0);
    back ??= [for (var i = 0; i < n; i++) i]
        .firstWhere((i) => i != front && i != tags && i != roman, orElse: () => front == 0 && n > 1 ? 1 : 0);
    if (roman == front || roman == back) roman = null;
    if (tags == front || tags == back) tags = null;
    return FieldMapping(front: front, back: back, roman: roman, tags: tags, note: note);
  }
}

/// Parses CSV / TSV / Anki plain-text exports. [hasHeader] null = guess.
/// Throws [FormatException] if there is nothing usable.
DelimitedTable parseDelimited(String text, {bool? hasHeader}) {
  var body = text.startsWith('﻿') ? text.substring(1) : text;
  body = body.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

  // Anki header lines: "#separator:tab", "#html:true", "#columns:…", "#tags column:3".
  String? sep;
  String? columnsRaw;
  int? tagsColumn;
  final lines = body.split('\n');
  var start = 0;
  while (start < lines.length && lines[start].startsWith('#')) {
    final line = lines[start].substring(1);
    final colon = line.indexOf(':');
    if (colon > 0) {
      final key = line.substring(0, colon).trim().toLowerCase();
      final value = line.substring(colon + 1).trim();
      switch (key) {
        case 'separator':
          sep = switch (value.toLowerCase()) {
            'tab' => '\t',
            'comma' => ',',
            'semicolon' => ';',
            'pipe' => '|',
            'space' => ' ',
            'colon' => ':',
            _ => value.isEmpty ? null : value[0],
          };
        case 'columns':
          columnsRaw = value;
        case 'tags column':
          final n = int.tryParse(value);
          if (n != null && n > 0) tagsColumn = n - 1;
      }
    }
    start++;
  }
  body = lines.skip(start).join('\n');
  if (body.trim().isEmpty) throw const FormatException('the file has no rows');

  final firstLine = body.split('\n').firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
  sep ??= _guessDelimiter(firstLine);
  final columns = columnsRaw?.split(sep);

  final raw = _splitRecords(body, sep).where((r) => r.any((c) => c.trim().isNotEmpty)).toList();
  if (raw.isEmpty) throw const FormatException('the file has no rows');
  final width = raw.fold<int>(0, (w, r) => r.length > w ? r.length : w);
  if (width < 2) {
    throw const FormatException('expected at least two columns (front and back) separated by tabs or commas');
  }

  final header = columns == null && (hasHeader ?? _looksLikeHeader(raw.first, raw.skip(1)));
  final names = columns ?? (header ? raw.first : null);
  final rows = [
    for (final r in header && columns == null ? raw.skip(1) : raw)
      [for (var i = 0; i < width; i++) i < r.length ? cleanField(r[i]) : ''],
  ];
  if (rows.isEmpty) throw const FormatException('the file only has a header row');
  return DelimitedTable(
    headers: [
      for (var i = 0; i < width; i++)
        names != null && i < names.length && names[i].trim().isNotEmpty ? cleanField(names[i]) : 'Column ${i + 1}',
    ],
    rows: rows,
    delimiter: sep,
    hasHeader: names != null,
    tagsColumn: tagsColumn,
  );
}

/// Builds a pack from [table] using [mapping]. Rows without a front or a
/// back are skipped. Throws [FormatException] if no row is usable.
LanguagePack buildImportedPack(
  DelimitedTable table,
  FieldMapping mapping, {
  required String id,
  required String name,
  required String targetLang,
  String baseLang = 'en',
}) {
  final cards = <Flashcard>[];
  for (final row in table.rows) {
    final front = table.cell(row, mapping.front);
    final back = table.cell(row, mapping.back);
    if (front.isEmpty || back.isEmpty) continue;
    final rawTags = table.cell(row, mapping.tags);
    final n = cards.length + 1;
    cards.add(
      Flashcard(
        id: n,
        packId: id,
        category: 'My deck',
        front: front,
        roman: table.cell(row, mapping.roman),
        meanings: {baseLang: back},
        freqRank: n, // file order = the order the learner meets them
        note: table.cell(row, mapping.note),
        tags: rawTags.isEmpty ? const [] : rawTags.split(RegExp(r'[\s,]+')).where((t) => t.isNotEmpty).toList(),
      ),
    );
  }
  if (cards.isEmpty) throw const FormatException('no rows had both a front and a back');
  final meta = PackMeta(
    id: id,
    name: name,
    targetLang: targetLang,
    script: '',
    baseLangs: [baseLang],
    version: '1.0.0',
    cardCount: cards.length,
    license: 'Your own deck',
    attribution: 'Imported on this device',
  );
  return LanguagePack(meta: meta, cards: cards);
}

/// Guesses the target language from its script (null = Latin / unknown).
String? detectLanguage(Iterable<String> samples) {
  final counts = <String, int>{};
  for (final s in samples) {
    for (final r in s.runes) {
      final lang = switch (r) {
        >= 0x0D00 && <= 0x0D7F => 'ml',
        >= 0x0900 && <= 0x097F => 'hi',
        >= 0x0A00 && <= 0x0A7F => 'pa',
        >= 0x0B80 && <= 0x0BFF => 'ta',
        >= 0x0C00 && <= 0x0C7F => 'te',
        >= 0x0C80 && <= 0x0CFF => 'kn',
        >= 0x0980 && <= 0x09FF => 'bn',
        >= 0x0A80 && <= 0x0AFF => 'gu',
        _ => null,
      };
      if (lang != null) counts[lang] = (counts[lang] ?? 0) + 1;
    }
  }
  if (counts.isEmpty) return null;
  return (counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
}

/// Strips Anki HTML (`<br>`, `<div>`, `<b>`…), `[sound:…]` tags and common
/// entities, and collapses whitespace.
String cleanField(String raw) {
  var s = raw.replaceAll(RegExp(r'\[sound:[^\]]*\]'), ' ');
  s = s.replaceAll(RegExp(r'<\s*(br|/div|/p|/li)\s*/?>', caseSensitive: false), ' ');
  s = s.replaceAll(RegExp(r'<[^>]+>'), '');
  const entities = {'&nbsp;': ' ', '&lt;': '<', '&gt;': '>', '&quot;': '"', '&#39;': "'", '&apos;': "'"};
  entities.forEach((k, v) => s = s.replaceAll(k, v));
  s = s.replaceAll('&amp;', '&');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _guessDelimiter(String line) {
  if (line.contains('\t')) return '\t';
  final semis = ';'.allMatches(line).length;
  final commas = ','.allMatches(line).length;
  if (semis > commas) return ';';
  if (commas > 0) return ',';
  if (line.contains('|')) return '|';
  return '\t';
}

/// RFC-4180-ish splitter: quoted fields may contain the delimiter, newlines
/// and doubled quotes.
List<List<String>> _splitRecords(String body, String sep) {
  final records = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;
  var atFieldStart = true;
  for (var i = 0; i < body.length; i++) {
    final ch = body[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < body.length && body[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        field.write(ch);
      }
    } else if (ch == '"' && atFieldStart) {
      quoted = true;
      atFieldStart = false;
    } else if (ch == sep) {
      row.add(field.toString());
      field.clear();
      atFieldStart = true;
    } else if (ch == '\n') {
      row.add(field.toString());
      field.clear();
      records.add(row);
      row = <String>[];
      atFieldStart = true;
    } else {
      field.write(ch);
      atFieldStart = false;
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    records.add(row);
  }
  return records;
}

const _headerWords = {
  'front', 'back', 'word', 'term', 'target', 'expression', 'question', 'meaning', 'english', 'definition', //
  'translation', 'answer', 'gloss', 'roman', 'romanization', 'romanisation', 'reading', 'transliteration',
  'pronunciation', 'tags', 'tag', 'note', 'notes', 'hint', 'extra',
};

bool _looksLikeHeader(List<String> first, Iterable<List<String>> rest) {
  final cells = first.map((c) => c.trim().toLowerCase()).toList();
  if (cells.where(_headerWords.contains).length >= 2) return true;
  return cells.any(_headerWords.contains) && rest.isNotEmpty;
}

double _nonLatinShare(List<String> values) {
  var letters = 0, nonLatin = 0;
  for (final v in values) {
    for (final r in v.runes) {
      if (r <= 0x20) continue;
      letters++;
      if (r > 0x024F) nonLatin++;
    }
  }
  return letters == 0 ? 0 : nonLatin / letters;
}
