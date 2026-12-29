import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'budget_month_bars.dart';
import 'transactions_expanded_panel.dart';

/// An open budget: its months this year and the rows behind them.
///
/// The rows follow the selected period until a month bar is picked, then that
/// month, so a bar can be checked against what was actually spent in it.
class BudgetActivity extends ConsumerStatefulWidget {
  const BudgetActivity({
    super.key,
    required this.budgetId,
    required this.currencySymbol,
    required this.period,
  });

  final String budgetId;
  final String currencySymbol;
  final PeriodSelection period;

  @override
  ConsumerState<BudgetActivity> createState() => _BudgetActivityState();
}

class _BudgetActivityState extends ConsumerState<BudgetActivity> {
  DateTime? _month;
  List<Transaction>? _transactions;
  Object? _loadError;
  bool _loading = false;

  // Picking months quickly starts overlapping reads; only the latest may land.
  int _request = 0;

  DateRangeBounds get _range {
    final month = _month;
    if (month == null) return widget.period.range(reference: clock.now());
    return DateRangeBounds(
      start: month,
      end: DateTime(month.year, month.month + 1),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant BudgetActivity oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period ||
        oldWidget.budgetId != widget.budgetId) {
      _month = null;
      _load();
    }
  }

  Future<void> _load() async {
    final request = ++_request;
    final range = _range;
    setState(() {
      _loading = true;
      _transactions = null;
      _loadError = null;
    });
    List<Transaction> rows;
    try {
      final service = ref.read(apiServiceProvider);
      rows = service == null
          ? const []
          : await service.getBudgetTransactions(
              widget.budgetId,
              start: range.start,
              end: range.end,
            );
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
      return;
    }
    if (!mounted || request != _request) return;
    setState(() {
      _transactions = filterByDateRange(rows, range, (row) => row.date);
      _loading = false;
    });
  }

  void _pick(DateTime? month) {
    _month = month == _month ? null : month;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final month = _month;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BudgetMonthBars(
          budgetId: widget.budgetId,
          currencySymbol: widget.currencySymbol,
          selectedMonth: month,
          onSelectMonth: _pick,
        ),
        const SizedBox(height: 16),
        TransactionsExpandedPanel(
          loading: _loading,
          transactions: _transactions,
          loadError: _loadError,
          emptyLabel: l10n.noTransactionsForBudget,
          onTransactionMutated: _load,
          headerWidget: month == null
              ? Text(
                  l10n.budgetMonthPickHint,
                  style: TextStyle(color: colors.text3, fontSize: 12),
                )
              : Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: Text(format.formatMonthYear(month)),
                    onDeleted: () => _pick(null),
                    deleteButtonTooltipMessage: l10n.budgetMonthBackToPeriod,
                  ),
                ),
        ),
      ],
    );
  }
}
