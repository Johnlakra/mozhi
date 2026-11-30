import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/language_pack.dart';
import '../../data/repositories/deck_import.dart';
import 'packs_providers.dart';

/// A file the learner picked: its name and text content.
typedef PickedDeckFile = ({String name, String text});

/// Opens the system file picker for a deck file. Returns null if the learner
/// cancels. Overridden in tests (no plugin).
final deckFilePickerProvider = Provider<Future<PickedDeckFile?> Function()>((ref) => _pickWithPlugin);

Future<PickedDeckFile?> _pickWithPlugin() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['json', 'csv', 'tsv', 'txt', 'apkg'],
  );
  if (file == null) return null;
  final name = file.name;
  if (name.toLowerCase().endsWith('.apkg')) return (name: name, text: '');
  final bytes = await file.readAsBytes();
  return (name: name, text: utf8.decode(bytes, allowMalformed: true));
}

enum ImportStage { source, mapping, done }

@immutable
class ImportDraft {
  const ImportDraft({
    this.stage = ImportStage.source,
    this.fileName,
    this.text = '',
    this.table,
    this.mapping,
    this.name = '',
    this.targetLang = 'ml',
    this.message,
    this.ok = false,
    this.busy = false,
    this.result,
  });

  final ImportStage stage;
  final String? fileName;
  final String text;
  final DelimitedTable? table;
  final FieldMapping? mapping;
  final String name;
  final String targetLang;
  final String? message;
  final bool ok;
  final bool busy;
  final LanguagePack? result;

  ImportDraft copyWith({
    ImportStage? stage,
    String? fileName,
    String? text,
    DelimitedTable? table,
    FieldMapping? mapping,
    String? name,
    String? targetLang,
    String? Function()? message,
    bool? ok,
    bool? busy,
    LanguagePack? result,
  }) => ImportDraft(
    stage: stage ?? this.stage,
    fileName: fileName ?? this.fileName,
    text: text ?? this.text,
    table: table ?? this.table,
    mapping: mapping ?? this.mapping,
    name: name ?? this.name,
    targetLang: targetLang ?? this.targetLang,
    message: message == null ? this.message : message(),
    ok: ok ?? this.ok,
    busy: busy ?? this.busy,
    result: result ?? this.result,
  );

  /// The first few cards as they will be imported (for the mapping preview).
  List<({String front, String back, String roman})> get preview {
    final t = table, m = mapping;
    if (t == null || m == null) return const [];
    return [
      for (final r in t.rows.take(3)) (front: t.cell(r, m.front), back: t.cell(r, m.back), roman: t.cell(r, m.roman)),
    ];
  }
}

/// Import flow: pick or paste → (JSON: import now | table: map fields) → done.
/// Invalid input never throws out of here; it becomes a friendly message.
class ImportNotifier extends AutoDisposeNotifier<ImportDraft> {
  @override
  ImportDraft build() => const ImportDraft();

  void setText(String text) => state = state.copyWith(text: text, message: () => null);

  Future<void> pickFile() async {
    try {
      final picked = await ref.read(deckFilePickerProvider)();
      if (picked == null) return;
      if (picked.name.toLowerCase().endsWith('.apkg')) {
        state = state.copyWith(
          ok: false,
          message: () =>
              'Anki packages (.apkg) can\'t be read directly yet. In Anki, use File → Export → "Notes in Plain Text" '
              'and pick that .txt file instead.',
        );
        return;
      }
      state = state.copyWith(fileName: picked.name, text: picked.text, message: () => null);
      await submitText();
    } catch (_) {
      state = state.copyWith(ok: false, message: () => "Kili couldn't open that file. You can paste its text below.");
    }
  }

  /// JSON → validate + import straight away. Anything else → parse as a
  /// table and go to the field-mapping step.
  Future<void> submitText() async {
    final text = state.text.trim();
    if (text.isEmpty) {
      state = state.copyWith(ok: false, message: () => 'Paste a deck or choose a file first.');
      return;
    }
    if (text.startsWith('{') || text.startsWith('[')) {
      state = state.copyWith(busy: true);
      try {
        final pack = await ref.read(packControllerProvider).importJson(text);
        _done(pack);
      } on FormatException catch (e) {
        state = state.copyWith(
          busy: false,
          ok: false,
          message: () => "That doesn't look like a Mozhi pack yet — ${e.message}.",
        );
      }
      return;
    }
    try {
      _setTable(parseDelimited(state.text));
    } on FormatException catch (e) {
      state = state.copyWith(ok: false, message: () => "Kili couldn't read that as a deck — ${e.message}.");
    }
  }

  void _setTable(DelimitedTable table) {
    final mapping = FieldMapping.guess(table);
    final fronts = table.rows.map((r) => table.cell(r, mapping.front));
    final base = (state.fileName ?? '').replaceAll(RegExp(r'\.[A-Za-z0-9]+$'), '');
    state = state.copyWith(
      stage: ImportStage.mapping,
      table: table,
      mapping: mapping,
      targetLang: detectLanguage(fronts.take(50)) ?? state.targetLang,
      name: state.name.isNotEmpty ? state.name : (base.isEmpty ? 'My deck' : base),
      message: () => null,
    );
  }

  void setHasHeader(bool hasHeader) {
    try {
      final table = parseDelimited(state.text, hasHeader: hasHeader);
      state = state.copyWith(table: table, mapping: FieldMapping.guess(table));
    } on FormatException catch (e) {
      state = state.copyWith(ok: false, message: () => e.message);
    }
  }

  void setMapping(FieldMapping mapping) => state = state.copyWith(mapping: mapping, message: () => null);
  void setName(String name) => state = state.copyWith(name: name);
  void setLanguage(String code) => state = state.copyWith(targetLang: code);
  void back() => state = state.copyWith(stage: ImportStage.source, message: () => null);

  Future<void> importTable() async {
    final t = state.table, m = state.mapping;
    if (t == null || m == null) return;
    if (m.front == m.back) {
      state = state.copyWith(ok: false, message: () => 'Front and back need different columns.');
      return;
    }
    state = state.copyWith(busy: true);
    try {
      final pack = await ref
          .read(packControllerProvider)
          .importTable(t, m, name: state.name, targetLang: state.targetLang);
      _done(pack);
    } on FormatException catch (e) {
      state = state.copyWith(busy: false, ok: false, message: () => "That deck couldn't be added — ${e.message}.");
    }
  }

  void _done(LanguagePack pack) => state = state.copyWith(
    stage: ImportStage.done,
    busy: false,
    ok: true,
    result: pack,
    message: () =>
        'Added "${pack.meta.name}" with ${pack.cards.length} cards. '
        'It has no recordings, so your on-device voice reads it when voice is on.',
  );
}

final importProvider = NotifierProvider.autoDispose<ImportNotifier, ImportDraft>(ImportNotifier.new);
