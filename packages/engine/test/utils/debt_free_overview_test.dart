import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Account _loan(
  String id, {
  required double balance,
  double? interest,
  bool active = true,
}) => Account(
  id: id,
  name: id,
  type: 'liability',
  role: 'loan',
  currentBalance: -balance,
  currencySymbol: '€',
  currencyCode: 'EUR',
  active: active,
  interest: interest,
  interestPeriod: 'yearly',
);

void main() {
  test('only active loans that still owe money join the plan', () {
    final open = debtPlanAccounts([
      _loan('card', balance: 500),
      _loan('paid', balance: 0),
      _loan('closed', balance: 300, active: false),
    ]);

    expect(open.map((a) => a.id), ['card']);
  });

  test('the suggested budget covers every minimum payment', () {
    final debts = [
      debtPlanDebt(_loan('a', balance: 1000, interest: 12), usualPayment: 0),
      debtPlanDebt(_loan('b', balance: 500, interest: 6), usualPayment: 40),
    ];

    final overview = debtFreeOverview(debts: debts);

    expect(overview.minimums, closeTo(debts[0].minimumPayment + 40, 1e-9));
    expect(overview.suggestedBudget, overview.minimums.ceil());
    expect(overview.budget, overview.suggestedBudget);
    expect(overview.avalanche.isDebtFree, isTrue);
  });

  test('a budget below the minimums never clears the debts', () {
    final debts = [
      debtPlanDebt(_loan('a', balance: 1000, interest: 12), usualPayment: 100),
    ];

    final overview = debtFreeOverview(debts: debts, budget: 50);

    expect(overview.budget, 50);
    expect(overview.avalanche.isDebtFree, isFalse);
    expect(overview.recommended, isNull);
  });

  test('a debt with no rate leaves one plan and no recommendation', () {
    final overview = debtFreeOverview(
      debts: [
        debtPlanDebt(_loan('a', balance: 1000, interest: 12), usualPayment: 50),
        debtPlanDebt(_loan('b', balance: 500), usualPayment: 40),
      ],
    );

    expect(overview.unratedIds, ['b']);
    expect(overview.compares, isFalse);
    expect(overview.recommended, isNull);
  });

  test('strategies that tie are not compared', () {
    final overview = debtFreeOverview(
      debts: [
        debtPlanDebt(_loan('a', balance: 1000, interest: 12), usualPayment: 50),
      ],
    );

    expect(overview.unratedIds, isEmpty);
    expect(overview.compares, isFalse);
    expect(overview.recommended, isNull);
  });

  test('rated debts that differ get a recommendation', () {
    final overview = debtFreeOverview(
      debts: [
        debtPlanDebt(
          _loan('a', balance: 5000, interest: 20),
          usualPayment: 100,
        ),
        debtPlanDebt(_loan('b', balance: 300, interest: 2), usualPayment: 30),
      ],
      budget: 300,
    );

    expect(overview.compares, isTrue);
    expect(overview.recommended, DebtStrategy.avalanche);
  });

  test('a loan with no rate plans at no interest', () {
    final debt = debtPlanDebt(_loan('a', balance: 1200), usualPayment: 0);

    expect(debt.monthlyRate, 0);
    expect(debt.minimumPayment, closeTo(1200 / 120, 1e-9));
  });

  test('steady payoff clears the balance in the ten-year term', () {
    final payoff = steadyPayoff(10000, monthlyRate(12, 'yearly'));

    expect(payoff, isNotNull);
    expect(payoff!.months, inInclusiveRange(119, 121));
    expect(payoff.balances.last, 0);
  });
}
