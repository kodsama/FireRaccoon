import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fireraccoon/widgets/budget_suggestions_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/dialog_test_helpers.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/screen_test_app.dart';

Budget _monthly(String id, String name, double limit) {
  return Budget(
    id: id,
    name: name,
    active: true,
    spent: 0,
    autoBudgetAmount: limit,
    autoBudgetType: AutoBudgetType.reset,
    autoBudgetPeriod: AutoBudgetPeriod.monthly,
  );
}

/// Every window reports the same spend per budget, so the figures do not
/// depend on which months the test clock lands in.
class _RecordingService extends FakeFireflyService {
  _RecordingService({required super.budgets, required this.spentById});

  final Map<String, double> spentById;
  final updates = <(String, BudgetInput)>[];

  @override
  Future<List<Budget>> getBudgets({DateTime? start, DateTime? end}) async {
    return [
      for (final budget in budgets)
        Budget(
          id: budget.id,
          name: budget.name,
          active: budget.active,
          spent: spentById[budget.id] ?? 0,
          autoBudgetAmount: budget.autoBudgetAmount,
          autoBudgetType: budget.autoBudgetType,
          autoBudgetPeriod: budget.autoBudgetPeriod,
        ),
    ];
  }

  @override
  Future<Budget> updateBudget(String budgetId, BudgetInput input) {
    updates.add((budgetId, input));
    return super.updateBudget(budgetId, input);
  }
}

_RecordingService _service() {
  return _RecordingService(
    budgets: [
      _monthly('eat', 'Eating out', 2500),
      _monthly('hea', 'Health', 800),
      _monthly('gro', 'Groceries', 7500),
    ],
    spentById: {'eat': 2800, 'hea': 400, 'gro': 6000},
  );
}

Finder _cardButton(String suggestionId, Type type) {
  return find.descendant(
    of: find.byKey(ValueKey(suggestionId)),
    matching: find.byType(type),
  );
}

void main() {
  setUp(allowDialogLayoutOverflow);

  testWidgets('shows a card only for budgets the rules flag', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetSuggestionsSection(),
        fireflyService: _service(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Worth a decision'), findsOneWidget);
    expect(find.byKey(const ValueKey('eat:raiseLimit:2800.0')), findsOneWidget);
    expect(find.byKey(const ValueKey('hea:lowerLimit:500.0')), findsOneWidget);
    expect(find.text('Groceries'), findsNothing);
  });

  testWidgets('renders nothing when no budget is flagged', (tester) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final service = _RecordingService(
      budgets: [_monthly('gro', 'Groceries', 7500)],
      spentById: {'gro': 6000},
    );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetSuggestionsSection(),
        fireflyService: service,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Worth a decision'), findsNothing);
  });

  testWidgets('accepting a raise sets the budget limit through the service', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final service = _service();
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetSuggestionsSection(),
        fireflyService: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(_cardButton('eat:raiseLimit:2800.0', ElevatedButton));
    await tester.pumpAndSettle();

    expect(service.updates, hasLength(1));
    final (id, input) = service.updates.single;
    expect(id, 'eat');
    expect(input.name, 'Eating out');
    expect(input.autoBudgetAmount, 2800);
    expect(input.autoBudgetPeriod, AutoBudgetPeriod.monthly);
  });

  testWidgets('accepting a cut sets the lower limit through the service', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final service = _service();
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetSuggestionsSection(),
        fireflyService: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(_cardButton('hea:lowerLimit:500.0', ElevatedButton));
    await tester.pumpAndSettle();

    expect(service.updates, hasLength(1));
    expect(service.updates.single.$1, 'hea');
    expect(service.updates.single.$2.autoBudgetAmount, 500);
  });

  testWidgets('leave it hides the card and remembers the choice', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final service = _service();
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetSuggestionsSection(),
        fireflyService: service,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(_cardButton('hea:lowerLimit:500.0', TextButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('hea:lowerLimit:500.0')), findsNothing);
    expect(find.byKey(const ValueKey('eat:raiseLimit:2800.0')), findsOneWidget);
    expect(service.updates, isEmpty);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('dismissedBudgetSuggestions'), [
      'hea:lowerLimit:500.0',
    ]);
  });

  testWidgets('a dismissed suggestion stays hidden while its amount holds', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetSuggestionsSection(),
        fireflyService: _service(),
        prefsValues: const {
          'isRaccoonMode': false,
          'dismissedBudgetSuggestions': ['eat:raiseLimit:2800.0'],
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('eat:raiseLimit:2800.0')), findsNothing);
    expect(find.byKey(const ValueKey('hea:lowerLimit:500.0')), findsOneWidget);
  });

  testWidgets('a dismissed suggestion reappears when its amount changes', (
    tester,
  ) async {
    configureLargeScreen(tester);
    addTearDown(tester.view.resetPhysicalSize);

    final service = _RecordingService(
      budgets: [_monthly('eat', 'Eating out', 2500)],
      spentById: {'eat': 2900},
    );
    await tester.pumpWidget(
      await buildScreenTestApp(
        child: const BudgetSuggestionsSection(),
        fireflyService: service,
        prefsValues: const {
          'isRaccoonMode': false,
          'dismissedBudgetSuggestions': ['eat:raiseLimit:2800.0'],
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('eat:raiseLimit:2900.0')), findsOneWidget);
    expect(find.byKey(const ValueKey('eat:raiseLimit:2800.0')), findsNothing);
  });
}
