import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/auth_provider.dart';
import 'package:fireraccoon/widgets/entity_linking_dialog.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/ui_test_data.dart';

void main() {
  setUp(allowDialogLayoutOverflow);

  testWidgets('linking a split reaches the lines that match, and only those', (
    tester,
  ) async {
    configureDialogTestSurface(tester);
    addTearDown(tester.view.resetPhysicalSize);
    Transaction leg(String journal, String shop) => Transaction(
      id: '99',
      journalId: journal,
      type: 'withdrawal',
      date: DateTime(2026, 7, 10),
      amount: 45,
      description: 'Line $journal',
      sourceName: 'Checking',
      destinationName: shop,
      categoryName: '',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );
    final split = leg('1', 'Elsewhere').copyWith(
      groupTitle: 'Errands',
      splits: [leg('1', 'Elsewhere'), leg('2', 'Store')],
    );
    final fake = buildDialogFireflyService(transactions: [split]);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Consumer(
          builder: (context, ref, _) => ElevatedButton(
            onPressed: () => showEntityLinkingDialog(
              context: context,
              ref: ref,
              sourceType: EntityLinkingSourceType.payee,
              sourceName: 'Store',
            ),
            child: const Text('Open Dialog'),
          ),
        ),
        fireflyService: fake,
        authSettings: AuthSettings(
          serverUrl: 'https://firefly.test',
          apiToken: 'token',
        ),
      ),
    );
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('Open Dialog'));
    await settleIgnoringOverflow(tester);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('Food').last);
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('Apply Link'));
    await settleIgnoringOverflow(tester);
    await confirmDialogWithChallenge(tester);

    expect(
      fake.updatedTransactions.single.splits.map((leg) => leg.categoryName),
      ['', 'Food'],
    );
  });

  testWidgets('linking a repeating transaction keeps its other lines', (
    tester,
  ) async {
    configureDialogTestSurface(tester);
    addTearDown(tester.view.resetPhysicalSize);
    RecurrenceTransactionLine line(String id, String shop) =>
        RecurrenceTransactionLine(
          id: id,
          description: 'Line $id',
          amount: 10,
          currencyCode: 'EUR',
          sourceId: '1',
          sourceName: 'Checking',
          destinationId: '2$id',
          destinationName: shop,
          billId: '4',
        );
    final fake = buildDialogFireflyService(
      recurrences: [
        Recurrence(
          id: 'r1',
          type: RecurrenceTransactionType.withdrawal,
          title: 'Monthly',
          firstDate: DateTime(2026, 1, 1),
          active: true,
          repetitions: const [],
          transactions: [line('1', 'Elsewhere'), line('2', 'Store')],
        ),
      ],
    );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Consumer(
          builder: (context, ref, _) => ElevatedButton(
            onPressed: () => showEntityLinkingDialog(
              context: context,
              ref: ref,
              sourceType: EntityLinkingSourceType.payee,
              sourceName: 'Store',
            ),
            child: const Text('Open Dialog'),
          ),
        ),
        fireflyService: fake,
        authSettings: AuthSettings(
          serverUrl: 'https://firefly.test',
          apiToken: 'token',
        ),
      ),
    );
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('Open Dialog'));
    await settleIgnoringOverflow(tester);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('Food').last);
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('Apply Link'));
    await settleIgnoringOverflow(tester);
    await confirmDialogWithChallenge(tester);

    final sent = fake.savedRecurrences.single.transactions;
    expect([for (final line in sent) line.id], ['1', '2']);
    expect(sent.first.categoryId, isNull);
    expect(sent.last.categoryId, isNotNull);
    expect(sent.last.billId, '4');
  });

  testWidgets('showEntityLinkingDialog links payee transactions to category', (
    tester,
  ) async {
    configureDialogTestSurface(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final matchingTransaction = Transaction(
      id: '99',
      type: 'withdrawal',
      date: DateTime(2026, 7, 10),
      amount: 45,
      description: 'Weekly shop',
      sourceName: 'Checking',
      destinationName: 'Store',
      categoryName: '',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

    final fake = buildDialogFireflyService(transactions: [matchingTransaction]);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Consumer(
          builder: (context, ref, _) {
            return ElevatedButton(
              onPressed: () => showEntityLinkingDialog(
                context: context,
                ref: ref,
                sourceType: EntityLinkingSourceType.payee,
                sourceName: 'Store',
              ),
              child: const Text('Open Dialog'),
            );
          },
        ),
        fireflyService: fake,
        authSettings: AuthSettings(
          serverUrl: 'https://firefly.test',
          apiToken: 'token',
        ),
      ),
    );
    await settleIgnoringOverflow(tester);

    await tester.tap(find.text('Open Dialog'));
    await settleIgnoringOverflow(tester);

    expect(find.textContaining('Link Payee: "Store"'), findsOneWidget);
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('Food').last);
    await settleIgnoringOverflow(tester);

    await tester.tap(find.text('Apply Link'));
    await settleIgnoringOverflow(tester);

    await confirmDialogWithChallenge(tester);

    expect(find.textContaining('Successfully linked'), findsOneWidget);
  });

  testWidgets('showEntityLinkingDialog can assign a tag target', (
    tester,
  ) async {
    configureDialogTestSurface(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService();

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: Consumer(
          builder: (context, ref, _) {
            return ElevatedButton(
              onPressed: () => showEntityLinkingDialog(
                context: context,
                ref: ref,
                sourceType: EntityLinkingSourceType.category,
                sourceName: 'Food',
              ),
              child: const Text('Open Dialog'),
            );
          },
        ),
        fireflyService: fake,
        authSettings: AuthSettings(
          serverUrl: 'https://firefly.test',
          apiToken: 'token',
        ),
      ),
    );
    await settleIgnoringOverflow(tester);

    await tester.tap(find.text('Open Dialog'));
    await settleIgnoringOverflow(tester);

    await tester.tap(find.text('Tag'));
    await settleIgnoringOverflow(tester);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('#groceries'));
    await settleIgnoringOverflow(tester);

    expect(find.textContaining('Tag: "groceries"'), findsOneWidget);
  });
}
