import 'package:fireraccoon/providers/auth_provider.dart';
import 'package:fireraccoon/widgets/budget_form_dialog.dart';
import 'package:fireraccoon/widgets/category_form_dialog.dart';
import 'package:fireraccoon/widgets/payee_form_dialog.dart';
import 'package:fireraccoon/widgets/piggy_bank_form_dialog.dart';
import 'package:fireraccoon/widgets/recurring_transaction_form_dialog.dart';
import 'package:fireraccoon/widgets/subscription_form_dialog.dart';
import 'package:fireraccoon/widgets/tag_form_dialog.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/ui_test_data.dart';

/// Keeps what each form sent, by the kind of row it was for.
class _Writes extends FakeFireflyService {
  _Writes()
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

  final Map<String, String?> sent = {};
  Object? refusal;

  @override
  Future<Category> updateCategory(
    String categoryId,
    String name, {
    String? notes,
  }) async {
    if (refusal case final error?) throw error;
    sent['category'] = notes;
    return Category(id: categoryId, name: name);
  }

  @override
  Future<Tag> updateTag(String tagId, String tag, {String? description}) async {
    sent['tag'] = description;
    return Tag(id: tagId, name: tag);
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
  }) async => sent['payee'] = notes;

  @override
  Future<Bill> updateBill(String billId, BillInput input) {
    sent['bill'] = input.notes;
    return super.updateBill(billId, input);
  }

  @override
  Future<Budget> updateBudget(String budgetId, BudgetInput input) {
    sent['budget'] = input.notes;
    return super.updateBudget(budgetId, input);
  }

  @override
  Future<PiggyBank> updatePiggyBank(String id, PiggyBankInput input) {
    sent['piggy'] = input.notes;
    return super.updatePiggyBank(id, input);
  }
}

Future<_Writes> _open(
  WidgetTester tester,
  Future<Object?> Function(BuildContext, WidgetRef) open, {
  Object? refusal,
}) async {
  configureDialogTestSurface(tester);
  addTearDown(tester.view.resetPhysicalSize);
  final api = _Writes()..refusal = refusal;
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

/// Empties the field holding [text]. Fails when the form did not load it.
Future<void> _empty(WidgetTester tester, String text) async {
  final field = find.widgetWithText(TextField, text);
  await tester.ensureVisible(field.first);
  await tester.enterText(field.first, '');
  await settleIgnoringOverflow(tester);
}

Future<void> _save(WidgetTester tester) async {
  await tapDialogPrimaryAction(tester, label: 'Save');
  await settleIgnoringOverflow(tester);
}

void main() {
  setUp(allowDialogLayoutOverflow);

  testWidgets('a category note is shown, and gone once emptied', (
    tester,
  ) async {
    final api = await _open(
      tester,
      (context, ref) => showCategoryFormDialog(
        context: context,
        ref: ref,
        category: const Category(id: 'c', name: 'Fun', notes: 'cinema'),
      ),
    );
    await _empty(tester, 'cinema');
    await _save(tester);
    expect(api.sent, {'category': ''});
  });

  testWidgets('a tag description is shown, and gone once emptied', (
    tester,
  ) async {
    final api = await _open(
      tester,
      (context, ref) => showTagFormDialog(
        context: context,
        ref: ref,
        tag: const Tag(id: 't', name: 'trip', description: 'Lisbon'),
      ),
    );
    await _empty(tester, 'Lisbon');
    await _save(tester);
    expect(api.sent, {'tag': ''});
  });

  testWidgets('a payee note is shown, and gone once emptied', (tester) async {
    final api = await _open(
      tester,
      (context, ref) => showPayeeFormDialog(
        context: context,
        ref: ref,
        payee: Account(
          id: 'p',
          name: 'Corner shop',
          type: 'expense',
          role: '',
          currentBalance: 0,
          currencySymbol: '€',
          currencyCode: 'EUR',
          notes: 'closed on Mondays',
        ),
      ),
    );
    await _empty(tester, 'closed on Mondays');
    await _save(tester);
    expect(api.sent, {'payee': ''});
  });

  testWidgets('a refusal that is not about the name says what it is', (
    tester,
  ) async {
    await _open(
      tester,
      (context, ref) => showCategoryFormDialog(
        context: context,
        ref: ref,
        category: const Category(id: 'c', name: 'Fun', notes: 'cinema'),
      ),
      refusal: Exception('422 The notes are too long.'),
    );
    await _save(tester);
    expect(find.textContaining('already exists'), findsNothing);
    expect(find.textContaining('The notes are too long.'), findsWidgets);
  });

  testWidgets('a subscription says what Firefly cannot empty', (tester) async {
    final api = await _open(
      tester,
      (context, ref) => showSubscriptionFormDialog(
        context: context,
        ref: ref,
        bill: Bill(
          id: 'b',
          name: 'Rent',
          amountMin: 1,
          amountMax: 1,
          amountAvg: 1,
          currencyCode: 'EUR',
          currencySymbol: '€',
          date: DateTime(2026),
          repeatFrequency: BillRepeatFrequency.monthly,
          active: true,
          notes: 'landlord moved',
        ),
      ),
    );
    await _empty(tester, 'landlord moved');
    await _save(tester);
    expect(find.textContaining('Firefly III cannot empty'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('a piggy bank says its group stays', (tester) async {
    final api = await _open(
      tester,
      (context, ref) => showPiggyBankFormDialog(
        context: context,
        ref: ref,
        piggyBank: PiggyBank(
          id: 'g',
          name: 'Trip',
          targetAmount: 10,
          currentAmount: 0,
          currencyCode: 'EUR',
          currencySymbol: '€',
          startDate: DateTime(2026),
          accounts: samplePiggyBank.accounts,
          objectGroupTitle: 'Later',
        ),
      ),
    );
    await _empty(tester, 'Later');
    await _save(tester);
    expect(find.textContaining('Firefly III cannot empty'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('a repeating transaction says its description stays', (
    tester,
  ) async {
    final api = await _open(
      tester,
      (context, ref) => showRecurringTransactionFormDialog(
        context: context,
        ref: ref,
        recurrence: Recurrence(
          id: 'r',
          type: RecurrenceTransactionType.withdrawal,
          title: 'Gym',
          description: 'twice a week',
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
              amount: 10,
              currencyCode: 'EUR',
              sourceId: '1',
              destinationId: '2',
            ),
          ],
        ),
      ),
    );
    await _empty(tester, 'twice a week');
    await _save(tester);
    expect(find.textContaining('Firefly III cannot empty'), findsOneWidget);
    expect(api.savedRecurrences, isEmpty);
  });

  testWidgets('a budget keeps its repeating amount and says so', (
    tester,
  ) async {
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
    await tester.tap(find.text('Repeating period').first);
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('No amount').last);
    await settleIgnoringOverflow(tester);
    await _save(tester);
    expect(find.textContaining('Firefly III cannot empty'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('a tap beside a form keeps what was typed', (tester) async {
    await _open(
      tester,
      (context, ref) => showCategoryFormDialog(context: context, ref: ref),
    );
    await tester.enterText(find.byType(TextField).first, 'Holidays');
    await tester.tapAt(const Offset(4, 4));
    await settleIgnoringOverflow(tester);

    expect(find.text('Holidays'), findsOneWidget);
  });
}
