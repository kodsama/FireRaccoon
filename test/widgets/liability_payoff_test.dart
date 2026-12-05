import 'package:fireraccoon/widgets/liability_payoff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('zero interest takes balance over payment months', () {
    final p = payoff(1200, 0, 100)!;
    expect(p.months, 12);
    expect(p.interest, 0);
    expect(p.balances, [1200, 0]);
  });

  test('interest accrues before the payment comes off', () {
    final p = payoff(1000, 0.01, 600)!;
    // 1010 - 600 = 410, 414.1 - 600 < 0
    expect(p.months, 2);
    expect(p.interest, closeTo(10 + 4.1, 1e-9));
  });

  test('payment that only covers interest never pays off', () {
    expect(payoff(1000, 0.01, 10), isNull);
    expect(payoff(1000, 0.01, 5), isNull);
  });

  test('guards: nothing owed or nothing paid', () {
    expect(payoff(0, 0.01, 10), isNull);
    expect(payoff(100, 0.01, 0), isNull);
  });

  test('runaway schedule gives up', () {
    expect(payoff(1e9, 0.001, 1e6 * 1.0001), isNull);
  });

  test('extra payment finishes sooner and costs less interest', () {
    const rate = 0.015 / 12;
    final base = baselinePayment(98400, rate);
    final slow = payoff(98400, rate, base)!;
    final fast = payoff(98400, rate, base + 500)!;
    expect(slow.months, closeTo(120, 1));
    expect(fast.months, lessThan(slow.months));
    expect(fast.interest, lessThan(slow.interest));
    expect(slow.balances.first, 98400);
    expect(slow.balances.last, 0);
  });

  test('baseline payment', () {
    expect(baselinePayment(1200, 0), 10);
    expect(baselinePayment(0, 0.01), 0);
  });

  test('monthly rate follows the period', () {
    expect(monthlyRate(12, 'yearly'), closeTo(0.01, 1e-12));
    expect(monthlyRate(12, null), closeTo(0.01, 1e-12));
    expect(monthlyRate(1, 'monthly'), closeTo(0.01, 1e-12));
    expect(monthlyRate(3, 'quarterly'), closeTo(0.01, 1e-12));
    expect(monthlyRate(6, 'half-year'), closeTo(0.01, 1e-12));
    expect(monthlyRate(12 / 365, 'daily'), closeTo(0.01, 1e-12));
  });
}
