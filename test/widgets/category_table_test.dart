import 'package:fireraccoon/widgets/category_table.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/localized_test_app.dart';

Transaction _tx(
  String type,
  String category,
  double amount,
  DateTime date, {
  String? categoryId,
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
  currencySymbol: 'kr',
  currencyCode: 'SEK',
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
      uncategorisedCount([
        _tx('withdrawal', '', 10, day),
        _tx('deposit', '', 10, day),
        _tx('transfer', '', 10, day),
        _tx('withdrawal', 'Food', 10, day),
        _tx('withdrawal', '', 10, day, categoryId: '7'),
      ]),
      2,
    );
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
