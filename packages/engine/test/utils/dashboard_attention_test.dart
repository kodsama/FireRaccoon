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

  test('the count is the whole ledger it is given, not a window of it', () {
    final attention = dashboardAttention(
      transactions: [
        _tx('old', 'withdrawal', date: DateTime(2019, 3, 1)),
        _tx('new', 'deposit', date: DateTime(2026, 12, 2)),
      ],
      piggyBanks: const [],
      budgets: const [],
      reference: DateTime(2026, 12, 8),
    );

    expect(attention.uncategorised.map((t) => t.id), ['old', 'new']);
    expect((attention.notes.single as UncategorisedNote).count, 2);
  });

  test('the note names how many uncategorised rows fall in the period', () {
    final attention = dashboardAttention(
      transactions: [
        _tx('old', 'withdrawal', date: DateTime(2025, 6, 1)),
        _tx('this', 'withdrawal', date: DateTime(2026, 2, 14)),
        _tx('done', 'withdrawal', date: DateTime(2026, 3, 1), category: 'Food'),
      ],
      piggyBanks: const [],
      budgets: const [],
      reference: DateTime(2026, 12, 8),
      period: DateRangeBounds(start: DateTime(2026), end: DateTime(2027)),
    );

    final note = attention.notes.single as UncategorisedNote;
    expect(note.count, 2);
    expect(note.inPeriod, 1);
  });

  test('all time names no period, so the share is zero', () {
    final attention = dashboardAttention(
      transactions: [_tx('a', 'withdrawal', date: DateTime(2026, 2, 14))],
      piggyBanks: const [],
      budgets: const [],
      reference: DateTime(2026, 12, 8),
      period: const DateRangeBounds(),
    );

    expect((attention.notes.single as UncategorisedNote).inPeriod, 0);
  });

  test('a period with no uncategorised row shares none', () {
    final attention = dashboardAttention(
      transactions: [_tx('a', 'withdrawal', date: DateTime(2026, 2, 14))],
      piggyBanks: const [],
      budgets: const [],
      reference: DateTime(2026, 12, 8),
      period: DateRangeBounds(start: DateTime(2024), end: DateTime(2025)),
    );

    expect((attention.notes.single as UncategorisedNote).count, 1);
    expect((attention.notes.single as UncategorisedNote).inPeriod, 0);
  });
}
