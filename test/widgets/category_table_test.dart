import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/category_table.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

Transaction _tx(
  String type,
  String category,
  double amount,
  DateTime date, {
  String? categoryId,
  String? budgetId,
}) => Transaction(
  id: '$type$category$amount$date',
  type: type,
  date: date,
  amount: amount,
  description: 'x',
  sourceName: 'a',
  destinationName: 'b',
  categoryName: category,
  categoryId: categoryId,
  budgetId: budgetId,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Budget _budget(String id, double amount, AutoBudgetPeriod? period) => Budget(
  id: id,
  name: id,
  active: true,
  spent: 0,
  autoBudgetAmount: amount,
  autoBudgetPeriod: period,
);

void main() {
  final now = DateTime(2026, 12, 10);

  test('month so far counts this month only, up to today', () {
    final flows = categoryFlowsFor([
      _tx('withdrawal', 'Food', 100, DateTime(2026, 12, 3)),
      _tx('withdrawal', 'Food', 50, DateTime(2026, 12, 9)),
      _tx('withdrawal', 'Food', 999, DateTime(2026, 12, 20)),
      _tx('deposit', 'Salary', 900, DateTime(2026, 12, 5)),
      _tx('transfer', 'Food', 70, DateTime(2026, 12, 6)),
      _tx('withdrawal', '', 10, DateTime(2026, 12, 7)),
    ], now);

    expect(flows['Food']!.spentMonth, 150);
    expect(flows['Salary']!.earnedMonth, 900);
    expect(flows.keys, unorderedEquals(['Food', 'Salary']));
  });

  test('usual month averages the 12 full months before this one', () {
    final flows = categoryFlowsFor([
      _tx('withdrawal', 'Food', 1200, DateTime(2026, 11, 30)),
      _tx('withdrawal', 'Food', 2400, DateTime(2025, 12, 1)),
      // Thirteen months back and this month stay out of the average.
      _tx('withdrawal', 'Food', 5000, DateTime(2025, 11, 30)),
      _tx('withdrawal', 'Food', 7000, DateTime(2026, 12, 2)),
      _tx('deposit', 'Salary', 24000, DateTime(2026, 6, 25)),
    ], now);

    expect(flows['Food']!.spentUsual, 300);
    expect(flows['Food']!.spentMonth, 7000);
    expect(flows['Salary']!.earnedUsual, 2000);
    expect(flows['Salary']!.hasIncome, isTrue);
    expect(flows['Salary']!.hasSpending, isFalse);
  });

  test('uncategorised counts spending and income, not transfers', () {
    final day = DateTime(2026, 12, 2);
    expect(
      uncategorisedTransactions([
        _tx('withdrawal', '', 10, day),
        _tx('deposit', '', 10, day),
        _tx('transfer', '', 10, day),
        _tx('withdrawal', 'Food', 10, day),
        _tx('withdrawal', '', 10, day, categoryId: '7'),
      ]).length,
      2,
    );
  });

  test(
    'a category takes the monthly amount of the budget it is spent through',
    () {
      final day = DateTime(2026, 12, 2);
      final monthly = categoryMonthlyBudgetsFor(
        [
          _tx('withdrawal', 'Food', 100, day, budgetId: 'b1'),
          _tx('withdrawal', 'Rent', 100, day),
        ],
        [_budget('b1', 7500, AutoBudgetPeriod.monthly)],
      );

      expect(monthly, {'Food': 7500});
    },
  );

  test('the budget most of a category spending names is the one shown', () {
    final day = DateTime(2026, 12, 2);
    final monthly = categoryMonthlyBudgetsFor(
      [
        _tx('withdrawal', 'Food', 100, day, budgetId: 'b1'),
        _tx('withdrawal', 'Food', 100, day, budgetId: 'b2'),
        _tx('withdrawal', 'Food', 100, day, budgetId: 'b2'),
      ],
      [
        _budget('b1', 500, AutoBudgetPeriod.monthly),
        _budget('b2', 900, AutoBudgetPeriod.monthly),
      ],
    );

    expect(monthly, {'Food': 900});
  });

  test('only monthly budgets on spending legs draw a line', () {
    final day = DateTime(2026, 12, 2);
    final monthly = categoryMonthlyBudgetsFor(
      [
        _tx('withdrawal', 'Travel', 100, day, budgetId: 'yearly'),
        _tx('deposit', 'Salary', 100, day, budgetId: 'monthly'),
      ],
      [
        _budget('yearly', 12000, AutoBudgetPeriod.yearly),
        _budget('monthly', 3000, AutoBudgetPeriod.monthly),
      ],
    );

    expect(monthly, isEmpty);
  });

  testWidgets('a Money out row with a monthly budget shows its line only', (
    tester,
  ) async {
    final format = LocaleFormatting(const Locale('en'));
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: CategoryTable(
          categories: const [
            Category(id: '1', name: 'Food'),
            Category(id: '2', name: 'Rent'),
            Category(id: '3', name: 'Salary'),
          ],
          flows: {
            'Food': const CategoryFlow(spentMonth: 100),
            'Salary': const CategoryFlow(earnedMonth: 900),
          },
          monthlyBudgets: const {'Food': 7500, 'Salary': 3000},
          currencySymbol: 'kr',
          format: format,
          onOpen: (_) {},
          actionsFor: (_) => const SizedBox(),
        ),
      ),
    );

    final line =
        'Budget ${format.formatMoney(7500, 'kr', decimalDigits: 0)} a month';
    expect(find.text(line), findsOneWidget);
    expect(find.textContaining('Budget '), findsOneWidget);
  });

  testWidgets('banner names the count and opens the sort action', (
    tester,
  ) async {
    var sorted = false;
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: UncategorisedBanner(count: 1, onSort: () => sorted = true),
      ),
    );

    expect(find.text('1 transaction needs a category.'), findsOneWidget);
    await tester.tap(find.text('Sort it'));
    expect(sorted, isTrue);
  });
}
