import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/router/liabilities_route.dart';
import 'package:fireraccoon/screens/liabilities_screen.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';

void main() {
  testWidgets('LiabilitiesScreen hides inactive liabilities by default', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final inactive = Account(
      id: '2',
      name: 'Closed Loan',
      type: 'liability',
      role: 'defaultAsset',
      currentBalance: 0,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      active: false,
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(accounts: [inactive]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Closed Loan'), findsNothing);
  });

  testWidgets('LiabilitiesScreen shows inactive liabilities when toggled', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final inactive = Account(
      id: '2',
      name: 'Closed Loan',
      type: 'liability',
      role: 'defaultAsset',
      currentBalance: 0,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      active: false,
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        initialLocation: '/liabilities?showInactive=true',
        fireflyService: FakeFireflyService(accounts: [inactive]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Closed Loan'), findsWidgets);
    expect(find.text('Inactive'), findsWidgets);
  });

  testWidgets('LiabilitiesScreen renders credit card accounts as liabilities', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final creditCard = Account(
      id: '3',
      name: 'Amex Credit Card',
      type: 'asset',
      role: 'ccAsset',
      currentBalance: -5000,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      active: true,
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(accounts: [creditCard]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Amex Credit Card'), findsWidgets);
  });

  testWidgets('LiabilitiesScreen shows a payoff planner on a loan card', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final loan = Account(
      id: '4',
      name: 'Student loan',
      type: 'liability',
      role: 'defaultAsset',
      liabilityType: 'loan',
      currentBalance: -98400,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      openingBalance: -160000,
      interest: 1.5,
      interestPeriod: 'yearly',
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(accounts: [loan]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pay a little extra each month'), findsOneWidget);
    expect(find.text('You owe'), findsOneWidget);
  });

  testWidgets('a payoff plan stays with the debt it was tried on', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    Account loan(String id, String name) => Account(
      id: id,
      name: name,
      type: 'liability',
      role: 'defaultAsset',
      liabilityType: 'loan',
      currentBalance: -98400,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      openingBalance: -160000,
      interest: 1.5,
      interestPeriod: 'yearly',
    );
    final accounts = [loan('4', 'Student loan'), loan('5', 'Zebra loan')];
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(accounts: accounts),
      ),
    );
    await tester.pumpAndSettle();
    double extra(int index) =>
        tester.widget<Slider>(find.byType(Slider).at(index)).value;
    await tester.drag(find.byType(Slider).first, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(extra(0), greaterThan(0));

    accounts.removeAt(0);
    ProviderScope.containerOf(tester.element(find.byType(LiabilitiesScreen)))
        .invalidate(accountsProvider);
    await tester.pumpAndSettle();

    expect(find.text('Zebra loan'), findsWidgets);
    expect(extra(0), 0);
  });

  testWidgets('LiabilitiesScreen lists recent rows for the selected loan', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final loan = Account(
      id: '4',
      name: 'Student loan',
      type: 'liability',
      role: 'defaultAsset',
      liabilityType: 'loan',
      currentBalance: -98400,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        initialLocation: LiabilitiesRoute.location(account: 'Student loan'),
        fireflyService: FakeFireflyService(
          accounts: [loan],
          accountTransactionPages: {
            '4': {
              1: TransactionPageResult(
                transactions: [sampleTransactions.first],
                currentPage: 1,
                totalPages: 1,
                total: 1,
              ),
            },
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Salary'), findsOneWidget);
  });

  testWidgets('LiabilitiesScreen keeps rows hidden until a loan is selected', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final loan = Account(
      id: '4',
      name: 'Student loan',
      type: 'liability',
      role: 'defaultAsset',
      liabilityType: 'loan',
      currentBalance: -98400,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const LiabilitiesScreen(),
        fireflyService: FakeFireflyService(
          accounts: [loan],
          accountTransactionPages: {
            '4': {
              1: TransactionPageResult(
                transactions: [sampleTransactions.first],
                currentPage: 1,
                totalPages: 1,
                total: 1,
              ),
            },
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Salary'), findsNothing);
  });
}
