import 'package:fireraccoon/screens/liabilities_screen.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

const _below =
    'This budget does not cover every minimum payment, so the debts are never cleared.';

Account _loan({required String id, required String name, double? interest}) =>
    Account(
      id: id,
      name: name,
      type: 'liability',
      role: 'defaultAsset',
      liabilityType: 'loan',
      currentBalance: -12000,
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
    'the plan suggests the usual payment and marks the cheaper plan',
    (tester) async {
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

      expect(find.text('Debt-free date across all debts'), findsOneWidget);
      expect(_budgetText(tester), '1500');
      expect(find.text('Recommended'), findsOneWidget);
      expect(find.text('Debt-free by'), findsNWidgets(2));
    },
  );

  testWidgets('a debt with no rate is flagged and counted at zero', (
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
    expect(find.text('Total interest'), findsNWidgets(2));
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
    expect(find.text('Not at this payment'), findsNWidgets(4));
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
