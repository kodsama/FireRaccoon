import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/widgets/payee_stats.dart';

Transaction _tx(
  String id,
  String to,
  double amount,
  int day, {
  String category = '',
  String type = 'withdrawal',
  List<Transaction> splits = const [],
}) => Transaction(
  id: id,
  type: type,
  date: DateTime(2026, 3, day),
  amount: amount,
  description: 'tx $id',
  sourceName: 'Checking',
  destinationName: to,
  categoryName: category,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  splits: splits,
);

void main() {
  test('sums withdrawals per payee and ignores other types', () {
    final stats = PayeeStats.byPayee([
      _tx('1', 'ICA', 100, 1, category: 'Groceries'),
      _tx('2', 'ICA', 50, 3, category: 'Groceries'),
      _tx('3', 'ICA', 999, 4, type: 'deposit'),
      _tx('4', '', 20, 5),
    ]);
    expect(stats.keys, ['ICA']);
    expect(stats['ICA']!.total, 150);
    expect(stats['ICA']!.count, 2);
    expect(stats['ICA']!.average, 75);
    expect(stats['ICA']!.lastPaid, DateTime(2026, 3, 3));
    expect(stats['ICA']!.recent.map((t) => t.id), ['2', '1']);
  });

  test('usual category is the most used, newest wins a tie', () {
    final stats = PayeeStats.byPayee([
      _tx('1', 'Shop', 10, 1, category: 'Home'),
      _tx('2', 'Shop', 10, 2, category: 'Gifts'),
      _tx('3', 'Shop', 10, 3, category: 'Home'),
      _tx('4', 'Shop', 10, 4, category: 'Gifts'),
    ]);
    expect(stats['Shop']!.usualCategory, 'Gifts');
  });

  test('payee with only uncategorised payments has no usual category', () {
    final stats = PayeeStats.byPayee([_tx('1', 'SumUp', 120, 2)]);
    expect(stats['SumUp']!.usualCategory, isNull);
  });

  test('split group counts each leg under its own payee', () {
    final stats = PayeeStats.byPayee([
      _tx(
        'g',
        'ignored',
        30,
        2,
        splits: [_tx('a', 'Coop', 10, 2), _tx('b', 'Lidl', 20, 2)],
      ),
    ]);
    expect(stats['Coop']!.total, 10);
    expect(stats['Lidl']!.total, 20);
    expect(stats.containsKey('ignored'), isFalse);
  });

  test('monthly buckets the last 12 months, oldest first', () {
    final now = DateTime(2026, 3, 15);
    final stats = PayeeStats.byPayee([
      _tx('1', 'ICA', 10, 2), // March
      _tx('2', 'ICA', 5, 20), // March
      Transaction(
        id: '3',
        type: 'withdrawal',
        date: DateTime(2025, 4, 30), // 11 months back, in range
        amount: 7,
        description: 'old',
        sourceName: 'Checking',
        destinationName: 'ICA',
        categoryName: '',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
      ),
      Transaction(
        id: '4',
        type: 'withdrawal',
        date: DateTime(2025, 3, 31), // 12 months back, out of range
        amount: 900,
        description: 'older',
        sourceName: 'Checking',
        destinationName: 'ICA',
        categoryName: '',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
      ),
    ], now: now);
    final monthly = stats['ICA']!.monthly;
    expect(monthly.length, 12);
    expect(monthly[11], 15);
    expect(monthly[0], 7);
    expect(monthly.sublist(1, 11).every((v) => v == 0), isTrue);
    expect(stats['ICA']!.total, 922);
  });

  test('monthly ignores future-dated payments', () {
    final monthly = PayeeStats.monthlyTotals([
      _tx('1', 'ICA', 10, 28),
    ], DateTime(2026, 2, 1));
    expect(monthly.every((v) => v == 0), isTrue);
  });

  test('recent is capped', () {
    final stats = PayeeStats.byPayee([
      for (var i = 1; i <= 8; i++) _tx('$i', 'ICA', 1, i),
    ]);
    expect(stats['ICA']!.recent.length, 5);
    expect(stats['ICA']!.recent.first.id, '8');
  });
}
