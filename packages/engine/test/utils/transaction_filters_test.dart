import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Transaction _tx({
  required String type,
  required DateTime date,
  String category = 'Food',
  String source = 'Checking',
  String destination = 'Groceries',
  bool reconciled = false,
}) {
  return Transaction(
    id: '1',
    type: type,
    date: date,
    amount: 10,
    description: 'Test',
    sourceName: source,
    destinationName: destination,
    categoryName: category,
    currencySymbol: '€',
    currencyCode: 'EUR',
    reconciled: reconciled,
  );
}

void main() {
  group('isFutureTransaction', () {
    final reference = DateTime(2026, 7, 9);

    test('true after reference day, false for today and past', () {
      expect(
        isFutureTransaction(DateTime(2026, 7, 10), reference: reference),
        isTrue,
      );
      expect(
        isFutureTransaction(DateTime(2026, 7, 9), reference: reference),
        isFalse,
      );
      expect(
        isFutureTransaction(DateTime(2026, 7, 8), reference: reference),
        isFalse,
      );
    });

    test('uses DateTime.now when reference omitted', () {
      final tomorrow = DateTime.now().add(const Duration(days: 2));
      expect(isFutureTransaction(tomorrow), isTrue);
    });
  });

  group('matchesReconciledFilter', () {
    test('all / reconciled / unreconciled', () {
      final reconciled = _tx(
        type: 'withdrawal',
        date: DateTime(2026, 1, 1),
        reconciled: true,
      );
      final unreconciled = _tx(type: 'withdrawal', date: DateTime(2026, 1, 2));

      expect(matchesReconciledFilter(reconciled, ReconciledFilter.all), isTrue);
      expect(
        matchesReconciledFilter(reconciled, ReconciledFilter.reconciled),
        isTrue,
      );
      expect(
        matchesReconciledFilter(unreconciled, ReconciledFilter.unreconciled),
        isTrue,
      );
      expect(
        matchesReconciledFilter(unreconciled, ReconciledFilter.reconciled),
        isFalse,
      );
    });
  });

  group('transactionTypeForFilter and totalLabelForType', () {
    test('maps filters', () {
      expect(transactionTypeForFilter(TransactionTypeFilter.all), isNull);
      expect(
        transactionTypeForFilter(TransactionTypeFilter.expense),
        'withdrawal',
      );
      expect(transactionTypeForFilter(TransactionTypeFilter.income), 'deposit');
      expect(
        transactionTypeForFilter(TransactionTypeFilter.transfer),
        'transfer',
      );
      expect(
        totalLabelForType(TransactionTypeFilter.expense),
        contains('spent'),
      );
      expect(
        totalLabelForType(TransactionTypeFilter.income),
        contains('income'),
      );
      expect(
        totalLabelForType(TransactionTypeFilter.transfer),
        contains('transferred'),
      );
      expect(totalLabelForType(TransactionTypeFilter.all), contains('Total'));
    });
  });

  group('filterTransactions', () {
    final transactions = [
      _tx(type: 'withdrawal', date: DateTime(2026, 7, 1), category: 'Food'),
      _tx(type: 'deposit', date: DateTime(2026, 7, 2), category: 'Salary'),
      _tx(type: 'transfer', date: DateTime(2026, 6, 1), category: 'Savings'),
    ];

    test('keeps a group when any leg carries the tag or budget', () {
      final base = transactions.first;
      final group = base.copyWith(
        id: 'group',
        splits: [
          base.copyWith(id: 'a'),
          base.copyWith(id: 'b', tags: ['Holiday'], budgetName: 'Fun'),
        ],
      );
      final all = [...transactions, group];

      expect(
        filterTransactions(
          all,
          type: TransactionTypeFilter.all,
          tags: {'Holiday'},
        ).map((t) => t.id),
        ['group'],
      );
      expect(
        filterTransactions(
          all,
          type: TransactionTypeFilter.all,
          budgets: {'Fun'},
        ).map((t) => t.id),
        ['group'],
      );
      expect(
        filterTransactions(
          all,
          type: TransactionTypeFilter.all,
          tags: {'Work'},
        ),
        isEmpty,
      );
    });

    test('several values in one filter match any of them', () {
      expect(
        filterTransactions(
          transactions,
          type: TransactionTypeFilter.all,
          categories: {'Food', 'Salary'},
        ).map((t) => t.type),
        ['withdrawal', 'deposit'],
      );
    });

    test('filters by type, category, account, and date', () {
      expect(
        filterTransactions(
          transactions,
          type: TransactionTypeFilter.income,
        ).single.type,
        'deposit',
      );
      expect(
        filterTransactions(
          transactions,
          type: TransactionTypeFilter.all,
          categories: {'Food'},
          account: 'Checking',
        ),
        hasLength(1),
      );
      expect(
        filterTransactions(
          transactions,
          type: TransactionTypeFilter.all,
          dateRange: DateRangeBounds(
            start: DateTime(2026, 7, 1),
            end: DateTime(2026, 8, 1),
          ),
        ),
        hasLength(2),
      );
    });
  });

  group('computeCategorySums', () {
    test('groups and sorts', () {
      final totals = computeCategorySums([
        _tx(type: 'withdrawal', date: DateTime(2026, 7, 1), category: ' Food '),
        _tx(type: 'withdrawal', date: DateTime(2026, 7, 2), category: 'Travel'),
        _tx(type: 'withdrawal', date: DateTime(2026, 7, 3), category: 'Food'),
      ]);
      expect(totals['Food'], 20);
      expect(totals['Travel'], 10);
      final sorted = sortedCategorySumEntries(totals);
      expect(sorted.first.key, 'Food');
    });

    test('counts each split line separately', () {
      final totals = computeCategorySums([
        Transaction(
          id: '1',
          type: 'withdrawal',
          date: DateTime(2026, 7, 1),
          amount: 30,
          description: 'Groceries',
          sourceName: 'Checking',
          destinationName: 'Market',
          categoryName: 'Food',
          currencySymbol: '€',
          currencyCode: 'EUR',
          splits: [
            Transaction(
              id: '1',
              type: 'withdrawal',
              date: DateTime(2026, 7, 1),
              amount: 30,
              description: 'Groceries',
              sourceName: 'Checking',
              destinationName: 'Market',
              categoryName: 'Food',
              currencySymbol: '€',
              currencyCode: 'EUR',
            ),
            Transaction(
              id: '1',
              type: 'withdrawal',
              date: DateTime(2026, 7, 1),
              amount: 20,
              description: 'Groceries',
              sourceName: 'Checking',
              destinationName: 'Pharmacy',
              categoryName: 'Health',
              currencySymbol: '€',
              currencyCode: 'EUR',
            ),
          ],
        ),
      ]);
      expect(totals['Food'], 30);
      expect(totals['Health'], 20);
    });
  });

  test('categoryGroupKey trims', () {
    expect(categoryGroupKey('  a  '), 'a');
    expect(categoryGroupKey(null), '');
  });
}
