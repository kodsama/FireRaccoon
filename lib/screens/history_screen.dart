import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../utils/export_delivery.dart';
import '../utils/app_feedback.dart';

import 'package:go_router/go_router.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/undo_history_provider.dart' as undo;
import '../providers/theme_provider.dart';
import '../providers/view_mode_provider.dart';
import '../router/history_route.dart';
import '../widgets/history_entry_details.dart';
import '../widgets/history_entry_row.dart';
import '../theme/app_theme.dart';
import '../utils/json_file_store.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _query = '';
  undo.UndoActionType? _typeFilter;
  final _listController = ScrollController();

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  String _historyExportPayload(undo.UndoHistoryState history) {
    final payload = {
      'cursor': history.cursor,
      'limit': history.limit,
      'exportedAtUtc': DateTime.now().toUtc().toIso8601String(),
      'entries': history.entries.map((e) => e.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<({String path, String contents})> _writeHistoryExport(
    undo.UndoHistoryState history,
  ) async {
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final fileName = 'fireraccoon_history_$timestamp.json';
    final path = await jsonStoreDocumentsPath(fileName);
    final contents = _historyExportPayload(history);
    await jsonStoreWrite(path, contents);
    return (path: path, contents: contents);
  }

  Future<void> _exportHistory(undo.UndoHistoryState history) async {
    final l10n = context.l10n;
    final export = await _writeHistoryExport(history);
    if (!mounted) return;
    showInfoToast(context, l10n.historyExportedTo(export.path));
  }

  Future<void> _exportAndShareHistory(undo.UndoHistoryState history) async {
    final l10n = context.l10n;
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final path = await deliverExportFile(
      fileName: 'fireraccoon_history_$timestamp.json',
      contents: _historyExportPayload(history),
      text: l10n.historyExportText,
      subject: l10n.historyExportSubject,
    );
    if (!mounted || path == null) return;
    showInfoToast(context, l10n.historyExportedTo(path));
  }

  void _jumpToCurrent(
    undo.UndoHistoryState history,
    List<undo.UndoEntry> visibleEntries,
  ) {
    if (history.cursor < 0 || history.cursor >= history.entries.length) return;
    final current = history.entries[history.cursor];
    final visibleIndex = visibleEntries.indexWhere(
      (entry) => entry.id == current.id,
    );
    if (visibleIndex < 0) return;
    _listController.animateTo(
      (visibleIndex * 96).toDouble(),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  Widget _searchField(String routeQuery, undo.UndoActionType? routeType) {
    final l10n = context.l10n;
    return TextField(
      controller: TextEditingController(text: routeQuery)
        ..selection = TextSelection.collapsed(offset: routeQuery.length),
      onChanged: (value) {
        _query = value;
        context.go(
          HistoryRoute.location(
            search: value.isEmpty ? null : value,
            type: routeType,
          ),
        );
      },
      decoration: InputDecoration(
        labelText: l10n.searchHistory,
        prefixIcon: const Icon(LucideIcons.search, size: 18),
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _typeDropdown(
    String routeQuery,
    undo.UndoActionType? routeType, {
    required bool compact,
  }) {
    final l10n = context.l10n;
    final colors = context.colors;
    final dropdown = DropdownButton<undo.UndoActionType?>(
      value: routeType,
      isExpanded: compact,
      underline: compact ? const SizedBox.shrink() : null,
      hint: Text(l10n.allActions),
      items: [
        DropdownMenuItem<undo.UndoActionType?>(
          value: null,
          child: Text(l10n.allActions),
        ),
        ...undo.UndoActionType.values.map(
          (type) => DropdownMenuItem<undo.UndoActionType?>(
            value: type,
            child: Text(type.localizedLabel(l10n)),
          ),
        ),
      ],
      onChanged: (value) {
        _typeFilter = value;
        context.go(
          HistoryRoute.location(
            search: routeQuery.isEmpty ? null : routeQuery,
            type: value,
          ),
        );
      },
    );
    if (!compact) return dropdown;
    // A bare DropdownButton draws its own underline, which on a phone landed
    // next to the search field as a stray line; a bordered pill replaces it.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: dropdown,
    );
  }

  Widget _compactHeader({
    required undo.UndoHistoryState history,
    required List<undo.UndoEntry> entries,
    required undo.UndoHistoryNotifier notifier,
    required String title,
  }) {
    final colors = context.colors;
    final l10n = context.l10n;
    final pillShape = ElevatedButton.styleFrom(
      minimumSize: const Size(0, 48),
      shape: const StadiumBorder(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.history, color: colors.accent.acc),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: context.textTheme.headlineMedium?.copyWith(fontSize: 26),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          l10n.historyEntriesCount(history.entries.length, history.limit),
          style: TextStyle(color: colors.text3),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: history.canUndo ? () => notifier.undo() : null,
                icon: const Icon(LucideIcons.undo2, size: 16),
                label: Text(l10n.undo),
                style: pillShape,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: history.canRedo ? () => notifier.redo() : null,
                icon: const Icon(LucideIcons.redo2, size: 16),
                label: Text(l10n.redo),
                style: pillShape,
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<VoidCallback>(
              tooltip: '',
              icon: const Icon(LucideIcons.ellipsis),
              onSelected: (action) => action(),
              itemBuilder: (context) => [
                _menuItem(
                  LucideIcons.trash2,
                  l10n.clear,
                  history.entries.isEmpty
                      ? null
                      : () => notifier.clearHistory(),
                ),
                _menuItem(
                  LucideIcons.fileDown,
                  l10n.exportJson,
                  history.entries.isEmpty
                      ? null
                      : () => _exportHistory(history),
                ),
                _menuItem(
                  LucideIcons.share2,
                  l10n.exportAndShare,
                  history.entries.isEmpty
                      ? null
                      : () => _exportAndShareHistory(history),
                ),
                _menuItem(
                  LucideIcons.crosshair,
                  l10n.jumpToCurrent,
                  entries.isEmpty
                      ? null
                      : () => _jumpToCurrent(history, entries),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<VoidCallback> _menuItem(
    IconData icon,
    String label,
    VoidCallback? action,
  ) {
    return PopupMenuItem<VoidCallback>(
      value: action,
      enabled: action != null,
      child: Row(
        children: [Icon(icon, size: 16), const SizedBox(width: 8), Text(label)],
      ),
    );
  }

  Widget _sideCards(BuildContext context, undo.UndoHistoryState history) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Image.asset(
              'assets/fireraccoon_logo.png',
              width: 64,
              height: 64,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(22),
                    topRight: Radius.circular(22),
                    bottomRight: Radius.circular(22),
                    bottomLeft: Radius.circular(6),
                  ),
                  border: Border.all(color: colors.border, width: 1.5),
                ),
                child: Text(l10n.historyUndoExplainer),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.historyKeepLimitTitle(history.limit),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.historyKeepLimitStored(history.entries.length),
                style: TextStyle(color: colors.text2, fontSize: 14),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/settings'),
                child: Text(l10n.historyOpenSettings),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final history = ref.watch(undo.undoHistoryProvider);
    final notifier = ref.read(undo.undoHistoryProvider.notifier);
    // The view mode is chosen once, in the header, and every list obeys it.
    final tight = ref.watch(viewModeProvider) == ViewMode.tight;
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final routeState = GoRouterState.of(context);
    final routeQuery = HistoryRoute.searchFrom(routeState) ?? _query;
    final routeType = HistoryRoute.typeFrom(routeState) ?? _typeFilter;
    final compact = MediaQuery.sizeOf(context).width < 1100;

    final entries = history.entries
        .where((entry) {
          final matchesType = routeType == null || entry.type == routeType;
          if (!matchesType) return false;
          if (routeQuery.trim().isEmpty) return true;
          final needle = routeQuery.toLowerCase();
          return entry.type
                  .localizedLabel(l10n)
                  .toLowerCase()
                  .contains(needle) ||
              entry.details.toLowerCase().contains(needle) ||
              entry.title.toLowerCase().contains(needle);
        })
        .toList()
        .reversed
        .toList();

    final now = DateTime.now();
    final today = <undo.UndoEntry>[];
    final yesterday = <undo.UndoEntry>[];
    final older = <undo.UndoEntry>[];
    for (final entry in entries) {
      final localDate = entry.timestampUtc.toLocal();
      final dayDiff = DateUtils.dateOnly(now)
          .difference(DateUtils.dateOnly(localDate))
          .inDays;
      if (dayDiff == 0) {
        today.add(entry);
      } else if (dayDiff == 1) {
        yesterday.add(entry);
      } else {
        older.add(entry);
      }
    }
    final flat = <({String? header, undo.UndoEntry? entry})>[
      if (today.isNotEmpty) (header: l10n.historySectionToday, entry: null),
      ...today.map((entry) => (header: null, entry: entry)),
      if (yesterday.isNotEmpty)
        (header: l10n.historySectionYesterday, entry: null),
      ...yesterday.map((entry) => (header: null, entry: entry)),
      if (older.isNotEmpty) (header: l10n.historySectionOlder, entry: null),
      ...older.map((entry) => (header: null, entry: entry)),
    ];

    final listArea = entries.isEmpty
        ? Center(
            child: Text(
              l10n.noHistoryEntriesMatchFilters,
              style: TextStyle(color: colors.text3),
            ),
          )
        : Container(
            padding: tight
                ? null
                : const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: tight
                ? null
                : BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: colors.border, width: 1.5),
                  ),
            child: ListView.separated(
              controller: _listController,
              itemCount: flat.length,
              separatorBuilder: (_, _) => tight
                  ? Divider(color: colors.border, height: 1)
                  : const SizedBox.shrink(),
              itemBuilder: (context, index) {
                final row = flat[index];
                if (row.header != null) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 6),
                    child: Text(
                      row.header!,
                      style: TextStyle(
                        color: colors.text2,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                }
                final entry = row.entry!;
                final absoluteIndex = history.entries.indexWhere(
                  (item) => item.id == entry.id,
                );
                final isCurrent = absoluteIndex == history.cursor;
                if (tight) {
                  return InkWell(
                    onTap: () =>
                        showHistoryEntryDetails(context: context, entry: entry),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      color: isCurrent ? colors.surface2 : null,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 180,
                            child: Text(
                              entry.type.localizedLabel(l10n),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              entry.details,
                              style: TextStyle(
                                color: colors.text2,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            dateFormat.format(entry.timestampUtc.toLocal()),
                            style: TextStyle(color: colors.text3, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return HistoryEntryRow(
                  entry: entry,
                  time: dateFormat.format(entry.timestampUtc.toLocal()),
                  undone: absoluteIndex > history.cursor,
                  latest: isCurrent,
                  current:
                      isCurrent && history.cursor < history.entries.length - 1,
                  onTap: () =>
                      showHistoryEntryDetails(context: context, entry: entry),
                );
              },
            ),
          );

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: Padding(
        padding: EdgeInsets.all(compact ? 16 : 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (compact)
              _compactHeader(
                history: history,
                entries: entries,
                notifier: notifier,
                title: fun.navHistory,
              )
            else
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Icon(LucideIcons.history, color: colors.accent.acc),
                  const SizedBox(width: 10),
                  Text(fun.navHistory, style: context.textTheme.headlineMedium),
                  Text(
                    l10n.historyEntriesCount(
                      history.entries.length,
                      history.limit,
                    ),
                    style: TextStyle(color: colors.text3),
                  ),
                  ElevatedButton.icon(
                    onPressed: history.canUndo ? () => notifier.undo() : null,
                    icon: const Icon(LucideIcons.undo2, size: 16),
                    label: Text(l10n.undo),
                  ),
                  ElevatedButton.icon(
                    onPressed: history.canRedo ? () => notifier.redo() : null,
                    icon: const Icon(LucideIcons.redo2, size: 16),
                    label: Text(l10n.redo),
                  ),
                  TextButton.icon(
                    onPressed: history.entries.isEmpty
                        ? null
                        : () => notifier.clearHistory(),
                    icon: const Icon(LucideIcons.trash2, size: 16),
                    label: Text(l10n.clear),
                  ),
                  TextButton.icon(
                    onPressed: history.entries.isEmpty
                        ? null
                        : () => _exportHistory(history),
                    icon: const Icon(LucideIcons.fileDown, size: 16),
                    label: Text(l10n.exportJson),
                  ),
                  TextButton.icon(
                    onPressed: history.entries.isEmpty
                        ? null
                        : () => _exportAndShareHistory(history),
                    icon: const Icon(LucideIcons.share2, size: 16),
                    label: Text(l10n.exportAndShare),
                  ),
                  TextButton.icon(
                    onPressed: entries.isEmpty
                        ? null
                        : () => _jumpToCurrent(history, entries),
                    icon: const Icon(LucideIcons.crosshair, size: 16),
                    label: Text(l10n.jumpToCurrent),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            if (compact)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _searchField(routeQuery, routeType),
                  const SizedBox(height: 12),
                  _typeDropdown(routeQuery, routeType, compact: true),
                ],
              )
            else
              Row(
                children: [
                  Expanded(child: _searchField(routeQuery, routeType)),
                  const SizedBox(width: 12),
                  _typeDropdown(routeQuery, routeType, compact: false),
                ],
              ),
            const SizedBox(height: 16),
            Expanded(
              child: compact
                  ? Column(
                      children: [
                        Expanded(child: listArea),
                        const SizedBox(height: 16),
                        _sideCards(context, history),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 3, child: listArea),
                        const SizedBox(width: 24),
                        Expanded(child: _sideCards(context, history)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
