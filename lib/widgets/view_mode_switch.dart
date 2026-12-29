// lib/widgets/view_mode_switch.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/app_localizations.dart';
import '../providers/view_mode_provider.dart';
import '../router/categories_tags_route.dart';
import '../router/transactions_route.dart';
import '../utils/layout_breakpoints.dart';
import '../widgets/fun_decorated_surface.dart';

/// Pages whose lists change with the view mode. Elsewhere the switcher would
/// be a control that does nothing, so the header leaves it out.
const _viewModePages = [
  '/transactions',
  '/categories-tags',
  '/payees',
  '/piggy-banks',
  '/subscriptions',
  '/history',
];

bool pageHonoursViewMode(Uri uri, {required double width}) {
  final path = uri.path;
  if (!_viewModePages.any((p) => path == p || path.startsWith('$p/'))) {
    return false;
  }
  // A phone's transaction list is always compact rows, and the categories
  // table only changes where there is room for the panel beside it.
  if (path == TransactionsRoute.path) return width >= kPhoneBreakpoint;
  if (path == CategoriesTagsRoute.path) {
    return CategoriesTagsRoute.tabFromUri(uri) == CategoriesTagsTab.tags ||
        width >= kCategoriesSidePanelBreakpoint;
  }
  return true;
}

/// A widget that displays a dropdown menu to switch between view modes.
/// The UI shows an icon and the label of the currently selected mode.
/// Available view modes: Standard (Cards), Compact (Rows), and Tight (Tight rows).
class ViewModeSwitcher extends ConsumerWidget {
  const ViewModeSwitcher({super.key, this.showLabel = true});

  /// False where the header has no room for it, which is phone width. The
  /// label is the widest thing in that row by some margin, and dropping it
  /// beats shrinking a tap target below what a thumb can hit.
  final bool showLabel;

  String _viewModeLabel(AppLocalizations l10n, ViewMode mode) => switch (mode) {
    ViewMode.standard => l10n.viewModeCards,
    ViewMode.compact => l10n.viewModeRows,
    ViewMode.tight => l10n.viewModeTightRows,
  };

  IconData _viewModeIcon(ViewMode mode) => switch (mode) {
    ViewMode.standard => LucideIcons.layoutGrid,
    ViewMode.compact => LucideIcons.rows3,
    ViewMode.tight => LucideIcons.list,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(viewModeProvider);
    final l10n = AppLocalizations.of(context);
    final modeLabel = _viewModeLabel(l10n, mode);
    final modeIcon = _viewModeIcon(mode);

    return FunDecoratedSurface(
      child: PopupMenuButton<ViewMode>(
        offset: const Offset(0, 12),
        padding: EdgeInsets.zero,
        tooltip: modeLabel,
        icon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(modeIcon, size: 18),
            if (showLabel) ...[
              const SizedBox(width: 4),
              Text(modeLabel, style: Theme.of(context).textTheme.bodySmall),
            ],
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: ViewMode.standard,
            child: Row(
              children: [
                const Icon(LucideIcons.layoutGrid, size: 18),
                const SizedBox(width: 8),
                Text(l10n.viewModeCards),
              ],
            ),
          ),
          PopupMenuItem(
            value: ViewMode.compact,
            child: Row(
              children: [
                const Icon(LucideIcons.rows3, size: 18),
                const SizedBox(width: 8),
                Text(l10n.viewModeRows),
              ],
            ),
          ),
          PopupMenuItem(
            value: ViewMode.tight,
            child: Row(
              children: [
                const Icon(LucideIcons.list, size: 18),
                const SizedBox(width: 8),
                Text(l10n.viewModeTightRows),
              ],
            ),
          ),
        ],
        onSelected: (selectedMode) =>
            ref.read(viewModeProvider.notifier).setMode(selectedMode),
      ),
    );
  }
}
