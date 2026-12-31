import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/budget_suggestion_providers.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';

void main() {
  Future<ProviderContainer> buildContainer(
    SharedPreferences prefs, {
    FireflyService? service,
  }) async {
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (service != null) apiServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('dismissed suggestions', () {
    test('a dismissed suggestion id is remembered across launches', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final first = await buildContainer(prefs);
      first.read(dismissedBudgetSuggestionsProvider.notifier).dismiss(
        'b1:raiseLimit:2650.0',
        {'b1:raiseLimit:2650.0'},
      );

      expect(first.read(dismissedBudgetSuggestionsProvider), {
        'b1:raiseLimit:2650.0',
      });
      expect(prefs.getStringList('dismissedBudgetSuggestions'), [
        'b1:raiseLimit:2650.0',
      ]);

      final relaunched = await buildContainer(prefs);
      expect(relaunched.read(dismissedBudgetSuggestionsProvider), {
        'b1:raiseLimit:2650.0',
      });
    });

    test(
      'a new dismissal drops stored ids no current suggestion matches',
      () async {
        SharedPreferences.setMockInitialValues({
          'dismissedBudgetSuggestions': [
            'eat:raiseLimit:2800.0',
            'old:lowerLimit:100.0',
          ],
        });
        final prefs = await SharedPreferences.getInstance();
        final container = await buildContainer(prefs);

        container.read(dismissedBudgetSuggestionsProvider.notifier).dismiss(
          'hea:lowerLimit:500.0',
          {'eat:raiseLimit:2800.0', 'hea:lowerLimit:500.0'},
        );

        expect(container.read(dismissedBudgetSuggestionsProvider), {
          'eat:raiseLimit:2800.0',
          'hea:lowerLimit:500.0',
        });
        expect(
          prefs.getStringList('dismissedBudgetSuggestions'),
          unorderedEquals(['eat:raiseLimit:2800.0', 'hea:lowerLimit:500.0']),
        );
      },
    );

    test('nothing is dismissed on a fresh install', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = await buildContainer(prefs);

      expect(container.read(dismissedBudgetSuggestionsProvider), isEmpty);
    });
  });

  group('spend history', () {
    test('asks Firefly for each of the last six complete months, oldest '
        'first', () async {
      final budget = Budget(
        id: 'm1',
        name: 'Eating out',
        active: true,
        spent: 0,
        autoBudgetAmount: 2500,
        autoBudgetType: AutoBudgetType.reset,
        autoBudgetPeriod: AutoBudgetPeriod.monthly,
      );
      final service = _SpendByWindow(
        budgets: [budget],
        spentIn: (start) => start?.month.toDouble() ?? 0,
      );
      final container = await buildContainer(
        await SharedPreferences.getInstance(),
        service: service,
      );

      final history = await withClock(
        Clock.fixed(DateTime(2026, 12, 5)),
        () => container.read(budgetSpendHistoryProvider.future),
      );

      // The first read is the budget list, over the running month. The end of a
      // window is exclusive, so a month's last day is in only when the window
      // ends on the first of the next.
      expect(service.windows, [
        (DateTime(2026, 12), DateTime(2027)),
        (DateTime(2026, 6), DateTime(2026, 7)),
        (DateTime(2026, 7), DateTime(2026, 8)),
        (DateTime(2026, 8), DateTime(2026, 9)),
        (DateTime(2026, 9), DateTime(2026, 10)),
        (DateTime(2026, 10), DateTime(2026, 11)),
        (DateTime(2026, 11), DateTime(2026, 12)),
      ]);
      expect(history['m1'], [6, 7, 8, 9, 10, 11]);
    });

    test('a ledger with no monthly limits asks for no past months', () async {
      final service = _SpendByWindow(
        budgets: [
          Budget(
            id: 'y',
            name: 'Holidays',
            active: true,
            spent: 0,
            autoBudgetAmount: 220000,
            autoBudgetType: AutoBudgetType.reset,
            autoBudgetPeriod: AutoBudgetPeriod.yearly,
          ),
        ],
        spentIn: (_) => 0,
      );
      final container = await buildContainer(
        await SharedPreferences.getInstance(),
        service: service,
      );

      final history = await withClock(
        Clock.fixed(DateTime(2026, 12, 5)),
        () => container.read(budgetSpendHistoryProvider.future),
      );

      expect(history, isEmpty);
      expect(service.windows, [(DateTime(2026, 12), DateTime(2027))]);
    });
  });
}

/// Answers each budget's spend for the window asked about, and records the
/// windows, so the history can be checked month by month.
class _SpendByWindow extends FakeFireflyService {
  _SpendByWindow({required super.budgets, required this.spentIn});

  final double Function(DateTime? start) spentIn;
  final windows = <(DateTime?, DateTime?)>[];

  @override
  Future<List<Budget>> getBudgets({DateTime? start, DateTime? end}) async {
    windows.add((start, end));
    final amount = spentIn(start);
    return [
      for (final budget in budgets)
        Budget(
          id: budget.id,
          name: budget.name,
          active: budget.active,
          spent: amount,
          autoBudgetAmount: budget.autoBudgetAmount,
          autoBudgetType: budget.autoBudgetType,
          autoBudgetPeriod: budget.autoBudgetPeriod,
        ),
    ];
  }
}
