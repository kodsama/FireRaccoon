import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../theme/app_theme.dart';
import '../providers/budget_period_providers.dart';
import '../providers/budget_year_providers.dart';
import '../providers/data_providers.dart';
import '../providers/undo_history_provider.dart';
import '../providers/theme_provider.dart';
import '../router/budgets_route.dart';
import '../router/route_navigation.dart';
import '../router/route_query.dart';
import '../utils/app_feedback.dart';
import '../utils/budget_summary.dart';
import '../utils/budget_year.dart';
import '../utils/search_filter.dart';
import '../utils/create_flows.dart';
import '../widgets/budget_form_dialog.dart';
import '../widgets/budget_month_bars.dart';
import '../widgets/budget_over_line.dart';
import '../widgets/budget_pace.dart';
import '../widgets/budget_summary_cards.dart';
import '../widgets/budget_year_grid.dart';
import '../widgets/budget_suggestions_section.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/entity_header_actions.dart';
import '../widgets/entity_list_layout.dart';
import '../widgets/entity_screen_header.dart';
import '../widgets/expandable_entity_shell.dart';
import '../widgets/transactions_expanded_panel.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../utils/locale_formatting.dart';
import '../providers/selected_period_provider.dart';
import '../widgets/period_selector.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final period = ref.watch(selectedPeriodProvider);
    final format = ref.watch(localeFormattingProvider);
    final expandedBudget = BudgetsRoute.budgetFrom(GoRouterState.of(context));
    final searchQuery = RouteQuery.searchFrom(GoRouterState.of(context).uri);
    final budgetsAsync = ref.watch(budgetsProvider);
    final metricsAsync = ref.watch(budgetPeriodMetricsProvider(period));

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: budgetsAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (budgets) {
          final visibleBudgets = budgets
              .where((b) => b.matchesSearch(searchQuery))
              .toList();
          final metrics = metricsAsync.value;
          final header = EntityScreenHeader(
            title: fun.budgetsTitle,
            createLabel: fun.newBudget,
            onCreate: () => openCreateBudgetDialog(context, ref),
          );
          // Cards drawn before their period figures arrive read every budget
          // as on track and then change under the user, so until the figures
          // for this period exist the page says it is loading and nothing else.
          if (metrics == null && budgets.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header,
                  const SizedBox(height: 24),
                  Expanded(
                    child: metricsAsync.hasError
                        ? Center(
                            child: Text(
                              l10n.errorGeneric(metricsAsync.error.toString()),
                            ),
                          )
                        : const Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                // A refresh keeps the figures on screen and says it is working.
                if (metricsAsync.isLoading)
                  const LinearProgressIndicator(minHeight: 2)
                else
                  const SizedBox(height: 2),
                const SizedBox(height: 22),
                if (metrics != null && budgets.isNotEmpty) ...[
                  BudgetSummaryCards(
                    summary: summarizeBudgets(
                      metrics: budgets.map(
                        (b) => metrics[b.id] ?? _fallbackMetrics(b, period),
                      ),
                      range: period.range(reference: clock.now()),
                      now: clock.now(),
                    ),
                    periodLabel: periodSelectionLabel(period, l10n, format),
                    currencySymbol:
                        ref
                            .watch(primaryCurrencyProvider)
                            .asData
                            ?.value
                            .symbol ??
                        '',
                    format: format,
                  ),
                  const SizedBox(height: 24),
                ],
                const BudgetSuggestionsSection(),
                EntityListLayout(
                  gridItems: visibleBudgets
                      .map(
                        (b) => _BudgetCard(
                          budget: b,
                          period: period,
                          metrics: metrics?[b.id],
                          isExpandedFromRoute: expandedBudget == b.name,
                        ),
                      )
                      .toList(),
                  compactItems: visibleBudgets
                      .map(
                        (b) => _BudgetCompactRow(
                          budget: b,
                          period: period,
                          metrics: metrics?[b.id],
                          isExpandedFromRoute: expandedBudget == b.name,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 32),
                BudgetYearGrid(budgets: visibleBudgets),
              ],
            ),
          );
        },
      ),
    );
  }
}

