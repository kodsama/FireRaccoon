import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

final _reference = DateTime(2026, 1, 15);

ScenarioBaseline _flatBaseline({
  double netWorth = 1000,
  double main = 500,
  Map<String, ExistingLoan> loans = const {},
}) => ScenarioBaseline(
  reference: _reference,
  netWorth: List.filled(scenarioMaxMonths + 1, netWorth),
  mainAccounts: List.filled(scenarioMaxMonths + 1, main),
  loans: loans,
);

LongTermScenario _scenario(List<ScenarioChange> changes) =>
    LongTermScenario(id: 's', name: 'Test', changes: changes);

void main() {
  group('annuityPayment', () {
    test('matches the standard level payment at a monthly rate', () {
      expect(
        LongTermScenarioService.annuityPayment(10000, 0.01, 12),
        closeTo(888.487, 0.001),
      );
    });

    test('splits a zero-rate loan evenly', () {
      expect(LongTermScenarioService.annuityPayment(1200, 0, 12), 100);
    });

    test('asks for the whole balance once the term has run out', () {
      expect(LongTermScenarioService.annuityPayment(800, 0.01, 0), 800);
    });

    test('is nothing for nothing owed', () {
      expect(LongTermScenarioService.annuityPayment(0, 0.01, 12), 0);
    });
  });

  group('recurring changes', () {
    test('income from a month adds to cash from that month for its length', () {
      final series = LongTermScenarioService.project(
        _scenario([
          RecurringChange(
            kind: RecurringKind.income,
            from: DateTime(2026, 3, 1),
            amountPerMonth: 500,
            months: 3,
          ),
        ]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts[1], 500);
      expect(series.mainAccounts[2], 1000);
      expect(series.mainAccounts[3], 1500);
      expect(series.mainAccounts[4], 2000);
      expect(series.mainAccounts[12], 2000);
    });

    test('a negative income change is a cut, open ended when no length', () {
      final series = LongTermScenarioService.project(
        _scenario([
          RecurringChange(
            kind: RecurringKind.income,
            from: DateTime(2026, 2, 1),
            amountPerMonth: -400,
          ),
        ]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts[1], 100);
      expect(series.mainAccounts[12], 500 - 400 * 12);
    });

    test('spending takes money away for each month it runs', () {
      final series = LongTermScenarioService.project(
        _scenario([
          RecurringChange(
            kind: RecurringKind.spending,
            from: DateTime(2026, 1, 1),
            amountPerMonth: 200,
            months: 2,
          ),
        ]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts[1], 300);
      expect(series.mainAccounts[2], 100);
      expect(series.mainAccounts[3], 100);
    });

    test('a start in the current or an earlier month begins next month', () {
      final series = LongTermScenarioService.project(
        _scenario([
          RecurringChange(
            kind: RecurringKind.income,
            from: DateTime(2025, 6, 1),
            amountPerMonth: 100,
            months: 2,
          ),
        ]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts[0], 500);
      expect(series.mainAccounts[1], 600);
      expect(series.mainAccounts[2], 700);
      expect(series.mainAccounts[3], 700);
    });
  });

  group('one-off changes', () {
    test('a down payment lands in its month and stays in the balance', () {
      final series = LongTermScenarioService.project(
        _scenario([OneOffChange(date: DateTime(2026, 4, 10), amount: -10000)]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts[2], 500);
      expect(series.mainAccounts[3], -9500);
      expect(series.netWorth[3], 1000 - 10000);
      expect(series.mainAccounts[12], -9500);
    });

    test('a date later this month lands at the end of this month', () {
      final series = LongTermScenarioService.project(
        _scenario([OneOffChange(date: DateTime(2026, 1, 20), amount: 300)]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts[1], 800);
    });

    test('a date today or before is already in the balance and is ignored', () {
      final series = LongTermScenarioService.project(
        _scenario([
          OneOffChange(date: DateTime(2026, 1, 15), amount: -999),
          OneOffChange(date: DateTime(2025, 12, 31), amount: -999),
        ]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts.every((v) => v == 500), isTrue);
    });
  });

  group('new loan', () {
    test(
      'at zero rate the principal and its repayments cancel in net worth',
      () {
        final series = LongTermScenarioService.project(
          _scenario([
            NewLoanChange(
              start: DateTime(2026, 2, 1),
              principal: 12000,
              annualRatePercent: 0,
              termMonths: 12,
            ),
          ]),
          _flatBaseline(),
          years: 1,
        );

        expect(series.mainAccounts[1], 500 + 12000 - 1000);
        expect(series.mainAccounts[12], 500);
        for (var m = 0; m <= 12; m++) {
          expect(series.netWorth[m], closeTo(1000, 1e-6), reason: 'month $m');
        }
      },
    );

    test('at a rate net worth falls by the interest each month', () {
      final payment = LongTermScenarioService.annuityPayment(12000, 0.01, 12);
      final series = LongTermScenarioService.project(
        _scenario([
          NewLoanChange(
            start: DateTime(2026, 2, 1),
            principal: 12000,
            annualRatePercent: 12,
            termMonths: 12,
          ),
        ]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.netWorth[1], closeTo(1000 - 120, 1e-6));
      expect(series.netWorth[12], closeTo(1000 + 12000 - 12 * payment, 1e-6));
      expect(series.netWorth[12], lessThan(1000));
    });

    test('a loan starting today or before is ignored', () {
      final series = LongTermScenarioService.project(
        _scenario([
          NewLoanChange(
            start: DateTime(2026, 1, 1),
            principal: 5000,
            annualRatePercent: 5,
            termMonths: 24,
          ),
        ]),
        _flatBaseline(),
        years: 1,
      );

      expect(series.mainAccounts.every((v) => v == 500), isTrue);
    });
  });

  group('loan rate change', () {
    final loans = {
      'loan': const ExistingLoan(owed: 100000, annualRatePercent: 6),
    };

    test('a lower rate from next month cuts the payment and the cash out', () {
      final oldPayment = LongTermScenarioService.annuityPayment(
        100000,
        0.005,
        120,
      );
      final newPayment = LongTermScenarioService.annuityPayment(
        100000,
        0.0025,
        120,
      );
      final series = LongTermScenarioService.project(
        _scenario([
          LoanRateChange(
            accountId: 'loan',
            from: DateTime(2026, 2, 1),
            annualRatePercent: 3,
          ),
        ]),
        _flatBaseline(loans: loans),
        years: 10,
      );

      expect(
        series.mainAccounts[1] - 500,
        closeTo(oldPayment - newPayment, 1e-6),
      );
      expect(
        series.netWorth[120] - 1000,
        closeTo(120 * (oldPayment - newPayment), 1),
      );
    });

    test('the same rate as today changes nothing', () {
      final series = LongTermScenarioService.project(
        _scenario([
          LoanRateChange(
            accountId: 'loan',
            from: DateTime(2026, 2, 1),
            annualRatePercent: 6,
          ),
        ]),
        _flatBaseline(loans: loans),
        years: 1,
      );

      for (var m = 0; m <= 12; m++) {
        expect(series.netWorth[m], closeTo(1000, 1e-6), reason: 'month $m');
        expect(series.mainAccounts[m], closeTo(500, 1e-6), reason: 'month $m');
      }
    });

    test('an account without a loan in the baseline is ignored', () {
      final series = LongTermScenarioService.project(
        _scenario([
          LoanRateChange(
            accountId: 'missing',
            from: DateTime(2026, 2, 1),
            annualRatePercent: 1,
          ),
        ]),
        _flatBaseline(loans: loans),
        years: 1,
      );

      expect(series.netWorth.every((v) => v == 1000), isTrue);
    });

    test('a change from beyond the horizon has no effect', () {
      final series = LongTermScenarioService.project(
        _scenario([
          LoanRateChange(
            accountId: 'loan',
            from: DateTime(2028, 1, 1),
            annualRatePercent: 1,
          ),
        ]),
        _flatBaseline(loans: loans),
        years: 1,
      );

      expect(series.netWorth.every((v) => v == 1000), isTrue);
    });
  });

  group('ordering', () {
    test('the order changes are listed in does not change the result', () {
      final income = RecurringChange(
        kind: RecurringKind.income,
        from: DateTime(2026, 3, 1),
        amountPerMonth: 700,
        months: 4,
      );
      final downPayment = OneOffChange(
        date: DateTime(2026, 4, 10),
        amount: -9000,
      );
      final loan = NewLoanChange(
        start: DateTime(2026, 5, 1),
        principal: 4000,
        annualRatePercent: 4,
        termMonths: 24,
      );

      final forward = LongTermScenarioService.project(
        _scenario([income, downPayment, loan]),
        _flatBaseline(),
        years: 2,
      );
      final reversed = LongTermScenarioService.project(
        _scenario([loan, downPayment, income]),
        _flatBaseline(),
        years: 2,
      );

      for (var m = 0; m <= 24; m++) {
        expect(
          reversed.mainAccounts[m],
          closeTo(forward.mainAccounts[m], 1e-6),
        );
      }
      for (var m = 0; m <= 24; m++) {
        expect(reversed.netWorth[m], closeTo(forward.netWorth[m], 1e-6));
      }
    });

    test('an empty scenario is the baseline', () {
      final series = LongTermScenarioService.project(
        _scenario(const []),
        _flatBaseline(),
        years: 3,
      );

      expect(series.netWorth.length, 37);
      expect(series.netWorth.every((v) => v == 1000), isTrue);
      expect(series.mainAccounts.every((v) => v == 500), isTrue);
    });

    test('years outside one to ten are refused', () {
      expect(
        () => LongTermScenarioService.project(
          _scenario(const []),
          _flatBaseline(),
          years: 0,
        ),
        throwsRangeError,
      );
      expect(
        () => LongTermScenarioService.project(
          _scenario(const []),
          _flatBaseline(),
          years: 11,
        ),
        throwsRangeError,
      );
    });
  });

  group('compare', () {
    test(
      'reports end net worth, lowest main balance and months under cushion',
      () {
        final comparison = LongTermScenarioService.compare(
          const ScenarioSeries(
            netWorth: [1, 2, 3, 9],
            mainAccounts: [500, 400, 300, 450],
          ),
          cushion: 350,
        );

        expect(comparison.endNetWorth, 9);
        expect(comparison.lowestMainAccounts, 300);
        expect(comparison.monthsBelowCushion, 1);
      },
    );

    test('the starting balance is not counted as a month under cushion', () {
      final comparison = LongTermScenarioService.compare(
        const ScenarioSeries(netWorth: [1, 1], mainAccounts: [100, 500]),
        cushion: 200,
      );

      expect(comparison.lowestMainAccounts, 100);
      expect(comparison.monthsBelowCushion, 0);
    });

    test('no cushion means no month count', () {
      final comparison = LongTermScenarioService.compare(
        const ScenarioSeries(netWorth: [1], mainAccounts: [1]),
      );

      expect(comparison.monthsBelowCushion, isNull);
    });
  });

  group('ExistingLoan', () {
    Account account({
      String type = 'liability',
      double balance = -5000,
      double? interest,
      String? period,
    }) => Account(
      id: 'a',
      name: 'Loan',
      type: type,
      role: 'defaultAsset',
      currentBalance: balance,
      currencySymbol: 'kr',
      currencyCode: 'SEK',
      interest: interest,
      interestPeriod: period,
    );

    test('reads what is owed and its rate in a yearly figure', () {
      final loan = ExistingLoan.fromAccount(
        account(interest: 0.5, period: 'monthly'),
      );

      expect(loan!.owed, 5000);
      expect(loan.annualRatePercent, closeTo(6, 1e-9));
    });

    test('is absent for assets and for liabilities not in debt', () {
      expect(ExistingLoan.fromAccount(account(type: 'asset')), isNull);
      expect(ExistingLoan.fromAccount(account(balance: 200)), isNull);
    });

    test('converts every quoted period to a yearly rate', () {
      expect(yearlyRatePercent(1, 'daily'), 365);
      expect(yearlyRatePercent(1, 'monthly'), 12);
      expect(yearlyRatePercent(1, 'quarterly'), 4);
      expect(yearlyRatePercent(1, 'half-year'), 2);
      expect(yearlyRatePercent(1, 'yearly'), 1);
      expect(yearlyRatePercent(1, null), 1);
    });
  });

  group('ScenarioBaseline.fromPrognosis', () {
    AccountPrognosis prognosis({
      required String id,
      required String type,
      required double expected,
    }) => AccountPrognosis(
      accountId: id,
      accountName: id,
      accountType: type,
      currencySymbol: 'kr',
      currentBalance: expected,
      endOfMonth: PrognosisBalanceSnapshot(
        expected: expected,
        pessimistic: expected,
        optimistic: expected,
      ),
      endOfNextMonth: PrognosisBalanceSnapshot(
        expected: expected,
        pessimistic: expected,
        optimistic: expected,
      ),
      milestones: const {},
      showWarning: false,
      events: const [],
      timeline: [
        PrognosisBalancePoint(
          date: DateTime(2026, 1, 1),
          expected: expected,
          pessimistic: expected,
          optimistic: expected,
        ),
      ],
    );

    test(
      'nets assets against loans and counts only the picked main accounts',
      () {
        final result = AccountPrognosisResult(
          reference: _reference,
          endOfThisMonth: DateTime(2026, 1, 31),
          endOfNextMonth: DateTime(2026, 2, 28),
          horizonEnd: DateTime(2036, 1, 31),
          horizon: PrognosisHorizon.tenYears,
          accounts: [
            prognosis(id: 'main', type: 'asset', expected: 500),
            prognosis(id: 'savings', type: 'asset', expected: 3000),
            prognosis(id: 'loan', type: 'liability', expected: -2000),
          ],
        );
        final baseline = ScenarioBaseline.fromPrognosis(
          prognosis: result,
          accounts: [
            Account(
              id: 'loan',
              name: 'Loan',
              type: 'liability',
              role: 'defaultAsset',
              currentBalance: -2000,
              currencySymbol: 'kr',
              currencyCode: 'SEK',
              interest: 3,
              interestPeriod: 'yearly',
            ),
          ],
          mainAccountIds: {'main'},
          reference: _reference,
        );

        expect(baseline.netWorth.length, scenarioMaxMonths + 1);
        expect(baseline.netWorth.first, 500 + 3000 - 2000);
        expect(baseline.netWorth.last, 1500);
        expect(baseline.mainAccounts.every((v) => v == 500), isTrue);
        expect(baseline.loans['loan']!.owed, 2000);
        expect(baseline.loans['loan']!.annualRatePercent, 3);
      },
    );
  });
}
