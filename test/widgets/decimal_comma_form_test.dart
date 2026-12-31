import 'package:fireraccoon/providers/auth_provider.dart';
import 'package:fireraccoon/widgets/account_edit_dialog.dart';
import 'package:fireraccoon/widgets/budget_form_dialog.dart';
import 'package:fireraccoon/widgets/liability_create_dialog.dart';
import 'package:fireraccoon/widgets/piggy_bank_form_dialog.dart';
import 'package:fireraccoon/widgets/recurring_transaction_form_dialog.dart';
import 'package:fireraccoon/widgets/subscription_form_dialog.dart';
import 'package:fireraccoon/widgets/transaction_edit_panel.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/ui_test_data.dart';

/// Keeps the amounts each form sent. A phone set to Swedish or French offers a
/// comma on its number pad and no full stop.
class _Amounts extends FakeFireflyService {
  _Amounts()
    : super(
        accounts: dialogAccounts,
        categories: dialogCategories,
        tags: dialogTags,
        currencies: const [_euro],
        primaryCurrency: _euro,
      );

  static const _euro = FireflyCurrency(
    id: '1',
    code: 'EUR',
    name: 'Euro',
    symbol: '€',
  );

  final List<double?> sent = [];
  Object? categoriesError;

  @override
  Future<List<Category>> getCategories() async {
    if (categoriesError case final error?) throw error;
    return super.getCategories();
  }

  @override
  Future<Account> createLiability(LiabilityInput input) {
    sent.addAll([input.amountOwed, input.interest]);
    return super.createLiability(input);
  }

  @override
  Future<void> updateAccount(
    String accountId, {
    String? name,
    String? type,
    String? iban,
    String? bic,
    String? accountNumber,
    String? notes,
    bool? active,
    String? role,
    String? currencyCode,
    String? liabilityType,
    String? liabilityDirection,
    bool? includeNetWorth,
    double? openingBalance,
    DateTime? openingBalanceDate,
    double? virtualBalance,
    double? interest,
    String? interestPeriod,
    DateTime? monthlyPaymentDate,
  }) async => sent.addAll([openingBalance, virtualBalance]);

  @override
  Future<Bill> updateBill(String billId, BillInput input) {
    sent.addAll([input.amountMin, input.amountMax]);
    return super.updateBill(billId, input);
  }

  @override
  Future<Budget> updateBudget(String budgetId, BudgetInput input) {
    sent.add(input.autoBudgetAmount);
    return super.updateBudget(budgetId, input);
  }

  @override
  Future<PiggyBank> updatePiggyBank(String id, PiggyBankInput input) {
    sent.add(input.targetAmount);
    return super.updatePiggyBank(id, input);
  }
}

Future<_Amounts> _open(
  WidgetTester tester,
  Future<Object?> Function(BuildContext, WidgetRef) open,
) async {
  configureDialogTestSurface(tester);
  addTearDown(tester.view.resetPhysicalSize);
  final api = _Amounts();
  await tester.pumpWidget(
    await buildScreenTestApp(
      child: Consumer(
        builder: (context, ref, _) => ElevatedButton(
          onPressed: () => open(context, ref),
          child: const Text('Open'),
        ),
      ),
      fireflyService: api,
      authSettings: AuthSettings(
        serverUrl: 'https://firefly.test',
        apiToken: 'token',
      ),
    ),
  );
  await settleIgnoringOverflow(tester);
  await tester.tap(find.text('Open'));
  await settleIgnoringOverflow(tester);
  return api;
}

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field.first);
  await tester.enterText(field.first, text);
  await settleIgnoringOverflow(tester);
}

Finder _labelled(String label) => find.widgetWithText(TextField, label);

final _account = Account(
  id: '1',
  name: 'Wallet',
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: 0,
  currencySymbol: '€',
  currencyCode: 'EUR',
  openingBalance: 111,
  virtualBalance: 222,
);

final _lunch = Transaction(
  id: 't',
  type: 'withdrawal',
  date: DateTime(2026, 7),
  amount: 44,
  description: 'Lunch',
  sourceName: dialogAccounts.first.name,
  destinationName: 'Corner shop',
  categoryName: '',
  currencySymbol: '€',
  currencyCode: 'EUR',
);

