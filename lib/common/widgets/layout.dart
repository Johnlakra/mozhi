import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// A grid whose rows size to their tallest child (no fixed aspect ratio), so
/// tiles never clip with long labels or large text. Cells in a row stretch to
/// equal height.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children, this.columns = 2, this.spacing = AppSpace.md});

  final List<Widget> children;
  final int columns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final cells = <Widget>[];
      for (var c = 0; c < columns; c++) {
        if (c > 0) cells.add(SizedBox(width: spacing));
        final index = i + c;
        cells.add(Expanded(child: index < children.length ? children[index] : const SizedBox.shrink()));
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}
