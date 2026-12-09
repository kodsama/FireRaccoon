import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/screens/transactions_screen.dart';
import 'package:fireraccoon/widgets/not_connected_view.dart';
import 'package:fireraccoon/widgets/small_loading_indicator.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';

Transaction _row(
  String id,
  String description,
  String type,
  DateTime date, {
  String category = '',
}) => Transaction(
  id: id,
  type: type,
  date: date,
  amount: 12,
  description: description,
  sourceName: 'Checking',
  destinationName: 'Shop',
  categoryName: category,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

void main() {
  testWidgets('the missing-category list shows exactly the uncategorised '
      'withdrawals and deposits', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await withClock(Clock.fixed(DateTime(2026, 12, 3, 9)), () async {
      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const TransactionsScreen(),
          initialLocation: '/transactions?missing=category',
          fireflyService: FakeFireflyService(
            accounts: sampleAccounts,
            transactions: [
              _row('1', 'Corner shop', 'withdrawal', DateTime(2026, 12, 2)),
              _row('2', 'Refund desk', 'deposit', DateTime(2026, 12, 1)),
              _row('3', 'Move to savings', 'transfer', DateTime(2026, 12, 1)),
              _row(
                '4',
                'Bakery',
                'withdrawal',
                DateTime(2026, 12, 1),
                category: 'Food',
              ),
            ],
          ),
          viewMode: ViewMode.compact,
        ),
      );
      await pumpScreen(tester);

      expect(find.text('Corner shop'), findsWidgets);
      expect(find.text('Refund desk'), findsWidgets);
      expect(find.text('Move to savings'), findsNothing);
      expect(find.text('Bakery'), findsNothing);
    });
  });

  testWidgets('the period chip narrows the list to the selected period', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await withClock(Clock.fixed(DateTime(2026, 12, 3, 9)), () async {
      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const TransactionsScreen(),
          initialLocation: '/transactions?missing=category&in_period=1',
          prefsValues: const {
            'isRaccoonMode': false,
            'defaultDashboardPeriod': 'thisYear',
          },
          fireflyService: FakeFireflyService(
            accounts: sampleAccounts,
            transactions: [
              _row('1', 'Corner shop', 'withdrawal', DateTime(2026, 12, 2)),
              _row('2', 'Old shop', 'withdrawal', DateTime(2019, 5, 1)),
            ],
          ),
          viewMode: ViewMode.compact,
        ),
      );
      await pumpScreen(tester);

      expect(find.text('Corner shop'), findsWidgets);
      expect(find.textContaining('2019'), findsNothing);

      await tester.tap(find.text('2026'));
      await pumpScreen(tester);

      final context = tester.element(find.byType(TransactionsScreen));
      expect(
        GoRouterState.of(context).uri.queryParameters['in_period'],
        isNull,
      );
      expect(find.textContaining('2019'), findsWidgets);
    });
  });

  testWidgets('the missing-category list still narrows to a tag', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await withClock(Clock.fixed(DateTime(2026, 12, 3, 9)), () async {
      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const TransactionsScreen(),
          initialLocation: '/transactions?missing=category&tag=Trip',
          fireflyService: FakeFireflyService(
            accounts: sampleAccounts,
            transactions: [
              _row(
                '1',
                'Corner shop',
                'withdrawal',
                DateTime(2026, 12, 2),
              ).copyWith(tags: const ['Trip']),
              _row('2', 'Refund desk', 'deposit', DateTime(2026, 12, 1)),
            ],
          ),
          viewMode: ViewMode.compact,
        ),
      );
      await pumpScreen(tester);

      expect(find.text('Corner shop'), findsWidgets);
      expect(find.text('Refund desk'), findsNothing);
    });
  });

  testWidgets('shows a loading indicator while the ledger is read', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?missing=category',
        fireflyService: FakeFireflyService(accounts: sampleAccounts),
        viewMode: ViewMode.compact,
        extraOverrides: [
          uncategorisedLedgerProvider.overrideWith(
            (ref) => Completer<List<Transaction>>().future,
          ),
        ],
      ),
    );
    await pumpScreen(tester);

    expect(find.byType(PageLoadingIndicator), findsOneWidget);
  });

  testWidgets('shows the failure when the ledger cannot be read', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const TransactionsScreen(),
        initialLocation: '/transactions?missing=category',
        fireflyService: FakeFireflyService(accounts: sampleAccounts)
          ..throwOn = Exception('network down'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoadFailureView), findsOneWidget);
  });
}
