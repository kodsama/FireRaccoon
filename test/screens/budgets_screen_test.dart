import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon/providers/undo_history_provider.dart';
import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/providers/view_mode_provider.dart';
import 'package:fireraccoon/screens/budgets_screen.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';
import '../helpers/test_data.dart';

void main() {
  setUp(allowDialogLayoutOverflow);

  testWidgets('BudgetsScreen renders budget list', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(child: const BudgetsScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Budgets'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);
    expect(find.text('New Budget'), findsOneWidget);
  });

  testWidgets('a budget Firefly gave no currency shows the ledger one', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    // Firefly leaves a budget's auto-budget currency unset unless somebody
    // chose one, and the model used to fall back to the euro, so every figure
    // on this screen read as euro while the amounts were in krona.
    final fake = FakeFireflyService(
      budgets: [
        Budget(
          id: '1',
          name: 'Housing',
          active: true,
          spent: 16880,
          autoBudgetAmount: 20000,
        ),
      ],
      primaryCurrency: const FireflyCurrency(
        id: '2',
        code: 'SEK',
        name: 'Swedish krona',
        symbol: 'kr',
      ),
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('kr'), findsWidgets);
    expect(find.textContaining('\u20ac'), findsNothing);
  });

  testWidgets('summary shows the used total and what is left per day', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      budgets: [
        Budget(
          id: '1',
          name: 'Housing',
          active: true,
          spent: 16880,
          autoBudgetAmount: 20000,
        ),
      ],
      primaryCurrency: const FireflyCurrency(
        id: '2',
        code: 'SEK',
        name: 'Swedish krona',
        symbol: 'kr',
      ),
    );

    await withClock(Clock.fixed(DateTime(2026, 12, 5, 12)), () async {
      await tester.pumpWidget(
        await buildScreenTestApp(
          child: const BudgetsScreen(),
          fireflyService: fake,
        ),
      );
      await tester.pumpAndSettle();
    });

    expect(find.textContaining('Used so far'), findsOneWidget);
    expect(find.textContaining('20,000.00'), findsWidgets);
    expect(find.textContaining('a day across every budget'), findsOneWidget);
  });

  testWidgets('budgets wait for their period figures before showing', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final fake = _SlowBudgetTransactions();

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        fireflyService: fake,
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    // Drawn early, every card read as on track and then changed.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Food'), findsNothing);

    fake.release.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Food'), findsWidgets);
  });

  testWidgets('BudgetsScreen has no period menu of its own', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(child: const BudgetsScreen()),
    );
    await tester.pumpAndSettle();

    // The period is the shared one, chosen in the header.
    expect(find.byTooltip('View period'), findsNothing);
  });

  testWidgets('BudgetsScreen shows expanded budget transactions', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      budgets: sampleBudgets,
      budgetTransactions: {'1': sampleTransactions},
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        initialLocation: '/?budget=Food',
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Salary'), findsWidgets);
  });

  testWidgets('BudgetsScreen creates a budget from the dialog', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final fake = FakeFireflyService(budgets: sampleBudgets);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        fireflyService: fake,
      ),
    );
    await settleIgnoringOverflow(tester);
    await tester.tap(find.text('New Budget'));
    await settleIgnoringOverflow(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'Travel');
    await tester.enterText(fields.last, '300');
    await tester.pump();

    await tapDialogPrimaryAction(tester, label: 'Create');

    expect(find.text('Budget created.'), findsOneWidget);
  });

  testWidgets('BudgetsScreen deletes budget after confirmation', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = DeletingFakeFireflyService(budgets: sampleBudgets);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();

    expect(find.text('Delete Budget'), findsOneWidget);
    await confirmDialogWithChallenge(tester);

    expect(fake.deletedBudgetIds, contains('1'));
  });

  testWidgets('leaving while a delete runs still records its undo', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);
    final gate = Completer<void>();
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: ValueListenableBuilder(
          valueListenable: shown,
          builder: (_, value, _) =>
              value ? const BudgetsScreen() : const Text('Elsewhere'),
        ),
        fireflyService: DeletingFakeFireflyService(
          budgets: sampleBudgets,
          gate: gate.future,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete').first);
    await tester.pumpAndSettle();
    await confirmDialogWithChallenge(tester);

    shown.value = false;
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.text('Elsewhere')),
    );
    expect(
      container.read(undoHistoryProvider).entries.map((e) => e.type),
      contains(UndoActionType.budgetDelete),
    );
  });

  testWidgets('BudgetsScreen expands budget on tap', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = FakeFireflyService(
      budgets: sampleBudgets,
      budgetTransactions: {'1': sampleTransactions},
    );

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Food').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Salary'), findsWidgets);
  });

  testWidgets('BudgetsScreen edits budget amount', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final fake = UpdatingFakeFireflyService(budgets: sampleBudgets);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        fireflyService: fake,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, '500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(fake.updatedBudgets.single.input.autoBudgetAmount, 500);
  });

  testWidgets('BudgetsScreen renders compact view', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        viewMode: ViewMode.compact,
      ),
    );
    await tester.pumpAndSettle();

    // The budget row and its name in the year grid below it.
    expect(find.text('Food'), findsNWidgets(2));
    expect(find.byType(ListView), findsWidgets);
  });

  testWidgets('BudgetsScreen shows over-budget status', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final overBudget = [
      Budget(
        id: '2',
        name: 'Travel',
        active: true,
        spent: 500,
        autoBudgetAmount: 300,
        autoBudgetPeriod: AutoBudgetPeriod.monthly,
        currencySymbol: '€',
        currencyCode: 'EUR',
      ),
    ];
    final overBudgetTransactions = [
      Transaction(
        id: '10',
        type: 'withdrawal',
        date: sampleDayInCurrentMonth(8),
        amount: 500,
        description: 'Trip',
        sourceName: 'Checking',
        destinationName: 'Airline',
        categoryName: 'Travel',
        currencySymbol: '€',
        currencyCode: 'EUR',
        budgetId: '2',
      ),
    ];

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetsScreen(),
        fireflyService: FakeFireflyService(
          budgets: overBudget,
          budgetTransactions: {'2': overBudgetTransactions},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Over budget'), findsOneWidget);
  });
}

class DeletingFakeFireflyService extends FakeFireflyService {
  DeletingFakeFireflyService({required super.budgets, this.gate});

  /// Holds the answer back until it completes.
  final Future<void>? gate;

  final deletedBudgetIds = <String>[];

  @override
  Future<void> deleteBudget(String budgetId) async {
    deletedBudgetIds.add(budgetId);
    await gate;
  }
}

class UpdatingFakeFireflyService extends FakeFireflyService {
  UpdatingFakeFireflyService({required super.budgets});

  final updatedBudgets = <({String id, BudgetInput input})>[];

  @override
  Future<Budget> updateBudget(String budgetId, BudgetInput input) async {
    updatedBudgets.add((id: budgetId, input: input));
    return super.updateBudget(budgetId, input);
  }
}

/// Holds back the per-budget transactions the period figures are built from.
class _SlowBudgetTransactions extends FakeFireflyService {
  _SlowBudgetTransactions() : super(budgets: sampleBudgets);

  final release = Completer<void>();

  @override
  Future<List<Transaction>> getBudgetTransactions(
    String budgetId, {
    DateTime? start,
    DateTime? end,
  }) async {
    await release.future;
    return super.getBudgetTransactions(budgetId, start: start, end: end);
  }
}
