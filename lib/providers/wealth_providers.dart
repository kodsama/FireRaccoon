import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../utils/wealth_buckets.dart';
import 'account_classification_provider.dart';
import 'dashboard_stats_providers.dart';
import 'data_providers.dart';
import 'people_providers.dart';
import 'primary_rates_provider.dart';

/// How far back the history goes when the period has no start ('all').
const kWealthDefaultMonths = 12;

/// The chart never reaches further back than this, however old the period.
const kWealthMaxMonths = 60;

/// The months a view covers, both ends as first-of-month dates.
typedef WealthWindow = ({DateTime from, DateTime to});

/// Net worth across the window, with the month before its first day so the
/// window's change has a starting point.
class WealthOverTime {
  final List<WealthMonth> months;
  final Map<DateTime, double> keptByMonth;

  const WealthOverTime({required this.months, required this.keptByMonth});

  static const empty = WealthOverTime(months: [], keptByMonth: {});

  double get change => netWorthChange(months);

  /// Every month after the first split into saved and market, oldest first.
  /// The first month only gives the next one a starting point.
  List<({DateTime month, MonthMove move})> get moves => [
    for (var i = 1; i < months.length; i++)
      (
        month: months[i].month,
        move: monthMove(
          start: months[i - 1].netWorth,
          end: months[i].netWorth,
          saved: keptByMonth[months[i].month] ?? 0,
        ),
      ),
  ];
}

/// The months the selected period covers, widened to whole months and capped
/// at [kWealthMaxMonths] back, and never past the current month.
final wealthWindowProvider = Provider.family<WealthWindow, PeriodSelection>((
  ref,
  period,
) {
  final now = clock.now();
  final range = ref.watch(dashboardPeriodContextProvider(period)).range;

  final oldest = DateTime(now.year, now.month - kWealthMaxMonths);
  final defaultFrom = DateTime(now.year, now.month - kWealthDefaultMonths);
  final from = monthOf(range.start ?? defaultFrom);

  // An end is exclusive, so the day before it is the last day in the period.
  final lastDay = range.end?.subtract(const Duration(days: 1)) ?? now;
  final to = monthOf(lastDay.isAfter(now) ? now : lastDay);

  return (from: from.isBefore(oldest) ? oldest : from, to: to);
});

/// One balance-chart call for every asset and liability over the window, and
/// one transaction read when the window reaches past the cached lookback.
/// Riverpod keeps the result per window, so revisiting a period is free.
final wealthHistoryProvider =
    FutureProvider.family<WealthOverTime, WealthWindow>((ref, window) async {
      final api = ref.watch(apiServiceProvider);
      if (api == null) return WealthOverTime.empty;

      final personId = ref.watch(activePersonFilterProvider);
      final people = ref.watch(peopleProvider).config;
      double shareOf(Account account) =>
          personId == null ? 1 : people.getOwnershipRatio(account.id, personId);

      final classifications = ref.watch(accountClassificationProvider);
      final accounts = [
        for (final account in ref.watch(ownedAccountsProvider))
          if (account.active &&
              (account.type == 'asset' || account.type == 'liability') &&
              shareOf(account) > 0)
            account,
      ];
      if (accounts.isEmpty) return WealthOverTime.empty;

      final ownedIds = ref.watch(ownedAccountIdsProvider);
      final rates = ref.watch(primaryRatesProvider);
      final transactionsRead = _transactionsFrom(ref, window.from);

      final now = clock.now();
      final priorMonth = DateTime(window.from.year, window.from.month - 1);
      final series = await api.getAccountBalanceSeries(
        accounts: accounts,
        start: priorMonth,
        end: now,
      );

      final buckets = [
        for (final account in accounts)
          if ((
                series[account.name],
                rates == null ? 1.0 : rates.rateOf(account.currencyCode),
              )
              case (final byKey?, final rate?))
            WealthSeries.fromChartKeys(
              bucket: wealthBucketFor(
                account,
                getCategoryForAccount(account, classifications),
              ),
              byKey: {
                for (final entry in byKey.entries)
                  entry.key:
                      wealthValueFor(account, entry.value) *
                      shareOf(account) *
                      rate,
              },
            ),
      ];

      final months = [
        for (
          var month = priorMonth;
          !month.isAfter(window.to);
          month = DateTime(month.year, month.month + 1)
        )
          month,
      ];
      final history = buildWealthHistory(series: buckets, months: months);

      final transactions = await transactionsRead;
      final scoped = personId == null
          ? transactions
          : [
              for (final transaction in transactions)
                if (touchesPersonAccounts(transaction, ownedIds)) transaction,
            ];

      return WealthOverTime(
        months: history,
        keptByMonth: keptByMonth(rates?.transactions(scoped) ?? scoped),
      );
    });

/// The cached lookback covers the last year. Anything older needs its own read.
Future<List<Transaction>> _transactionsFrom(Ref ref, DateTime from) async {
  final cacheStart = clock.now().subtract(const Duration(days: 365));
  if (!from.isBefore(cacheStart)) {
    return ref.watch(transactionsProvider.future);
  }
  return ref.watch(rangedTransactionsProvider((start: from, end: null)).future);
}
