import 'package:clock/clock.dart';
import 'package:fireraccoon/widgets/transaction_edit_panel.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

final _today = DateTime(2026, 12, 5, 9);

Budget _groceries() => Budget(
  id: 'b-groceries',
  name: 'Groceries',
  active: true,
  spent: 1000,
  autoBudgetAmount: 7860,
  autoBudgetType: AutoBudgetType.reset,
  autoBudgetPeriod: AutoBudgetPeriod.monthly,
);

/// Spending against the budget this month. The harness works out a budget's
/// spent figure from these, not from the budget's own spent field.
Transaction _spend(double amount) => Transaction(
  id: 'spend-${amount.toInt()}',
  type: 'withdrawal',
  date: DateTime(2026, 12, 2, 12),
  amount: amount,
  description: 'Earlier shop',
  sourceName: 'Everyday',
  destinationName: 'Willys',
  categoryName: 'Groceries',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  budgetId: 'b-groceries',
  budgetName: 'Groceries',
);

Transaction _weeklyShop({DateTime? createdAt}) => Transaction(
  id: 'shop-1',
  type: 'withdrawal',
  date: DateTime(2026, 12, 3, 10, 42),
  amount: 412,
  description: 'Weekly shop',
  sourceName: 'Everyday',
  destinationName: 'ICA Kvantum',
  categoryName: 'Groceries',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  budgetId: 'b-groceries',
  budgetName: 'Groceries',
  createdAt: createdAt,
);

Future<void> _pumpPanel(
  WidgetTester tester, {
  required Transaction transaction,
  List<Budget> budgets = const [],
  List<Transaction> spending = const [],
  bool isCreating = false,
  VoidCallback? onDuplicate,
}) async {
  tester.view.physicalSize = const Size(1440, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    await buildScreenTestApp(
      fireflyService: FakeFireflyService(
        budgets: budgets,
        budgetTransactions: {'b-groceries': spending},
      ),
      child: Material(
        child: SingleChildScrollView(
          child: TransactionEditPanel(
            transaction: transaction,
            isCreating: isCreating,
            onDuplicate: onDuplicate,
            onCancel: () {},
            onSave: (_) async {},
          ),
        ),
      ),
    ),
  );
  await pumpScreen(tester);
}

Finder _textStartingAndEndingWith(String start, String end) {
  return find.byWidgetPredicate((widget) {
    if (widget is! Text) return false;
    final data = widget.data ?? '';
    return data.startsWith(start) && data.endsWith(end);
  });
}

void main() {
  group('TransactionEditPanel budget and creation time', () {
    testWidgets('a saved transaction says when it was added', (tester) async {
      await withClock(Clock.fixed(_today), () async {
        await _pumpPanel(
          tester,
          transaction: _weeklyShop(createdAt: DateTime(2026, 12, 5, 8, 20)),
          budgets: [_groceries()],
        );

        expect(find.text('Added 08:20'), findsOneWidget);
      });
    });

    testWidgets('a transaction added on an earlier day shows its full date', (
      tester,
    ) async {
      await withClock(Clock.fixed(_today), () async {
        await _pumpPanel(
          tester,
          transaction: _weeklyShop(createdAt: DateTime(2026, 12, 3, 10, 42)),
          budgets: [_groceries()],
        );

        expect(
          find.byWidgetPredicate((w) {
            final data = w is Text ? (w.data ?? '') : '';
            return data.startsWith('Added ') &&
                data.contains('2026') &&
                data.contains('10:42');
          }),
          findsOneWidget,
        );
      });
    });

    testWidgets('a new transaction has no added line', (tester) async {
      await withClock(Clock.fixed(_today), () async {
        await _pumpPanel(
          tester,
          transaction: _weeklyShop(createdAt: DateTime(2026, 12, 5, 8, 20)),
          budgets: [_groceries()],
          isCreating: true,
        );

        expect(find.textContaining('Added'), findsNothing);
      });
    });

    testWidgets('the budget field names what is left of the budget', (
      tester,
    ) async {
      await withClock(Clock.fixed(_today), () async {
        await _pumpPanel(
          tester,
          transaction: _weeklyShop(),
          budgets: [_groceries()],
          spending: [_spend(1000)],
        );

        expect(
          _textStartingAndEndingWith('Groceries, ', 'left'),
          findsOneWidget,
        );
      });
    });

    testWidgets('an overspent budget says so in the budget field', (
      tester,
    ) async {
      await withClock(Clock.fixed(_today), () async {
        await _pumpPanel(
          tester,
          transaction: _weeklyShop(),
          budgets: [_groceries()],
          spending: [_spend(9000)],
        );

        expect(
          _textStartingAndEndingWith('Groceries, ', 'over'),
          findsOneWidget,
        );
        expect(find.textContaining('about'), findsNothing);
      });
    });

    testWidgets('the hint card says what is left for the days of the month', (
      tester,
    ) async {
      await withClock(Clock.fixed(_today), () async {
        await _pumpPanel(
          tester,
          transaction: _weeklyShop(),
          budgets: [_groceries()],
          spending: [_spend(1000)],
        );

        // 5 Dec to 31 Dec, both days counted: 27 days. 6 860 / 27 is about 254.
        expect(find.textContaining('Groceries has'), findsOneWidget);
        expect(find.textContaining('for 27 days'), findsOneWidget);
        expect(find.textContaining('about'), findsOneWidget);
        expect(find.textContaining('254'), findsOneWidget);
      });
    });

    testWidgets('an overspent budget gets no per-day hint', (tester) async {
      await withClock(Clock.fixed(_today), () async {
        await _pumpPanel(
          tester,
          transaction: _weeklyShop(),
          budgets: [_groceries()],
          spending: [_spend(9000)],
        );

        expect(find.textContaining('Groceries has'), findsNothing);
      });
    });
  });

  group('TransactionEditPanel duplicate action', () {
    testWidgets('Duplicate on a saved transaction calls back', (tester) async {
      var duplicated = false;
      await _pumpPanel(
        tester,
        transaction: _weeklyShop(),
        onDuplicate: () => duplicated = true,
      );

      await tester.tap(find.text('Duplicate'));
      await tester.pump();

      expect(duplicated, isTrue);
    });

    testWidgets('a new transaction offers no Duplicate action', (tester) async {
      await _pumpPanel(
        tester,
        transaction: _weeklyShop(),
        isCreating: true,
        onDuplicate: () {},
      );

      expect(find.text('Duplicate'), findsNothing);
    });
  });
}
