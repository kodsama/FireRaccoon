import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'account_classification_provider.dart';
import 'card_payment_provider.dart';
import 'data_providers.dart';
import 'people_providers.dart';
import 'primary_rates_provider.dart';
import 'prognosis_settings_provider.dart';

typedef DashboardKpisKey = ({PeriodSelection period, String periodLabel});

typedef CashFlowBucketsKey = ({PeriodSelection period, String languageCode});

class DashboardPeriodContext {
  final DateRangeBounds range;
  final DateRangeBounds? comparison;

  const DashboardPeriodContext({required this.range, required this.comparison});
}

/// Real balances: what each account holds, whoever it is shared with.
List<Account> _accounts(Ref ref) => ref.watch(ownedAccountsProvider);

/// Share-weighted balances in the primary currency, for net worth and debt
/// only.
List<Account> _shareOfAccounts(Ref ref) =>
    accountsForTotals(ref, ref.watch(shareWeightedAccountsProvider));

List<Transaction> _transactions(Ref ref) =>
    ref.watch(filteredTransactionsProvider);

/// Transactions covering [period] plus its comparison range.
///
/// The shared cache only holds the default lookback window; longer periods
/// (last year and beyond, or 'all') would silently compute wrong stats from
/// truncated data. For those, fetch the actual window and fall back to the
/// cache while the fetch is in flight.
List<Transaction> _transactionsForPeriod(Ref ref, PeriodSelection period) {
  final context = ref.watch(dashboardPeriodContextProvider(period));
  final rangeStart = context.range.start;
  final comparisonStart = context.comparison?.start;

  DateTime? neededStart;
  if (rangeStart == null) {
    neededStart = null; // 'all': no lower bound.
  } else if (comparisonStart != null && comparisonStart.isBefore(rangeStart)) {
    neededStart = comparisonStart;
  } else {
    neededStart = rangeStart;
  }

  final cacheWindowStart = DateTime.now().subtract(const Duration(days: 365));
  if (neededStart != null && !neededStart.isBefore(cacheWindowStart)) {
    return _transactions(ref);
  }

  final fetchStart = neededStart == null
      ? DateTime(2000, 1, 1)
      : DateTime(neededStart.year, neededStart.month, neededStart.day);
  final ranged = ref
      .watch(rangedTransactionsProvider((start: fetchStart, end: null)))
      .asData
      ?.value;
  return ranged == null
      ? _transactions(ref)
      : shownPersonTransactions(ref, ranged);
}

/// [_transactionsForPeriod] in the primary currency, to be added up.
List<Transaction> _flowsForPeriod(Ref ref, PeriodSelection period) =>
    transactionsForTotals(ref, _transactionsForPeriod(ref, period));

/// Cached net worth breakdown shared by sidebar, dashboard, and MCP callers.
final netWorthBreakdownProvider = Provider<NetWorthBreakdown>((ref) {
  return computeNetWorthBreakdown(_shareOfAccounts(ref));
});

/// Cached asset accounts list.
final assetAccountsProvider = Provider<List<Account>>((ref) {
  return assetAccounts(_accounts(ref));
});

/// Cached date ranges for the selected period and the one before it.
final dashboardPeriodContextProvider =
    Provider.family<DashboardPeriodContext, PeriodSelection>((ref, period) {
      final now = clock.now();
      return DashboardPeriodContext(
        range: period.range(reference: now),
        comparison: period.previous(reference: now),
      );
    });

/// Cached dashboard KPIs for a period.
final dashboardKpisProvider = Provider.autoDispose
    .family<DashboardKpis, DashboardKpisKey>((ref, key) {
      final period = ref.watch(dashboardPeriodContextProvider(key.period));
      final netWorth = ref.watch(netWorthBreakdownProvider);
      final currency = ref.watch(primaryCurrencyProvider).asData?.value.symbol;

      return computeDashboardKpis(
        accounts: _shareOfAccounts(ref),
        transactions: _flowsForPeriod(ref, key.period),
        periodRange: period.range,
        comparisonRange: period.comparison,
        primaryCurrencySymbol: currency,
        periodLabel: key.periodLabel,
        netWorth: netWorth.netWorth,
      );
    });

/// Cached cash-flow buckets for charts and sparklines.
final cashFlowBucketsProvider = Provider.autoDispose
    .family<List<CashFlowBucket>, CashFlowBucketsKey>((ref, key) {
      final period = ref.watch(dashboardPeriodContextProvider(key.period));
      return computeCashFlowBuckets(
        _flowsForPeriod(ref, key.period),
        period.range,
        languageCode: key.languageCode,
      );
    });

/// Cached category breakdown for the selected period.
final moneyFlowProvider = Provider.autoDispose
    .family<MoneyFlow, PeriodSelection>((ref, period) {
      final context = ref.watch(dashboardPeriodContextProvider(period));
      return computeMoneyFlow(
        _flowsForPeriod(ref, period),
        context.range,
        comparison: context.comparison,
        now: clock.now(),
      );
    });

/// Cached net-worth sparkline composed from shared breakdown + cash-flow buckets.
final netWorthSparklineProvider = Provider.autoDispose
    .family<List<double>, CashFlowBucketsKey>((ref, key) {
      final period = ref.watch(dashboardPeriodContextProvider(key.period));
      final netWorth = ref.watch(netWorthBreakdownProvider).netWorth;
      return netWorthSparkline(
        accounts: _shareOfAccounts(ref),
        transactions: _flowsForPeriod(ref, key.period),
        range: period.range,
        languageCode: key.languageCode,
        netWorth: netWorth,
      );
    });

