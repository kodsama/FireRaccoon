import 'package:fireraccoon/providers/budget_year_providers.dart';
import 'package:fireraccoon/utils/budget_year.dart';
import 'package:fireraccoon/widgets/budget_activity.dart';
import 'package:fireraccoon/widgets/budget_month_bars.dart';
import 'package:fireraccoon/widgets/budget_over_line.dart';
import 'package:fireraccoon/widgets/budget_year_grid.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

/// September is running, so January to August are finished. Food runs 100 a
/// month more each month against 500, so it is inside for five months and over
/// for three. Rent is inside every finished month.
BudgetYear _year() {
  List<BudgetMonthFigures?> months(List<double> spent, double limit) => [
    for (final amount in spent) BudgetMonthFigures(spent: amount, limit: limit),
    ...List<BudgetMonthFigures?>.filled(12 - spent.length, null),
  ];
  return BudgetYear(
    year: 2026,
    currentMonth: 9,
    byBudget: {
      'food': months(const [100, 200, 300, 400, 500, 600, 700, 800, 900], 500),
      'rent': months(const [100, 100, 100, 100, 100, 100, 100, 100, 100], 500),
    },
  );
}

final _budgets = [
  Budget(
    id: 'food',
    name: 'Food',
    active: true,
    spent: 900,
    autoBudgetAmount: 500,
  ),
  Budget(
    id: 'rent',
    name: 'Rent',
    active: true,
    spent: 100,
    autoBudgetAmount: 500,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  BudgetYear? year,
  FakeFireflyService? service,
}) async {
  await tester.pumpWidget(
    await buildScreenTestApp(
      child: child,
      fireflyService: service,
      extraOverrides: [
        budgetYearProvider.overrideWith((ref) async => year ?? _year()),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

void _useSize(WidgetTester tester, Size logical) {
  tester.view.physicalSize = logical * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('the year grid counts every finished month inside the limit', (
    tester,
  ) async {
    _useSize(tester, const Size(1440, 900));

    await _pump(tester, BudgetYearGrid(budgets: _budgets));

    expect(find.text('The year so far'), findsOneWidget);
    // Food 5 of 8 inside, Rent 8 of 8: 13 of 16. September is not counted.
    expect(
      find.text('Inside the limit 13 times out of 16 this year'),
      findsOneWidget,
    );
    expect(find.text('Food'), findsOneWidget);
    expect(
      find.text('The outlined month has not finished, so it is not counted.'),
      findsOneWidget,
    );
  });

  testWidgets('the year grid stacks one row per budget on a phone', (
    tester,
  ) async {
    _useSize(tester, const Size(390, 844));

    await _pump(tester, BudgetYearGrid(budgets: _budgets));

    expect(
      find.text('Inside the limit 13 times out of 16 this year'),
      findsOneWidget,
    );
    expect(find.text('Over in 3 of 8 months'), findsOneWidget);
    expect(find.text('Never over this year'), findsOneWidget);
    // The year's own figures, as the wide table's last column has them.
    expect(find.textContaining('4,500.00'), findsWidgets);
    expect(find.textContaining('900.00'), findsWidgets);
  });

  testWidgets('a budget line says how many finished months it went over', (
    tester,
  ) async {
    _useSize(tester, const Size(390, 844));

    await _pump(tester, const BudgetOverLine(budgetId: 'food'));

    expect(find.text('Over in 3 of 8 months'), findsOneWidget);
  });

  testWidgets('a budget with no tallied month shows no line', (tester) async {
    _useSize(tester, const Size(390, 844));

    await _pump(tester, const BudgetOverLine(budgetId: 'unknown'));

    expect(find.textContaining('Over in'), findsNothing);
    expect(find.textContaining('Never over'), findsNothing);
  });

  testWidgets('the month bars carry one tooltip per month reached', (
    tester,
  ) async {
    _useSize(tester, const Size(390, 844));

    await _pump(
      tester,
      const BudgetMonthBars(budgetId: 'food', currencySymbol: 'kr'),
    );

    expect(
      find.text('Every month this year, against its limit'),
      findsOneWidget,
    );
    // January to September are reached; October to December are not.
    expect(find.byType(Tooltip), findsNWidgets(9));
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Tooltip &&
            (widget.message ?? '').startsWith('Jun:') &&
            (widget.message ?? '').contains(' of '),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a yearly budget shows its own months and the average', (
    tester,
  ) async {
    _useSize(tester, const Size(1440, 900));

    await _pump(
      tester,
      const BudgetMonthBars(budgetId: 'holidays', currencySymbol: 'kr'),
      year: _yearlyHolidaysYear(),
    );

    // Eight finished months averaging 6,221. Whether a month ran over is the
    // header's line, so the average does not count months a second way.
    expect(find.textContaining('Average kr'), findsOneWidget);
    expect(find.textContaining('months above'), findsNothing);
    // Each month is measured against its share, not the whole year.
    final tooltips = [
      for (final tooltip in tester.widgetList<Tooltip>(find.byType(Tooltip)))
        tooltip.message ?? '',
    ];
    expect(tooltips, hasLength(9));
    final limits = {for (final m in tooltips) m.split(' of ').last};
    expect(limits, hasLength(1));
    expect(limits.single.contains('300'), isFalse);
    expect(tooltips.where((m) => m.startsWith('Feb:')), hasLength(1));
    expect(tooltips.toSet(), hasLength(9));
  });

  testWidgets('a yearly budget is judged over the year, not month by month', (
    tester,
  ) async {
    _useSize(tester, const Size(390, 844));

    await _pump(
      tester,
      const BudgetOverLine(budgetId: 'holidays'),
      year: _yearlyHolidaysYear(),
    );

    expect(find.text('Never over this year'), findsOneWidget);
    expect(find.textContaining('Over in'), findsNothing);
  });

  testWidgets('a yearly budget past its limit for the year says so', (
    tester,
  ) async {
    _useSize(tester, const Size(390, 844));

    await _pump(
      tester,
      const BudgetOverLine(budgetId: 'holidays'),
      year: BudgetYear(
        year: 2026,
        currentMonth: 9,
        byBudget: {
          'holidays': [
            for (var index = 0; index < 12; index++)
              index < 8
                  ? const BudgetMonthFigures(spent: 30000, limit: 25000)
                  : null,
          ],
        },
        periods: const {'holidays': AutoBudgetPeriod.yearly},
      ),
    );

    expect(find.text('Over this year'), findsOneWidget);
  });

  testWidgets('a yearly budget with no months read shows no line', (
    tester,
  ) async {
    _useSize(tester, const Size(390, 844));

    await _pump(
      tester,
      const BudgetOverLine(budgetId: 'unknown'),
      year: BudgetYear(
        year: 2026,
        currentMonth: 9,
        byBudget: const {},
        periods: const {'unknown': AutoBudgetPeriod.yearly},
      ),
    );

    expect(find.textContaining('this year'), findsNothing);
  });

  testWidgets('a budget with no finished month has no average line', (
    tester,
  ) async {
    _useSize(tester, const Size(1440, 900));

    await _pump(
      tester,
      const BudgetMonthBars(budgetId: 'unknown', currencySymbol: 'kr'),
    );

    expect(find.textContaining('Average'), findsNothing);
  });
  testWidgets('a failed read says so instead of showing no transactions', (
    tester,
  ) async {
    _useSize(tester, const Size(1440, 900));

    await _pump(
      tester,
      SingleChildScrollView(
        child: BudgetActivity(
          budgetId: 'food',
          currencySymbol: 'kr',
          period: PeriodSelection.custom(
            from: DateTime(2026, 9, 1),
            to: DateTime(2026, 9, 30),
          ),
        ),
      ),
      service: _FailingBudgetReads(),
    );

    expect(find.textContaining('server down'), findsOneWidget);
    expect(find.text('No transactions for this budget.'), findsNothing);
  });

  testWidgets('picking a month lists that month and the chip goes back', (
    tester,
  ) async {
    _useSize(tester, const Size(1440, 900));
    Transaction row(String id, DateTime date, String description) =>
        Transaction(
          id: id,
          type: 'withdrawal',
          date: date,
          amount: 100,
          description: description,
          sourceName: 'Checking',
          destinationName: 'Shop',
          categoryName: 'Groceries',
          currencySymbol: 'kr',
          currencyCode: 'SEK',
        );

    await _pump(
      tester,
      SingleChildScrollView(
        child: BudgetActivity(
          budgetId: 'food',
          currencySymbol: 'kr',
          period: PeriodSelection.custom(
            from: DateTime(2026, 9, 1),
            to: DateTime(2026, 9, 30),
          ),
        ),
      ),
      service: FakeFireflyService(
        budgetTransactions: {
          'food': [
            row('1', DateTime(2026, 9, 10), 'September groceries'),
            row('2', DateTime(2026, 6, 5), 'June groceries'),
          ],
        },
      ),
    );

    expect(find.text('September groceries'), findsOneWidget);
    expect(find.text('June groceries'), findsNothing);
    expect(find.text('Pick a month to see its transactions.'), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is Tooltip && (widget.message ?? '').startsWith('Jun:'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('June groceries'), findsOneWidget);
    expect(find.text('September groceries'), findsNothing);
    expect(find.text('June 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Back to the period'));
    await tester.pumpAndSettle();

    expect(find.text('September groceries'), findsOneWidget);
    expect(find.text('June groceries'), findsNothing);
  });
}

/// Holidays is a yearly budget of 300,000, so each month's share is 25,000.
/// Its eight finished months spend unevenly: 100, 9,000, nothing, 250, 40,000,
/// 300, nothing and 120. September is running.
BudgetYear _yearlyHolidaysYear() {
  const spent = <double>[100, 9000, 0, 250, 40000, 300, 0, 120];
  return BudgetYear(
    year: 2026,
    currentMonth: 9,
    byBudget: {
      'holidays': [
        for (final amount in spent)
          BudgetMonthFigures(spent: amount, limit: 25000),
        const BudgetMonthFigures(spent: 800, limit: 25000),
        ...List<BudgetMonthFigures?>.filled(3, null),
      ],
    },
    periods: const {'holidays': AutoBudgetPeriod.yearly},
  );
}

class _FailingBudgetReads extends FakeFireflyService {
  @override
  Future<List<Transaction>> getBudgetTransactions(
    String budgetId, {
    DateTime? start,
    DateTime? end,
  }) async => throw Exception('server down');
}
