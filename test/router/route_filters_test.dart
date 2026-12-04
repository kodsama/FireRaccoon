import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/router/stats_route.dart';
import 'package:fireraccoon/router/transactions_route.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:go_router/go_router.dart';
import 'package:fireraccoon/providers/data_providers.dart';

/// Routes carry no period: the shared selection is the one period, so a link
/// that names only the filters still opens the page on the selected period.
void main() {
  group('StatsRoute', () {
    test('a bare link is the path, and defaults are left out', () {
      expect(StatsRoute.location(), '/stats');
      expect(
        StatsRoute.location(types: StatsRouteFilters.defaultTypes),
        '/stats',
      );
    });

    test('encodes each filter it is given and reads them back', () {
      final location = StatsRoute.location(
        types: {TransactionTypeFilter.income, TransactionTypeFilter.transfer},
        categories: ['Food'],
        tags: ['Holiday'],
        budgets: ['Fun'],
        accounts: ['Main'],
        grouping: StatsGrouping.time,
        interval: StatsInterval.month,
        chart: StatsChart.line,
        split: StatsSplit.tag,
        showNet: true,
      );
      final uri = Uri.parse(location);
      expect(uri.path, '/stats');
      expect(uri.queryParameters['types'], 'income,transfer');
      expect(uri.queryParameters['category'], 'Food');
      expect(uri.queryParameters['tag'], 'Holiday');
      expect(uri.queryParameters['budget'], 'Fun');
      expect(uri.queryParameters['account'], 'Main');
      expect(uri.queryParameters['view'], 'time');
      expect(uri.queryParameters['interval'], 'month');
      expect(uri.queryParameters['chart'], 'line');
      expect(uri.queryParameters['split'], 'tag');
      expect(uri.queryParameters['net'], '1');

      final filters = StatsRoute.filtersFromUri(uri);
      expect(filters.types, {
        TransactionTypeFilter.income,
        TransactionTypeFilter.transfer,
      });
      expect(filters.categories, {'Food'});
      expect(filters.tags, {'Holiday'});
      expect(filters.budgets, {'Fun'});
      expect(filters.accounts, {'Main'});
      expect(filters.grouping, StatsGrouping.time);
      expect(filters.interval, StatsInterval.month);
      expect(filters.chart, StatsChart.line);
      expect(filters.split, StatsSplit.tag);
      expect(filters.showNet, isTrue);
    });

    test('typesFromUri keeps the default when nothing named is real', () {
      expect(
        StatsRoute.typesFromUri(Uri.parse('/stats')),
        StatsRouteFilters.defaultTypes,
      );
      expect(
        StatsRoute.typesFromUri(Uri.parse('/stats?types=nonsense')),
        StatsRouteFilters.defaultTypes,
      );
      expect(
        StatsRoute.typesFromUri(Uri.parse('/stats?types=transfer,bogus')),
        {TransactionTypeFilter.transfer},
      );
    });

    test('an unknown chart, interval or grouping reads as the default', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse('/stats?chart=pie&interval=decade&view=nope'),
      );
      expect(filters.chart, isNull);
      expect(filters.interval, isNull);
      expect(filters.grouping, StatsGrouping.category);
    });

    test('a retired page keeps its filters and turns its type into types', () {
      final location = StatsRoute.fromRetiredLink(
        Uri.parse('/expenses?category=Food&type=income'),
      );
      final uri = Uri.parse(location);
      expect(uri.path, '/stats');
      expect(uri.queryParameters['category'], 'Food');
      expect(uri.queryParameters['type'], isNull);
      expect(uri.queryParameters['types'], 'income');
    });

    test('an old type of all means all three types', () {
      final uri = Uri.parse(
        StatsRoute.fromRetiredLink(Uri.parse('/transfers?type=all')),
      );
      expect(uri.queryParameters['types'], 'expense,income,transfer');
    });

    test('the page reads its filters from router state', () {
      final filters = StatsRoute.filtersFrom(
        _RouteStateStub(Uri.parse('/stats?tag=Work')),
      );
      expect(filters.tags, {'Work'});
    });
  });

  group('StatsRouteFilters', () {
    test('a chart suits its grouping, the default first', () {
      expect(
        const StatsRouteFilters(chart: StatsChart.line).effectiveChart,
        StatsChart.donut,
      );
      expect(
        const StatsRouteFilters(
          grouping: StatsGrouping.time,
          chart: StatsChart.line,
        ).effectiveChart,
        StatsChart.line,
      );
      expect(
        const StatsRouteFilters(grouping: StatsGrouping.time).effectiveChart,
        StatsChart.bars,
      );
    });

    test('types come out in page order, singleType only for one', () {
      const filters = StatsRouteFilters(
        types: {TransactionTypeFilter.transfer, TransactionTypeFilter.expense},
      );
      expect(filters.orderedTypes, [
        TransactionTypeFilter.expense,
        TransactionTypeFilter.transfer,
      ]);
      expect(filters.singleType, isNull);
      expect(
        const StatsRouteFilters(types: {TransactionTypeFilter.income})
            .singleType,
        TransactionTypeFilter.income,
      );
    });

    test('a narrowing filter counts as active, the defaults do not', () {
      expect(const StatsRouteFilters().hasActiveFilters, isFalse);
      expect(
        const StatsRouteFilters(tags: {'Holiday'}).hasActiveFilters,
        isTrue,
      );
      expect(
        const StatsRouteFilters(types: {TransactionTypeFilter.expense})
            .hasActiveFilters,
        isTrue,
      );
    });

    test('location changes one filter and keeps the rest', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse('/stats?tag=Holiday&view=time'),
      );
      final uri = Uri.parse(filters.location(categories: {'Food'}));
      expect(uri.queryParameters['tag'], 'Holiday');
      expect(uri.queryParameters['view'], 'time');
      expect(uri.queryParameters['category'], 'Food');
    });

    test('location clears a filter passed as an empty set', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse('/stats?tag=Holiday'),
      );
      expect(filters.location(tags: {}), '/stats');
    });

    test('auto interval drops the chosen one', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse('/stats?interval=month'),
      );
      expect(
        Uri.parse(filters.location(autoInterval: true)).queryParameters,
        isNot(contains('interval')),
      );
    });

    test('crossing between a breakdown and time drops the chart', () {
      final filters = StatsRoute.filtersFromUri(Uri.parse('/stats?chart=line'));
      expect(
        Uri.parse(filters.location(grouping: StatsGrouping.time))
            .queryParameters,
        isNot(contains('chart')),
      );
      expect(
        Uri.parse(filters.location(showNet: true)).queryParameters['chart'],
        'line',
      );
    });

    test('clearedLocation keeps the layout and drops the filters', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse('/stats?tag=Work&view=time&net=1'),
      );
      final uri = Uri.parse(filters.clearedLocation);
      expect(uri.queryParameters['view'], 'time');
      expect(uri.queryParameters['net'], '1');
      expect(uri.queryParameters['tag'], isNull);
    });
  });

  group('TransactionsRoute', () {
    test('a bare link is the path', () {
      expect(TransactionsRoute.location(), '/transactions');
    });

    test('encodes and reads back its filters', () {
      final location = TransactionsRoute.location(
        account: 'Main',
        accounts: [' Savings ', ''],
        group: TransactionGroupType.payee,
        categories: ['Food'],
        tags: ['Holiday'],
        budgets: ['Fun'],
        type: TransactionTypeFilter.expense,
        reconcile: true,
        reconciledFilter: ReconciledFilter.unreconciled,
        missingFields: {TransactionField.category, TransactionField.budget},
      );
      final filters = TransactionsRoute.filtersFromUri(Uri.parse(location));
      expect(filters.account, 'Main');
      expect(filters.accounts, ['Savings']);
      expect(filters.group, TransactionGroupType.payee);
      expect(filters.categories, {'Food'});
      expect(filters.tags, {'Holiday'});
      expect(filters.budgets, {'Fun'});
      expect(filters.type, TransactionTypeFilter.expense);
      expect(filters.reconcile, isTrue);
      expect(filters.reconciledFilter, ReconciledFilter.unreconciled);
      expect(filters.missingFields, {
        TransactionField.category,
        TransactionField.budget,
      });
      expect(filters.hasScopedFilters, isTrue);
    });

    test('a bare link has no scoped filters and reads the defaults', () {
      final filters = TransactionsRoute.filtersFromUri(
        Uri.parse('/transactions'),
      );
      expect(filters.hasScopedFilters, isFalse);
      expect(filters.group, TransactionGroupType.date);
      expect(filters.reconciledFilter, ReconciledFilter.all);
      expect(filters.missingFields, isEmpty);
    });

    test('an unrecognised missing field is ignored, not fatal', () {
      expect(
        TransactionsRoute.missingFieldsFromUri(
          Uri.parse('/transactions?missing=nope'),
        ),
        isEmpty,
      );
    });

    test('accountFromUri and accountsFromUri read the account names', () {
      final uri = Uri.parse('/transactions?account=Main&accounts=A, B,,');
      expect(TransactionsRoute.accountFromUri(uri), 'Main');
      expect(TransactionsRoute.accountsFromUri(uri), ['A', 'B']);
      expect(
        TransactionsRoute.accountsFromUri(Uri.parse('/transactions?accounts=')),
        isEmpty,
      );
    });

    test('locationWithEntities changes one set and keeps the rest', () {
      final base = TransactionsRoute.filtersFromUri(
        Uri.parse('/transactions?category=Food&tag=Holiday&type=income'),
      );
      final uri = Uri.parse(
        TransactionsRoute.locationWithEntities(base, tags: {'Work'}),
      );
      expect(uri.queryParameters['category'], 'Food');
      expect(uri.queryParameters['tag'], 'Work');
      expect(uri.queryParameters['type'], 'income');
    });

    test('locationPreservingScope keeps the account and the type', () {
      final base = TransactionsRoute.filtersFromUri(
        Uri.parse('/transactions?account=Main&type=expense&group=category'),
      );
      final uri = Uri.parse(
        TransactionsRoute.locationPreservingScope(
          base,
          group: TransactionGroupType.date,
        ),
      );
      expect(uri.queryParameters['account'], 'Main');
      expect(uri.queryParameters['type'], 'expense');
      expect(uri.queryParameters['group'], isNull);
    });

    test('localizedSummary names the filters that narrow the list', () async {
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final format = LocaleFormatting(const Locale('en'));
      final filters = TransactionsRoute.filtersFromUri(
        Uri.parse('/transactions?category=Food&type=expense&account=Main'),
      );
      expect(filters.localizedSummary(l10n, format), contains('Food'));
      expect(
        const TransactionsRouteFilters().localizedSummary(l10n, format),
        isEmpty,
      );
    });
  });
}

class _RouteStateStub extends Fake implements GoRouterState {
  _RouteStateStub(this._uri);
  final Uri _uri;

  @override
  Uri get uri => _uri;
}
