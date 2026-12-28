import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/l10n/app_localizations.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/locale_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/screens/dashboard_screen.dart';
import 'package:fireraccoon/theme/app_colors.dart';
import 'package:fireraccoon/theme/app_theme.dart';
import 'package:fireraccoon/widgets/entity_screen_header.dart';
import 'package:fireraccoon/widgets/fun_decorated_surface.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../helpers/fixed_accounts_notifier.dart';
import '../helpers/fixed_transactions_notifier.dart';

DateTime _sampleDay(int preferredDay, {int hour = 12}) {
  final now = DateTime.now();
  final day = preferredDay.clamp(1, now.day).toInt();
  return DateTime(now.year, now.month, day, hour);
}

final _sampleTransactions = [
  Transaction(
    id: '1',
    type: 'deposit',
    date: _sampleDay(5, hour: 14),
    amount: 1200,
    description: 'Salary',
    sourceName: 'Employer',
    destinationName: 'Checking',
    categoryName: 'Income',
    currencySymbol: '€',
    currencyCode: 'EUR',
  ),
  Transaction(
    id: '2',
    type: 'withdrawal',
    date: _sampleDay(8, hour: 10),
    amount: 45,
    description: 'Groceries',
    sourceName: 'Checking',
    destinationName: 'Store',
    categoryName: 'Food',
    currencySymbol: '€',
    currencyCode: 'EUR',
  ),
];

final _sampleAccounts = [
  Account(
    id: '1',
    name: 'Checking',
    type: 'asset',
    role: 'defaultAsset',
    currentBalance: 2500,
    currencySymbol: '€',
    currencyCode: 'EUR',
  ),
  Account(
    id: '2',
    name: 'Old Savings',
    type: 'asset',
    role: 'savingAsset',
    currentBalance: 0,
    currencySymbol: '€',
    currencyCode: 'EUR',
    active: false,
  ),
];

Transaction _historyTransaction(
  String id,
  String type,
  DateTime date,
  double amount,
) => Transaction(
  id: id,
  type: type,
  date: date,
  amount: amount,
  description: id,
  sourceName: 'Checking',
  destinationName: 'Elsewhere',
  categoryName: 'History',
  currencySymbol: '€',
  currencyCode: 'EUR',
);

final _sampleBudgets = [
  Budget(
    id: '1',
    name: 'Food',
    active: true,
    spent: 120,
    autoBudgetAmount: 400,
    currencySymbol: '€',
    currencyCode: 'EUR',
  ),
  Budget(
    id: '2',
    name: 'Transport',
    active: true,
    spent: 500,
    autoBudgetAmount: 300,
    currencySymbol: '€',
    currencyCode: 'EUR',
  ),
];

Transaction _uncategorised(String id, DateTime date) => Transaction(
  id: id,
  type: 'withdrawal',
  date: date,
  amount: 20,
  description: id,
  sourceName: 'Checking',
  destinationName: 'Shop',
  categoryName: '',
  currencySymbol: '€',
  currencyCode: 'EUR',
);

Future<Widget> buildTestApp({
  bool raccoonMode = false,
  String initialLocation = '/',
  List<Transaction>? transactions,
  List<Transaction>? uncategorisedLedger,
  List<Transaction>? shownPersonTransactions,
}) async {
  SharedPreferences.setMockInitialValues({'isRaccoonMode': raccoonMode});
  final prefs = await SharedPreferences.getInstance();

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: DashboardScreen()),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const Scaffold(body: Text('Transactions')),
      ),
      GoRoute(
        path: '/projection',
        builder: (context, state) => const Scaffold(body: Text('Projection')),
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) => const Scaffold(body: Text('Accounts')),
      ),
      GoRoute(
        path: '/stats',
        builder: (context, state) => Scaffold(
          body: Text('Stats of ${state.uri.queryParameters['types'] ?? ''}'),
        ),
      ),
      GoRoute(
        path: '/piggy-banks',
        builder: (context, state) => const Scaffold(body: Text('Piggy banks')),
      ),
      GoRoute(
        path: '/budgets',
        builder: (context, state) => const Scaffold(body: Text('Budgets')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      transactionsProvider.overrideWith(
        () => FixedTransactionsNotifier(transactions ?? _sampleTransactions),
      ),
      uncategorisedLedgerProvider.overrideWith(
        (ref) async =>
            uncategorisedLedger ??
            uncategorisedTransactions(transactions ?? _sampleTransactions)
                .toList(),
      ),
      accountsProvider.overrideWith(
        () => FixedAccountsNotifier(_sampleAccounts),
      ),
      if (shownPersonTransactions != null)
        filteredTransactionsProvider.overrideWithValue(shownPersonTransactions),
      budgetsProvider.overrideWith((ref) async => _sampleBudgets),
      primaryCurrencyProvider.overrideWith(
        (ref) async => const FireflyCurrency(
          id: '1',
          code: 'EUR',
          name: 'Euro',
          symbol: '€',
        ),
      ),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final themeSettings = ref.watch(themeProvider);
        return MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocale.supported,
          theme: AppTheme.buildTheme(
            false,
            AppAccent.fromType(themeSettings.accentType),
          ),
          routerConfig: router,
        );
      },
    ),
  );
}

