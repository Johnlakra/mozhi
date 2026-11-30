// Anki / CSV / TSV import: parsing, field mapping, and the rule that
// imported cards are `enhances` audio (on-device TTS), never `needs`.
import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/data/models/flashcard.dart';
import 'package:mozhi/data/repositories/deck_import.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';

import '../helpers/test_app.dart';

const ankiExport =
    '#separator:tab\n'
    '#html:true\n'
    '#tags column:4\n'
    'നമസ്കാരം\thello<br>(formal)\tnamaskāram\tgreeting survival\n'
    'നന്ദി\t<b>thank you</b>\tnandi\tgreeting\n'
    'ചായ\ttea [sound:chaya.mp3]\tchāya\tfood\n';

void main() {
  group('parseDelimited', () {
    test('Anki "Notes in Plain Text": tab separator, html stripped, tags column', () {
      final t = parseDelimited(ankiExport);
      expect(t.delimiter, '\t');
      expect(t.hasHeader, isFalse);
      expect(t.rows, hasLength(3));
      expect(t.rows[0][1], 'hello (formal)');
      expect(t.rows[1][1], 'thank you');
      expect(t.rows[2][1], 'tea');
      expect(t.tagsColumn, 3);
    });

    test('CSV with a header row and quoted commas / quotes / newlines', () {
      final t = parseDelimited(
        'Front,Back,Romanization,Tags\n'
        'വെള്ളം,"water, drinking",veḷḷam,food\n'
        'എന്ത്,"what (""enthu"")",enthu,question\n'
        'ശരി,"okay\nall right",shari,\n',
      );
      expect(t.hasHeader, isTrue);
      expect(t.headers, ['Front', 'Back', 'Romanization', 'Tags']);
      expect(t.rows[0][1], 'water, drinking');
      expect(t.rows[1][1], 'what ("enthu")');
      expect(t.rows[2][1], 'okay all right');
    });

    test('semicolon CSV and header override', () {
      final t = parseDelimited('ഒന്ന്;one\nരണ്ട്;two\n');
      expect(t.delimiter, ';');
      expect(t.rows, hasLength(2));
      final forced = parseDelimited('word;meaning\nഒന്ന്;one\n', hasHeader: false);
      expect(forced.rows, hasLength(2));
    });

    test('unusable input fails gracefully', () {
      expect(() => parseDelimited(''), throwsFormatException);
      expect(() => parseDelimited('just one column\nand another line'), throwsFormatException);
      expect(() => parseDelimited('Front,Back\n'), throwsFormatException);
    });
  });

  group('FieldMapping', () {
    test('guesses from header names', () {
      final t = parseDelimited('Tags,Meaning,Reading,Word\nfood,water,veḷḷam,വെള്ളം\n');
      final m = FieldMapping.guess(t);
      expect((m.front, m.back, m.roman, m.tags), (3, 1, 2, 0));
    });

    test('guesses the front by script when there is no header', () {
      final t = parseDelimited('water,വെള്ളം\ntea,ചായ\n');
      final m = FieldMapping.guess(t);
      expect(m.front, 1);
      expect(m.back, 0);
    });

    test('Anki export: front/back/roman by position + script, tags from the header line', () {
      final m = FieldMapping.guess(parseDelimited(ankiExport));
      expect(m.front, 0);
      expect(m.back, 1);
      expect(m.tags, 3);
    });

    test('detectLanguage reads the script', () {
      expect(detectLanguage(['നമസ്കാരം']), 'ml');
      expect(detectLanguage(['नमस्ते']), 'hi');
      expect(detectLanguage(['வணக்கம்']), 'ta');
      expect(detectLanguage(['hola']), isNull);
    });
  });

  group('buildImportedPack', () {
    test('maps fields; cards are `enhances` with no clip; file order = freqRank', () {
      final t = parseDelimited(ankiExport);
      final m = FieldMapping.guess(t).copyWith(roman: () => 2);
      final pack = buildImportedPack(t, m, id: 'my-anki', name: 'Anki deck', targetLang: 'ml');
      expect(pack.cards, hasLength(3));
      final c = pack.cards.first;
      expect(c.front, 'നമസ്കാരം');
      expect(c.meaning('en'), 'hello (formal)');
      expect(c.roman, 'namaskāram');
      expect(c.tags, ['greeting', 'survival']);
      expect(c.freqRank, 1);
      expect(pack.cards.every((c) => c.audioMode == AudioMode.enhances && c.audioPath == null), isTrue);
      expect(pack.cards.any((c) => c.audioMode == AudioMode.needs), isFalse);
      expect(pack.meta.license, isNotEmpty);
    });

    test('a custom mapping (swapped columns) is honoured; empty rows skipped', () {
      final t = parseDelimited('water,വെള്ളം\n,ചായ\ntea,\nhouse,വീട്\n');
      final pack = buildImportedPack(t, const FieldMapping(front: 1, back: 0), id: 'my-x', name: 'X', targetLang: 'ml');
      expect(pack.cards.map((c) => c.front), ['വെള്ളം', 'വീട്']);
    });

    test('stored through PackRepository: queryable, enhances, no clip', () async {
      final store = InMemoryLearningRepository();
      final repo = testPackRepository(store);
      final t = parseDelimited(ankiExport);
      final pack = buildImportedPack(
        t,
        FieldMapping.guess(t),
        id: repo.customIdFor('Anki deck'),
        name: 'Anki deck',
        targetLang: 'ml',
      );
      await repo.importPack(pack);
      expect(pack.meta.id, 'my-anki-deck');
      expect(store.cardsWithTag('my-anki-deck', 'food').single.front, 'ചായ');
      expect(store.cards('my-anki-deck').every((c) => c.audioMode == AudioMode.enhances), isTrue);
      expect(repo.customIdFor('Anki deck'), 'my-anki-deck-2');
    });
  });
}