void main() {
  setUp(allowDialogLayoutOverflow);

  testWidgets('a liability keeps the amount and interest typed', (
    tester,
  ) async {
    final api = await _open(
      tester,
      (context, ref) => showLiabilityCreateDialog(context: context, ref: ref),
    );
    await _type(tester, find.byType(TextField), 'Car loan');
    await _type(tester, _labelled('I owe amount'), '15 000,50');
    await _type(tester, _labelled('Interest'), '3,25');
    await tapDialogPrimaryAction(tester, label: 'Create');
    expect(api.sent, [15000.5, 3.25]);
  });

  testWidgets('a liability is not created without the amount typed', (
    tester,
  ) async {
    final api = await _open(
      tester,
      (context, ref) => showLiabilityCreateDialog(context: context, ref: ref),
    );
    await _type(tester, find.byType(TextField), 'Car loan');
    await _type(tester, _labelled('I owe amount'), '1,500');
    await tapDialogPrimaryAction(tester, label: 'Create');
    expect(find.text('Enter a valid amount'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('an account takes its balances', (tester) async {
    final api = await _open(
      tester,
      (context, ref) =>
          showAccountEditDialog(context: context, ref: ref, account: _account),
    );
    await tester.tap(find.text('Banking'));
    await settleIgnoringOverflow(tester);
    // Without it a phone's number pad has no minus.
    for (final balance in ['111.00', '222.00']) {
      final field = tester.widget<TextField>(_labelled(balance));
      expect(field.keyboardType.signed, isTrue);
    }
    await _type(tester, _labelled('111.00'), '10,25');
    await _type(tester, _labelled('222.00'), '-5,5');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(api.sent, [10.25, -5.5]);
  });

  testWidgets('an account says which balance it cannot read', (tester) async {
    final api = await _open(
      tester,
      (context, ref) =>
          showAccountEditDialog(context: context, ref: ref, account: _account),
    );
    await tester.tap(find.text('Banking'));
    await settleIgnoringOverflow(tester);
    await _type(tester, _labelled('111.00'), '1,500');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(find.text('Enter a valid amount'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('a subscription takes both ends of its range', (tester) async {
    final api = await _open(
      tester,
      (context, ref) => showSubscriptionFormDialog(
        context: context,
        ref: ref,
        bill: Bill(
          id: 'b',
          name: 'Rent',
          amountMin: 11,
          amountMax: 22,
          amountAvg: 15,
          currencyCode: 'EUR',
          currencySymbol: '€',
          date: DateTime(2026),
          repeatFrequency: BillRepeatFrequency.monthly,
          active: true,
        ),
      ),
    );
    await _type(tester, _labelled('Minimum amount'), '9,99');
    await _type(tester, _labelled('Maximum amount'), '12,49');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(api.sent, [9.99, 12.49]);
  });

  testWidgets('a piggy bank takes its target', (tester) async {
    final api = await _open(
      tester,
      (context, ref) => showPiggyBankFormDialog(
        context: context,
        ref: ref,
        piggyBank: PiggyBank(
          id: 'g',
          name: 'Trip',
          targetAmount: 77,
          currentAmount: 0,
          currencyCode: 'EUR',
          currencySymbol: '€',
          startDate: DateTime(2026),
          accounts: samplePiggyBank.accounts,
        ),
      ),
    );
    await _type(tester, _labelled('Target amount'), '99,95');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(api.sent, [99.95]);
  });

  testWidgets('saving a form keeps figures finer than a cent', (tester) async {
    final api = await _open(tester, (context, ref) async {
      await showPiggyBankFormDialog(
        context: context,
        ref: ref,
        piggyBank: PiggyBank(
          id: 'g',
          name: 'Coins',
          targetAmount: 0.00123456,
          currentAmount: 0,
          currencyCode: 'BTC',
          currencySymbol: '₿',
          startDate: DateTime(2026),
          accounts: samplePiggyBank.accounts,
        ),
      );
      if (!context.mounted) return null;
      return showSubscriptionFormDialog(
        context: context,
        ref: ref,
        bill: Bill(
          id: 'b',
          name: 'Node',
          amountMin: 0.0625,
          amountMax: 0.125,
          amountAvg: 0.1,
          currencyCode: 'BTC',
          currencySymbol: '₿',
          date: DateTime(2026),
          repeatFrequency: BillRepeatFrequency.monthly,
          active: true,
        ),
      );
    });
    await tapDialogPrimaryAction(tester, label: 'Save');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(api.sent, [0.00123456, 0.0625, 0.125]);
  });

  testWidgets('a budget takes its repeating amount', (tester) async {
    final api = await _open(
      tester,
      (context, ref) => showBudgetFormDialog(
        context: context,
        ref: ref,
        budget: Budget(
          id: 'u',
          name: 'Food',
          active: true,
          autoBudgetType: AutoBudgetType.reset,
          autoBudgetAmount: 100,
          spent: 0,
          autoBudgetPeriod: AutoBudgetPeriod.monthly,
        ),
      ),
    );
    await _type(tester, _labelled('100.00'), '250,75');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(api.sent, [250.75]);
  });

  testWidgets('a repeating transaction takes its amount', (tester) async {
    final api = await _open(
      tester,
      (context, ref) => showRecurringTransactionFormDialog(
        context: context,
        ref: ref,
        recurrence: Recurrence(
          id: 'r',
          type: RecurrenceTransactionType.withdrawal,
          title: 'Gym',
          firstDate: DateTime(2026),
          active: true,
          repetitions: const [
            RecurrenceRepetition(
              type: RecurrenceRepetitionType.monthly,
              moment: '1',
            ),
          ],
          transactions: const [
            RecurrenceTransactionLine(
              id: 'l',
              description: 'Gym',
              amount: 33,
              currencyCode: 'EUR',
              sourceId: '1',
              destinationId: '2',
            ),
          ],
        ),
      ),
    );
    await _type(tester, _labelled('33.00'), '34,50');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(api.savedRecurrences.single.transactions.single.amount, 34.5);
  });

  testWidgets('a transaction takes its amount', (tester) async {
    Transaction? saved;
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Material(
          child: SingleChildScrollView(
            child: TransactionEditPanel(
              transaction: _lunch,
              onCancel: () {},
              onSave: (updated) async => saved = updated,
            ),
          ),
        ),
        fireflyService: _Amounts(),
      ),
    );
    await settleIgnoringOverflow(tester);
    await _type(tester, _labelled('44.0'), '45,90');
    await tapDialogPrimaryAction(tester, label: 'Save');
    expect(saved?.amount, 45.9);
  });

  testWidgets('a transaction that cannot be saved says why', (tester) async {
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Material(
          child: SingleChildScrollView(
            child: TransactionEditPanel(
              transaction: _lunch,
              onCancel: () {},
              onSave: (_) async => fail('nothing to save'),
            ),
          ),
        ),
        fireflyService: _Amounts()..categoriesError = Exception('no route'),
      ),
    );
    await settleIgnoringOverflow(tester);
    await tapDialogPrimaryAction(tester, label: 'Save');
    // The list is asked for ten more times first.
    for (var second = 0; second < 60; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining('no route'), findsOneWidget);
    final save = find.widgetWithText(ElevatedButton, 'Save');
    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
  });
}
