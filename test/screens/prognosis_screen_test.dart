import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/screens/prognosis_screen.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

Account _account({
  required String id,
  required String name,
  bool active = true,
}) => Account(
  id: id,
  name: name,
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: 1000,
  currencySymbol: '€',
  currencyCode: 'EUR',
  active: active,
);

Transaction _tx(String accountName) => Transaction(
  id: 't-$accountName',
  type: 'withdrawal',
  date: DateTime.now().subtract(const Duration(days: 5)),
  amount: 25,
  description: 'Groceries',
  sourceName: accountName,
  destinationName: 'Store',
  categoryName: 'Food',
  currencySymbol: '€',
  currencyCode: 'EUR',
);

void main() {
  testWidgets(
    'PrognosisScreen offers open accounts and leaves out closed ones',
    (tester) async {
      configureLargeScreen(tester);
      addTearDown(tester.view.resetPhysicalSize);

      // A closed account has nothing ahead of it, so a forecast of it is a
      // forecast of nothing.
      final accounts = [
        _account(id: '1', name: 'Everyday'),
        _account(id: '2', name: 'Old Savings', active: false),
      ];
      final transactions = [_tx('Everyday'), _tx('Old Savings')];

      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const PrognosisScreen(),
          fireflyService: FakeFireflyService(
            accounts: accounts,
            transactions: transactions,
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

      final field = find.byType(DropdownMenu<String>);
      expect(field, findsOneWidget);

      final offered = tester
          .widget<DropdownMenu<String>>(field)
          .dropdownMenuEntries
          .map((entry) => entry.label)
          .toList();
      expect(offered, contains('Everyday'));
      expect(offered, isNot(contains('Old Savings')));
    },
  );

  testWidgets('the horizon runs from two weeks to a day of your own', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final accounts = [_account(id: '1', name: 'Everyday')];
    final transactions = [_tx('Everyday')];

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PrognosisScreen(),
        fireflyService: FakeFireflyService(
          accounts: accounts,
          transactions: transactions,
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
        prefsValues: {
          'isRaccoonMode': false,
          'prognosisHorizon': 'customDate',
          'prognosisCustomHorizonDate': DateTime(
            2026,
            11,
            20,
          ).toIso8601String(),
        },
      ),
    );
    await pumpScreen(tester);

    // A horizon of one's own reads as the day it runs to, not as the invitation
    // to pick one.
    expect(find.text('Until Nov 20, 2026'), findsWidgets);

    await tester.tap(
      find.byType(DropdownButtonFormField<PrognosisHorizon>).first,
    );
    await pumpScreen(tester);

    expect(find.text('2 weeks'), findsWidgets);
    expect(find.text('Mid next month'), findsWidgets);
  });

  testWidgets('the account dropdown opens, filters, and selects', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    // Both halves matter: the list opens on a click for a ledger of three
    // accounts, and narrows as it is typed into for a ledger of eighty.
    final accounts = [
      _account(id: '1', name: 'Everyday'),
      _account(id: '2', name: 'Holiday fund'),
    ];
    final transactions = [_tx('Everyday'), _tx('Holiday fund')];

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PrognosisScreen(),
        fireflyService: FakeFireflyService(
          accounts: accounts,
          transactions: transactions,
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

    final picker = find.byType(DropdownMenu<String>);
    final field = find.descendant(of: picker, matching: find.byType(TextField));

    await tester.tap(field);
    await pumpScreen(tester);
    expect(find.text('Holiday fund'), findsWidgets);

    await tester.enterText(field, 'Holi');
    await pumpScreen(tester);
    expect(
      find.descendant(
        of: find.byType(MenuItemButton),
        matching: find.text('Everyday'),
      ),
      findsNothing,
    );

    // The account list further down repeats the name, so aim at the menu entry.
    await tester.tap(
      find.descendant(
        of: find.byType(MenuItemButton),
        matching: find.text('Holiday fund'),
      ),
    );
    await pumpScreen(tester);

    expect(
      tester.widget<DropdownMenu<String>>(picker).controller!.text,
      'Holiday fund',
    );
    // Remembered, so Ahead opens on it next time.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('aheadAccount'), '2');
  });

  group('defaultForecastAccount', () {
    Account plain(String id, {String role = 'savingAsset'}) => Account(
      id: id,
      name: id,
      type: 'asset',
      role: role,
      currentBalance: 0,
      currencySymbol: '€',
      currencyCode: 'EUR',
    );
    Transaction from(String id) => Transaction(
      id: 't',
      type: 'withdrawal',
      date: DateTime(2026, 12, 1),
      amount: 1,
      description: 'x',
      sourceId: id,
      sourceName: id,
      destinationName: 'Store',
      categoryName: 'Food',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

    test('picks the default account that moves the most money', () {
      final quiet = plain('quiet', role: 'defaultAsset');
      final busy = plain('busy', role: 'defaultAsset');
      final savings = plain('savings');
      final txs = [
        from('busy'),
        from('busy'),
        from('quiet'),
        ...List.filled(5, from('savings')),
      ];
      expect(defaultForecastAccount([quiet, busy, savings], txs), busy);
    });

    test('without a default account, the busiest of all', () {
      final a = plain('a');
      final b = plain('b');
      expect(defaultForecastAccount([a, b], [from('b')]), b);
    });

    test('nothing to choose from gives nothing', () {
      expect(defaultForecastAccount(const [], const []), isNull);
    });
  });

  testWidgets('a tag can be left out of the forecast and put back', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final accounts = [_account(id: '1', name: 'Everyday')];
    final transactions = [_tx('Everyday')];
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PrognosisScreen(),
        fireflyService: FakeFireflyService(
          accounts: accounts,
          transactions: transactions,
          tags: const [
            Tag(id: '1', name: 'Holiday'),
            Tag(id: '2', name: 'Work'),
          ],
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

    await tester.ensureVisible(find.widgetWithText(ActionChip, 'Tag'));
    await tester.tap(find.widgetWithText(ActionChip, 'Tag'));
    await tester.pumpAndSettle();
    expect(find.text('All tags'), findsNothing);
    await tester.tap(find.text('Holiday'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    final chip = find.widgetWithText(InputChip, 'Holiday');
    expect(chip, findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(ActionChip, 'Words'));
    await tester.tap(find.widgetWithText(ActionChip, 'Words'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'samarkand');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, '"samarkand"'), findsOneWidget);

    final clear = find.descendant(of: chip, matching: find.byIcon(Icons.clear));
    await tester.ensureVisible(clear);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Holiday'), findsNothing);
  });

  testWidgets('the ahead page leads with its headline numbers', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final accounts = [_account(id: '1', name: 'Everyday')];
    final transactions = [_tx('Everyday')];

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PrognosisScreen(),
        fireflyService: FakeFireflyService(
          accounts: accounts,
          transactions: transactions,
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

    expect(find.text('Ahead'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Lowest point'), findsOneWidget);
    expect(find.text('Where it ends'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
  });

  Future<void> pumpAhead(
    WidgetTester tester, {
    Map<String, Object> prefs = const {'isRaccoonMode': false},
    List<PiggyBank> piggyBanks = const [],
  }) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final accounts = [_account(id: '1', name: 'Everyday')];
    final transactions = [_tx('Everyday')];
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const PrognosisScreen(),
        fireflyService: FakeFireflyService(
          accounts: accounts,
          transactions: transactions,
          transactionPages: {
            1: TransactionPageResult(
              transactions: transactions,
              currentPage: 1,
              totalPages: 1,
              total: transactions.length,
            ),
          },
          piggyBanks: piggyBanks,
        ),
        viewMode: ViewMode.compact,
        prefsValues: prefs,
      ),
    );
    await pumpScreen(tester);
  }

  testWidgets(
    'a saved cushion is flagged when the lowest point dips under it',
    (tester) async {
      await pumpAhead(
        tester,
        prefs: {'isRaccoonMode': false, 'aheadCushion': 5000.0},
      );

      expect(find.text('Your cushion'), findsOneWidget);
      expect(find.text('Dips below your cushion'), findsWidgets);
    },
  );

  testWidgets('a cushion typed in is remembered and cleared again', (
    tester,
  ) async {
    await pumpAhead(tester);
    expect(find.text('Dips below your cushion'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Cushion'), '300');
    await pumpScreen(tester);
    expect(find.text('Stays above your cushion'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('aheadCushion'), 300);

    await tester.enterText(find.widgetWithText(TextField, 'Cushion'), '');
    await pumpScreen(tester);
    expect(prefs.containsKey('aheadCushion'), isFalse);
  });

  testWidgets('what if shows the new lowest point and saves nothing', (
    tester,
  ) async {
    await pumpAhead(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Amount'), '-200');
    await tester.ensureVisible(find.text('Every month'));
    await tester.tap(find.text('Every month'));
    await pumpScreen(tester);
    expect(find.textContaining('Lowest point would be'), findsOneWidget);

    await tester.ensureVisible(find.text('Clear'));
    await tester.tap(find.text('Clear'));
    await pumpScreen(tester);
    expect(find.textContaining('Lowest point would be'), findsNothing);
  });
  testWidgets('jars being filled show their progress and target date', (
    tester,
  ) async {
    await pumpAhead(
      tester,
      piggyBanks: [
        PiggyBank(
          id: 'j1',
          name: 'Japan trip',
          targetAmount: 40000,
          currentAmount: 18400,
          currencyCode: 'EUR',
          currencySymbol: '€',
          startDate: DateTime(2026, 1, 1),
          targetDate: DateTime(2027, 9, 1),
        ),
        PiggyBank(
          id: 'j2',
          name: 'Old jar',
          targetAmount: 100,
          currentAmount: 10,
          currencyCode: 'EUR',
          currencySymbol: '€',
          startDate: DateTime(2026, 1, 1),
          active: false,
        ),
      ],
    );

    expect(find.text('Jars you are filling'), findsOneWidget);
    expect(find.text('Japan trip'), findsOneWidget);
    expect(find.textContaining('Ready by'), findsOneWidget);
    expect(find.text('Old jar'), findsNothing);
  });
}
