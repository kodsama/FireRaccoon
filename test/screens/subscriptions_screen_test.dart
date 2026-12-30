import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/screens/subscriptions_screen.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon/widgets/entity_list_layout.dart';
import 'package:fireraccoon/widgets/expandable_entity_shell.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';
import '../helpers/ui_test_data.dart';

void main() {
  setUp(allowDialogLayoutOverflow);

  final billTransaction = Transaction(
    id: '77',
    type: 'withdrawal',
    date: DateTime(2026, 7, 1),
    amount: 1200,
    description: 'July rent payment',
    sourceName: 'Checking',
    destinationName: 'Landlord',
    categoryName: 'Housing',
    currencySymbol: '€',
    currencyCode: 'EUR',
    billId: '1',
    billName: 'Monthly Rent',
  );

  testWidgets('a background reload keeps the subscriptions on screen', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      bills: sampleBills,
      transactions: [billTransaction],
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Monthly Rent'), findsWidgets);

    fake.responseDelay = const Duration(milliseconds: 300);
    ProviderScope.containerOf(tester.element(find.byType(SubscriptionsScreen)))
        .invalidate(billsProvider);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Monthly Rent'), findsWidgets);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'SubscriptionsScreen expands a subscription to show its transactions',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      final fake = FakeFireflyService(
        bills: sampleBills,
        transactions: [billTransaction],
      );

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const SubscriptionsScreen(),
          fireflyService: fake,
        ),
      );
      await tester.pumpAndSettle();

      // Linked transactions are hidden until the card is expanded.
      expect(find.text('July rent payment'), findsNothing);

      await tester.tap(find.text('Monthly Rent').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('July rent payment'), findsWidgets);
    },
  );

  testWidgets('expanded subscription transaction row offers duplicate action', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      bills: sampleBills,
      transactions: [billTransaction],
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Monthly Rent').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // The standard row exposes the same actions as the transactions
    // screen, including duplicate.
    expect(find.byTooltip('Duplicate'), findsWidgets);
  });

  testWidgets('subscription card shows when its next payment is due', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final today = DateTime.now();
    final nextDue = DateTime(
      today.year,
      today.month,
      today.day,
    ).add(const Duration(days: 3));
    final streaming = Bill(
      id: '2',
      name: 'Streaming',
      amountMin: 99,
      amountMax: 99,
      amountAvg: 99,
      currencyCode: 'EUR',
      currencySymbol: '€',
      date: nextDue,
      repeatFrequency: BillRepeatFrequency.monthly,
      active: true,
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: FakeFireflyService(bills: [streaming]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Next payment:'), findsOneWidget);
  });

  testWidgets('SubscriptionsScreen opens create subscription dialog', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService();

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Subscription'));
    await settleIgnoringOverflow(tester);

    expect(find.text('Create Subscription'), findsOneWidget);
  });

  testWidgets('SubscriptionsScreen opens recurring transaction dialog', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(recurrences: [sampleRecurrence]);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Weekly groceries'), findsWidgets);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Recurring'));
    await settleIgnoringOverflow(tester);

    expect(find.text('Create Recurring Transaction'), findsOneWidget);
  });

  testWidgets('Show filter narrows the list to one kind of entry', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: buildDialogFireflyService(
          recurrences: [sampleRecurrence],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final rows = find.byType(ExpandableEntityCompactRow);
    final billRow = find.descendant(
      of: rows,
      matching: find.text('Monthly Rent'),
    );
    final recurrenceRow = find.descendant(
      of: rows,
      matching: find.text('Weekly groceries'),
    );

    expect(billRow, findsOneWidget);
    expect(recurrenceRow, findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Subscriptions'));
    await tester.pumpAndSettle();

    expect(billRow, findsOneWidget);
    expect(recurrenceRow, findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Repeating transactions'));
    await tester.pumpAndSettle();

    expect(billRow, findsNothing);
    expect(recurrenceRow, findsOneWidget);
  });

  testWidgets('repeating transaction row shows its next payment date', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: buildDialogFireflyService(
          recurrences: [sampleRecurrence],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Next payment:'), findsWidgets);
  });

  testWidgets('list fits a phone-width surface without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: buildDialogFireflyService(
          recurrences: [sampleRecurrence],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Weekly groceries'), findsWidgets);
  });

  testWidgets('pause writes the rule back inactive from the list', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(recurrences: [sampleRecurrence]);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Pause'));
    await tester.pumpAndSettle();

    expect(fake.savedRecurrences.single.active, isFalse);
    expect(fake.savedRecurrences.single.title, 'Weekly groceries');
  });

  testWidgets('pause sends back every line and schedule the rule has', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService(
      recurrences: [
        Recurrence(
          id: 'rec-2',
          type: RecurrenceTransactionType.withdrawal,
          title: 'Loan',
          firstDate: DateTime(2026, 8, 1),
          repetitions: [
            ...sampleRecurrence.repetitions,
            const RecurrenceRepetition(
              type: RecurrenceRepetitionType.monthly,
              moment: '5',
            ),
          ],
          transactions: [
            ...sampleRecurrence.transactions,
            const RecurrenceTransactionLine(
              id: 'tx-line-2',
              description: 'Interest',
              amount: 5,
              currencyCode: 'EUR',
              sourceId: '1',
              destinationId: '2',
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Pause'));
    await tester.pumpAndSettle();

    // Firefly deletes a stored line the update leaves out.
    final saved = fake.savedRecurrences.single;
    expect(saved.transactions.map((t) => t.id), ['tx-line-1', 'tx-line-2']);
    expect(saved.repetitions.map((r) => r.moment), ['1', '5']);
  });

  testWidgets('an open row does not pass its transactions to the next', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final bills = [
      sampleBills.single,
      Bill(
        id: '2',
        name: 'Zoo pass',
        amountMin: 10,
        amountMax: 10,
        amountAvg: 10,
        currencyCode: 'EUR',
        currencySymbol: '€',
        date: DateTime(2021, 3, 1),
        repeatFrequency: BillRepeatFrequency.monthly,
        active: true,
      ),
    ];
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: FakeFireflyService(
          bills: bills,
          transactions: [billTransaction],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monthly Rent').last);
    await tester.pumpAndSettle();
    expect(find.text('July rent payment'), findsWidgets);

    bills.removeAt(0);
    ProviderScope.containerOf(tester.element(find.byType(SubscriptionsScreen)))
        .invalidate(billsProvider);
    await tester.pumpAndSettle();

    expect(find.text('Zoo pass'), findsWidgets);
    expect(find.text('July rent payment'), findsNothing);
  });

  testWidgets('resume writes an inactive rule back active', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final paused = Recurrence(
      id: sampleRecurrence.id,
      type: sampleRecurrence.type,
      title: sampleRecurrence.title,
      firstDate: sampleRecurrence.firstDate,
      active: false,
      repetitions: sampleRecurrence.repetitions,
      transactions: sampleRecurrence.transactions,
    );
    final fake = buildDialogFireflyService(recurrences: [paused]);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Paused'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Resume'));
    await tester.pumpAndSettle();

    expect(fake.savedRecurrences.single.active, isTrue);
  });

  testWidgets('footnote names the real write-ahead horizon', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: buildDialogFireflyService(
          recurrences: [sampleRecurrence],
        ),
        prefsValues: const {
          'isRaccoonMode': false,
          'recurrenceWriteAheadDays': 30,
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Repeating transactions are written into the ledger 30 days ahead. '
        'Change that in Settings.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'footnote says nothing is written ahead when the horizon is off',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const SubscriptionsScreen(),
          fireflyService: buildDialogFireflyService(
            recurrences: [sampleRecurrence],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Repeating transactions are not written ahead. Change that in Settings.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'a chosen compact view keeps its layout instead of the board list',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const SubscriptionsScreen(),
          viewMode: ViewMode.compact,
          fireflyService: buildDialogFireflyService(
            recurrences: [sampleRecurrence],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EntityListLayout), findsOneWidget);
    },
  );

  testWidgets(
    'the default view draws the board list, not the switcher layout',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const SubscriptionsScreen(),
          fireflyService: buildDialogFireflyService(
            recurrences: [sampleRecurrence],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EntityListLayout), findsNothing);
      expect(find.text('Weekly groceries'), findsOneWidget);
    },
  );

  testWidgets('SubscriptionsScreen opens edit subscription dialog', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = buildDialogFireflyService();

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const SubscriptionsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Subscription'), findsOneWidget);
  });
}
