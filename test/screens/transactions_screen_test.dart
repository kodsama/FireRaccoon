import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/paginated_transactions_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/screens/transactions_screen.dart';
import 'package:fireraccoon/widgets/selection_check_control.dart';
import 'package:fireraccoon/widgets/small_loading_indicator.dart';
import 'package:fireraccoon/widgets/transaction_month_header.dart';
import 'package:fireraccoon/widgets/firefly_refresh_button.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';

/// Expansion of a bare header, for the future block, which is a header over
/// month groups rather than over rows.
bool _headerExpanded(WidgetTester tester, Finder header) {
  final widget = tester.widget<TransactionMonthHeader>(
    find
        .ancestor(of: header, matching: find.byType(TransactionMonthHeader))
        .first,
  );
  return widget.expanded ?? false;
}

bool _isExpandedForHeader(WidgetTester tester, Finder header) {
  final group = tester.widget<SliverCollapsibleTransactionGroup>(
    find
        .ancestor(
          of: header,
          matching: find.byType(SliverCollapsibleTransactionGroup),
        )
        .first,
  );
  return group.expanded;
}

/// Keeps what it is sent, and lets a test hold a save or refuse a later one.
class _LedgerService extends FakeFireflyService {
  _LedgerService(this.rows, {super.accounts, this.refuseFrom, this.gate});

  final List<Transaction> rows;
  final int? refuseFrom;
  final Completer<void>? gate;

  @override
  Future<TransactionPageResult> getAccountTransactionsPage(
    String accountId, {
    int page = 1,
    int limit = 50,
    DateTime? start,
    DateTime? end,
  }) async => TransactionPageResult(
    transactions: List.of(rows),
    currentPage: 1,
    totalPages: 1,
    total: rows.length,
  );

  @override
  Future<Transaction> updateTransaction(Transaction transaction) async {
    await gate?.future;
    if (refuseFrom case final from? when updatedTransactions.length >= from) {
      throw Exception('the server stopped answering');
    }
    rows[rows.indexWhere((row) => row.id == transaction.id)] = transaction;
    return super.updateTransaction(transaction);
  }
}