String? _budgetCadenceLabel(Budget budget, AppLocalizations l10n) {
  final period = budget.autoBudgetPeriod;
  if (period == null || budget.autoBudgetAmount <= 0) return null;
  return period.localizedCadence(l10n);
}

/// The figures a card's header shows. In the current year's view they are the
/// months the bars and the year total add up, so a monthly budget with a limit
/// missing from some months reads the same here as there. Elsewhere the
/// period's own read stands.
BudgetPeriodMetrics _headerMetrics({
  required WidgetRef ref,
  required Budget budget,
  required BudgetPeriodMetrics? metrics,
  required PeriodSelection period,
}) {
  final now = clock.now();
  final yearMetrics = yearViewMetrics(
    year: ref.watch(budgetYearProvider).value,
    budgetId: budget.id,
    range: period.range(reference: now),
    now: now,
  );
  return yearMetrics ?? metrics ?? _fallbackMetrics(budget, period);
}

BudgetPeriodMetrics _fallbackMetrics(Budget budget, PeriodSelection period) {
  return resolveBudgetPeriodMetrics(
    budget: budget,
    viewingRange: period.range(reference: clock.now()),
    transactions: const [],
  );
}

String _budgetInfoLine({
  required Budget budget,
  required PeriodSelection period,
  required BudgetPeriodMetrics metrics,
  required AppLocalizations l10n,
  required LocaleFormatting format,
  required String currencySymbol,
}) {
  final cadence = _budgetCadenceLabel(budget, l10n);
  if (cadence != null) {
    return l10n.budgetPerPeriod(
      format.formatMoney(budget.autoBudgetAmount, currencySymbol),
      cadence,
    );
  }
  return l10n.ofAmount(
    format.formatMoney(budget.autoBudgetAmount, currencySymbol),
  );
}

String _budgetLimitLine({
  required Budget budget,
  required PeriodSelection period,
  required BudgetPeriodMetrics metrics,
  required AppLocalizations l10n,
  required LocaleFormatting format,
  required String currencySymbol,
}) {
  final viewPeriod = periodSelectionLabel(period, l10n, format);
  final limitText = format.formatMoney(metrics.periodLimit, currencySymbol);

  if (metrics.periodLimit != budget.autoBudgetAmount) {
    return l10n.budgetLimitForPeriod(limitText, viewPeriod);
  }

  return l10n.ofAmount(limitText);
}

class _BudgetCard extends ConsumerStatefulWidget {
  final Budget budget;
  final PeriodSelection period;
  final BudgetPeriodMetrics? metrics;
  final bool isExpandedFromRoute;

  const _BudgetCard({
    required this.budget,
    required this.period,
    required this.metrics,
    required this.isExpandedFromRoute,
  });

