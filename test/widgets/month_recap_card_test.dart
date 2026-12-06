import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/month_recap_card.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

Transaction _tx(String type, double amount, String category) {
  return Transaction(
    id: '$type-$category',
    type: type,
    date: DateTime(2026, 11, 10),
    amount: amount,
    description: 'Test',
    sourceName: 'A',
    destinationName: 'B',
    categoryName: category,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

void main() {
  // Every category is new this month, so each row reads "New this month" and
  // the order is the amount order.
  final income = [
    for (var i = 0; i < 5; i++) _tx('deposit', 1000 - i * 100.0, 'Income $i'),
  ];
  final spending = [
    for (var i = 0; i < 7; i++) _tx('withdrawal', 700 - i * 100.0, 'Spend $i'),
  ];

  Future<void> pump(WidgetTester tester, List<Transaction> transactions) async {
    tester.view.physicalSize = const Size(1100, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: SingleChildScrollView(
          child: MonthRecapCard(
            transactions: transactions,
            month: DateTime(2026, 11),
            currency: '€',
            format: LocaleFormatting(const Locale('en')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the three biggest income and five biggest spends', (
    tester,
  ) async {
    await pump(tester, [...income, ...spending]);

    expect(find.text('Income 2'), findsOneWidget);
    expect(find.text('Income 3'), findsNothing);
    expect(find.text('Spend 4'), findsOneWidget);
    expect(find.text('Spend 5'), findsNothing);
    expect(find.text('Show all'), findsOneWidget);
  });

  testWidgets('show all lists every line, and show fewer folds them again', (
    tester,
  ) async {
    await pump(tester, [...income, ...spending]);

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(find.text('Income 4'), findsOneWidget);
    expect(find.text('Spend 6'), findsOneWidget);

    await tester.tap(find.text('Show fewer'));
    await tester.pumpAndSettle();
    expect(find.text('Income 4'), findsNothing);
    expect(find.text('Spend 6'), findsNothing);
  });

  testWidgets('no show all when every line already fits', (tester) async {
    await pump(tester, [
      _tx('deposit', 500, 'Salary'),
      _tx('withdrawal', 200, 'Rent'),
    ]);

    expect(find.text('Salary'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('Show all'), findsNothing);
  });
}
