import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/primary_rates_provider.dart';
import '../providers/data_providers.dart';
import '../providers/theme_provider.dart';
import '../providers/view_mode_provider.dart';
import '../router/transactions_route.dart';
import '../router/route_query.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../widgets/entity_header_actions.dart';
import '../widgets/entity_linking_dialog.dart';
import '../widgets/entity_list_layout.dart';
import '../widgets/entity_screen_header.dart';
import '../widgets/payee_detail_panel.dart';
import '../widgets/payee_form_dialog.dart';
import '../widgets/payee_stats.dart';
import '../widgets/payee_tile.dart';

enum _PayeeSort { spent, recent, name }

/// Held apart from the screen, which rebuilds on every letter typed in the
/// search, so the ledger is walked once.
final _payeeStatsProvider = Provider.autoDispose<Map<String, PayeeStats>>(
  (ref) => PayeeStats.byPayee(
    ref.watch(transactionsProvider).value ?? const <Transaction>[],
    rates: ref.watch(primaryRatesProvider),
  ),
);

class PayeesScreen extends ConsumerStatefulWidget {
  const PayeesScreen({super.key});

  @override
  ConsumerState<PayeesScreen> createState() => _PayeesScreenState();
}

class _PayeesScreenState extends ConsumerState<PayeesScreen> {
  _PayeeSort _sort = _PayeeSort.spent;
  String? _selectedId;

  List<Account> _ordered(List<Account> payees, Map<String, PayeeStats> stats) {
    final list = [...payees];
    switch (_sort) {
      case _PayeeSort.name:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case _PayeeSort.spent:
        list.sort(
          (a, b) =>
              (stats[b.name]?.total ?? 0).compareTo(stats[a.name]?.total ?? 0),
        );
      case _PayeeSort.recent:
        final epoch = DateTime.fromMillisecondsSinceEpoch(0);
        list.sort(
          (a, b) => (stats[b.name]?.lastPaid ?? epoch).compareTo(
            stats[a.name]?.lastPaid ?? epoch,
          ),
        );
    }
    return list;
  }

