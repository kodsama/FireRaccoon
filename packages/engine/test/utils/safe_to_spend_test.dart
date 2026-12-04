import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

UpcomingMovement _m(int day, double amount, String what) => UpcomingMovement(
  date: DateTime(2026, 12, day),
  description: what,
  accountName: 'Everyday',
  currencySymbol: 'kr',
  amount: amount,
  source: PrognosisEventSource.recurrence,
);

void main() {
  final today = DateTime(2026, 12, 3, 9);

  test('bills before payday are set aside, the rest spread per day', () {
    final s = computeSafeToSpend(
      balance: 18940,
      reference: today,
      movements: [
        _m(5, -1120, 'Subscriptions'),
        _m(23, 38400, 'Salary'),
        _m(26, -5000, 'Into the jars'),
      ],
    );
    expect(s.until, DateTime(2026, 12, 23));
    expect(s.days, 20);
    expect(s.committed, 1120);
    expect(s.perDay, closeTo((18940 - 1120) / 20, 1e-9));
  });

  test('a move between own accounts is neither income nor a bill', () {
    final s = computeSafeToSpend(
      balance: 10000,
      reference: today,
      movements: [
        _m(10, -5000, 'To savings'),
        _m(10, 5000, 'To savings'),
        _m(20, 30000, 'Salary'),
      ],
    );
    expect(s.until, DateTime(2026, 12, 20));
    expect(s.committed, 0);
  });

  test('without income in sight, the horizon bounds the spread', () {
    final s = computeSafeToSpend(
      balance: 3100,
      reference: today,
      horizonDays: 31,
      movements: [_m(4, -100, 'Phone'), _m(1, 999, 'Already past')],
    );
    expect(s.until, isNull);
    expect(s.days, 31);
    expect(s.perDay, closeTo(3000 / 31, 1e-9));
  });

  test('money arriving today does not count as the next payday', () {
    final s = computeSafeToSpend(
      balance: 100,
      reference: today,
      movements: [_m(3, 500, 'Refund'), _m(13, 900, 'Pay')],
    );
    expect(s.until, DateTime(2026, 12, 13));
  });

  test('when bills outrun the balance nothing is safe to spend', () {
    final s = computeSafeToSpend(
      balance: 500,
      reference: today,
      movements: [_m(4, -800, 'Rent'), _m(9, 900, 'Pay')],
    );
    expect(s.perDay, 0);
  });
}