  @override
  ConsumerState<_BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends ConsumerState<_BudgetCard> {
  List<Transaction>? _transactions;
  bool _loadingTx = false;

  bool get _expanded => widget.isExpandedFromRoute;

  @override
  void initState() {
    super.initState();
    if (_expanded) _loadTransactions();
  }

  @override
  void didUpdateWidget(covariant _BudgetCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The fetch is range-scoped, so a period/date change invalidates any
    // previously loaded rows.
    final filtersChanged = oldWidget.period != widget.period;
    if (!_expanded) {
      _transactions = null;
      _loadingTx = false;
    } else if (filtersChanged || (_transactions == null && !_loadingTx)) {
      _transactions = null;
      _loadTransactions();
    }
  }

  Future<void> _loadTransactions() async {
    setState(() => _loadingTx = true);
    try {
      final service = ref.read(apiServiceProvider);
      if (service != null) {
        final range = widget.period.range(reference: clock.now());
        final txs = await service.getBudgetTransactions(
          widget.budget.id,
          start: range.start,
          end: range.end,
        );
        if (mounted) {
          setState(() {
            _transactions = txs;
            _loadingTx = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingTx = false;
          _transactions = [];
        });
      }
    }
  }

  void _toggleExpand() {
    context.goPreservingSearch(
      BudgetsRoute.location(budget: _expanded ? null : widget.budget.name),
    );
  }

  List<Transaction>? get _visibleTransactions {
    if (_transactions == null) return null;
    return filterByDateRange(
      _transactions!,
      widget.period.range(reference: clock.now()),
      (transaction) => transaction.date,
    );
  }

  Future<void> _deleteBudget() async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: context.l10n.deleteBudget,
      message: context.l10n.deleteBudgetConfirmBody(widget.budget.name),
      confirmLabel: context.l10n.delete,
    );
    if (confirmed == true) {
      try {
        final service = ref.read(apiServiceProvider);
        await service?.deleteBudget(widget.budget.id);
        ref
            .read(undoHistoryProvider.notifier)
            .record(
              title: 'Budget deleted',
              details: 'Deleted budget "${widget.budget.name}"',
              type: UndoActionType.budgetDelete,
              undoPayload: {
                'name': widget.budget.name,
                'amount': widget.budget.autoBudgetAmount,
                'currencyCode':
                    widget.budget.currencyCode ??
                    ref.read(primaryCurrencyProvider).asData?.value.code ??
                    '',
              },
              redoPayload: {'budgetId': widget.budget.id},
            );
        ref.invalidate(budgetsProvider);
        ref.invalidate(budgetPeriodMetricsProvider);
        ref.invalidate(budgetMonthReadsProvider);
        if (mounted) {
          showInfoToast(
            context,
            context.l10n.budgetDeleted(widget.budget.name),
          );
        }
      } catch (e) {
        if (mounted) {
          reportError(
            context,
            context.l10n.failedToDeleteBudget(readableError(e)),
            error: e,
          );
        }
      }
    }
  }

