import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/debt_free_plan_card.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/localized_test_app.dart';

Account _debt(
  String id,
  String name,
  double balance,
  double? interest, {
  String code = 'SEK',
  String symbol = 'kr',
  double? rate,
}) => Account(
  id: id,
  name: name,
  type: 'liability',
  role: 'defaultAsset',
  liabilityType: 'loan',
  currentBalance: -balance,
  currencySymbol: symbol,
  currencyCode: code,
  primaryCurrencyRate: rate,
  interest: interest,
  interestPeriod: 'yearly',
);

Future<void> _pump(WidgetTester tester, List<Account> accounts) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        usualMonthlyPaymentProvider.overrideWith((ref, id) async => 0),
        primaryCurrencyProvider.overrideWith(
          (ref) async => const FireflyCurrency(
            id: '1',
            code: 'SEK',
            name: 'Krona',
            symbol: 'kr',
          ),
        ),
        accountsProvider.overrideWith(() => FixedAccountsNotifier(accounts)),
      ],
      child: buildLocalizedTestApp(
        child: SingleChildScrollView(
          child: DebtFreePlanCard(
            accounts: accounts,
            format: LocaleFormatting(const Locale('en')),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a debt without a rate gives one result with unknown interest', (
    tester,
  ) async {
    await _pump(tester, [
      _debt('1', 'Student loan', 98000, 3),
      _debt('2', 'Car loan', 40000, null),
    ]);

    expect(find.text('Recommended'), findsNothing);
    expect(find.text('Highest interest first'), findsNothing);
    expect(find.text('Smallest balance first'), findsNothing);
    expect(find.text('Debt-free by'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
    expect(
      find.text(
        'Add an interest rate to Car loan for a real date and total interest.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('identical strategies collapse into one card without a badge', (
    tester,
  ) async {
    await _pump(tester, [_debt('1', 'Student loan', 98000, 3)]);

    expect(find.text('Recommended'), findsNothing);
    expect(find.text('Debt-free by'), findsOneWidget);
    expect(find.text('Total interest'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
  });

  testWidgets('a loan in euro is planned for in kronor beside one in kronor', (
    tester,
  ) async {
    List<String> figures() => [
      for (final text in tester.widgetList<Text>(find.textContaining('kr')))
        text.data!,
    ];
    await _pump(tester, [
      _debt('1', 'Student loan', 98000, 3),
      _debt('2', 'Flat', 1000, 5, code: 'EUR', symbol: '€', rate: 11),
    ]);
    final mixed = figures();
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, [
      _debt('1', 'Student loan', 98000, 3),
      _debt('2', 'Flat', 11000, 5),
    ]);

    expect(mixed, isNotEmpty);
    expect(mixed, figures());
  });
}
