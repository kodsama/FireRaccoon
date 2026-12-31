import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/screens/accounts_screen.dart';
import 'package:fireraccoon/widgets/expandable_entity_shell.dart';
import 'package:fireraccoon/widgets/investment_section.dart';
import 'package:fireraccoon/widgets/view_mode_switch.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/static_people_notifier.dart';
import '../helpers/test_data.dart';

void main() {
  testWidgets('AccountsScreen renders asset accounts', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Accounts'), findsOneWidget);
    expect(find.text('Checking'), findsWidgets);
    expect(find.text('Asset Accounts'), findsOneWidget);
  });

  testWidgets('the view-mode control is the header one, not a second', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();

    // The screen carried its own beside the filters, under the one in the
    // header, so the same control appeared twice on the same page.
    expect(find.byType(ViewModeSwitcher), findsNothing);
  });

  testWidgets('AccountsScreen reconcile action jumps to the account view', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Reconcile account').first);
    await tester.pumpAndSettle();

    // Navigates to the account's transactions, pre-armed for reconciliation.
    final uri = GoRouterState.of(tester.element(find.byType(AccountsScreen)))
        .uri;
    expect(uri.path, '/transactions');
    expect(uri.queryParameters['account'], 'Checking');
    expect(uri.queryParameters['reconcile'], '1');
  });

  testWidgets('account reconcile tile jumps to the reconcile view', (
    tester,
  ) async {
    // Below the side-panel width the expanded card carries the tile.
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        // Start with Checking card expanded so the reconcile tile is visible.
        initialLocation: '/accounts?account=Checking',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Click to reconcile'), findsWidgets);
    await tester.tap(find.text('Click to reconcile').first);
    await tester.pumpAndSettle();

    final uri = GoRouterState.of(tester.element(find.byType(AccountsScreen)))
        .uri;
    expect(uri.path, '/transactions');
    expect(uri.queryParameters['account'], 'Checking');
    expect(uri.queryParameters['reconcile'], '1');
  });

  testWidgets('AccountsScreen renders liability accounts', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final liability = Account(
      id: '2',
      name: 'Mortgage',
      type: 'liability',
      role: 'defaultAsset',
      currentBalance: -300,
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        fireflyService: FakeFireflyService(
          accounts: [...sampleAccounts, liability],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Liability Accounts'), findsOneWidget);
    expect(find.text('Mortgage'), findsWidgets);
  });

  testWidgets('AccountsScreen filters to liabilities only', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final liability = Account(
      id: '2',
      name: 'Mortgage',
      type: 'liability',
      role: 'defaultAsset',
      currentBalance: -300,
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?type=liability',
        fireflyService: FakeFireflyService(
          accounts: [...sampleAccounts, liability],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asset Accounts'), findsNothing);
    expect(find.text('Mortgage'), findsWidgets);
  });

  testWidgets('AccountsScreen edits account name', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = UpdatingAccountsFake(accounts: sampleAccounts);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit').first);
    await tester.pumpAndSettle();

    final nameField = find
        .descendant(of: find.byType(Dialog), matching: find.byType(TextField))
        .first;
    await tester.enterText(nameField, 'Savings');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(fake.updatedNames, contains('Savings'));
  });

  testWidgets('AccountsScreen renders compact view', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        viewMode: ViewMode.compact,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Checking'), findsOneWidget);
    expect(find.byType(ListView), findsWidgets);
  });

  testWidgets('the tooltip carries the recorded balance and the caveat', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        viewMode: ViewMode.compact,
        fireflyService: FakeFireflyService(
          accounts: sampleAccounts,
          balancesByDate: const {
            '1': {'2027-03-15': 4321},
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final ref = ProviderScope.containerOf(
      tester.element(find.byType(AccountsScreen)),
    );
    ref.read(accountBalanceDateProvider.notifier).select(DateTime(2027, 3, 15));
    await tester.pumpAndSettle();

    // The tight rows have one narrow column and no room for a second number,
    // so both figures have to be reachable from the tooltip.
    final tooltip = tester
        .widgetList<Tooltip>(find.byType(Tooltip))
        .map((t) => t.message)
        .whereType<String>()
        .firstWhere((message) => message.contains('Recorded'));
    expect(tooltip, contains('4,321'));
    // A date past the horizon gets the last projected figure, and says so.
    expect(tooltip, contains('does not reach this far ahead'));
  });

  testWidgets('an expanded account keeps its history out of its future', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Firefly returns newest first, and a ledger that materialises its
    // recurrences has its newest rows months ahead: one page of twenty came
    // back with eighteen future rows and no history on it at all.
    final now = DateTime.now();
    final past = DateTime(now.year, now.month, now.day - 2);
    final ahead = DateTime(now.year, now.month, now.day + 40);
    Transaction row(String id, DateTime date) => Transaction(
      id: id,
      type: 'withdrawal',
      date: date,
      amount: 100,
      description: 'Row $id',
      sourceName: 'Checking',
      destinationName: 'Shop',
      categoryName: 'Food',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

    final rows = [row('future', ahead), row('posted', past)];
    final service = FakeFireflyService(
      accounts: sampleAccounts,
      accountTransactionPages: {
        '1': {
          1: TransactionPageResult(
            transactions: rows,
            currentPage: 1,
            totalPages: 1,
            total: rows.length,
          ),
        },
      },
    );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?account=Checking',
        // Compact rows are full width. The card grid gives the expanded panel
        // about 270px, where a transaction row overflows by 28px on its own,
        // which predates this and is not what the test is about.
        viewMode: ViewMode.compact,
        fireflyService: service,
      ),
    );
    await tester.pumpAndSettle();

    // The posted row is listed; the future one sits behind its own heading.
    expect(find.text('Row posted'), findsWidgets);
    expect(find.text('Upcoming'), findsWidgets);
    expect(find.text('Row future'), findsNothing);

    // Firefly answers a one-sided range with nothing at all, so both windows
    // have to name both ends. A fake that reads a missing bound as unbounded
    // cannot tell, which is how this shipped once already.
    expect(service.accountPageWindows, hasLength(2));
    for (final window in service.accountPageWindows) {
      expect(window.start, isNotNull);
      expect(window.end, isNotNull);
    }
  });

  testWidgets('a selected account opens its side panel on a wide screen', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?account=Checking',
      ),
    );
    await tester.pumpAndSettle();

    final panel = find.byKey(const ValueKey('accounts-detail-panel'));
    expect(panel, findsOneWidget);
    expect(
      find.descendant(of: panel, matching: find.text('Checking')),
      findsOneWidget,
    );
    expect(find.text('Click to reconcile'), findsNothing);
    expect(find.text('View all'), findsOneWidget);
  });

  testWidgets('the card whose side panel is open carries the accent ring', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?account=Checking',
      ),
    );
    await tester.pumpAndSettle();

    final checkingCard = tester.widget<ExpandableEntityCard>(
      find
          .ancestor(
            of: find.text('Checking').first,
            matching: find.byType(ExpandableEntityCard),
          )
          .first,
    );
    expect(checkingCard.highlighted, isTrue);
    final highlighted = tester
        .widgetList<ExpandableEntityCard>(find.byType(ExpandableEntityCard))
        .where((card) => card.highlighted);
    expect(highlighted, hasLength(1));
  });

  testWidgets('the bank check shows the difference from the account balance', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?account=Checking',
      ),
    );
    await tester.pumpAndSettle();

    final panel = find.byKey(const ValueKey('accounts-detail-panel'));
    final field = find.descendant(of: panel, matching: find.byType(TextField));
    expect(field, findsOneWidget);
    expect(find.text('Enter a balance to compare'), findsOneWidget);

    await tester.enterText(field, '2400');
    await tester.pump();
    expect(find.textContaining('Difference: '), findsOneWidget);
    expect(find.text('Balances match'), findsNothing);

    await tester.enterText(field, '2500');
    await tester.pump();
    expect(find.text('Balances match'), findsOneWidget);
    expect(find.textContaining('Difference: '), findsNothing);
  });

  testWidgets('no side panel without a selection or on a narrow screen', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('accounts-detail-panel')), findsNothing);

    tester.view.physicalSize = const Size(1000, 1200);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?account=Checking',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('accounts-detail-panel')), findsNothing);
  });

  Future<void> openDetailsSheet(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    String account = 'Checking',
    FakeFireflyService? service,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?account=$account',
        viewMode: ViewMode.compact,
        fireflyService: service,
        extraOverrides: overrides,
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Account details'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account details'));
    await tester.pumpAndSettle();
  }

  final sheet = find.byKey(const ValueKey('accounts-detail-panel'));

  for (final size in const [Size(360, 740), Size(800, 1000)]) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets(
        'account details open in a sheet at ${size.width}, text x$scale',
        (tester) async {
          await openDetailsSheet(tester, size: size, textScale: scale);

          expect(sheet, findsOneWidget);
          for (final label in ['Enter a balance to compare', 'View all']) {
            expect(
              find.descendant(of: sheet, matching: find.text(label)),
              findsOneWidget,
              reason: label,
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('an investment account keeps its holdings import in the sheet', (
    tester,
  ) async {
    final broker = Account(
      id: '9',
      name: 'Broker',
      type: 'asset',
      role: 'investmentAsset',
      currentBalance: 12345,
      currencySymbol: '€',
      currencyCode: 'EUR',
    );
    await openDetailsSheet(
      tester,
      size: const Size(360, 740),
      textScale: 2,
      account: 'Broker',
      service: FakeFireflyService(accounts: [broker]),
    );

    expect(
      find.descendant(of: sheet, matching: find.byType(InvestmentSection)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving for the transactions list closes the sheet', (
    tester,
  ) async {
    await openDetailsSheet(tester, size: const Size(800, 1000));

    await tester.ensureVisible(find.text('View all'));
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(sheet, findsNothing);
    final uri = GoRouterState.of(tester.element(find.byType(AccountsScreen)))
        .uri;
    expect(uri.path, '/transactions');
    expect(uri.queryParameters['account'], 'Checking');
  });

  testWidgets('deleting from the sheet closes it and asks first', (
    tester,
  ) async {
    await openDetailsSheet(tester, size: const Size(800, 1000));

    final delete = find.descendant(of: sheet, matching: find.text('Delete'));
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await tester.pumpAndSettle();

    expect(sheet, findsNothing);
    expect(
      find.textContaining(
        'Delete the account "Checking"? Firefly III also deletes every '
        'transaction to or from it',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a viewer gets the details without edit or delete', (
    tester,
  ) async {
    await openDetailsSheet(
      tester,
      size: const Size(800, 1000),
      overrides: [
        peopleProvider.overrideWith(
          () => StaticPeopleNotifier([
            testPerson('p1', 'Ada', role: PersonRole.viewer),
          ]),
        ),
      ],
    );

    expect(sheet, findsOneWidget);
    for (final label in ['Edit', 'Delete']) {
      expect(
        find.descendant(of: sheet, matching: find.text(label)),
        findsNothing,
        reason: label,
      );
    }
  });

  testWidgets('the side panel width has no details button', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?account=Checking',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Account details'), findsNothing);
  });

  testWidgets('AccountsScreen hides inactive accounts by default', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final inactive = Account(
      id: '3',
      name: 'Closed Savings',
      type: 'asset',
      role: 'savingAsset',
      currentBalance: 0,
      currencySymbol: '€',
      currencyCode: 'EUR',
      active: false,
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        fireflyService: FakeFireflyService(
          accounts: [...sampleAccounts, inactive],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Closed Savings'), findsNothing);
  });

  testWidgets('AccountsScreen shows inactive accounts when toggled', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final inactive = Account(
      id: '3',
      name: 'Closed Savings',
      type: 'asset',
      role: 'savingAsset',
      currentBalance: 0,
      currencySymbol: '€',
      currencyCode: 'EUR',
      active: false,
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        initialLocation: '/accounts?showInactive=true',
        fireflyService: FakeFireflyService(
          accounts: [...sampleAccounts, inactive],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Closed Savings'), findsWidgets);
    expect(find.text('Inactive'), findsWidgets);
  });

  testWidgets('the balance column opens on the end of the current month', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();

    // The only figure the column could show before the date became selectable,
    // so an existing view opens exactly as it did.
    final endOfMonth = endOfMonthFor(DateTime.now());
    final label = LocaleFormatting(const Locale('en'))
        .formatMediumDate(endOfMonth);
    expect(find.text(label), findsWidgets);
  });

  testWidgets('picking a date moves the column to that date', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const AccountsScreen(),
        fireflyService: FakeFireflyService(
          accounts: sampleAccounts,
          balancesByDate: const {
            '1': {'2027-03-15': 4321},
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final ref = ProviderScope.containerOf(
      tester.element(find.byType(AccountsScreen)),
    );
    ref.read(accountBalanceDateProvider.notifier).select(DateTime(2027, 3, 15));
    await tester.pumpAndSettle();

    final label = LocaleFormatting(const Locale('en'))
        .formatMediumDate(DateTime(2027, 3, 15));
    expect(find.text(label), findsWidgets);
    // And the recorded balance the ledger holds through that day comes with it.
    expect(find.textContaining('4,321'), findsWidgets);
  });

  testWidgets('the chip opens a picker and takes the date from it', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Show balances at another date'));
    await tester.pumpAndSettle();

    // Confirming without moving takes the date the chip was already showing.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final ref = ProviderScope.containerOf(
      tester.element(find.byType(AccountsScreen)),
    );
    expect(ref.read(accountBalanceDateProvider), endOfMonthFor(DateTime.now()));
  });

  testWidgets('cancelling the picker leaves the date alone', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Show balances at another date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    final ref = ProviderScope.containerOf(
      tester.element(find.byType(AccountsScreen)),
    );
    expect(ref.read(accountBalanceDateProvider), isNull);
    // And no reset control, since there is nothing to reset.
    expect(find.byTooltip('Back to the end of this month'), findsNothing);
  });

  testWidgets('the reset control goes back to the end of the month', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      await buildScreenTestApp(child: const AccountsScreen()),
    );
    await tester.pumpAndSettle();

    final ref = ProviderScope.containerOf(
      tester.element(find.byType(AccountsScreen)),
    );
    ref.read(accountBalanceDateProvider.notifier).select(DateTime(2027, 3, 15));
    await tester.pumpAndSettle();

    // Only there once a date has been picked, so it never invites a reset of
    // the default.
    await tester.tap(find.byTooltip('Back to the end of this month'));
    await tester.pumpAndSettle();

    expect(ref.read(accountBalanceDateProvider), isNull);
    final label = LocaleFormatting(const Locale('en'))
        .formatMediumDate(endOfMonthFor(DateTime.now()));
    expect(find.text(label), findsWidgets);
  });
}

class UpdatingAccountsFake extends FakeFireflyService {
  UpdatingAccountsFake({required super.accounts});

  final updatedNames = <String>[];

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
  }) async {
    if (name != null) updatedNames.add(name);
  }
}
