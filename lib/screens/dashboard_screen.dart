import 'package:material_ui/material_ui.dart';
import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../providers/primary_rates_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/data_providers.dart';
import '../router/accounts_route.dart';
import '../router/budgets_route.dart';
import '../router/dashboard_route.dart';
import '../router/piggy_banks_route.dart';
import '../router/stats_route.dart';
import '../router/projection_route.dart';
import '../router/route_navigation.dart';
import '../router/route_query.dart';
import '../router/transactions_route.dart';
import '../utils/app_feedback.dart';
import '../utils/search_filter.dart';
import '../utils/create_flows.dart';
import '../theme/app_theme.dart';
import '../utils/display_labels.dart';
import '../widgets/entity_screen_header.dart';
import '../widgets/loading_body.dart';
import '../widgets/not_connected_view.dart';
import '../widgets/simple_charts.dart';
import '../widgets/fun_decorated_surface.dart';
import '../widgets/money_flow_card.dart';
import '../widgets/raccoon_notes_card.dart';

import '../l10n/app_localizations.dart';
import '../l10n/fun_l10n.dart';
import '../l10n/l10n_extensions.dart';
import '../utils/locale_formatting.dart';
import '../providers/selected_period_provider.dart';
import '../widgets/period_selector.dart';
import '../providers/locale_provider.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/account_classification_provider.dart';
import '../providers/main_accounts_provider.dart';
import '../providers/people_providers.dart';
import '../utils/layout_breakpoints.dart';
import '../widgets/everyday_balance_hero.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  void _navigate(DashboardRouteFilters filters) {
    context.goPreservingSearch(DashboardRoute.location(tab: filters.tab));
  }

  void _openPrognosis() {
    context.goPreservingSearch(ProjectionRoute.location());
  }

  void _openTransactions() {
    context.goPreservingSearch(TransactionsRoute.location());
  }

  void _openIncome(DashboardRouteFilters filters) {
    context.goPreservingSearch(
      StatsRoute.location(types: const {TransactionTypeFilter.income}),
    );
  }

  void _openExpenses(DashboardRouteFilters filters) {
    context.goPreservingSearch(
      StatsRoute.location(types: const {TransactionTypeFilter.expense}),
    );
  }

  void _openProjection() {
    context.goPreservingSearch(ProjectionRoute.location());
  }

  void _openAccounts() {
    context.goPreservingSearch(AccountsRoute.location());
  }

  void _openBudgets() {
    context.goPreservingSearch(BudgetsRoute.location());
  }

  void _openRaccoonNote(RaccoonNote note) {
    switch (note) {
      case UncategorisedNote():
        context.goPreservingSearch(
          TransactionsRoute.location(
            missingFields: const {TransactionField.category},
          ),
        );
      case JarNearTargetNote():
        context.goPreservingSearch(PiggyBanksRoute.location());
      case BudgetAheadNote():
        _openBudgets();
      case TopUpNote():
        _openProjection();
    }
  }

  ({
    DateRangeBounds range,
    DateRangeBounds? comparison,
    String periodLabel,
    String? comparisonPeriodLabel,
  })
  _periodContext(
    PeriodSelection selection,
    AppLocalizations l10n,
    LocaleFormatting format,
  ) {
    final now = clock.now();
    final range = selection.range(reference: now);
    final comparison = selection.previous(reference: now);
    final periodLabel = periodSelectionLabel(selection, l10n, format);
    final comparisonPeriodLabel = comparison == null
        ? null
        : localizedDashboardComparisonLabel(l10n, format, selection);
    return (
      range: range,
      comparison: comparison,
      periodLabel: periodLabel,
      comparisonPeriodLabel: comparisonPeriodLabel,
    );
  }

  Widget _greetingHeader() {
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final now = clock.now();
    final greeting = switch (now.hour) {
      < 12 => l10n.greetingMorning,
      < 18 => l10n.greetingAfternoon,
      _ => l10n.greetingEvening,
    };
    return EntityScreenHeader(
      leading: const FunLogo(width: 56, height: 56),
      title: greeting,
      subtitle:
          '${format.formatWeekdayName(now.weekday)}, ${format.formatDayMonth(now)}',
      createLabel: l10n.addButton,
      onCreate: () => openNewTransactionFlow(
        context,
        ref,
        type: 'withdrawal',
        lockType: false,
        invalidateTransactions: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final filters = DashboardRoute.filtersFrom(GoRouterState.of(context));
    final searchQuery = RouteQuery.searchFrom(GoRouterState.of(context).uri);
    final tab = filters.tab;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(left: 30, right: 30, top: 26, bottom: 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _greetingHeader(),
          const SizedBox(height: 20),
          Center(
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LayoutPill(fun.tabInsights, DashboardTab.insights, tab, (t) {
                    _navigate(DashboardRouteFilters(tab: t));
                  }),
                  _LayoutPill(fun.tabAccounts, DashboardTab.accounts, tab, (t) {
                    _navigate(DashboardRouteFilters(tab: t));
                  }),
                  _LayoutPill(fun.tabFocus, DashboardTab.focus, tab, (t) {
                    _navigate(DashboardRouteFilters(tab: t));
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (tab == DashboardTab.insights)
            _buildInsightsLayout(context, filters, searchQuery),
          if (tab == DashboardTab.accounts)
            _buildAccountsLayout(context, filters, searchQuery),
          if (tab == DashboardTab.focus)
            _buildFocusLayout(context, filters, searchQuery),
        ],
      ),
    );
  }

  Widget _buildInsightsLayout(
    BuildContext context,
    DashboardRouteFilters filters,
    String? searchQuery,
  ) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final languageCode = ref.watch(localeProvider).languageCode;
    final transactionsAsync = ref.watch(transactionsProvider);

    return transactionsAsync.when(
      skipLoadingOnReload: true,
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => transactionsAsync.isLoading
          ? const LoadingBody()
          : LoadFailureView(
              error: error,
              message: l10n.errorLoadingData(readableError(error)),
            ),
      data: (_) {
        final period = _periodContext(
          ref.watch(selectedPeriodProvider),
          l10n,
          format,
        );
        final selection = ref.watch(selectedPeriodProvider);
        final netWorth = ref.watch(netWorthBreakdownProvider);
        final kpis = ref.watch(
          dashboardKpisProvider((
            period: selection,
            periodLabel: period.periodLabel,
          )),
        );
        final cashFlow = ref.watch(
          cashFlowBucketsProvider((
            period: selection,
            languageCode: languageCode,
          )),
        );
        final recent = recentTransactions(
          ref.watch(filteredTransactionsProvider),
          period.range,
        ).where((t) => t.matchesSearch(searchQuery)).toList();
        final outlook = ref.watch(endOfMonthOutlookProvider);

        final safe = ref.watch(safeToSpendProvider);
        final health = ref.watch(budgetHealthProvider);
        final lookahead = ref.watch(ninetyDayOutlookProvider);
        final rates = ref.watch(primaryRatesProvider);
        final raccoonNoteList = dashboardAttention(
          transactions:
              ref.watch(uncategorisedLedgerProvider).asData?.value ?? const [],
          piggyBanks: ref.watch(piggyBanksProvider).asData?.value ?? const [],
          budgets: ref.watch(budgetsProvider).asData?.value ?? const [],
          reference: clock.now(),
          period: period.range,
          topUps: ref.watch(topUpNeedsProvider),
          rates: rates,
        ).notes;
        final uncounted = ref.watch(uncountedCurrenciesProvider);
        final assets = ref.watch(assetAccountsProvider);
        final mainAccounts = ref.watch(mainAccountsProvider);
        final mainBalance = ref.watch(mainAccountsBalanceProvider);
        final mainTitle = mainAccounts.length > 1
            ? l10n.mainAccountsCombined(mainAccounts.length)
            : fun.everydayAccount;
        final classifications = ref.watch(accountClassificationProvider);
        final savings = [
          for (final account in assets)
            if (getCategoryForAccount(account, classifications) ==
                AccountCategory.savings)
              account,
        ];
        final savingsTotal = (rates?.accounts(savings) ?? savings).fold(
          0.0,
          (sum, a) => sum + a.currentBalance,
        );
        final compactHero =
            MediaQuery.sizeOf(context).width < kSidebarBreakpoint;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RaccoonNotesCard(
              notes: raccoonNoteList,
              currency: kpis.currency,
              format: format,
              onAction: _openRaccoonNote,
              periodLabel: period.periodLabel,
            ),
            if (raccoonNoteList.isNotEmpty) const SizedBox(height: 16),
            if (uncounted.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  l10n.totalsLeaveOut(uncounted.join(', ')),
                  style: TextStyle(color: colors.text2, fontSize: 13),
                ),
              ),
            _ResponsiveKpiGrid(
              cards: [
                mainAccounts.isEmpty
                    ? _KPICard(
                        fun.totalBalance,
                        format.formatMoney(kpis.totalBalance, kpis.currency),
                        '',
                        true,
                        LucideIcons.wallet,
                        onTap: _openTransactions,
                        tooltip: fun.totalBalance,
                        breakdownRows: [
                          (
                            l10n.filterAssetsShort,
                            format.formatMoney(netWorth.assets, kpis.currency),
                          ),
                          (
                            l10n.filterLiabilitiesShort,
                            format.formatMoney(
                              netWorth.liabilities,
                              kpis.currency,
                            ),
                          ),
                        ],
                      )
                    : EverydayBalanceHero(
                        title: mainTitle,
                        balance: format.formatMoney(
                          mainBalance,
                          kpis.currency,
                          decimalDigits: 0,
                        ),
                        savingsLine: l10n.pulseSavedInJar(
                          format.formatMoney(
                            savingsTotal,
                            kpis.currency,
                            decimalDigits: 0,
                          ),
                        ),
                        // Only the until-income limit reads as "a day until
                        // a date"; an income-capped figure is explained on
                        // the card beside this one.
                        safeLine:
                            safe.until == null ||
                                safe.limit != SafeToSpendLimit.untilIncome
                            ? null
                            : l10n.pulseSafeHero(
                                format.formatMoney(
                                  safe.perDay,
                                  kpis.currency,
                                  decimalDigits: 0,
                                ),
                                format.formatDayMonth(safe.until!),
                              ),
                        compact: compactHero,
                        onTap: _openTransactions,
                        tooltip: mainTitle,
                      ),
                // The rest of the row answers how things stand now, not how
                // the period went: the money flow card below covers that.
                _KPICard(
                  l10n.pulseSafeToSpend,
                  l10n.pulsePerDay(
                    format.formatMoney(
                      safe.perDay,
                      kpis.currency,
                      decimalDigits: 0,
                    ),
                  ),
                  _safeToSpendNote(
                    l10n,
                    safe,
                    money: (amount) => format.formatMoney(
                      amount,
                      kpis.currency,
                      decimalDigits: 0,
                    ),
                    dayMonth: format.formatDayMonth,
                  ),
                  true,
                  LucideIcons.handCoins,
                  onTap: _openProjection,
                  tooltip: l10n.pulseSafeToSpend,
                  deltaColor: colors.text2,
                ),
                _KPICard(
                  l10n.pulseBudgets,
                  l10n.pulseBudgetsOnTrack(
                    health.within,
                    health.within + health.over,
                  ),
                  health.over > 0
                      ? l10n.pulseBudgetsOver(health.over)
                      : l10n.pulseBudgetsAllWithin,
                  health.over == 0,
                  LucideIcons.target,
                  onTap: () => context.goPreservingSearch('/budgets'),
                  tooltip: l10n.pulseBudgets,
                ),
                _KPICard(
                  l10n.pulseLowestPoint,
                  format.formatMoney(
                    lookahead.low,
                    kpis.currency,
                    decimalDigits: 0,
                  ),
                  lookahead.firstNegativeDate != null
                      ? l10n.pulseBelowZeroOn(
                          format.formatDayMonth(lookahead.firstNegativeDate!),
                        )
                      : l10n.pulseLowestOn(
                          format.formatDayMonth(lookahead.lowDate),
                        ),
                  lookahead.firstNegativeDate == null,
                  LucideIcons.trendingDown,
                  onTap: _openProjection,
                  tooltip: l10n.pulseLowestPoint,
                  deltaColor: lookahead.firstNegativeDate == null
                      ? colors.text2
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            MoneyFlowCard(
              flow: ref.watch(moneyFlowProvider(selection)),
              currency: kpis.currency,
              format: format,
              onOpenIncome: () => _openIncome(filters),
              onOpenSpending: () => _openExpenses(filters),
            ),
            const SizedBox(height: 16),
            _CashFlowCard(
              title: fun.cashFlow,
              tooltip: fun.cashFlow,
              incomeLabel: fun.income,
              spendingLabel: fun.spending,
              cashFlow: cashFlow,
              currency: kpis.currency,
              format: format,
              onTap: _openTransactions,
            ),
            const SizedBox(height: 16),
            _DashboardTappableCard(
              tooltip: fun.recentActivity,
              onTap: _openTransactions,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          fun.recentActivity,
                          style: context.textTheme.titleMedium,
                        ),
                        Tooltip(
                          message: l10n.viewAll,
                          child: TextButton(
                            onPressed: () => context.goPreservingSearch(
                              TransactionsRoute.location(),
                            ),
                            child: Text(
                              l10n.viewAll,
                              style: TextStyle(color: colors.accent.acc),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (recent.isEmpty)
                      Text(
                        fun.noTransactionsYet,
                        style: TextStyle(color: colors.text3),
                      )
                    else
                      ...recent.map((transaction) {
                        final isIncome = transaction.type == 'deposit';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ActivityRow(
                            transaction.description,
                            transaction.displayCategory(l10n),
                            format.formatSignedMoney(
                              isIncome
                                  ? transaction.totalAmount
                                  : -transaction.totalAmount,
                              transaction.currencySymbol,
                            ),
                            isIncome
                                ? LucideIcons.arrowDownLeft
                                : LucideIcons.arrowUpRight,
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Material(
              color: colors.accent.deep,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _openProjection,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colors.accent.deep,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fun.lookingAhead,
                              style: TextStyle(
                                color: colors.accent.hi,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.projectedSavingsHeadline(
                                format.formatMoney(
                                  outlook.projectedSavings,
                                  kpis.currency,
                                  decimalDigits: 0,
                                ),
                              ),
                              style: TextStyle(
                                fontFamily: AppTypography.figureFont,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              outlook.savedSoFarPositive
                                  ? l10n.onPaceDetail(
                                      format.formatMoney(
                                        outlook.projectedSavings,
                                        kpis.currency,
                                        decimalDigits: 0,
                                      ),
                                    )
                                  : l10n.spendingOutpacingDetail(
                                      format.formatMoney(
                                        outlook.projectedSavings.abs(),
                                        kpis.currency,
                                        decimalDigits: 0,
                                      ),
                                    ),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                            if (outlook.showWarning) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.warning.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      LucideIcons.alertTriangle,
                                      color: colors.warning,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        l10n.spendingPaceWarning,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.9,
                                          ),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Tooltip(
                        message: fun.openProjection,
                        child: FilledButton(
                          onPressed: () => context.goPreservingSearch(
                            ProjectionRoute.location(),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: colors.accent.hi,
                            foregroundColor: colors.accent.deep,
                          ),
                          child: Text(fun.openProjection),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAccountsLayout(
    BuildContext context,
    DashboardRouteFilters filters,
    String? searchQuery,
  ) {
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final languageCode = ref.watch(localeProvider).languageCode;
    final accountsAsync = ref.watch(accountsProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final budgetsAsync = ref.watch(budgetsProvider);
    final currencyAsync = ref.watch(primaryCurrencyProvider);
    final colors = context.colors;

    return accountsAsync.when(
      skipLoadingOnReload: true,
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => accountsAsync.isLoading
          ? const LoadingBody()
          : LoadFailureView(
              error: error,
              message: l10n.errorGeneric(readableError(error)),
            ),
      data: (accounts) {
        final transactions = transactionsAsync.value ?? [];
        final budgets = budgetsAsync.value ?? [];
        final assets = ref
            .watch(assetAccountsProvider)
            .where((a) => a.matchesSearch(searchQuery))
            .toList();
        final prognosis = ref.watch(accountPrognosisProvider);
        final balanceHistories =
            ref.watch(accountBalanceHistoriesProvider).value ?? const {};
        final netWorth = ref.watch(netWorthBreakdownProvider);
        final currency = resolveCurrency(
          currencyAsync.value?.symbol,
          transactions,
        );
        final selection = ref.watch(selectedPeriodProvider);
        final sparkline = ref.watch(
          netWorthSparklineProvider((
            period: selection,
            languageCode: languageCode,
          )),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AccountsOutlookTable(
              title: fun.yourAccounts,
              accounts: assets,
              prognosis: prognosis,
              weigh: ref.watch(currencyWeightProvider),
              balanceHistories: balanceHistories,
              format: format,
              currency: currency,
              onOpenPrognosis: _openPrognosis,
              onOpenAccount: (account) => context.goPreservingSearch(
                TransactionsRoute.location(account: account.name),
              ),
            ),
            const SizedBox(height: 24),
            Material(
              color: colors.accent.deep,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _openAccounts,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: colors.accent.deep,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fun.totalBalance,
                              style: TextStyle(color: colors.accent.hi),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              format.formatMoney(netWorth.netWorth, currency),
                              style: TextStyle(
                                fontFamily: AppTypography.figureFont,
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SimpleSparkline(
                        values: sparkline,
                        color: colors.accent.hi,
                        width: 180,
                        height: 50,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (budgets.isNotEmpty) ...[
              const SizedBox(height: 24),
              _DashboardTappableCard(
                tooltip: fun.budgetsAtGlance,
                onTap: _openBudgets,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fun.budgetsAtGlance,
                        style: context.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      ...budgets
                          .take(4)
                          .map(
                            (budget) => _BudgetGlanceRow(
                              budget: budget,
                              format: format,
                              budgetSymbol:
                                  budget.currencySymbol ??
                                  currencyAsync.asData?.value.symbol ??
                                  '',
                            ),
                          ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: Tooltip(
                message: fun.viewAllAccounts,
                child: TextButton(
                  onPressed: () =>
                      context.goPreservingSearch(AccountsRoute.location()),
                  child: Text(
                    fun.viewAllAccounts,
                    style: TextStyle(color: colors.accent.acc),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFocusLayout(
    BuildContext context,
    DashboardRouteFilters filters,
    String? searchQuery,
  ) {
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final languageCode = ref.watch(localeProvider).languageCode;
    final accountsAsync = ref.watch(accountsProvider);
    final budgetsAsync = ref.watch(budgetsProvider);

    return accountsAsync.when(
      skipLoadingOnReload: true,
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => accountsAsync.isLoading
          ? const LoadingBody()
          : LoadFailureView(
              error: error,
              message: l10n.errorGeneric(readableError(error)),
            ),
      data: (accounts) {
        final selection = ref.watch(selectedPeriodProvider);
        final periodLabels = _periodContext(
          ref.watch(selectedPeriodProvider),
          l10n,
          format,
        );
        final kpis = ref.watch(
          dashboardKpisProvider((
            period: selection,
            periodLabel: periodLabels.periodLabel,
          )),
        );
        final sparkline = ref.watch(
          netWorthSparklineProvider((
            period: selection,
            languageCode: languageCode,
          )),
        );
        final outlook = ref.watch(ninetyDayOutlookProvider);
        final coming = ref.watch(upcomingMovementsProvider);
        final netWorth = ref.watch(netWorthBreakdownProvider);
        final health = ref.watch(budgetHealthProvider);
        final budgets =
            (budgetsAsync.value ?? const <Budget>[])
                .where((budget) => budget.active && budget.autoBudgetAmount > 0)
                .toList()
              ..sort(
                (a, b) => (b.spent / b.autoBudgetAmount).compareTo(
                  a.spent / a.autoBudgetAmount,
                ),
              );

        return Column(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: _NetWorthCard(
                      netWorth: netWorth,
                      kpis: kpis,
                      sparkline: sparkline,
                      format: format,
                      fun: fun,
                      comparisonPeriodLabel: periodLabels.comparisonPeriodLabel,
                      onTap: _openAccounts,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: _OutlookCard(
                      outlook: outlook,
                      currency: kpis.currency,
                      format: format,
                      onTap: _openProjection,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: _UpcomingCard(
                      movements: coming,
                      format: format,
                      onTap: _openTransactions,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: _BudgetHealthCard(
                      health: health,
                      budgets: budgets,
                      currency: kpis.currency,
                      format: format,
                      onTap: _openBudgets,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The headline card: what everything adds up to, what it is made of, and
/// how the period has gone.
class _NetWorthCard extends StatelessWidget {
  const _NetWorthCard({
    required this.netWorth,
    required this.kpis,
    required this.sparkline,
    required this.format,
    required this.fun,
    required this.comparisonPeriodLabel,
    required this.onTap,
  });

  final NetWorthBreakdown netWorth;
  final DashboardKpis kpis;
  final List<double> sparkline;
  final LocaleFormatting format;
  final FunL10n fun;
  final String? comparisonPeriodLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final saved = kpis.periodSaved;
    final rate = kpis.periodIncome <= 0 ? null : saved / kpis.periodIncome;

    return Material(
      color: colors.accent.deep,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fun.netWorth, style: TextStyle(color: colors.accent.hi)),
              const SizedBox(height: 12),
              Text(
                format.formatMoney(netWorth.netWorth, kpis.currency),
                style: TextStyle(
                  fontFamily: AppTypography.figureFont,
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${l10n.filterAssetsShort} '
                '${format.formatMoney(netWorth.assets, kpis.currency, decimalDigits: 0)}'
                '   ·   '
                '${l10n.filterLiabilitiesShort} '
                '${format.formatMoney(netWorth.liabilities, kpis.currency, decimalDigits: 0)}',
                style: TextStyle(color: colors.accent.hi, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                formatDeltaLabel(
                  l10n,
                  format,
                  kpis.savedDelta,
                  comparisonPeriodLabel: comparisonPeriodLabel,
                ),
                style: TextStyle(
                  color: kpis.savedDelta.isPositive
                      ? colors.success
                      : colors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              SimpleSparkline(
                values: sparkline,
                color: colors.accent.hi,
                width: double.infinity,
                height: 64,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _InsetStat(
                      label: fun.income,
                      value: format.formatMoney(
                        kpis.periodIncome,
                        kpis.currency,
                        decimalDigits: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InsetStat(
                      label: fun.spending,
                      value: format.formatMoney(
                        kpis.periodSpending,
                        kpis.currency,
                        decimalDigits: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InsetStat(
                      label: rate == null
                          ? fun.saved
                          : '${fun.saved} · '
                                '${format.formatPercent(rate * 100, decimalDigits: 0)}%',
                      value: format.formatMoney(
                        saved,
                        kpis.currency,
                        decimalDigits: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the forecast has dated over the next month: the rent, the salary,
/// the subscriptions. The figures elsewhere on this tab are made of these,
/// and until now the only way to see them was the projection page.
class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({
    required this.movements,
    required this.format,
    required this.onTap,
  });

  final List<UpcomingMovement> movements;
  final LocaleFormatting format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return _DashboardTappableCard(
      tooltip: l10n.whatIsComing,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.whatIsComing, style: context.textTheme.titleMedium),
            const SizedBox(height: 16),
            if (movements.isEmpty)
              Text(
                l10n.nothingScheduledAhead,
                style: TextStyle(color: colors.text3),
              )
            else
              for (final movement in movements)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 54,
                        child: Text(
                          format.formatDayMonth(movement.date),
                          style: TextStyle(
                            color: colors.text3,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        movement.isIncome
                            ? LucideIcons.arrowDownLeft
                            : LucideIcons.arrowUpRight,
                        size: 15,
                        color: movement.isIncome
                            ? colors.success
                            : colors.text3,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movement.description,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              movement.accountName,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.text3,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        format.formatSignedMoney(
                          movement.amount,
                          movement.currencySymbol,
                          decimalDigits: 0,
                        ),
                        style: TextStyle(
                          fontFamily: AppTypography.figureFont,
                          fontWeight: FontWeight.w700,
                          color: movement.isIncome
                              ? colors.success
                              : colors.text,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// Where the asset accounts are heading over the next ninety days, off the
/// same forecast the projection page draws: scheduled transactions, recurring
/// items and bills, not a line ruled through last month's spending.
class _OutlookCard extends StatelessWidget {
  const _OutlookCard({
    required this.outlook,
    required this.currency,
    required this.format,
    required this.onTap,
  });

  final ProjectionOutlook outlook;
  final String currency;
  final LocaleFormatting format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final falling = outlook.delta < 0;
    final negative = outlook.firstNegativeDate;

    return _DashboardTappableCard(
      tooltip: l10n.ninetyDayOutlook,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.ninetyDayOutlook, style: context.textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(
              format.formatMoney(outlook.atEnd, currency, decimalDigits: 0),
              style: TextStyle(
                fontFamily: AppTypography.figureFont,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: outlook.atEnd < 0 ? colors.danger : colors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.outlookDeltaFromToday(
                format.formatSignedMoney(
                  outlook.delta,
                  currency,
                  decimalDigits: 0,
                ),
              ),
              style: TextStyle(
                color: falling ? colors.warning : colors.success,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            SimpleSparkline(
              values: outlook.series,
              color: negative == null ? colors.accent.acc : colors.danger,
              zeroLineColor: colors.danger.withValues(alpha: 0.6),
              width: double.infinity,
              height: 70,
            ),
            const SizedBox(height: 12),
            Text(
              negative != null
                  ? l10n.outlookNegativeFrom(format.formatMediumDate(negative))
                  : l10n.outlookLowOn(
                      format.formatMoney(
                        outlook.low,
                        currency,
                        decimalDigits: 0,
                      ),
                      format.formatMediumDate(outlook.lowDate),
                    ),
              style: TextStyle(
                color: negative != null ? colors.danger : colors.text3,
                fontSize: 12,
                fontWeight: negative != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Budgets in a nutshell: what is spent against what was set, whether that is
/// ahead of where the month has got to, and the ones running hottest.
class _BudgetHealthCard extends StatelessWidget {
  const _BudgetHealthCard({
    required this.health,
    required this.budgets,
    required this.currency,
    required this.format,
    required this.onTap,
  });

  final BudgetHealth health;
  final List<Budget> budgets;
  final String currency;
  final LocaleFormatting format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return _DashboardTappableCard(
      tooltip: l10n.budgetsInANutshell,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.budgetsInANutshell, style: context.textTheme.titleMedium),
            const SizedBox(height: 12),
            if (!health.hasBudgets)
              Text(l10n.budgetsNoneSet, style: TextStyle(color: colors.text3))
            else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      l10n.budgetSpentFraction(
                        format.formatMoney(
                          health.spent,
                          currency,
                          decimalDigits: 0,
                        ),
                        format.formatMoney(
                          health.budgeted,
                          currency,
                          decimalDigits: 0,
                        ),
                      ),
                      style: TextStyle(
                        fontFamily: AppTypography.figureFont,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    l10n.budgetsWithinCount(health.within, health.counted),
                    style: TextStyle(
                      color: health.over == 0 ? colors.success : colors.warning,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: health.progress.clamp(0.0, 1.0),
                backgroundColor: colors.surface2,
                color: health.progress > 1
                    ? colors.danger
                    : health.aheadOfPace
                    ? colors.warning
                    : colors.success,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(
                health.aheadOfPace
                    ? l10n.budgetsAheadOfPace(
                        format.formatMoney(
                          health.pace,
                          currency,
                          decimalDigits: 0,
                        ),
                      )
                    : l10n.budgetsWithinPace(
                        format.formatMoney(
                          health.pace.abs(),
                          currency,
                          decimalDigits: 0,
                        ),
                      ),
                style: TextStyle(
                  color: health.aheadOfPace ? colors.warning : colors.success,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              ...budgets
                  .take(4)
                  .map(
                    (budget) => _BudgetGlanceRow(
                      budget: budget,
                      format: format,
                      budgetSymbol: budget.currencySymbol ?? currency,
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Every asset account in one list: where it stands, where the month leaves
/// it, and the line between.
///
/// The month-end figures used to sit in a panel of their own over a grid of
/// the same accounts, so each name was on the page twice and pairing the two
/// up was the reader's job.
class _AccountsOutlookTable extends StatelessWidget {
  const _AccountsOutlookTable({
    required this.title,
    required this.accounts,
    required this.prognosis,
    required this.weigh,
    required this.balanceHistories,
    required this.format,
    required this.currency,
    required this.onOpenPrognosis,
    required this.onOpenAccount,
  });

  final String title;
  final List<Account> accounts;
  final AccountPrognosisResult prognosis;

  /// What each account counts for in the total; null counts all at face value.
  final AccountWeight? weigh;
  final Map<String, List<double>> balanceHistories;
  final LocaleFormatting format;
  final String currency;
  final VoidCallback onOpenPrognosis;
  final ValueChanged<Account> onOpenAccount;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final l10n = context.l10n;

    // What needs watching goes to the top; the rest by what is in them.
    final ordered = [...accounts]
      ..sort((a, b) {
        final riskA = prognosis.forAccount(a.id)?.showWarning ?? false;
        final riskB = prognosis.forAccount(b.id)?.showWarning ?? false;
        if (riskA != riskB) return riskA ? -1 : 1;
        return b.currentBalance.compareTo(a.currentBalance);
      });

    var totalNow = 0.0;
    var totalEnd = 0.0;
    for (final account in ordered) {
      final item = prognosis.forAccount(account.id);
      final weight = weigh == null ? 1.0 : weigh!(account.id);
      if (weight == null) continue;
      totalNow += account.currentBalance * weight;
      totalEnd +=
          (item?.endOfMonth.expected ?? account.currentBalance) * weight;
    }

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title, style: context.textTheme.titleMedium),
                  ),
                  TextButton(
                    onPressed: onOpenPrognosis,
                    child: Text(l10n.openPrognosis),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Row(
                children: [
                  const Spacer(),
                  SizedBox(
                    width: 120,
                    child: Text(
                      l10n.prognosisCurrentBalance,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: colors.text3, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 140,
                    child: Text(
                      l10n.projectedEndOfMonth,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: colors.text3, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
            for (final account in ordered)
              _AccountOutlookRow(
                account: account,
                item: prognosis.forAccount(account.id),
                history: balanceHistories[account.name],
                format: format,
                onTap: () => onOpenAccount(account),
              ),
            Divider(height: 1, color: colors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.totalBalance,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: Text(
                      format.formatMoney(totalNow, currency),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: AppTypography.figureFont,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 140,
                    child: Text(
                      format.formatMoney(totalEnd, currency),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: AppTypography.figureFont,
                        fontWeight: FontWeight.w700,
                        color: totalEnd < totalNow
                            ? colors.warning
                            : colors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountOutlookRow extends StatelessWidget {
  const _AccountOutlookRow({
    required this.account,
    required this.item,
    required this.history,
    required this.format,
    required this.onTap,
  });

  final Account account;
  final AccountPrognosis? item;
  final List<double>? history;
  final LocaleFormatting format;
  final VoidCallback onTap;

  /// The forecast if there is one, since the figures beside it are forecasts
  /// too; the balances behind it when there is not.
  List<double> _line() {
    final forecast = item?.forwardSparkline ?? const [];
    if (forecast.length >= 2) return forecast;
    final past = [...?history];
    if (past.length >= 2) return past;
    return [account.currentBalance, account.currentBalance];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final symbol = account.currencySymbol;
    final endOfMonth = item?.endOfMonth;
    final falling =
        endOfMonth != null && endOfMonth.expected < account.currentBalance;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: [
            Icon(
              account.isLiability
                  ? LucideIcons.creditCard
                  : LucideIcons.landmark,
              size: 18,
              color: item?.showWarning ?? false
                  ? colors.warning
                  : colors.accent.acc,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                account.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            SimpleSparkline(
              values: _line(),
              color: falling ? colors.warning : colors.success,
              width: 72,
              height: 24,
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 120,
              child: Text(
                format.formatMoney(account.currentBalance, symbol),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: AppTypography.figureFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    endOfMonth == null
                        ? '—'
                        : format.formatMoney(endOfMonth.expected, symbol),
                    style: TextStyle(
                      fontFamily: AppTypography.figureFont,
                      fontWeight: FontWeight.w700,
                      color: item?.showWarning ?? false
                          ? colors.warning
                          : colors.text,
                    ),
                  ),
                  if (endOfMonth != null)
                    Text(
                      '${format.formatMoney(endOfMonth.pessimistic, symbol, decimalDigits: 0)} – '
                      '${format.formatMoney(endOfMonth.optimistic, symbol, decimalDigits: 0)}',
                      style: TextStyle(color: colors.text3, fontSize: 11),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetGlanceRow extends StatelessWidget {
  final Budget budget;
  final LocaleFormatting format;

  /// Resolved by the caller, which has the primary currency to hand. Firefly
  /// leaves a budget's own unset unless somebody chose one.
  final String budgetSymbol;

  const _BudgetGlanceRow({
    required this.budget,
    required this.format,
    required this.budgetSymbol,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final progress = budget.autoBudgetAmount == 0
        ? 0.0
        : budget.spent / budget.autoBudgetAmount;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                budget.name,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                l10n.budgetSpentFraction(
                  format.formatMoney(
                    budget.spent,
                    budgetSymbol,
                    decimalDigits: 0,
                  ),
                  format.formatMoney(
                    budget.autoBudgetAmount,
                    budgetSymbol,
                    decimalDigits: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: colors.surface2,
            color: progress > 0.9 ? colors.danger : colors.accent.acc,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }
}

class _InsetStat extends StatelessWidget {
  final String label;
  final String value;

  const _InsetStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool highlighted;

  const _LegendDot({
    required this.color,
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: highlighted ? context.colors.text : context.colors.text3,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _LayoutPill extends StatelessWidget {
  final String label;
  final DashboardTab tab;
  final DashboardTab currentTab;
  final ValueChanged<DashboardTab> onTap;

  const _LayoutPill(this.label, this.tab, this.currentTab, this.onTap);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isActive = tab == currentTab;
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: () => onTap(tab),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? colors.accent.acc : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.headingFont,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? Colors.white : colors.text2,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardTappableCard extends StatelessWidget {
  final VoidCallback onTap;
  final String? tooltip;
  final Widget child;

  const _DashboardTappableCard({
    required this.onTap,
    this.tooltip,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    );

    if (tooltip == null) return card;
    return Tooltip(message: tooltip!, child: card);
  }
}

/// Lays the KPI cards out in a responsive grid: one column on phones, two on
/// small tablets, and a single row on wide screens. Prevents the cards from
/// being squeezed into unreadable vertical text on narrow viewports.
/// Ensures all cards in each row have equal height.
class _ResponsiveKpiGrid extends StatelessWidget {
  const _ResponsiveKpiGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width < 520
            ? 1
            : width < 960
            ? 2
            : cards.length;
        const gap = 16.0;

        final rows = <List<Widget>>[];
        for (var i = 0; i < cards.length; i += columns) {
          rows.add(
            cards.sublist(
              i,
              i + columns > cards.length ? cards.length : i + columns,
            ),
          );
        }

        return Column(
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < rows[r].length; c++) ...[
                      if (c > 0) const SizedBox(width: gap),
                      Expanded(child: rows[r][c]),
                    ],
                    if (rows[r].length < columns)
                      for (
                        var empty = 0;
                        empty < columns - rows[r].length;
                        empty++
                      ) ...[
                        const SizedBox(width: gap),
                        const Expanded(child: SizedBox.shrink()),
                      ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// The safe-to-spend card's note: which limit the figure came from, then the
/// monthly gap when outgoings run past income.
String _safeToSpendNote(
  AppLocalizations l10n,
  SafeToSpend safe, {
  required String Function(double amount) money,
  required String Function(DateTime date) dayMonth,
}) {
  final limit = switch (safe.limit) {
    SafeToSpendLimit.incomeSupports => l10n.pulseIncomeSupports,
    SafeToSpendLimit.untilIncome when safe.until == null => l10n.pulseNextDays(
      safe.days,
    ),
    SafeToSpendLimit.untilIncome => l10n.pulseUntil(
      dayMonth(safe.until!),
      safe.days,
    ),
  };
  if (safe.monthlyShortfall <= 0) return limit;
  return '$limit\n${l10n.pulseShortfall(money(safe.monthlyShortfall))}';
}

class _KPICard extends StatelessWidget {
  final String title;
  final String value;
  final String delta;
  final bool isPositive;
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final List<(String, String)> breakdownRows;

  /// Overrides the good/bad colour of [delta] for a note that is neither.
  final Color? deltaColor;

  const _KPICard(
    this.title,
    this.value,
    this.delta,
    this.isPositive,
    this.icon, {
    required this.onTap,
    required this.tooltip,
    this.breakdownRows = const [],
    this.deltaColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: FunDecoratedSurface(
        decorationKey: 'kpi-$title',
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: colors.iconBg,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Icon(icon, size: 18, color: colors.iconFg),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontFamily: AppTypography.headingFont,
                                fontSize: 13,
                                color: colors.text3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        value,
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontFamily: AppTypography.figureFont,
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                        ),
                      ),
                    ],
                  ),
                  if (breakdownRows.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...breakdownRows.map(
                      (row) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                row.$1,
                                style: TextStyle(
                                  fontFamily: AppTypography.headingFont,
                                  fontSize: 11,
                                  color: colors.text3,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              row.$2,
                              style: TextStyle(
                                fontFamily: AppTypography.figureFont,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colors.text2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else if (delta.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      delta,
                      style: TextStyle(
                        fontFamily: AppTypography.headingFont,
                        fontSize: 12,
                        color:
                            deltaColor ??
                            (isPositive ? colors.success : colors.danger),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;

  const _ActivityRow(this.title, this.subtitle, this.amount, this.icon);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isIncome = amount.startsWith('+');
    return FunDecoratedSurface(
      decorationKey: 'activity-$title',
      borderRadius: BorderRadius.zero,
      compact: true,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: colors.text2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: colors.text3, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontWeight: FontWeight.w700,
              color: isIncome ? colors.success : colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cash-flow chart card owning its own hover state so pointer movement only
/// rebuilds this card instead of the whole dashboard.
class _CashFlowCard extends StatefulWidget {
  final String title;
  final String tooltip;
  final String incomeLabel;
  final String spendingLabel;
  final List<CashFlowBucket> cashFlow;
  final String currency;
  final LocaleFormatting format;
  final VoidCallback onTap;

  const _CashFlowCard({
    required this.title,
    required this.tooltip,
    required this.incomeLabel,
    required this.spendingLabel,
    required this.cashFlow,
    required this.currency,
    required this.format,
    required this.onTap,
  });

  @override
  State<_CashFlowCard> createState() => _CashFlowCardState();
}

class _CashFlowCardState extends State<_CashFlowCard> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cashFlow = widget.cashFlow;
    final hovered = _hoveredIndex != null && _hoveredIndex! < cashFlow.length
        ? _hoveredIndex
        : null;

    return _DashboardTappableCard(
      tooltip: widget.tooltip,
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: context.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                _LegendDot(
                  color: colors.moneyIn,
                  label: widget.incomeLabel,
                  highlighted: hovered != null,
                ),
                const SizedBox(width: 16),
                _LegendDot(
                  color: colors.moneyOut,
                  label: widget.spendingLabel,
                  highlighted: hovered != null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            GroupedBarChart(
              labels: [for (final bucket in cashFlow) bucket.label],
              incomeValues: [for (final bucket in cashFlow) bucket.income],
              spendingValues: [for (final bucket in cashFlow) bucket.spending],
              incomeColor: colors.moneyIn,
              spendingColor: colors.moneyOut,
              height: 190,
              highlightedGroupIndex: hovered,
              onGroupHover: (index) {
                if (_hoveredIndex == index) return;
                setState(() => _hoveredIndex = index);
              },
            ),
            if (hovered != null) ...[
              const SizedBox(height: 12),
              Text(
                '${cashFlow[hovered].label} - '
                '${widget.incomeLabel}: ${widget.format.formatMoney(cashFlow[hovered].income, widget.currency, decimalDigits: 0)} - '
                '${widget.spendingLabel}: ${widget.format.formatMoney(cashFlow[hovered].spending, widget.currency, decimalDigits: 0)}',
                style: TextStyle(
                  color: colors.text2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
