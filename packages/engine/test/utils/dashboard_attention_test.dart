import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _tx(String id, String type, {String? category, DateTime? date}) =>
    Transaction(
      id: id,
      type: type,
      date: date ?? DateTime(2026, 12, 2),
      amount: 10,
      description: id,
      sourceName: 'Checking',
      destinationName: 'Shop',
      categoryName: category ?? '',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );

void main() {
  test(
    'uncategorised rows are withdrawals and deposits without a category',
    () {
      final rows = uncategorisedTransactions([
        _tx('shop', 'withdrawal'),
        _tx('pay', 'deposit'),
        _tx('move', 'transfer'),
        _tx('food', 'withdrawal', category: 'Food'),
      ]);

      expect(rows.map((t) => t.id), ['shop', 'pay']);
    },
  );

  test('the attention read carries the ids behind its count', () {
    final attention = dashboardAttention(
      transactions: [
        _tx('a', 'withdrawal'),
        _tx('b', 'withdrawal', category: 'Food'),
        _tx('c', 'deposit'),
      ],
      piggyBanks: const [],
      budgets: const [],
      reference: DateTime(2026, 12, 8),
    );

    expect(attention.uncategorised.map((t) => t.id), ['a', 'c']);
    expect(attention.notes.single, isA<UncategorisedNote>());
    expect((attention.notes.single as UncategorisedNote).count, 2);
  });

  test('no uncategorised note when every row is categorised', () {
    final attention = dashboardAttention(
      transactions: [_tx('b', 'withdrawal', category: 'Food')],
      piggyBanks: const [],
      budgets: const [],
      reference: DateTime(2026, 12, 8),
    );

    expect(attention.uncategorised, isEmpty);
    expect(attention.notes, isEmpty);
  });
}
