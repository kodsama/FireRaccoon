import 'package:fireraccoon/screens/liabilities_screen.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

const _below =
    'This budget does not cover every minimum payment, so the debts are never cleared.';

Account _loan({
  required String id,
  required String name,
  double? interest,
  double balance = 12000,
}) => Account(
  id: id,
  name: name,
  type: 'liability',
  role: 'defaultAsset',
  liabilityType: 'loan',
  currentBalance: -balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  interest: interest,
  interestPeriod: interest == null ? null : 'yearly',
);

/// A payment into [loanId] on the 15th of each of the three months before
/// this one, so the usual payment reads as [amount].
List<Transaction> _usualPayments(String loanId, double amount) {
  final now = DateTime.now();
  return [
    for (var i = 1; i <= 3; i++)
      Transaction(
        id: 'pay-$loanId-$i',
        type: 'transfer',
        date: DateTime(now.year, now.month - i, 15),
        amount: amount,
        description: 'Loan payment',
        sourceName: 'Checking',
        destinationName: 'Loan',
        destinationId: loanId,
        categoryName: '',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
      ),
  ];
}

String _budgetText(WidgetTester tester) => tester
    .widget<EditableText>(find.byType(EditableText).first)
    .controller
    .text;

void main() {
  testWidgets(
    'the plan suggests the usual payments and marks the cheaper plan',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const LiabilitiesScreen(),
          fireflyService: FakeFireflyService(
            // The small debt is the cheap one, so the two orders differ.
            accounts: [
              _loan(id: 'small', name: 'Car loan', interest: 2, balance: 3000),
              _loan(id: 'big', name: 'Card', interest: 20),
            ],
            transactions: [
              ..._usualPayments('small', 500),
              ..._usualPayments('big', 1000),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Debt-free date across all debts'), findsOneWidget);
      expect(_budgetText(tester), '1500');

      // At the minimums no extra money moves, so the orders tie. Above them
      // the extra goes to a different debt under each strategy.
      await tester.enterText(find.byType(EditableText).first, '2500');
      await tester.pumpAndSettle();
      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Debt-free by'), findsNWidgets(2));
    },
  );

  testWidgets('a debt with no rate is flagged and its interest unknown', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(
          accounts: [_loan(id: 'loan', name: 'Family loan')],
          transactions: _usualPayments('loan', 1500),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add an interest rate'), findsOneWidget);
    expect(find.text('Total interest'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
    expect(find.text('Recommended'), findsNothing);
  });

  testWidgets('a budget below the minimums says the debts are never cleared', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(
          accounts: [_loan(id: 'loan', name: 'Car loan', interest: 4)],
          transactions: _usualPayments('loan', 1500),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_below), findsNothing);

    await tester.enterText(find.byType(EditableText).first, '900');
    await tester.pumpAndSettle();

    expect(find.text(_below), findsOneWidget);
    // One loan leaves one plan: its date, its interest and the loan's row.
    expect(find.text('Not at this payment'), findsNWidgets(3));
  });

  testWidgets('the reset button brings back the suggested budget', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(
          accounts: [_loan(id: 'loan', name: 'Car loan', interest: 4)],
          transactions: _usualPayments('loan', 1500),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText).first, '2000');
    await tester.pumpAndSettle();
    expect(_budgetText(tester), '2000');

    await tester.tap(find.text('Use suggested'));
    await tester.pumpAndSettle();

    expect(_budgetText(tester), '1500');
    expect(find.text('Use suggested'), findsNothing);
  });
}
