import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/router/stats_route.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

void main() {
  group('Label extensions', () {
    test('transaction type labels map to expected strings', () {
      expect(TransactionTypeFilter.all.label, 'All Types');
      expect(TransactionTypeFilter.expense.label, 'Expenses');
      expect(TransactionTypeFilter.income.label, 'Income');
      expect(TransactionTypeFilter.transfer.label, 'Transfers');
    });
  });

  group('StatsRoute.location', () {
    test('leaves out everything at its default', () {
      expect(StatsRoute.location(), '/stats');
    });

    test('names the types in page order, whatever order they came in', () {
      final uri = Uri.parse(
        StatsRoute.location(
          types: {
            TransactionTypeFilter.transfer,
            TransactionTypeFilter.expense,
          },
        ),
      );
      expect(uri.queryParameters['types'], 'expense,transfer');
    });
  });

  group('StatsRoute.filtersFromUri', () {
    test('falls back to the default types when none it names is real', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse('/stats?types=all,nonsense'),
      );
      expect(filters.types, StatsRouteFilters.defaultTypes);
    });
  });

  group('StatsRoute.fromRetiredLink', () {
    test('each old page opens Stats on its own type', () {
      expect(
        StatsRoute.fromRetiredLink(Uri.parse('/expenses')),
        '/stats?types=expense',
      );
      expect(
        StatsRoute.fromRetiredLink(Uri.parse('/income')),
        '/stats?types=income',
      );
      expect(
        StatsRoute.fromRetiredLink(Uri.parse('/transfers')),
        '/stats?types=transfer',
      );
    });

    test('an old type of all shows all three', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse(StatsRoute.fromRetiredLink(Uri.parse('/transfers?type=all'))),
      );
      expect(filters.types, statsTypes.toSet());
    });
  });

  group('StatsRoute view', () {
    test('round-trips the layout and leaves defaults out of the link', () {
      const view = StatsRouteFilters(
        grouping: StatsGrouping.time,
        interval: StatsInterval.week,
        chart: StatsChart.line,
        showNet: true,
      );
      final uri = Uri.parse(view.location());
      expect(uri.queryParameters, {
        'view': 'time',
        'interval': 'week',
        'chart': 'line',
        'net': '1',
      });
      final back = StatsRoute.filtersFromUri(uri);
      expect(back.grouping, StatsGrouping.time);
      expect(back.interval, StatsInterval.week);
      expect(back.chart, StatsChart.line);
      expect(back.showNet, isTrue);
      expect(back.hasActiveFilters, isFalse);

      expect(
        StatsRoute.filtersFromUri(Uri.parse(view.location(autoInterval: true)))
            .interval,
        isNull,
      );
    });

    test('clearing the filters keeps the layout', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse('/stats?view=time&chart=line&tag=Holiday&types=transfer'),
      );
      final cleared = StatsRoute.filtersFromUri(
        Uri.parse(filters.clearedLocation),
      );
      expect(cleared.tags, isEmpty);
      expect(cleared.types, StatsRouteFilters.defaultTypes);
      expect(cleared.grouping, StatsGrouping.time);
      expect(cleared.chart, StatsChart.line);
    });
  });

  group('StatsRoute charts', () {
    test('each grouping offers its own charts, the default first', () {
      const byTag = StatsRouteFilters(grouping: StatsGrouping.tag);
      expect(byTag.charts, [StatsChart.donut, StatsChart.bars]);
      expect(byTag.effectiveChart, StatsChart.donut);
      const overTime = StatsRouteFilters(grouping: StatsGrouping.time);
      expect(overTime.charts, [StatsChart.bars, StatsChart.line]);
      expect(overTime.effectiveChart, StatsChart.bars);
    });

    test(
      'a chart that does not suit the grouping falls back to its default',
      () {
        final filters = StatsRoute.filtersFromUri(
          Uri.parse('/stats?view=budget&chart=line'),
        );
        expect(filters.grouping, StatsGrouping.budget);
        expect(filters.effectiveChart, StatsChart.donut);
      },
    );

    test('crossing to or from time drops the chart, staying keeps it', () {
      const bars = StatsRouteFilters(chart: StatsChart.bars);
      final toTag = StatsRoute.filtersFromUri(
        Uri.parse(bars.location(grouping: StatsGrouping.tag)),
      );
      expect(toTag.chart, StatsChart.bars);
      final toTime = StatsRoute.filtersFromUri(
        Uri.parse(bars.location(grouping: StatsGrouping.time)),
      );
      expect(toTime.chart, isNull);
    });

    test('the split round-trips and is left out at its default', () {
      const stacked = StatsRouteFilters(
        grouping: StatsGrouping.time,
        split: StatsSplit.tag,
      );
      final uri = Uri.parse(stacked.location());
      expect(uri.queryParameters['split'], 'tag');
      expect(StatsRoute.filtersFromUri(uri).split, StatsSplit.tag);
      expect(
        Uri.parse(stacked.location(split: StatsSplit.category)).queryParameters
            .containsKey('split'),
        isFalse,
      );
    });
  });

  group('StatsRouteFilters', () {
    test('orderedTypes follows the page, singleType only for one', () {
      const filters = StatsRouteFilters(
        types: {TransactionTypeFilter.transfer, TransactionTypeFilter.income},
      );
      expect(filters.orderedTypes, [
        TransactionTypeFilter.income,
        TransactionTypeFilter.transfer,
      ]);
      expect(filters.singleType, isNull);
    });

    test('a type other than expenses counts as a filter', () {
      const filters = StatsRouteFilters(types: {TransactionTypeFilter.income});
      expect(filters.hasActiveFilters, isTrue);
    });

    test('a tag or budget alone counts as a filter', () {
      expect(
        const StatsRouteFilters(tags: {'Holiday'}).hasActiveFilters,
        isTrue,
      );
      expect(
        const StatsRouteFilters(budgets: {'Fun'}).hasActiveFilters,
        isTrue,
      );
    });

    test('location clears a filter passed as an empty set', () {
      const filters = StatsRouteFilters(
        tags: {'Holiday'},
        categories: {'Food'},
      );
      final next = StatsRoute.filtersFromUri(
        Uri.parse(filters.location(tags: const {})),
      );
      expect(next.tags, isEmpty);
      expect(next.categories, {'Food'});
    });
  });

  group('StatsRouteFilters account scope', () {
    test('counts the main accounts when no account is named', () {
      const filters = StatsRouteFilters(mainAccounts: {'Everyday'});
      expect(filters.scopedAccounts, {'Everyday'});
      expect(filters.hasActiveFilters, isFalse);
    });

    test('a named account takes the place of the main accounts', () {
      const filters = StatsRouteFilters(
        accounts: {'Holiday fund'},
        mainAccounts: {'Everyday'},
      );
      expect(filters.scopedAccounts, {'Holiday fund'});
    });

    test('all accounts lifts the main accounts and counts as a filter', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse(StatsRoute.location(allAccounts: true)),
      ).withMainAccounts({'Everyday'});
      expect(filters.allAccounts, isTrue);
      expect(filters.scopedAccounts, isEmpty);
      expect(filters.hasActiveFilters, isTrue);
    });

    test('the default scope stays out of the link', () {
      expect(StatsRoute.location(), '/stats');
      expect(
        StatsRoute.location(allAccounts: true),
        contains('accountScope=all'),
      );
    });

    test('clearing the filters returns to the main accounts', () {
      final filters = StatsRoute.filtersFromUri(
        Uri.parse(StatsRoute.location(allAccounts: true)),
      );
      final cleared = StatsRoute.filtersFromUri(
        Uri.parse(filters.clearedLocation),
      ).withMainAccounts({'Everyday'});
      expect(cleared.allAccounts, isFalse);
      expect(cleared.scopedAccounts, {'Everyday'});
    });
  });
}