// Thursday 3 December 2026, so the header's date is fixed as well as the hour.
Future<void> _atHour(int hour, Future<void> Function() body) {
  return withClock(Clock.fixed(DateTime(2026, 12, 3, hour)), body);
}

void main() {
  for (final (hour, greeting) in [
    (9, 'Good morning'),
    (14, 'Good afternoon'),
    (21, 'Good evening'),
  ]) {
    testWidgets('the header greets by local time: $greeting', (tester) {
      return _atHour(hour, () async {
        tester.view.physicalSize = const Size(1400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(await buildTestApp());
        await tester.pumpAndSettle();

        expect(find.text(greeting), findsOneWidget);
        expect(find.text('Thursday, Dec 3'), findsOneWidget);
      });
    });
  }

  testWidgets('the raccoon sits left of the greeting', (tester) {
    return _atHour(14, () async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(await buildTestApp());
      await tester.pumpAndSettle();

      final header = find.ancestor(
        of: find.text('Good afternoon'),
        matching: find.byType(EntityScreenHeader),
      );
      final logo = find.descendant(of: header, matching: find.byType(FunLogo));
      expect(logo, findsOneWidget);
      expect(
        tester.getRect(logo).right,
        lessThanOrEqualTo(tester.getRect(find.text('Good afternoon')).left),
      );
    });
  });

  testWidgets('the header Add button opens the new transaction dialog', (
    tester,
  ) {
    return _atHour(9, () async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(await buildTestApp());
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Add'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
    });
  });

  testWidgets('DashboardScreen renders KPIs from live data in normal mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    // How things stand now, beside the balance.
    expect(find.text('Safe to spend'), findsOneWidget);
    expect(find.text('Budgets this month'), findsOneWidget);
    expect(find.text('Lowest point ahead'), findsOneWidget);
    expect(find.text('Everyday account'), findsOneWidget);
    expect(find.text('€2,500'), findsWidgets);
    // How the period went, in the money flow card.
    expect(find.text('Where it came from, where it went'), findsOneWidget);
    expect(find.text('€1,200'), findsWidgets);
    expect(find.text('€45'), findsWidgets);
    expect(find.text('Salary'), findsWidgets);
  });

  testWidgets('recent rows are only the shown person\'s', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final theirs = Transaction(
      id: '3',
      type: 'withdrawal',
      date: _sampleDay(9, hour: 9),
      amount: 30,
      description: 'Partner lunch',
      sourceName: 'Partner account',
      destinationName: 'Cafe',
      categoryName: 'Food',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

    await tester.pumpWidget(
      await buildTestApp(
        transactions: [..._sampleTransactions, theirs],
        shownPersonTransactions: _sampleTransactions,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsWidgets);
    expect(find.text('Partner lunch'), findsNothing);
  });

  testWidgets('safe to spend names income as the limit when it cannot sustain '
      'the balance', (tester) {
    return _atHour(10, () async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // Six full months: June and November each bring in 3,000, so income
      // averages 1,000 a month, and November spends 66,000: 10,000 short.
      final history = [
        _historyTransaction('start', 'deposit', DateTime(2026, 5, 25), 100),
        _historyTransaction('june', 'deposit', DateTime(2026, 6, 25), 3000),
        _historyTransaction('nov', 'deposit', DateTime(2026, 11, 25), 3000),
        _historyTransaction(
          'rent',
          'withdrawal',
          DateTime(2026, 11, 20),
          66000,
        ),
      ];
      await tester.pumpWidget(await buildTestApp(transactions: history));
      await tester.pumpAndSettle();

      expect(find.text('Safe to spend'), findsOneWidget);
      expect(find.textContaining('What your income supports'), findsOneWidget);
      expect(
        find.textContaining('€10,000 a month ahead of income'),
        findsOneWidget,
      );
    });
  });

  testWidgets('raccoon note sends an uncategorised transaction to the list', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Early in the month: the sample budgets stop being ahead of it by the 28th.
    await withClock(Clock.fixed(DateTime(2026, 12, 10, 9)), () async {
      await tester.pumpWidget(
        await buildTestApp(
          transactions: [
            Transaction(
              id: 'uncat',
              type: 'withdrawal',
              date: DateTime(2026, 12, 4, 9),
              amount: 80,
              description: 'Unknown shop',
              sourceName: 'Checking',
              destinationName: 'Shop',
              categoryName: '',
              currencySymbol: '€',
              currencyCode: 'EUR',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // The sample budgets are running ahead of the month, so their note leads.
      expect(find.text('Spending runs ahead of the month'), findsOneWidget);
      await tester.tap(find.text('Next note, 1 of 2'));
      await tester.pumpAndSettle();

      // The row is dated this month, so the banner names it as this month's share.
      expect(
        find.text('1 transaction needs a category, 1 in December 2026.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Sort them now'));
      await tester.pumpAndSettle();

      expect(find.text('Transactions'), findsOneWidget);
    });
  });

  testWidgets('the banner counts the whole ledger and names the period share', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await withClock(Clock.fixed(DateTime(2026, 12, 3, 9)), () async {
      await tester.pumpWidget(
        await buildTestApp(
          uncategorisedLedger: [
            _uncategorised('this-month', DateTime(2026, 12, 2)),
            _uncategorised('earlier', DateTime(2026, 2, 14)),
            _uncategorised('years-back', DateTime(2019, 3, 1)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next note, 1 of 2'));
      await tester.pumpAndSettle();

      expect(
        find.text('3 transactions need a category, 1 in December 2026.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('DashboardScreen renders KPIs correctly in Raccoon mode', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp(raccoonMode: true));
    await tester.pumpAndSettle();

    expect(find.text('Everyday Stash'), findsOneWidget);
  });

  testWidgets('Dashboard toggles layouts', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Cash flow'), findsOneWidget);

    await tester.tap(find.text('Accounts').first);
    await tester.pumpAndSettle();
    expect(find.text('Your Accounts'), findsOneWidget);
    expect(find.text('Budgets at a glance'), findsOneWidget);

    await tester.tap(find.text('Focus').first);
    await tester.pumpAndSettle();
    expect(find.text('Net worth'), findsOneWidget);
    expect(find.text('90-day outlook'), findsOneWidget);
    expect(find.text('Budgets in a nutshell'), findsOneWidget);
  });

  testWidgets('the accounts tab names each account once', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Accounts').first);
    await tester.pumpAndSettle();

    // The month-end figures used to be a panel of their own above a grid of
    // the same accounts, so every name was on the page twice.
    expect(find.text('Month-end prognosis'), findsNothing);
    expect(find.text('Checking'), findsOneWidget);
    // A closed account is a row of zeroes nobody asked for.
    expect(find.text('Old Savings'), findsNothing);
    expect(find.text('End of month'), findsOneWidget);
    expect(find.textContaining('€2,500'), findsWidgets);
  });

  testWidgets('the focus tab sizes up the ninety days and the budgets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Focus').first);
    await tester.pumpAndSettle();

    // Nothing scheduled ahead, so ninety days out is where the account
    // stands today rather than a line ruled through last month.
    expect(find.text('90-day outlook'), findsOneWidget);
    expect(find.textContaining('€2,500'), findsWidgets);

    // Transport is past its amount, Food is not.
    expect(find.text('1 of 2 within budget'), findsOneWidget);
    expect(find.text('€620 / €700'), findsOneWidget);

    // Nothing is dated ahead in the fixture, and the card says so rather
    // than sitting there empty.
    expect(find.text("What's coming"), findsOneWidget);
    expect(find.text('Nothing scheduled in the next month'), findsOneWidget);
  });

  testWidgets('Dashboard KPI cards navigate to their destinations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Everyday account'));
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsOneWidget);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Came in'));
    await tester.pumpAndSettle();
    expect(find.text('Stats of income'), findsOneWidget);

    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Went out'));
    await tester.pumpAndSettle();
    expect(find.text('Stats of expense'), findsOneWidget);

    for (final (tile, page) in [
      ('Budgets this month', 'Budgets'),
      ('Safe to spend', 'Projection'),
      ('Lowest point ahead', 'Projection'),
    ]) {
      await tester.pumpWidget(await buildTestApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text(tile));
      await tester.pumpAndSettle();
      expect(find.text(page), findsOneWidget, reason: tile);
    }
  });
}