  /// Phone has no room for a side panel, so the same panel opens as a sheet.
  void _openSheet(Account payee) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _PayeeSheet(payeeId: payee.id),
    );
  }

  Widget _actions(Account payee) => EntityHeaderActions(
    onLink: () => showEntityLinkingDialog(
      context: context,
      ref: ref,
      sourceType: EntityLinkingSourceType.payee,
      sourceName: payee.name,
    ),
    onEdit: () => showPayeeFormDialog(context: context, ref: ref, payee: payee),
    onDelete: () => deletePayee(context, ref, payee),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final uri = GoRouterState.of(context).uri;
    final searchQuery = RouteQuery.searchFrom(uri) ?? '';
    final payeesAsync = ref.watch(payeesProvider);
    final stats = ref.watch(_payeeStatsProvider);
    final width = MediaQuery.sizeOf(context).width;
    final viewMode = ref.watch(viewModeProvider);
    final roomy = viewMode == ViewMode.standard;
    final wide = roomy && width >= 900;
    final narrow = width < 600;

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: payeesAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) =>
            Center(child: Text(l10n.errorGeneric(readableError(e)))),
        data: (payees) {
          final needle = searchQuery.toLowerCase();
          final filtered = _ordered(
            payees
                .where(
                  (p) =>
                      needle.isEmpty ||
                      p.name.toLowerCase().contains(needle) ||
                      (p.iban != null &&
                          p.iban!.toLowerCase().contains(needle)),
                )
                .toList(),
            stats,
          );
          final biggest = filtered.fold<double>(
            0,
            (m, p) =>
                (stats[p.name]?.total ?? 0) > m ? stats[p.name]!.total : m,
          );
          Account? selected;
          for (final p in filtered) {
            if (p.id == _selectedId) selected = p;
          }
          selected ??= filtered.isEmpty ? null : filtered.first;
          final selectedId = selected?.id;

          final controls = Wrap(
            spacing: 20,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: narrow ? double.infinity : 360,
                child: _PayeeSearchBox(searchQuery: searchQuery, uri: uri),
              ),
              _SortSwitch(
                value: _sort,
                onChanged: (v) => setState(() => _sort = v),
              ),
            ],
          );

          final Widget list;
          if (filtered.isEmpty) {
            list = Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  searchQuery.isEmpty
                      ? l10n.noPayeesCreateFirst
                      : l10n.noPayeesMatching(searchQuery),
                  style: TextStyle(color: colors.text3, fontSize: 14),
                ),
              ),
            );
          } else if (!roomy) {
            Widget row(Account p, {required bool dense}) => PayeeRow(
              payee: p,
              stats: stats[p.name],
              dense: dense,
              trailing: _actions(p),
              onTap: () =>
                  context.go(TransactionsRoute.location(account: p.name)),
            );
            list = EntityListLayout(
              gridItems: const [],
              compactItems: [for (final p in filtered) row(p, dense: false)],
              tightItems: [for (final p in filtered) row(p, dense: true)],
            );
          } else if (wide) {
            list = LayoutBuilder(
              builder: (context, box) {
                const gap = 12.0;
                final cols = ((box.maxWidth + gap) / (250 + gap)).floor().clamp(
                  1,
                  6,
                );
                final cardWidth = (box.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final p in filtered)
                      SizedBox(
                        width: cardWidth,
                        child: PayeeCard(
                          payee: p,
                          stats: stats[p.name],
                          share: biggest == 0
                              ? 0
                              : (stats[p.name]?.total ?? 0) / biggest,
                          selected: p.id == selectedId,
                          onTap: () => setState(() => _selectedId = p.id),
                        ),
                      ),
                  ],
                );
              },
            );
          } else {
            list = Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.border, width: 1.5),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < filtered.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: colors.divider),
                    PayeeRow(
                      payee: filtered[i],
                      stats: stats[filtered[i].name],
                      onTap: () => _openSheet(filtered[i]),
                    ),
                  ],
                ],
              ),
            );
          }

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(narrow ? 16 : 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EntityScreenHeader(
                  title: l10n.navPayees,
                  subtitle: l10n.navPayeesSubtitle,
                  createLabel: l10n.newPayeeLabel,
                  onCreate: () =>
                      showPayeeFormDialog(context: context, ref: ref),
                ),
                const SizedBox(height: 20),
                controls,
                const SizedBox(height: 20),
                if (wide && selected != null)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: list),
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 360,
                        child: PayeeDetailPanel(
                          key: ValueKey(selected.id),
                          payee: selected,
                          stats: stats[selected.name],
                        ),
                      ),
                    ],
                  )
                else
                  list,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PayeeSheet extends ConsumerWidget {
  final String payeeId;
  const _PayeeSheet({required this.payeeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payees = ref.watch(payeesProvider).value;
    Account? payee;
    for (final p in payees ?? const <Account>[]) {
      if (p.id == payeeId) payee = p;
    }
    if (payee == null) {
      // Deleted from inside the sheet: nothing left to show.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }
    final stats = ref.watch(_payeeStatsProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: PayeeDetailPanel(
          payee: payee,
          stats: stats[payee.name],
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

class _SortSwitch extends StatelessWidget {
  final _PayeeSort value;
  final ValueChanged<_PayeeSort> onChanged;
  const _SortSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final labels = {
      _PayeeSort.spent: l10n.payeeSortSpent,
      _PayeeSort.recent: l10n.payeeSortRecent,
      _PayeeSort.name: l10n.payeeSortName,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.payeeSortLabel,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: colors.text2,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.sunken,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in labels.entries)
                  Flexible(
                    child: Semantics(
                      button: true,
                      selected: e.key == value,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => onChanged(e.key),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: e.key == value ? colors.surface : null,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              e.value,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: e.key == value
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: e.key == value
                                    ? colors.text
                                    : colors.text2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PayeeSearchBox extends ConsumerStatefulWidget {
  final String searchQuery;
  final Uri uri;

  const _PayeeSearchBox({required this.searchQuery, required this.uri});

  @override
  ConsumerState<_PayeeSearchBox> createState() => _PayeeSearchBoxState();
}

class _PayeeSearchBoxState extends ConsumerState<_PayeeSearchBox> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant _PayeeSearchBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _controller.text &&
        widget.searchQuery != oldWidget.searchQuery) {
      _controller.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(offset: widget.searchQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    context.go(RouteQuery.withSearch(widget.uri, val));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: colors.border, width: 1.5),
    );

    return SizedBox(
      height: 48,
      child: TextField(
        controller: _controller,
        onChanged: _onSearchChanged,
        style: TextStyle(color: colors.text, fontSize: 15),
        decoration: InputDecoration(
          hintText: fun.search,
          hintStyle: TextStyle(color: colors.text3, fontSize: 15),
          prefixIcon: Icon(LucideIcons.search, size: 18, color: colors.text3),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  tooltip: context.l10n.clear,
                  icon: Icon(LucideIcons.x, size: 14, color: colors.text3),
                  onPressed: () {
                    _controller.clear();
                    _onSearchChanged('');
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              : null,
          filled: true,
          fillColor: colors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: colors.accent.acc, width: 1.5),
          ),
        ),
      ),
    );
  }
}
