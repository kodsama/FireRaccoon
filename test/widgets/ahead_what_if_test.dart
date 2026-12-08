import 'package:fireraccoon/models/account_prognosis.dart';
import 'package:fireraccoon/widgets/ahead_what_if.dart';
import 'package:flutter_test/flutter_test.dart';

PrognosisBalancePoint _p(DateTime d, double v) => PrognosisBalancePoint(
  date: d,
  expected: v,
  pessimistic: v - 10,
  optimistic: v + 10,
);

void main() {
  final today = DateTime(2026, 12, 4);
  final line = [
    _p(DateTime(2026, 12, 4), 1000),
    _p(DateTime(2026, 12, 5), 1000),
    _p(DateTime(2027, 1, 3), 1000),
    _p(DateTime(2027, 1, 4), 1000),
    _p(DateTime(2027, 2, 10), 1000),
  ];

  test('a one-off lands from tomorrow, not on today', () {
    final out = applyWhatIf(
      line,
      const AheadWhatIf(amount: -200, monthly: false),
      today: today,
    );
    expect(out.map((p) => p.expected), [1000, 800, 800, 800, 800]);
    expect(out[1].pessimistic, 790);
    expect(out[1].optimistic, 810);
  });

  test('a monthly amount lands on the same day of each following month', () {
    final out = applyWhatIf(
      line,
      const AheadWhatIf(amount: 100, monthly: true),
      today: today,
    );
    expect(out.map((p) => p.expected), [1000, 1000, 1000, 1100, 1200]);
  });

  test('lowestExpected is null on an empty line', () {
    expect(lowestExpected(const []), isNull);
    expect(lowestExpected(line), 1000);
  });
}
