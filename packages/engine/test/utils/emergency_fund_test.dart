import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _w(
  DateTime date,
  double amount,
  String category, {
  String type = 'withdrawal',
}) => Transaction(
  id: '${date.microsecondsSinceEpoch}-$category-$amount',
  type: type,
  date: date,
  amount: amount,
  description: 'x',
  sourceName: 'Everyday',
  destinationName: 'Shop',
  categoryName: category,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  final now = DateTime(2026, 12, 5);
  final old = _w(DateTime(2026, 1, 3), 1, 'Other');

  group('essentialMonthlySpend', () {
    test('averages six complete months and skips the current one', () {
      final spend = essentialMonthlySpend(
        transactions: [
          old,
          _w(DateTime(2026, 6, 1), 6000, 'Rent'),
          _w(DateTime(2026, 11, 30), 6000, 'Rent'),
          _w(DateTime(2026, 12, 1), 99999, 'Rent'),
          _w(DateTime(2026, 5, 31), 99999, 'Rent'),
        ],
        categories: {'Rent'},
        now: now,
      );
      expect(spend, 2000);
    });

    test('counts only the essential categories and only withdrawals', () {
      final spend = essentialMonthlySpend(
        transactions: [
          old,
          _w(DateTime(2026, 8, 1), 600, 'Food'),
          _w(DateTime(2026, 8, 2), 900, 'Fun'),
          _w(DateTime(2026, 8, 3), 5000, 'Food', type: 'deposit'),
        ],
        categories: {'Food'},
        now: now,
      );
      expect(spend, 100);
    });

    test('reads each split under its own category', () {
      final journal = _w(DateTime(2026, 7, 1), 1200, 'Mixed').copyWith(
        splits: [
          _w(DateTime(2026, 7, 1), 600, 'Rent'),
          _w(DateTime(2026, 7, 1), 600, 'Fun'),
        ],
      );
      final spend = essentialMonthlySpend(
        transactions: [old, journal],
        categories: {'Rent'},
        now: now,
      );
      expect(spend, 100);
    });

    test('a young ledger is averaged over the months it covers', () {
      final spend = essentialMonthlySpend(
        transactions: [
          _w(DateTime(2026, 10, 10), 3000, 'Rent'),
          _w(DateTime(2026, 11, 10), 3000, 'Rent'),
        ],
        categories: {'Rent'},
        now: now,
      );
      expect(spend, 3000);
    });

    test('nothing to measure gives zero', () {
      expect(
        essentialMonthlySpend(transactions: [old], categories: {}, now: now),
        0,
      );
      expect(
        essentialMonthlySpend(transactions: [], categories: {'a'}, now: now),
        0,
      );
      expect(
        essentialMonthlySpend(
          transactions: [_w(DateTime(2026, 12, 2), 10, 'Rent')],
          categories: {'Rent'},
          now: now,
        ),
        0,
      );
    });
  });

  group('EmergencyFund', () {
    test('months is reachable over essential spend', () {
      const fund = EmergencyFund(
        reachable: 42000,
        essentialMonthly: 10000,
        targetMonths: 6,
      );
      expect(fund.months, closeTo(4.2, 1e-9));
      expect(fund.targetAmount, 60000);
      expect(fund.shortfall, 18000);
      expect(fund.monthlyToSave, 1500);
      expect(fund.reachedBy(DateTime(2026, 12, 5)), DateTime(2027, 12));
    });

    test('a met target needs nothing set aside', () {
      const fund = EmergencyFund(
        reachable: 90000,
        essentialMonthly: 10000,
        targetMonths: 6,
      );
      expect(fund.shortfall, 0);
      expect(fund.monthlyToSave, 0);
    });

    test('no essential spend leaves months unknown', () {
      const fund = EmergencyFund(
        reachable: 5000,
        essentialMonthly: 0,
        targetMonths: 6,
      );
      expect(fund.months, isNull);
    });
  });
}