void main() {
  FakeFireflyService transactionsFake() => FakeFireflyService(
    accounts: sampleAccounts,
    transactionPages: {
      1: TransactionPageResult(
        transactions: sampleTransactions,
        currentPage: 1,
        totalPages: 1,
        total: sampleTransactions.length,
      ),
    },
  );

  testWidgets('TransactionsScreen shows loading indicator while fetching', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = transactionsFake()..responseDelay = const Duration(seconds: 5);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(PageLoadingIndicator), findsOneWidget);
    expect(find.text('Loading…'), findsOneWidget);

    // Drain the delayed fake response so no pending timers remain.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('TransactionsScreen shows loading then transactions', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: transactionsFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    expect(find.text('Transactions'), findsOneWidget);
    expect(find.text('Salary'), findsWidgets);
    expect(find.text('Groceries'), findsWidgets);
  });

  testWidgets('TransactionsScreen shows error when fetch fails', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = transactionsFake()..throwOn = Exception('network down');

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: fake,
      ),
    );
    await pumpScreen(tester);

    expect(find.textContaining('network down'), findsOneWidget);
  });

  testWidgets('TransactionsScreen narrows to a tag picked from its list', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final groceries = sampleTransactions.last;
    final fake = FakeFireflyService(
      accounts: sampleAccounts,
      transactions: [
        sampleTransactions.first,
        groceries.copyWith(tags: ['5-stan trip 2026']),
      ],
      tags: const [
        Tag(id: '1', name: '5-stan trip 2026'),
        Tag(id: '2', name: 'Work'),
      ],
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions',
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);
    expect(find.text('Salary'), findsWidgets);

    await tester.tap(find.text('Tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5-stan trip 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await pumpScreen(tester);

    final context = tester.element(find.byType(TransactionsScreen));
    expect(
      GoRouterState.of(context).uri.queryParameters['tag'],
      '5-stan trip 2026',
    );
    expect(find.text('Salary'), findsNothing);
    expect(find.text('Groceries'), findsWidgets);
    expect(find.text('Tag: 5-stan trip 2026'), findsOneWidget);

    await tester.tap(
      find
          .descendant(
            of: find.ancestor(
              of: find.text('Tag: 5-stan trip 2026'),
              matching: find.byType(Row),
            ),
            matching: find.byType(InkWell),
          )
          .last,
    );
    await pumpScreen(tester);
    expect(GoRouterState.of(context).uri.queryParameters['tag'], isNull);
    expect(find.text('Salary'), findsWidgets);
  });

  testWidgets('a tag-filtered list still narrows to the selected person', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final groceries = sampleTransactions.last;
    final fake = FakeFireflyService(
      accounts: [
        ...sampleAccounts,
        for (final id in ['olivier-card', 'alex-card'])
          sampleAccounts.first.copyWith(id: id, name: id),
      ],
      transactions: [
        groceries.copyWith(
          id: 'hers',
          description: 'Her groceries',
          sourceId: 'olivier-card',
          tags: ['Holiday'],
        ),
        groceries.copyWith(
          id: 'his',
          description: 'His groceries',
          sourceId: 'alex-card',
          tags: ['Holiday'],
        ),
      ],
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?tag=Holiday',
        fireflyService: fake,
        viewMode: ViewMode.compact,
        extraOverrides: [
          peopleSettingsProvider.overrideWithValue(
            const AccountOwnershipConfig(
              accountOwnerships: {
                'olivier-card': AccountOwnership(
                  accountId: 'olivier-card',
                  personShares: {'olivier': 1},
                ),
                'alex-card': AccountOwnership(
                  accountId: 'alex-card',
                  personShares: {'alex': 1},
                ),
              },
            ),
          ),
          activePersonFilterProvider.overrideWith(_OlivierSelected.new),
        ],
      ),
    );
    await pumpScreen(tester);

    expect(find.text('Her groceries'), findsWidgets);
    expect(find.text('His groceries'), findsNothing);
  });

  testWidgets('TransactionsScreen filters by account from route', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      accounts: sampleAccounts,
      accountTransactionPages: {
        '1': {
          1: TransactionPageResult(
            transactions: sampleTransactions,
            currentPage: 1,
            totalPages: 1,
            total: sampleTransactions.length,
          ),
        },
      },
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/?account=Checking',
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    expect(find.textContaining('Checking'), findsWidgets);
    expect(find.text('Salary'), findsWidgets);
  });

  testWidgets('TransactionsScreen shows balance check when account selected', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      accounts: sampleAccounts,
      accountTransactionPages: {
        '1': {
          1: TransactionPageResult(
            transactions: sampleTransactions,
            currentPage: 1,
            totalPages: 1,
            total: sampleTransactions.length,
          ),
        },
      },
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?account=Checking',
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    expect(find.text('Check balance'), findsOneWidget);

    await tester.tap(find.text('Check balance'));
    await tester.pumpAndSettle();

    expect(find.text('Balance from selected'), findsOneWidget);
    expect(find.textContaining('€2,500.00'), findsWidgets);
  });

  testWidgets('TransactionsScreen disables reconcile when nothing is pending', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      accounts: sampleAccounts,
      accountTransactionPages: {
        '1': {
          1: TransactionPageResult(
            transactions: sampleTransactions,
            currentPage: 1,
            totalPages: 1,
            total: sampleTransactions.length,
          ),
        },
      },
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?account=Checking&reconcile=1',
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    // Default selection excludes unreconciled rows, so selected balance is
    // reportedBalance - unselectedEffect = 2500 - (1200 - 45) = 1345.
    expect(find.text('Balance from selected'), findsOneWidget);
    expect(find.textContaining('€1,345.00'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, '1345');
    await tester.pump();

    expect(find.text('Balances match'), findsOneWidget);
    expect(find.textContaining('Nothing to reconcile'), findsOneWidget);

    final reconcileButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Reconcile selected'),
    );
    expect(reconcileButton.onPressed, isNull);
    expect(fake.updatedTransactions, isEmpty);
  });

  testWidgets(
    'TransactionsScreen reconciles after opting in unreconciled rows',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      final fake = FakeFireflyService(
        accounts: sampleAccounts,
        accountTransactionPages: {
          '1': {
            1: TransactionPageResult(
              transactions: sampleTransactions,
              currentPage: 1,
              totalPages: 1,
              total: sampleTransactions.length,
            ),
          },
        },
      );

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const TransactionsScreen(),
          initialLocation: '/transactions?account=Checking&reconcile=1',
          fireflyService: fake,
          viewMode: ViewMode.compact,
        ),
      );
      await pumpScreen(tester);

      // Month-header check opts in every unreconciled row in the group.
      final monthHeaderCheck = find.descendant(
        of: find.byType(TransactionMonthHeader),
        matching: find.byType(SelectionCheckControl),
      );
      expect(monthHeaderCheck, findsOneWidget);
      await tester.tap(monthHeaderCheck);
      await tester.pumpAndSettle();

      expect(find.textContaining('€2,500.00'), findsWidgets);

      await tester.enterText(find.byType(TextField).first, '2500');
      await tester.pump();

      expect(find.text('Balances match'), findsOneWidget);
      expect(find.textContaining('Nothing to reconcile'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Reconcile selected'));
      await tester.pumpAndSettle();

      expect(find.text('Selected transactions reconciled'), findsOneWidget);
      expect(fake.updatedTransactions, hasLength(2));
      expect(fake.updatedTransactions.every((tx) => tx.isReconciled), isTrue);
    },
  );

  Future<void> reconcileAll(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(TransactionMonthHeader),
        matching: find.byType(SelectionCheckControl),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '-70');
    await tester.pump();
    final button = find.widgetWithText(FilledButton, 'Reconcile selected');
    await tester.ensureVisible(button);
    await tester.tap(button);
  }

  Transaction purchase(String id, double amount) => Transaction(
    id: id,
    journalId: 'j$id',
    type: 'withdrawal',
    date: DateTime(2026, 7, 10),
    amount: amount,
    description: 'Purchase $id',
    sourceName: 'Card',
    sourceId: '2',
    destinationName: 'Shop',
    categoryName: '',
    currencySymbol: '€',
    currencyCode: 'EUR',
  );

  final checking = Account(
    id: '1',
    name: 'Checking',
    type: 'asset',
    role: 'defaultAsset',
    currentBalance: 500,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
  Account card(String role) => Account(
    id: '2',
    name: 'Card',
    type: 'asset',
    role: role,
    currentBalance: -70,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );

  testWidgets('a payback that fails halfway shows what Firefly holds', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final service = _LedgerService(
      [purchase('a', 30), purchase('b', 40)],
      accounts: [checking, card('ccAsset')],
      refuseFrom: 1,
    );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?account=Card&reconcile=1',
        fireflyService: service,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TransactionsScreen)),
    );

    await reconcileAll(tester);
    await tester.pumpAndSettle();

    expect(service.updatedTransactions, hasLength(1));
    final saved = service.updatedTransactions.single.id;
    final shown = container
        .read(paginatedTransactionsProvider('Card'))
        .transactions;
    expect(
      {for (final row in shown) row.id: row.isReconciled},
      {for (final row in service.rows) row.id: row.id == saved},
    );
  });

  testWidgets('leaving while rows are being reconciled still records them', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final gate = Completer<void>();
    final service = _LedgerService(
      [purchase('a', 30), purchase('b', 40)],
      accounts: [checking, card('defaultAsset')],
      gate: gate,
    );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?account=Card&reconcile=1',
        fireflyService: service,
        viewMode: ViewMode.compact,
        extraRoutes: [
          GoRoute(path: '/elsewhere', builder: (_, _) => const SizedBox()),
        ],
      ),
    );
    await pumpScreen(tester);
    final context = tester.element(find.byType(TransactionsScreen));
    final container = ProviderScope.containerOf(context);

    await reconcileAll(tester);
    await tester.pump();
    GoRouter.of(context).go('/elsewhere');
    await tester.pumpAndSettle();
    expect(find.byType(TransactionsScreen), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();

    expect(service.updatedTransactions, hasLength(2));
    expect(container.read(undoHistoryProvider).entries, hasLength(2));
  });

  testWidgets('TransactionsScreen auto-enables reconcile mode from route', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      accounts: sampleAccounts,
      accountTransactionPages: {
        '1': {
          1: TransactionPageResult(
            transactions: sampleTransactions,
            currentPage: 1,
            totalPages: 1,
            total: sampleTransactions.length,
          ),
        },
      },
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?account=Checking&reconcile=1',
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    // Balance-check mode is active without the user tapping "Check balance".
    expect(find.text('Balance from selected'), findsOneWidget);
  });

  testWidgets('TransactionsScreen groups by category from route', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/?group=category',
        fireflyService: transactionsFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    expect(find.text('Income'), findsWidgets);
    expect(find.text('Food'), findsWidgets);
  });

  testWidgets('TransactionsScreen opens account filter menu', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: transactionsFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    await tester.tap(find.text('Filter Account'));
    await tester.pumpAndSettle();

    expect(find.text('All accounts'), findsOneWidget);
    expect(find.text('Checking'), findsWidgets);

    await tester.tap(find.text('Checking').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Checking'), findsWidgets);
  });

  testWidgets('TransactionsScreen opens grouping menu', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: transactionsFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    await tester.tap(find.text('Group By'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Group by Account').last);
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsWidgets);
  });

  testWidgets('TransactionsScreen opens new transaction dialog', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: transactionsFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    await tester.tap(find.text('New Transaction'));
    await tester.pumpAndSettle();

    expect(find.text('Withdrawal'), findsOneWidget);
    expect(find.text('Deposit'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);
  });

  testWidgets('TransactionsScreen creates a transfer from the flow', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: transactionsFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);
    await tester.tap(find.text('New Transaction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    // By label, not by index: the panel puts the amount first now, and a
    // test that counts fields fills in whichever one moved into the slot.
    Finder labelled(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
    await tester.enterText(labelled('Amount'), '5.00');
    await tester.enterText(labelled('From'), 'Checking');
    await tester.enterText(labelled('To'), 'Checking');
    await tester.enterText(labelled('Description'), 'Coffee');
    await tester.pump();

    final save = find.widgetWithText(ElevatedButton, 'Save');
    expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
    await tester.ensureVisible(save);
    await tester.tap(save, warnIfMissed: false);
    await tester.pump();
    final validationMessages = [
      'Please enter a description.',
      'Please enter an amount.',
      'Amount must be a valid number greater than 0.',
      'Please select both source and destination accounts.',
    ].where((message) => find.text(message).evaluate().isNotEmpty).toList();
    expect(validationMessages, isEmpty);
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ElevatedButton, 'Save'), findsNothing);
  });

  testWidgets('TransactionsScreen opens a row duplicate in the add dialog', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = transactionsFake();

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('Duplicate').first);
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Transaction duplicated.'), findsNothing);
  });

  testWidgets('TransactionsScreen collapses and expands a period group', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final transactions = [
      Transaction(
        id: 'june',
        type: 'withdrawal',
        date: DateTime(2026, 6, 12),
        amount: 80,
        description: 'June payment',
        sourceName: 'Checking',
        destinationName: 'Store',
        categoryName: 'Food',
        currencySymbol: '€',
        currencyCode: 'EUR',
      ),
      ...sampleTransactions,
    ];

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: FakeFireflyService(
          accounts: sampleAccounts,
          transactionPages: {
            1: TransactionPageResult(
              transactions: transactions,
              currentPage: 1,
              totalPages: 1,
              total: transactions.length,
            ),
          },
        ),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    final juneHeader = find.text('June 2026');
    expect(_isExpandedForHeader(tester, juneHeader), isFalse);

    await tester.tap(juneHeader);
    await tester.pumpAndSettle();

    expect(_isExpandedForHeader(tester, juneHeader), isTrue);
  });

  testWidgets(
    'TransactionsScreen reveals future months, then the rows inside one',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      final transactions = [
        ...sampleTransactions,
        Transaction(
          id: 'future',
          type: 'withdrawal',
          date: DateTime(2099, 3, 15),
          amount: 99,
          description: 'Scheduled rent',
          sourceName: 'Checking',
          destinationName: 'Landlord',
          categoryName: 'Housing',
          currencySymbol: '€',
          currencyCode: 'EUR',
        ),
      ];

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const TransactionsScreen(),
          fireflyService: FakeFireflyService(
            accounts: sampleAccounts,
            transactionPages: {
              1: TransactionPageResult(
                transactions: transactions,
                currentPage: 1,
                totalPages: 1,
                total: transactions.length,
              ),
            },
          ),
          viewMode: ViewMode.compact,
        ),
      );
      await pumpScreen(tester);

      final futureHeader = find.text('Future transactions');
      expect(futureHeader, findsOneWidget);
      expect(_headerExpanded(tester, futureHeader), isFalse);
      expect(find.text('March 2099 · Upcoming'), findsNothing);

      await tester.tap(futureHeader);
      await tester.pumpAndSettle();

      // The months carry the expected balance, so the block opens onto them
      // and the rows sit one level further in.
      expect(_headerExpanded(tester, futureHeader), isTrue);
      final monthHeader = find.text('March 2099 · Upcoming');
      expect(monthHeader, findsOneWidget);
      // Marked, so it cannot be mistaken for the posted month of the same name.
      expect(find.text('Scheduled rent'), findsNothing);

      await tester.tap(monthHeader);
      await tester.pumpAndSettle();

      expect(find.text('Scheduled rent'), findsWidgets);

      await tester.tap(futureHeader);
      await tester.pumpAndSettle();

      expect(_headerExpanded(tester, futureHeader), isFalse);
      expect(find.text('March 2099 · Upcoming'), findsNothing);
    },
  );

  testWidgets('TransactionsScreen reads the balance at a chosen date', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      accounts: sampleAccounts,
      accountTransactionPages: {
        '1': {
          1: TransactionPageResult(
            transactions: sampleTransactions,
            currentPage: 1,
            totalPages: 1,
            total: sampleTransactions.length,
          ),
        },
      },
      balancesByDate: const {
        '1': {'*': 4321.0},
      },
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?account=Checking',
        fireflyService: fake,
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    // Today, straight from the account.
    expect(find.textContaining('\u20ac2,500.00'), findsWidgets);

    await tester.tap(find.text('Balance:'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);

    // The picker opens on today, so confirming it asks the ledger for a date
    // rather than reading the account's own balance.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.textContaining('\u20ac4,321.00'), findsWidgets);

    // Clearing it goes back to today, straight from the account.
    await tester.tap(find.byTooltip('today'));
    await tester.pumpAndSettle();

    expect(find.textContaining('\u20ac2,500.00'), findsWidgets);
  });

  testWidgets('TransactionsScreen leaves refresh to the header', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        fireflyService: transactionsFake(),
        viewMode: ViewMode.compact,
      ),
    );
    await pumpScreen(tester);

    // It lives in the shell header now, beside undo and redo, so it is there
    // on every page instead of the three that happened to carry their own.
    // Re-reading is covered by the button's own test and by
    // firefly_data_refresh_test, which also covers the focused account.
    expect(find.byType(FireflyRefreshButton), findsNothing);
    expect(find.text('Refresh'), findsNothing);
    // View mode lives in the app shell header too, not on this filter bar.
    expect(find.text('Rows'), findsNothing);
  });

  testWidgets('a search hit holding another leg of a split group adds it', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    Transaction leg(String journalId, String description, double amount) =>
        sampleTransactions.last.copyWith(
          journalId: journalId,
          description: description,
          amount: amount,
        );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?q=Soap',
        fireflyService: FakeFireflyService(
          accounts: sampleAccounts,
          transactionPages: {
            1: TransactionPageResult(
              transactions: [leg('j1', 'Bread', 45)],
              currentPage: 1,
              totalPages: 1,
              total: 1,
            ),
          },
          transactions: [leg('j2', 'Soap', 5)],
        ),
        viewMode: ViewMode.compact,
      ),
    );
    await tester.pumpAndSettle();

    final group = tester.widget<SliverCollapsibleTransactionGroup>(
      find.byType(SliverCollapsibleTransactionGroup).first,
    );
    expect(group.transactions.single.resolvedSplits(), hasLength(2));
    expect(group.transactions.single.amount, 50);
  });
}

class _OlivierSelected extends ActivePersonFilterNotifier {
  @override
  String? build() => 'olivier';
}
