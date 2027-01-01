import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/column_config_provider.dart';
import '../theme/app_theme.dart';
import 'resize_handle.dart';

/// One column's heading in a table whose columns can be moved and resized.
///
/// Dragging and the keyboard do the same things: Left and Right move the
/// column, with Shift they resize it.
class TableColumnHeader<T extends Object> extends StatefulWidget {
  const TableColumnHeader({
    super.key,
    required this.column,
    required this.columns,
    required this.label,
    required this.icon,
    required this.alignment,
    required this.width,
    required this.onMove,
    required this.onResize,
  });

  final T column;

  /// The columns shown, left to right.
  final List<T> columns;
  final String label;
  final IconData icon;
  final Alignment alignment;
  final double width;

  /// Moves [column] to where [onto] is.
  final void Function(T column, T onto) onMove;
  final void Function(T column, double delta) onResize;

  /// How far one key press resizes.
  static const double keyboardStep = 16;

  @override
  State<TableColumnHeader<T>> createState() => _TableColumnHeaderState<T>();
}

class _TableColumnHeaderState<T extends Object>
    extends State<TableColumnHeader<T>> {
  bool _focused = false;

  void _moveBy(int places) {
    final to = widget.columns.indexOf(widget.column) + places;
    if (to < 0 || to >= widget.columns.length) return;
    widget.onMove(widget.column, widget.columns[to]);
  }

  void _resizeBy(double delta) => widget.onResize(widget.column, delta);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final index = widget.columns.indexOf(widget.column);
    const step = TableColumnHeader.keyboardStep;

    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(widget.icon, size: 12, color: colors.text3),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.text3,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return DragTarget<T>(
      onWillAcceptWithDetails: (details) => details.data != widget.column,
      onAcceptWithDetails: (details) =>
          widget.onMove(details.data, widget.column),
      builder: (context, candidates, _) {
        final dragged = candidates.firstOrNull;
        final edge = BorderSide(color: colors.text2, width: 2);
        return SizedBox(
          width: widget.width,
          height: 36,
          child: Stack(
            children: [
              Positioned.fill(
                right: tightRowResizeGutter,
                child: Semantics(
                  customSemanticsActions: {
                    if (index > 0)
                      CustomSemanticsAction(label: l10n.columnMoveLeft): () =>
                          _moveBy(-1),
                    if (index < widget.columns.length - 1)
                      CustomSemanticsAction(label: l10n.columnMoveRight): () =>
                          _moveBy(1),
                    CustomSemanticsAction(label: l10n.columnWiden): () =>
                        _resizeBy(step),
                    CustomSemanticsAction(label: l10n.columnNarrow): () =>
                        _resizeBy(-step),
                  },
                  child: CallbackShortcuts(
                    bindings: {
                      const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                          _moveBy(-1),
                      const SingleActivator(
                        LogicalKeyboardKey.arrowRight,
                      ): () =>
                          _moveBy(1),
                      const SingleActivator(
                        LogicalKeyboardKey.arrowLeft,
                        shift: true,
                      ): () =>
                          _resizeBy(-step),
                      const SingleActivator(
                        LogicalKeyboardKey.arrowRight,
                        shift: true,
                      ): () =>
                          _resizeBy(step),
                    },
                    child: Focus(
                      onFocusChange: (focused) =>
                          setState(() => _focused = focused),
                      child: Tooltip(
                        message: l10n.columnHeaderHint,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          decoration: BoxDecoration(
                            color: dragged != null || _focused
                                ? colors.surface2.withValues(alpha: 0.8)
                                : Colors.transparent,
                            // On the side the dragged column will land on.
                            border: _focused
                                ? Border.fromBorderSide(edge)
                                : dragged == null
                                ? null
                                : widget.columns.indexOf(dragged) > index
                                ? Border(left: edge)
                                : Border(right: edge),
                          ),
                          alignment: widget.alignment,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.grab,
                            child: Draggable<T>(
                              data: widget.column,
                              feedback: Material(
                                elevation: 4,
                                borderRadius: BorderRadius.circular(6),
                                color: colors.surface2,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  child: label,
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: label,
                              ),
                              child: label,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: tightRowResizeGutter,
                child: ResizeHandle(onDrag: _resizeBy),
              ),
            ],
          ),
        );
      },
    );
  }
}
