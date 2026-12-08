import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/view_mode_provider.dart';
import '../theme/app_theme.dart';
import 'tight_rows_table_shell.dart';

/// Switches between a bordered compact list and a spaced grid of cards.
class EntityListLayout extends ConsumerWidget {
  final List<Widget> gridItems;
  final List<Widget> compactItems;
  final List<Widget>? tightItems;
  final Widget? tightHeader;

  /// Minimum width for the tight-rows table (columns + actions + padding).
  /// When the viewport is narrower, header and rows scroll horizontally together.
  final double? tightMinContentWidth;

  const EntityListLayout({
    super.key,
    required this.gridItems,
    required this.compactItems,
    this.tightItems,
    this.tightHeader,
    this.tightMinContentWidth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final viewMode = ref.watch(viewModeProvider);

    if (viewMode == ViewMode.tight) {
      final items = tightItems ?? compactItems;
      return Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.border, width: 1.5),
        ),
        child: TightRowsTableShell(
          minContentWidth: tightMinContentWidth ?? 0,
          header: tightHeader ?? const SizedBox.shrink(),
          rows: items,
        ),
      );
    }

    if (viewMode == ViewMode.compact) {
      return Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.border, width: 1.5),
        ),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: compactItems.length,
          separatorBuilder: (context, index) =>
              Divider(color: colors.border, height: 1),
          itemBuilder: (context, index) => compactItems[index],
        ),
      );
    }

    return Wrap(spacing: 16, runSpacing: 16, children: gridItems);
  }
}