/// Cached month-to-date savings outlook.
final endOfMonthOutlookProvider = Provider<EndOfMonthOutlook>((ref) {
  return computeEndOfMonthOutlook(
    transactions: transactionsForTotals(ref, _transactions(ref)),
  );
});

/// How far ahead the dashboard's outlook card looks.
const kDashboardOutlookDays = 90;

/// The forecast the dashboard reads: ninety days ahead, on its own horizon
/// rather than the projection page's.
///
/// That page is where a horizon is chosen and changed; a card that says
/// ninety days on it has to mean ninety days whatever was left set there.
final dashboardForecastProvider = Provider<AccountPrognosisResult>((ref) {
  final reference = DateTime.now();
  final bills = ref.watch(billsProvider).asData?.value ?? const [];
  final recurrences = ref.watch(recurrencesProvider).asData?.value ?? const [];
  final settings = ref.watch(prognosisSettingsProvider);

  return AccountPrognosisService.compute(
    accounts: _accounts(ref),
    transactions: _transactions(ref),
    bills: bills,
    recurrences: recurrences,
    cardPayments: ref.watch(cardPaymentProjectionsProvider),
    options: PrognosisOptions(
      reference: reference,
      inclusion: settings.inclusion,
      marginPercent: settings.marginPercent,
      horizon: PrognosisHorizon.customDate,
      customHorizonDate: DateTime(
        reference.year,
        reference.month,
        reference.day + kDashboardOutlookDays,
      ),
    ),
  );
});

/// Ninety days of that forecast, added up over the asset accounts.
final ninetyDayOutlookProvider = Provider<ProjectionOutlook>((ref) {
  return projectionOutlook(
    ref.watch(dashboardForecastProvider),
    reference: DateTime.now(),
    days: kDashboardOutlookDays,
    weigh: ref.watch(currencyWeightProvider),
  );
});

/// The accounts the dashboard forecast takes below zero within
/// [kCashForecastDays], each with what has to move in and by when. Cards stay
/// out: their balance is a debt the payback clears, not money running short.
final topUpNeedsProvider = Provider<List<TopUpNeed>>((ref) {
  final kinds = ref.watch(accountClassificationProvider);
  return [
    for (final forecast in cashForecasts(
      ref.watch(dashboardForecastProvider),
      accountIds: {
        for (final account in ref.watch(assetAccountsProvider))
          if (getCategoryForAccount(account, kinds) !=
              AccountCategory.creditCard)
            account.id,
      },
      reference: DateTime.now(),
    ))
      ?forecast.topUp(),
  ];
});

/// What the forecast has dated over the next month.
final upcomingMovementsProvider = Provider<List<UpcomingMovement>>((ref) {
  return upcomingMovements(
    ref.watch(dashboardForecastProvider),
    reference: DateTime.now(),
  );
});

/// How the budgets are holding against the month so far.
final budgetHealthProvider = Provider<BudgetHealth>((ref) {
  final budgets = ref.watch(budgetsProvider).asData?.value ?? const [];
  return budgetHealth(
    budgets,
    reference: DateTime.now(),
    rates: ref.watch(primaryRatesProvider),
  );
});

/// Cached account prognosis shared across dashboard, accounts, and prognosis screens.
final accountPrognosisProvider = Provider<AccountPrognosisResult>((ref) {
  final bills = ref.watch(billsProvider).asData?.value ?? const [];
  final recurrences = ref.watch(recurrencesProvider).asData?.value ?? const [];
  final options = ref.watch(prognosisSettingsProvider).toOptions();

  return AccountPrognosisService.compute(
    accounts: _accounts(ref),
    transactions: _transactions(ref),
    bills: bills,
    recurrences: recurrences,
    cardPayments: ref.watch(cardPaymentProjectionsProvider),
    options: options,
  );
});

/// Server-computed balance histories for account sparklines.
final accountBalanceHistoriesProvider =
    FutureProvider<Map<String, List<double>>>((ref) async {
      final api = ref.watch(apiServiceProvider);
      if (api == null) return const {};

      final accounts = await ref.watch(accountsProvider.future);
      final relevant = accounts
          .where(
            (account) => account.type == 'asset' || account.type == 'liability',
          )
          .toList();
      if (relevant.isEmpty) return const {};

      final end = DateTime.now();
      final start = DateTime(
        end.year,
        end.month,
        end.day,
      ).subtract(const Duration(days: 180));

      try {
        return await api.getAccountBalanceHistories(
          accounts: relevant,
          start: start,
          end: end,
        );
      } catch (_) {
        final transactions = await ref.watch(transactionsProvider.future);
        final openingDate = start.subtract(const Duration(days: 1));
        final openingEntries = await Future.wait(
          relevant.map((account) async {
            try {
              final balance = await api.getAccountBalanceAtDate(
                account.id,
                openingDate,
              );
              return MapEntry(account.id, balance);
            } catch (_) {
              return MapEntry(account.id, account.currentBalance);
            }
          }),
        );
        final openings = Map.fromEntries(openingEntries);
        return {
          for (final account in relevant)
            account.name: reconstructAccountBalanceInRange(
              accountName: account.name,
              openingBalance: openings[account.id] ?? account.currentBalance,
              transactions: transactions,
              start: start,
              end: end,
            ),
        };
      }
    });
