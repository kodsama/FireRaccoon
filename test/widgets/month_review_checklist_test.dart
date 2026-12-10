import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/widgets/month_review_checklist.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/localized_test_app.dart';

final _checking = Account(
  id: 'checking',
  name: 'Checking',
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: 1000,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

Transaction _withdrawal(String payee, double amount, DateTime date) {
  return Transaction(
    id: '$payee-${date.toIso8601String()}',
    type: 'withdrawal',
    date: date,
    amount: amount,
    description: payee,
    sourceName: 'Checking',
    destinationName: payee,
    categoryName: 'Food',
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

void main() {
  final november = DateTime(2026, 11);

  Future<void> pump(
    WidgetTester tester, {
    Map<String, String> entered = const {},
    List<Transaction> uncategorised = const [],
    List<UnusualSpend> unusual = const [],
    BudgetOutcome? budgets = const BudgetOutcome(onTrack: 2, over: 1),
    double netWorthChange = 0,
    DateTime? closedOn,
    VoidCallback? onClose,
    VoidCallback? onShowUncategorised,
    ValueChanged<UnusualSpend>? onShowSpend,
    VoidCallback? onShowBudgets,
    VoidCallback? onShowNetWorth,
    void Function(String, String)? onEnteredChanged,
    VoidCallback? onReopen,
  }) async {
    tester.view.physicalSize = const Size(1100, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final bank = [
      BankCheck(
        account: _checking,
        expected: 1000,
        result: compareBalances(
          expected: 1000,
          enteredText: entered['checking'],
        ),
      ),
    ];
    final review = MonthReviewSummary(
      bank: bank,
      bankState: bankMatchStatus(bank.map((c) => c.result)),
      uncategorised: uncategorised,
      unusual: unusual,
      budgets: budgets,
      budgetsState: budgets == null
          ? ReviewStatus.pending
          : budgetStatus(budgets),
      netWorthChange: netWorthChange,
      netWorthState: netWorthStatus(netWorthChange),
    );
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: SingleChildScrollView(
          child: MonthReviewChecklist(
            month: november,
            format: LocaleFormatting(const Locale('en')),
            currency: '€',
            review: review,
            entered: entered,
            onEnteredChanged: onEnteredChanged ?? (_, _) {},
            onShowUncategorised: onShowUncategorised ?? () {},
            onShowSpend: onShowSpend ?? (_) {},
            onShowBudgets: onShowBudgets ?? () {},
            onShowNetWorth: onShowNetWorth ?? () {},
            closedOn: closedOn,
            onClose: onClose ?? () {},
            onReopen: onReopen ?? () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('bank check waits for a statement balance', (tester) async {
    await pump(tester);

    expect(find.text('Accounts match the bank'), findsOneWidget);
    expect(find.text('1 still to check'), findsOneWidget);
  });

  testWidgets('a statement balance that agrees clears the bank check', (
    tester,
  ) async {
    await pump(tester, entered: const {'checking': '1000'});

    expect(find.text('All accounts match'), findsOneWidget);
  });

  testWidgets('a statement balance that differs flags the bank check', (
    tester,
  ) async {
    await pump(tester, entered: const {'checking': '990'});

    expect(find.text('1 differ from the bank'), findsOneWidget);
  });

  testWidgets('typing in the expanded bank check reports the account', (
    tester,
  ) async {
    final reported = <(String, String)>[];
    await pump(
      tester,
      onEnteredChanged: (id, text) => reported.add((id, text)),
    );

    await tester.tap(find.text('Accounts match the bank'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1000');
    await tester.pump();

    expect(reported, [('checking', '1000')]);
  });

  testWidgets('transactions without a category link out and count', (
    tester,
  ) async {
    var opened = 0;
    await pump(
      tester,
      uncategorised: [
        _withdrawal('Shop', 20, DateTime(2026, 11, 2)),
        _withdrawal('Cafe', 30, DateTime(2026, 11, 3)),
      ],
      onShowUncategorised: () => opened++,
    );

    expect(find.text('2 to categorise'), findsOneWidget);
    await tester.tap(find.text('Show transactions'));
    expect(opened, 1);
  });

  testWidgets('a clear category check offers no link', (tester) async {
    await pump(tester);

    expect(find.text('Everything has a category'), findsOneWidget);
    expect(find.text('Show transactions'), findsNothing);
  });

  testWidgets('each unusual spend shows its usual beside it', (tester) async {
    await pump(
      tester,
      unusual: [
        UnusualSpend(
          transaction: _withdrawal('Shop', 260, DateTime(2026, 11, 12)),
          usual: 100,
        ),
      ],
    );

    expect(find.text('1 well above the usual'), findsOneWidget);
    expect(find.text('€260 at Shop, usually €100'), findsOneWidget);
  });

  testWidgets('tapping an unusual spend opens that spend', (tester) async {
    final spend = UnusualSpend(
      transaction: _withdrawal('Shop', 260, DateTime(2026, 11, 12)),
      usual: 100,
    );
    final opened = <UnusualSpend>[];
    await pump(tester, unusual: [spend], onShowSpend: opened.add);

    await tester.tap(find.text('€260 at Shop, usually €100'));
    expect(opened, [spend]);
  });

  testWidgets('budgets and net worth open their own pages', (tester) async {
    var budgets = 0;
    var netWorth = 0;
    await pump(
      tester,
      onShowBudgets: () => budgets++,
      onShowNetWorth: () => netWorth++,
    );

    await tester.tap(find.text('How budgets ended'));
    await tester.tap(find.text('Net worth'));
    expect((budgets, netWorth), (1, 1));
  });

  testWidgets('budgets report how many held, and wait while loading', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('2 of 3 on track'), findsOneWidget);

    await pump(tester, budgets: null);
    expect(find.text('Loading…'), findsOneWidget);
  });

  testWidgets('no budget with a limit says so', (tester) async {
    await pump(tester, budgets: const BudgetOutcome(onTrack: 0, over: 0));

    expect(find.text('No budgets had a limit'), findsOneWidget);
  });

  testWidgets('net worth shows the change for the month, signed', (
    tester,
  ) async {
    await pump(tester, netWorthChange: -300);

    expect(find.text('-€300 over the month'), findsOneWidget);
  });

  testWidgets('an open month offers to close it', (tester) async {
    var closed = 0;
    await pump(tester, onClose: () => closed++);

    expect(find.text('Close the month'), findsOneWidget);
    await tester.tap(find.text('Close the month'));
    expect(closed, 1);
  });

  testWidgets('a closed month shows its closing date and can be reopened', (
    tester,
  ) async {
    var reopened = 0;
    await pump(
      tester,
      closedOn: DateTime(2026, 12, 5),
      onReopen: () => reopened++,
    );

    expect(find.text('Close the month'), findsNothing);
    expect(find.text('November closed on Dec 5, 2026'), findsOneWidget);
    await tester.tap(find.text('Reopen'));
    expect(reopened, 1);
  });
}
