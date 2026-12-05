import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/widgets/category_stats.dart';

final _now = DateTime(2026, 12, 5);

Transaction _tx(
  String id,
  DateTime date,
  double amount, {
  String category = 'Groceries',
  String type = 'withdrawal',
  String to = 'ICA',
  List<Transaction> splits = const [],
}) => Transaction(
  id: id,
  type: type,
  date: date,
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
  test(
    'monthly spend covers the six months ending this month, oldest first',
    () {
      final stats = CategoryStats.of(
        'Groceries',
        transactions: [
          _tx('dec', DateTime(2026, 12, 1), 50),
          _tx('nov', DateTime(2026, 11, 10), 100),
          _tx('jul', DateTime(2026, 7, 30), 30),
          _tx('may', DateTime(2026, 5, 31), 999),
        ],
        now: _now,
      );
      expect(stats.monthly, [30, 0, 0, 0, 100, 50]);
    },
  );

  test('payees in the window sum per destination, largest first', () {
    final stats = CategoryStats.of(
      'Groceries',
      transactions: [
        _tx('1', DateTime(2026, 12, 1), 40, to: 'Lidl'),
        _tx('2', DateTime(2026, 11, 2), 300, to: 'ICA'),
        _tx('3', DateTime(2026, 11, 9), 200, to: 'ICA'),
        _tx('4', DateTime(2026, 1, 9), 900, to: 'Willys'),
      ],
      now: _now,
    );
    expect(stats.payees.map((p) => p.name), ['ICA', 'Lidl']);
    expect(stats.payees.first.total, 500);
    expect(stats.payees.first.trips, 2);
    expect(stats.payees.last.trips, 1);
  });

  test('recent lines are newest first, capped, and only this category', () {
    final stats = CategoryStats.of(
      'Groceries',
      transactions: [
        _tx('a', DateTime(2026, 12, 1), 10),
        _tx('b', DateTime(2026, 11, 30), 10, type: 'deposit'),
        _tx('c', DateTime(2026, 11, 29), 10),
        _tx('d', DateTime(2026, 11, 28), 10),
        _tx('e', DateTime(2026, 11, 27), 10),
        _tx('f', DateTime(2026, 11, 26), 10),
        _tx('g', DateTime(2026, 11, 25), 10),
        _tx('other', DateTime(2026, 12, 2), 10, category: 'Housing'),
        _tx('moved', DateTime(2026, 12, 3), 10, type: 'transfer'),
      ],
      now: _now,
    );
    expect(stats.recent.map((t) => t.id), ['a', 'b', 'c', 'd', 'e']);
    expect(stats.count, 7);
  });

  test('a split journal counts each leg under its own category', () {
    final journal = _tx(
      'split',
      DateTime(2026, 12, 2),
      0,
      category: '',
      splits: [
        _tx('leg-food', DateTime(2026, 12, 2), 80),
        _tx('leg-home', DateTime(2026, 12, 2), 120, category: 'Housing'),
      ],
    );
    final stats = CategoryStats.of(
      'Groceries',
      transactions: [journal],
      now: _now,
    );
    expect(stats.count, 1);
    expect(stats.recent.single.id, 'leg-food');
    expect(stats.monthly.last, 80);
  });

  test('this month and usual month come from the category flows', () {
    final stats = CategoryStats.of(
      'Groceries',
      transactions: [
        _tx('now', DateTime(2026, 12, 2), 200),
        _tx('past', DateTime(2026, 11, 2), 1200),
      ],
      now: _now,
    );
    expect(stats.flow.spentMonth, 200);
    expect(stats.flow.spentUsual, 100);
  });

  test('a category with no lines has empty stats', () {
    final stats = CategoryStats.of(
      'Nothing',
      transactions: [_tx('1', DateTime(2026, 12, 1), 10)],
      now: _now,
    );
    expect(stats.count, 0);
    expect(stats.recent, isEmpty);
    expect(stats.payees, isEmpty);
    expect(stats.monthly, everyElement(0));
  });
}
