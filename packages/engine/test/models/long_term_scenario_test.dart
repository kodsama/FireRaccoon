import 'dart:convert';

import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  group('LongTermScenario JSON', () {
    test('every change kind survives a round trip through JSON text', () {
      final scenario = LongTermScenario(
        id: 'parental',
        name: 'Parental leave',
        changes: [
          RecurringChange(
            kind: RecurringKind.income,
            from: DateTime(2027, 3, 1),
            amountPerMonth: -4000,
            months: 6,
          ),
          RecurringChange(
            kind: RecurringKind.spending,
            from: DateTime(2026, 12, 1),
            amountPerMonth: 1200,
          ),
          OneOffChange(date: DateTime(2028, 5, 20), amount: -150000),
          NewLoanChange(
            start: DateTime(2028, 6, 1),
            principal: 2000000,
            annualRatePercent: 3.25,
            termMonths: 360,
          ),
          LoanRateChange(
            accountId: '42',
            from: DateTime(2027, 1, 1),
            annualRatePercent: 2.5,
          ),
        ],
      );

      final decoded = LongTermScenario.fromJson(
        jsonDecode(jsonEncode(scenario.toJson())) as Map<String, dynamic>,
      );

      expect(decoded.id, 'parental');
      expect(decoded.name, 'Parental leave');
      expect(decoded.changes.length, 5);
      final income = decoded.changes[0] as RecurringChange;
      expect(income.kind, RecurringKind.income);
      expect(income.from, DateTime(2027, 3, 1));
      expect(income.amountPerMonth, -4000);
      expect(income.months, 6);
      final spending = decoded.changes[1] as RecurringChange;
      expect(spending.kind, RecurringKind.spending);
      expect(spending.months, isNull);
      final oneOff = decoded.changes[2] as OneOffChange;
      expect(oneOff.date, DateTime(2028, 5, 20));
      expect(oneOff.amount, -150000);
      final loan = decoded.changes[3] as NewLoanChange;
      expect(loan.principal, 2000000);
      expect(loan.annualRatePercent, 3.25);
      expect(loan.termMonths, 360);
      final rate = decoded.changes[4] as LoanRateChange;
      expect(rate.accountId, '42');
      expect(rate.annualRatePercent, 2.5);
    });

    test('an unknown change kind is refused rather than skipped', () {
      expect(
        () => ScenarioChange.fromJson({'kind': 'windfall'}),
        throwsFormatException,
      );
    });

    test('copyWith keeps the id and replaces what is given', () {
      const scenario = LongTermScenario(id: 'a', name: 'Old');
      final renamed = scenario.copyWith(name: 'New');

      expect(renamed.id, 'a');
      expect(renamed.name, 'New');
      expect(renamed.changes, isEmpty);
    });
  });
}
