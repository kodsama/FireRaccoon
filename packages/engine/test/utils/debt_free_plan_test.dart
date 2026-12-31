import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

DebtPlanDebt _debt(
  String id, {
  required double balance,
  double monthlyRate = 0,
  double minimumPayment = 0,
}) => DebtPlanDebt(
  id: id,
  balance: balance,
  monthlyRate: monthlyRate,
  minimumPayment: minimumPayment,
);

Transaction _payment({
  required DateTime date,
  required double amount,
  String destinationId = 'loan',
  String type = 'transfer',
}) => Transaction(
  id: '${date.toIso8601String()}-$amount',
  type: type,
  date: date,
  amount: amount,
  description: 'Payment',
  sourceName: 'Checking',
  destinationName: 'Loan',
  destinationId: destinationId,
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  group('planDebtFree', () {
    test('a single debt matches the single-loan payoff', () {
      for (final (balance, rate) in [(98400.0, 0.0045), (12000.0, 0.012)]) {
        final payment = baselinePayment(balance, rate);
        final single = payoff(balance, rate, payment)!;

        final plan = planDebtFree(
          debts: [
            _debt(
              'loan',
              balance: balance,
              monthlyRate: rate,
              minimumPayment: payment,
            ),
          ],
          budget: payment,
          strategy: DebtStrategy.avalanche,
        );

        expect(plan.months, single.months);
        expect(plan.totalInterest, closeTo(single.interest, 0.01));
        expect(plan.payoffMonths, {'loan': single.months});
      }
    });

    test('a single zero-rate debt clears in balance over payment months', () {
      final plan = planDebtFree(
        debts: [_debt('card', balance: 1200, minimumPayment: 100)],
        budget: 100,
        strategy: DebtStrategy.snowball,
      );

      expect(plan.months, 12);
      expect(plan.totalInterest, 0);
    });

    test('money freed by a cleared debt rolls over to the next one', () {
      final plan = planDebtFree(
        debts: [
          _debt('small', balance: 100, minimumPayment: 100),
          _debt('large', balance: 1000, minimumPayment: 10),
        ],
        budget: 110,
        strategy: DebtStrategy.snowball,
      );

      expect(plan.payoffMonths, {'small': 1, 'large': 10});
      expect(plan.months, 10);
    });

    test('avalanche clears the highest rate first, snowball the smallest', () {
      final debts = [
        _debt(
          'small-cheap',
          balance: 800,
          monthlyRate: 0.001,
          minimumPayment: 20,
        ),
        _debt('big-dear', balance: 6000, monthlyRate: 0.03, minimumPayment: 60),
      ];

      final avalanche = planDebtFree(
        debts: debts,
        budget: 400,
        strategy: DebtStrategy.avalanche,
      );
      final snowball = planDebtFree(
        debts: debts,
        budget: 400,
        strategy: DebtStrategy.snowball,
      );

      expect(
        avalanche.payoffMonths['big-dear']!,
        lessThan(snowball.payoffMonths['big-dear']!),
      );
      expect(
        snowball.payoffMonths['small-cheap']!,
        lessThan(avalanche.payoffMonths['small-cheap']!),
      );
    });

    test('avalanche never costs more interest than snowball', () {
      final scenarios = <(List<DebtPlanDebt>, double)>[
        (
          [
            _debt('a', balance: 9000, monthlyRate: 0.002, minimumPayment: 150),
            _debt('b', balance: 1500, monthlyRate: 0.03, minimumPayment: 40),
            _debt('c', balance: 4200, monthlyRate: 0.012, minimumPayment: 90),
          ],
          900,
        ),
        (
          [
            _debt('a', balance: 25000, monthlyRate: 0.004, minimumPayment: 300),
            _debt('b', balance: 3000, monthlyRate: 0.021, minimumPayment: 60),
          ],
          1000,
        ),
        (
          [
            _debt('a', balance: 500, monthlyRate: 0.05, minimumPayment: 25),
            _debt('b', balance: 800, monthlyRate: 0.0, minimumPayment: 20),
            _debt(
              'c',
              balance: 60000,
              monthlyRate: 0.0035,
              minimumPayment: 700,
            ),
          ],
          1500,
        ),
      ];

      for (final (debts, budget) in scenarios) {
        final avalanche = planDebtFree(
          debts: debts,
          budget: budget,
          strategy: DebtStrategy.avalanche,
        );
        final snowball = planDebtFree(
          debts: debts,
          budget: budget,
          strategy: DebtStrategy.snowball,
        );

        expect(avalanche.isDebtFree, isTrue);
        expect(snowball.isDebtFree, isTrue);
        expect(
          avalanche.totalInterest!,
          lessThanOrEqualTo(snowball.totalInterest! + 0.01),
        );
      }
    });

    test('a budget below the minimums reports never without a plan', () {
      final plan = planDebtFree(
        debts: [
          _debt('a', balance: 5000, monthlyRate: 0.01, minimumPayment: 200),
          _debt('b', balance: 900, monthlyRate: 0.02, minimumPayment: 100),
        ],
        budget: 299,
        strategy: DebtStrategy.avalanche,
      );

      expect(plan.months, isNull);
      expect(plan.totalInterest, isNull);
      expect(plan.payoffMonths, {'a': null, 'b': null});
    });

    test('a payment that never beats the interest reports never', () {
      final plan = planDebtFree(
        debts: [
          _debt('loan', balance: 1000, monthlyRate: 0.01, minimumPayment: 10),
        ],
        budget: 10,
        strategy: DebtStrategy.avalanche,
      );

      expect(plan.months, isNull);
      expect(plan.payoffMonths, {'loan': null});
    });

    test('a plan that runs past the cap reports never', () {
      final debt = _debt(
        'loan',
        balance: 1000,
        monthlyRate: 0.01,
        minimumPayment: 10.02,
      );
      final uncapped = planDebtFree(
        debts: [debt],
        budget: 10.02,
        strategy: DebtStrategy.avalanche,
        capMonths: 100000,
      );
      final months = uncapped.months!;
      expect(months, greaterThan(kDebtPlanCapMonths));

      final capped = planDebtFree(
        debts: [debt],
        budget: 10.02,
        strategy: DebtStrategy.avalanche,
      );
      expect(capped.months, isNull);
      expect(capped.payoffMonths, {'loan': null});
    });

    test('a debt inside the cap reads its month, not never', () {
      final plan = planDebtFree(
        debts: [
          _debt('loan', balance: 1200, monthlyRate: 0.005, minimumPayment: 100),
        ],
        budget: 100,
        strategy: DebtStrategy.avalanche,
      );

      expect(plan.months, lessThanOrEqualTo(kDebtPlanCapMonths));
      expect(plan.isDebtFree, isTrue);
    });

    test('debts already at zero are paid in month zero', () {
      final plan = planDebtFree(
        debts: [
          _debt('settled', balance: 0, minimumPayment: 50),
          _debt('open', balance: 300, minimumPayment: 100),
        ],
        budget: 100,
        strategy: DebtStrategy.snowball,
      );

      expect(plan.payoffMonths, {'settled': 0, 'open': 3});
      expect(plan.months, 3);
    });

    test('no open debt is debt free at once', () {
      final plan = planDebtFree(
        debts: [_debt('settled', balance: 0)],
        budget: 0,
        strategy: DebtStrategy.avalanche,
      );

      expect(plan.months, 0);
      expect(plan.totalInterest, 0);
    });
  });

  group('recommendedStrategy', () {
    DebtFreePlan plan(double? interest) => DebtFreePlan(
      months: interest == null ? null : 12,
      totalInterest: interest,
      payoffMonths: const {},
    );

    test('picks the strategy with less interest', () {
      expect(
        recommendedStrategy(avalanche: plan(100), snowball: plan(140)),
        DebtStrategy.avalanche,
      );
      expect(
        recommendedStrategy(avalanche: plan(140), snowball: plan(100)),
        DebtStrategy.snowball,
      );
    });

    test('a tie goes to avalanche', () {
      expect(
        recommendedStrategy(avalanche: plan(100), snowball: plan(100)),
        DebtStrategy.avalanche,
      );
    });

    test('the plan that clears the debts beats one that never does', () {
      expect(
        recommendedStrategy(avalanche: plan(null), snowball: plan(100)),
        DebtStrategy.snowball,
      );
      expect(
        recommendedStrategy(avalanche: plan(100), snowball: plan(null)),
        DebtStrategy.avalanche,
      );
    });

    test('nothing is recommended when neither plan clears the debts', () {
      expect(
        recommendedStrategy(avalanche: plan(null), snowball: plan(null)),
        isNull,
      );
    });
  });

  group('usualMonthlyPayment', () {
    final today = DateTime(2026, 12, 5);

    test('is the median of the last three completed months', () {
      final usual = usualMonthlyPayment(
        transactions: [
          _payment(date: DateTime(2026, 11, 25), amount: 4000),
          _payment(date: DateTime(2026, 10, 25), amount: 4000),
          _payment(date: DateTime(2026, 9, 25), amount: 3500),
        ],
        accountId: 'loan',
        today: today,
      );

      expect(usual, 4000);
    });

    test('a month without a payment counts as zero, not as a gap', () {
      final usual = usualMonthlyPayment(
        transactions: [
          _payment(date: DateTime(2026, 11, 2), amount: 4000),
          _payment(date: DateTime(2026, 9, 28), amount: 4000),
        ],
        accountId: 'loan',
        today: today,
      );

      expect(usual, 4000);
    });

    test('sums several payments inside one month', () {
      final usual = usualMonthlyPayment(
        transactions: [
          _payment(date: DateTime(2026, 11, 1), amount: 2000),
          _payment(date: DateTime(2026, 11, 20), amount: 2000),
          _payment(date: DateTime(2026, 10, 15), amount: 4000),
          _payment(date: DateTime(2026, 9, 15), amount: 4000),
        ],
        accountId: 'loan',
        today: today,
      );

      expect(usual, 4000);
    });

    test(
      'ignores this month, older months, other accounts and non-transfers',
      () {
        final usual = usualMonthlyPayment(
          transactions: [
            _payment(date: DateTime(2026, 12, 3), amount: 9999),
            _payment(date: DateTime(2026, 6, 3), amount: 9999),
            _payment(
              date: DateTime(2026, 11, 3),
              amount: 9999,
              destinationId: 'other',
            ),
            _payment(
              date: DateTime(2026, 11, 3),
              amount: 9999,
              type: 'withdrawal',
            ),
            _payment(date: DateTime(2026, 11, 3), amount: 500),
          ],
          accountId: 'loan',
          today: today,
        );

        expect(usual, 0);
      },
    );

    test('a month boundary belongs to the month it starts', () {
      final usual = usualMonthlyPayment(
        transactions: [
          _payment(date: DateTime(2026, 11, 1), amount: 100),
          _payment(date: DateTime(2026, 10, 31, 23, 59), amount: 200),
        ],
        accountId: 'loan',
        today: today,
      );

      expect(usual, 100);
    });
  });

  group('minimumPaymentFor', () {
    test('uses the usual payment when there is one', () {
      expect(
        minimumPaymentFor(
          usualPayment: 4000,
          balance: 98400,
          monthlyRate: 0.0045,
        ),
        4000,
      );
    });

    test('falls back to the ten year payment without history', () {
      expect(
        minimumPaymentFor(usualPayment: 0, balance: 98400, monthlyRate: 0.0045),
        baselinePayment(98400, 0.0045),
      );
    });
  });

  test('a payment split into interest and principal counts its own lines', () {
    Transaction paid(DateTime date) {
      final line = _payment(date: date, amount: 60);
      return line.copyWith(
        destinationId: 'savings',
        splits: [
          line.copyWith(destinationId: 'savings', amount: 40),
          line,
          line.copyWith(amount: 15),
        ],
      );
    }

    expect(
      usualMonthlyPayment(
        transactions: [
          for (var month = 1; month <= 6; month++)
            paid(DateTime(2026, month, 5)),
        ],
        accountId: 'loan',
        today: DateTime(2026, 7, 10),
      ),
      75,
    );
  });
}