  void _editBudget() {
    showBudgetFormDialog(context: context, ref: ref, budget: widget.budget);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final b = widget.budget;
    // Firefly leaves a budget's auto-budget currency unset unless somebody
    // chose one, so these figures are in the ledger's primary currency and
    // that is what has to be shown. They used to fall back to the euro.
    final currencySymbol =
        b.currencySymbol ??
        ref.watch(primaryCurrencyProvider).asData?.value.symbol ??
        '';
    final metrics = _headerMetrics(
      ref: ref,
      budget: b,
      metrics: widget.metrics,
      period: widget.period,
    );
    final spent = metrics.spent;
    final periodLimit = metrics.periodLimit;
    final progress = periodLimit > 0 ? spent / periodLimit : 0.0;
    final isOver = periodLimit > 0 && spent > periodLimit;
    final remaining = periodLimit - spent;
    final pace = budgetPace(
      spent: spent,
      limit: periodLimit,
      range: widget.period.range(reference: clock.now()),
      now: clock.now(),
    );
    final budgetInfo = _budgetInfoLine(
      budget: b,
      period: widget.period,
      metrics: metrics,
      l10n: l10n,
      format: format,
      currencySymbol: currencySymbol,
    );
    final limitLine = _budgetLimitLine(
      budget: b,
      period: widget.period,
      metrics: metrics,
      l10n: l10n,
      format: format,
      currencySymbol: currencySymbol,
    );

    return ExpandableEntityCard(
      expanded: _expanded,
      onToggleExpand: _toggleExpand,
      expandedChild: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BudgetMonthBars(budgetId: b.id, currencySymbol: currencySymbol),
          const SizedBox(height: 16),
          TransactionsExpandedPanel(
            loading: _loadingTx,
            transactions: _visibleTransactions,
            emptyLabel: l10n.noTransactionsForBudget,
            onTransactionMutated: _loadTransactions,
          ),
        ],
      ),
      header: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    b.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                EntityHeaderActions(
                  leading: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isOver
                            ? colors.danger.withValues(alpha: 0.1)
                            : colors.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isOver
                            ? l10n.budgetStatusOver
                            : l10n.budgetStatusOnTrack,
                        style: TextStyle(
                          color: isOver ? colors.danger : colors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  onEdit: _editBudget,
                  onDelete: _deleteBudget,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              budgetInfo,
              style: TextStyle(color: colors.text2, fontSize: 13),
            ),
            const SizedBox(height: 4),
            BudgetOverLine(budgetId: b.id),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Both sides give way rather than overflow: a symbol made of
                // letters carries a space now, and kr 16,880.00 / kr 20,000.00
                // is wider than the row it used to fit in.
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fun.spent,
                        style: TextStyle(color: colors.text3, fontSize: 12),
                      ),
                      Text(
                        format.formatMoney(spent, currencySymbol),
                        style: TextStyle(
                          fontFamily: AppTypography.figureFont,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Text(
                    limitLine,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: colors.text2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            BudgetPaceBar(
              progress: progress,
              pace: pace,
              todayLabel: l10n.budgetTodayMark,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isOver
                      ? l10n.overBudget(
                          format.formatMoney(remaining.abs(), currencySymbol),
                        )
                      : l10n.leftInBudget(
                          format.formatMoney(remaining, currencySymbol),
                        ),
                  style: TextStyle(
                    color: isOver ? colors.danger : colors.text2,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BudgetPaceNote(
                    pace: pace,
                    isOver: isOver,
                    remaining: remaining,
                    format: (v) => format.formatMoney(v, currencySymbol),
                  ),
                ),
                ExpandChevron(expanded: _expanded),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetCompactRow extends ConsumerStatefulWidget {
  final Budget budget;
  final PeriodSelection period;
  final BudgetPeriodMetrics? metrics;
  final bool isExpandedFromRoute;

  const _BudgetCompactRow({
    required this.budget,
    required this.period,
    required this.metrics,
    required this.isExpandedFromRoute,
  });

  @override
  ConsumerState<_BudgetCompactRow> createState() => _BudgetCompactRowState();
}

class _BudgetCompactRowState extends ConsumerState<_BudgetCompactRow> {
  List<Transaction>? _transactions;
  bool _loadingTx = false;

  bool get _expanded => widget.isExpandedFromRoute;

  @override
  void initState() {
    super.initState();
    if (_expanded) _loadTransactions();
  }

  @override
  void didUpdateWidget(covariant _BudgetCompactRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The fetch is range-scoped, so a period/date change invalidates any
    // previously loaded rows.
    final filtersChanged = oldWidget.period != widget.period;
    if (!_expanded) {
      _transactions = null;
      _loadingTx = false;
    } else if (filtersChanged || (_transactions == null && !_loadingTx)) {
      _transactions = null;
      _loadTransactions();
    }
  }

  Future<void> _loadTransactions() async {
    setState(() => _loadingTx = true);
    try {
      final service = ref.read(apiServiceProvider);
      if (service != null) {
        final range = widget.period.range(reference: clock.now());
        final txs = await service.getBudgetTransactions(
          widget.budget.id,
          start: range.start,
          end: range.end,
        );
        if (mounted) {
          setState(() {
            _transactions = txs;
            _loadingTx = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingTx = false;
          _transactions = [];
        });
      }
    }
  }

  void _toggleExpand() {
    context.goPreservingSearch(
      BudgetsRoute.location(budget: _expanded ? null : widget.budget.name),
    );
  }

  List<Transaction>? get _visibleTransactions {
    if (_transactions == null) return null;
    return filterByDateRange(
      _transactions!,
      widget.period.range(reference: clock.now()),
      (transaction) => transaction.date,
    );
  }

  Future<void> _deleteBudget() async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: context.l10n.deleteBudget,
      message: context.l10n.deleteBudgetConfirmBody(widget.budget.name),
      confirmLabel: context.l10n.delete,
    );
    if (confirmed == true) {
      try {
        final service = ref.read(apiServiceProvider);
        await service?.deleteBudget(widget.budget.id);
        ref
            .read(undoHistoryProvider.notifier)
            .record(
              title: 'Budget deleted',
              details: 'Deleted budget "${widget.budget.name}"',
              type: UndoActionType.budgetDelete,
              undoPayload: {
                'name': widget.budget.name,
                'amount': widget.budget.autoBudgetAmount,
                'currencyCode':
                    widget.budget.currencyCode ??
                    ref.read(primaryCurrencyProvider).asData?.value.code ??
                    '',
              },
              redoPayload: {'budgetId': widget.budget.id},
            );
        ref.invalidate(budgetsProvider);
        ref.invalidate(budgetPeriodMetricsProvider);
        ref.invalidate(budgetMonthReadsProvider);
        if (mounted) {
          showInfoToast(
            context,
            context.l10n.budgetDeleted(widget.budget.name),
          );
        }
      } catch (e) {
        if (mounted) {
          reportError(
            context,
            context.l10n.failedToDeleteBudget(readableError(e)),
            error: e,
          );
        }
      }
    }
  }

  void _editBudget() {
    showBudgetFormDialog(context: context, ref: ref, budget: widget.budget);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final b = widget.budget;
    // Firefly leaves a budget's auto-budget currency unset unless somebody
    // chose one, so these figures are in the ledger's primary currency and
    // that is what has to be shown. They used to fall back to the euro.
    final currencySymbol =
        b.currencySymbol ??
        ref.watch(primaryCurrencyProvider).asData?.value.symbol ??
        '';
    final metrics = _headerMetrics(
      ref: ref,
      budget: b,
      metrics: widget.metrics,
      period: widget.period,
    );
    final spent = metrics.spent;
    final periodLimit = metrics.periodLimit;
    final progress = periodLimit > 0 ? spent / periodLimit : 0.0;
    final isOver = periodLimit > 0 && spent > periodLimit;
    final remaining = periodLimit - spent;
    final budgetInfo = _budgetInfoLine(
      budget: b,
      period: widget.period,
      metrics: metrics,
      l10n: l10n,
      format: format,
      currencySymbol: currencySymbol,
    );

    return ExpandableEntityCompactRow(
      expanded: _expanded,
      onToggleExpand: _toggleExpand,
      expandedChild: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BudgetMonthBars(budgetId: b.id, currencySymbol: currencySymbol),
          const SizedBox(height: 16),
          TransactionsExpandedPanel(
            loading: _loadingTx,
            transactions: _visibleTransactions,
            emptyLabel: l10n.noTransactionsForBudget,
            onTransactionMutated: _loadTransactions,
          ),
        ],
      ),
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    b.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  l10n.budgetSpentFraction(
                    format.formatMoney(spent, currencySymbol),
                    format.formatMoney(periodLimit, currencySymbol),
                  ),
                  style: TextStyle(
                    fontFamily: AppTypography.figureFont,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                EntityHeaderActions(
                  iconSize: 16,
                  onEdit: _editBudget,
                  onDelete: _deleteBudget,
                ),
                const SizedBox(width: 4),
                ExpandChevron(expanded: _expanded, size: 16),
              ],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                budgetInfo,
                style: TextStyle(color: colors.text3, fontSize: 12),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: BudgetOverLine(budgetId: b.id),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: colors.surface2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isOver ? colors.danger : colors.accent.acc,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isOver
                      ? l10n.overBudget(
                          format.formatMoney(remaining.abs(), currencySymbol),
                        )
                      : l10n.leftInBudget(
                          format.formatMoney(remaining, currencySymbol),
                        ),
                  style: TextStyle(
                    color: isOver ? colors.danger : colors.text3,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
