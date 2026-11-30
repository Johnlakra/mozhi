import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/deck_import.dart';
import 'import_providers.dart';
import 'packs_providers.dart';

/// 20b · Import a custom deck: choose a file (Mozhi `.json`, Anki "Notes in
/// Plain Text" `.txt`, `.csv` / `.tsv`) or paste its text. JSON is validated
/// and added straight away; tables go through a field-mapping step. Imported
/// decks have no recordings — the on-device voice reads them (never required).
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _text = TextEditingController();
  final _name = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(importProvider);
    final n = ref.read(importProvider.notifier);
    if (_text.text != d.text) _text.text = d.text;
    if (d.stage == ImportStage.mapping && _name.text.isEmpty && d.name.isNotEmpty) _name.text = d.name;

    return Scaffold(
      appBar: AppBar(title: Text(d.stage == ImportStage.mapping ? 'Match the columns' : 'Import a deck')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          ...switch (d.stage) {
            ImportStage.source => _source(d, n),
            ImportStage.mapping => _mapping(d, n),
            ImportStage.done => const <Widget>[],
          },
          if (d.message != null) ...[
            MozhiCard(
              key: const Key('import-message'),
              color: d.ok ? AppColors.okTint : AppColors.warnTint,
              borderColor: d.ok ? AppColors.okLine : AppColors.peach,
              child: Text(
                d.message!,
                style: AppTypography.ui(size: 12.5, color: d.ok ? AppColors.tealDeep : AppColors.ink),
              ),
            ),
            const SizedBox(height: AppSpace.md),
          ],
          if (d.stage == ImportStage.done && d.result != null) ...[
            MozhiButton(
              label: 'Learn this deck',
              icon: Icons.play_arrow_rounded,
              onPressed: () async {
                await ref.read(packControllerProvider).switchTo(d.result!.meta.id);
                if (context.mounted) context.go('/home');
              },
            ),
            const SizedBox(height: AppSpace.sm),
            MozhiButton.ghost(label: 'Back to Languages', onPressed: () => context.pop()),
          ],
        ],
      ),
    );
  }

  List<Widget> _source(ImportDraft d, ImportNotifier n) => [
    Text(
      'Bring your own words: a Mozhi pack (.json), an Anki export ("Notes in Plain Text", .txt) or a '
      'spreadsheet saved as .csv / .tsv.',
      style: AppTypography.ui(size: 12.5, color: AppColors.ink2),
    ),
    const SizedBox(height: AppSpace.md),
    MozhiButton(
      label: d.fileName == null ? 'Choose a file' : 'Choose another file',
      icon: Icons.folder_open_rounded,
      onPressed: d.busy ? null : n.pickFile,
    ),
    const SizedBox(height: AppSpace.lg),
    Text('…or paste it here', style: AppTypography.ui(size: 13, weight: FontWeight.w600)),
    const SizedBox(height: AppSpace.sm),
    TextField(
      key: const Key('import-text'),
      controller: _text,
      onChanged: n.setText,
      minLines: 8,
      maxLines: 14,
      style: AppTypography.ui(size: 12),
      decoration: InputDecoration(
        hintText: '{"pack": {"id": "my-deck", …}, "cards": [ … ]}\n\nor\n\nnamaste<TAB>hello\ndhanyavaad<TAB>thank you',
        filled: true,
        fillColor: AppColors.paper,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      ),
    ),
    const SizedBox(height: AppSpace.md),
    MozhiButton(
      label: d.busy ? 'Importing…' : 'Import',
      icon: Icons.file_download_done_rounded,
      onPressed: d.busy ? null : n.submitText,
    ),
    const SizedBox(height: AppSpace.md),
  ];

  List<Widget> _mapping(ImportDraft d, ImportNotifier n) {
    final t = d.table!;
    final m = d.mapping!;
    return [
      Text(
        '${t.rows.length} rows found. Tell Kili which column is which — only Front and Back are needed.',
        style: AppTypography.ui(size: 12.5, color: AppColors.ink2),
      ),
      const SizedBox(height: AppSpace.md),
      TextField(
        key: const Key('import-name'),
        controller: _name,
        onChanged: n.setName,
        decoration: const InputDecoration(labelText: 'Deck name'),
      ),
      const SizedBox(height: AppSpace.sm),
      _Row(
        label: 'Language',
        child: DropdownButton<String>(
          key: const Key('import-lang'),
          isExpanded: true,
          value: importLanguages.containsKey(d.targetLang) ? d.targetLang : null,
          items: [for (final e in importLanguages.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: (v) => v == null ? null : n.setLanguage(v),
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('First row is a header', style: AppTypography.ui(size: 13.5)),
        value: t.hasHeader,
        onChanged: n.setHasHeader,
      ),
      _ColumnPicker(
        label: 'Front (word)',
        fieldKey: 'front',
        table: t,
        value: m.front,
        onChanged: (v) => n.setMapping(m.copyWith(front: v)),
      ),
      _ColumnPicker(
        label: 'Back (meaning)',
        fieldKey: 'back',
        table: t,
        value: m.back,
        onChanged: (v) => n.setMapping(m.copyWith(back: v)),
      ),
      _ColumnPicker(
        label: 'Romanization',
        fieldKey: 'roman',
        table: t,
        value: m.roman,
        optional: true,
        onChanged: (v) => n.setMapping(m.copyWith(roman: () => v)),
      ),
      _ColumnPicker(
        label: 'Tags',
        fieldKey: 'tags',
        table: t,
        value: m.tags,
        optional: true,
        onChanged: (v) => n.setMapping(m.copyWith(tags: () => v)),
      ),
      const SizedBox(height: AppSpace.md),
      const SectionHeader('Preview'),
      for (final c in d.preview)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: MozhiCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
            child: Row(
              children: [
                Expanded(child: ScriptText(c.front, size: 18)),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(c.back, textAlign: TextAlign.end, style: AppTypography.ui(size: 13)),
                      if (c.roman.isNotEmpty) Text(c.roman, style: AppTypography.ui(size: 11.5, color: AppColors.ink3)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: AppSpace.md),
      MozhiButton(
        label: d.busy ? 'Adding…' : 'Add ${t.rows.length} cards',
        icon: Icons.file_download_done_rounded,
        onPressed: d.busy ? null : n.importTable,
      ),
      const SizedBox(height: AppSpace.sm),
      MozhiButton.ghost(label: 'Back', onPressed: n.back),
      const SizedBox(height: AppSpace.md),
    ];
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 120,
        child: Text(label, style: AppTypography.ui(size: 13.5, weight: FontWeight.w600)),
      ),
      Expanded(child: child),
    ],
  );
}

class _ColumnPicker extends StatelessWidget {
  const _ColumnPicker({
    required this.label,
    required this.fieldKey,
    required this.table,
    required this.value,
    required this.onChanged,
    this.optional = false,
  });

  final String label;
  final String fieldKey;
  final DelimitedTable table;
  final int? value;
  final bool optional;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => _Row(
    label: label,
    child: DropdownButton<int?>(
      key: Key('map-$fieldKey'),
      isExpanded: true,
      value: value,
      items: [
        if (optional) const DropdownMenuItem<int?>(value: null, child: Text('— none —')),
        for (var i = 0; i < table.columnCount; i++)
          DropdownMenuItem<int?>(
            value: i,
            child: Text(
              '${table.headers[i]}${table.samples(i, 1).isEmpty ? '' : ' · ${table.samples(i, 1).first}'}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null || optional) onChanged(v);
      },
    ),
  );
}
