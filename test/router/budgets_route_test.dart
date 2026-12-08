import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/router/budgets_route.dart';

void main() {
  test('location encodes the expanded budget only', () {
    expect(BudgetsRoute.location(), '/budgets');
    expect(BudgetsRoute.location(budget: 'Food'), '/budgets?budget=Food');
  });

  test('budgetFromUri reads the expanded budget', () {
    expect(
      BudgetsRoute.budgetFromUri(Uri.parse('/budgets?budget=Food')),
      'Food',
    );
    expect(BudgetsRoute.budgetFromUri(Uri.parse('/budgets')), isNull);
  });
}
