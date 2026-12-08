import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  group('Transaction.formatApiDateTime', () {
    test('never sends an offset, so the server reads the wall clock', () {
      // The offset was the bug. Firefly stores an instant and reads the day
      // off it, so midnight plus a positive offset was the previous day, and
      // the calendar date is what a ledger means.
      final formatted = Transaction.formatApiDateTime(
        DateTime(2026, 9, 2, 8, 45),
      );
      expect(formatted, '2026-09-02T08:45:00.000');
      expect(formatted, isNot(contains('+')));
      expect(formatted, isNot(endsWith('Z')));
    });

    test('a UTC instant goes out as the wall clock it reads as', () {
      final utc = DateTime.utc(2026, 7, 11, 10, 30);
      expect(
        Transaction.formatApiDateTime(utc),
        utc.toLocal().toIso8601String(),
      );
      expect(Transaction.formatApiDateTime(utc), isNot(endsWith('Z')));
    });

    test('an hour smaller than the offset keeps its day', () {
      // The case a stamped midday could not reach: 01:00 with an offset ahead
      // of the server is the previous day once converted.
      expect(
        Transaction.formatApiDateTime(DateTime(2026, 9, 2, 1)),
        '2026-09-02T01:00:00.000',
      );
    });

    test('a bare calendar date keeps its day', () {
      expect(
        Transaction.formatApiDateTime(DateTime(2026, 9, 2)),
        '2026-09-02T00:00:00.000',
      );
    });

    test('a date survives a round trip through Firefly unchanged', () {
      // parseFireflyDate drops the offset the server stamped on; this sends
      // none back. The pair is what makes an edit that never mentions the date
      // leave it alone, which it did not when the two disagreed.
      final read = parseFireflyDate('2026-09-02T00:00:00+02:00');
      expect(Transaction.formatApiDateTime(read!), '2026-09-02T00:00:00.000');
    });

    test('toSplitJson dates a transaction on the day it was given', () {
      final transaction = Transaction(
        id: '1',
        type: 'withdrawal',
        date: DateTime(2026, 7, 11, 0, 0),
        amount: 5,
        description: 'Coffee',
        sourceName: 'Checking',
        destinationName: 'Cafe',
        categoryName: '',
        currencySymbol: '\u20ac',
        currencyCode: 'EUR',
      );

      expect(transaction.toSplitJson()['date'], '2026-07-11T00:00:00.000');
    });

    test('an opening balance is sent under the type Firefly validates', () {
      // Firefly reads the type back as "opening balance" but its update rule
      // only admits "opening-balance", so echoing what was read refused every
      // edit of an account's first row with a 422.
      final transaction = Transaction(
        id: '1',
        type: 'opening balance',
        date: DateTime(2026, 1, 1),
        amount: 100,
        description: 'Initial balance',
        sourceName: 'Initial balance account of Card',
        destinationName: 'Card',
        categoryName: '',
        currencySymbol: '\u20ac',
        currencyCode: 'EUR',
      ).withReconciled(true);

      expect(
        transaction.toSplitJson(isUpdate: true)['type'],
        'opening-balance',
      );
    });

    test('toSplitJson serializes budget_name and category_name', () {
      final transaction = Transaction(
        id: '1',
        type: 'withdrawal',
        date: DateTime(2026, 7, 11, 0, 0),
        amount: 5,
        description: 'Coffee',
        sourceName: 'Checking',
        destinationName: 'Cafe',
        categoryName: 'New Category',
        budgetName: 'New Budget',
        currencySymbol: '€',
        currencyCode: 'EUR',
      );

      final json = transaction.toSplitJson();
      expect(json['category_name'], 'New Category');
      expect(json['budget_name'], 'New Budget');
    });

    test('a cleared field is sent as an empty value, not left out', () {
      // An empty value is left out, so omitting a field and emptying one were
      // the same request and Firefly kept what it had. Naming the intent is
      // the only way to take a note or a category away.
      final transaction = Transaction(
        id: '1',
        type: 'withdrawal',
        date: DateTime(2026, 7, 11),
        amount: 5,
        description: 'Coffee',
        sourceName: 'Checking',
        destinationName: 'Cafe',
        categoryName: '',
        currencySymbol: '€',
        currencyCode: 'EUR',
        clearedFields: const {'notes', 'category_name', 'tags'},
      );

      final json = transaction.toSplitJson();
      expect(json['notes'], '');
      expect(json['category_name'], '');
      expect(json['tags'], isEmpty);
    });

    test('a field left unmentioned stays out of the payload', () {
      final transaction = Transaction(
        id: '1',
        type: 'withdrawal',
        date: DateTime(2026, 7, 11),
        amount: 5,
        description: 'Coffee',
        sourceName: 'Checking',
        destinationName: 'Cafe',
        categoryName: '',
        currencySymbol: '€',
        currencyCode: 'EUR',
      );

      final json = transaction.toSplitJson();
      expect(json.containsKey('notes'), isFalse);
      expect(json.containsKey('category_name'), isFalse);
    });

    test(
      'toSplitJson includes foreign currency, piggy bank, and interest date',
      () {
        final transaction = Transaction(
          id: '1',
          type: 'withdrawal',
          date: DateTime(2026, 7, 11, 0, 0),
          amount: 5,
          description: 'Coffee',
          sourceName: 'Checking',
          destinationName: 'Cafe',
          categoryName: 'Food',
          currencySymbol: '€',
          currencyCode: 'EUR',
          foreignAmount: 6,
          foreignCurrencyCode: 'USD',
          categoryId: 'c1',
          budgetId: 'b1',
          notes: 'note',
          tags: ['food'],
          billId: 'bill1',
          piggyBankId: 'p1',
          interestDate: DateTime(2026, 7, 12),
        );

        final json = transaction.toSplitJson();
        expect(json['foreign_amount'], '6.00');
        expect(json['foreign_currency_code'], 'USD');
        expect(json['category_id'], 'c1');
        expect(json['budget_id'], 'b1');
        expect(json['notes'], 'note');
        expect(json['tags'], ['food']);
        expect(json['bill_id'], 'bill1');
        expect(json['piggy_bank_id'], 'p1');
        expect(json['interest_date'], '2026-07-12');
      },
    );
  });

  group('transactionAccountNames', () {
    test('collects top-level and split account names, dropping empties', () {
      final split = Transaction(
        id: '1-a',
        type: 'transfer',
        date: DateTime(2026, 7, 1),
        amount: 10,
        description: 'move',
        sourceName: 'Checking',
        destinationName: 'Savings',
        categoryName: '',
        currencySymbol: '\u20ac',
        currencyCode: 'EUR',
      );
      final transaction = Transaction(
        id: '1',
        type: 'transfer',
        date: DateTime(2026, 7, 1),
        amount: 10,
        description: 'move',
        sourceName: 'Checking',
        destinationName: '',
        categoryName: '',
        currencySymbol: '\u20ac',
        currencyCode: 'EUR',
        splits: [split],
      );

      expect(transactionAccountNames(transaction), {'Checking', 'Savings'});
    });
  });

  group('Transaction update serialization', () {
    test('omits financial fields for reconciled transactions when isUpdate is true', () {
      final transaction = Transaction(
        id: '97083',
        type: 'transfer',
        date: DateTime(2026, 7, 22),
        amount: 10000.0,
        description: 'Transfer',
        sourceId: '9101',
        sourceName: 'Wallet SEK',
        destinationId: '9102',
        destinationName: 'Personal Current',
        categoryName: '',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
        reconciled: true,
      );

      final payload = transaction.toApiPayload(isUpdate: true);
      final split =
          (payload['transactions'] as List).first as Map<String, dynamic>;

      expect(split['reconciled'], isTrue);
      expect(split['description'], 'Transfer');
      expect(split.containsKey('amount'), isFalse);
      expect(split.containsKey('currency_code'), isFalse);
      expect(split.containsKey('source_id'), isFalse);
      expect(split.containsKey('source_name'), isFalse);
      expect(split.containsKey('destination_id'), isFalse);
      expect(split.containsKey('destination_name'), isFalse);
    });

    test('includes financial fields for unreconciled transaction updates', () {
      final transaction = Transaction(
        id: '97083',
        type: 'transfer',
        date: DateTime(2026, 7, 22),
        amount: 10000.0,
        description: 'Transfer',
        sourceId: '9101',
        sourceName: 'Wallet SEK',
        destinationId: '9102',
        destinationName: 'Personal Current',
        categoryName: '',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
        reconciled: false,
      );

      final payload = transaction.toApiPayload(isUpdate: true);
      final split =
          (payload['transactions'] as List).first as Map<String, dynamic>;

      expect(split['reconciled'], isFalse);
      expect(split['amount'], '10000.00');
      expect(split['currency_code'], 'SEK');
      expect(split['source_id'], '9101');
      expect(split['destination_id'], '9102');
    });

    test('includes financial fields for reconciled transactions on creation (isUpdate: false)', () {
      final transaction = Transaction(
        id: '97083',
        type: 'transfer',
        date: DateTime(2026, 7, 22),
        amount: 10000.0,
        description: 'Transfer',
        sourceId: '9101',
        sourceName: 'Wallet SEK',
        destinationId: '9102',
        destinationName: 'Personal Current',
        categoryName: '',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
        reconciled: true,
      );

      final payload = transaction.toApiPayload(isUpdate: false);
      final split =
          (payload['transactions'] as List).first as Map<String, dynamic>;

      expect(split['reconciled'], isTrue);
      expect(split['amount'], '10000.00');
      expect(split['currency_code'], 'SEK');
      expect(split['source_id'], '9101');
      expect(split['destination_id'], '9102');
    });
  });

  group('leg identity on an update', () {
    Transaction group() => Transaction.fromJson({
      'id': '77',
      'attributes': {
        'group_title': 'Rent and fees',
        'transactions': [
          {
            'transaction_journal_id': '811',
            'type': 'withdrawal',
            'date': '2026-02-01',
            'amount': '1200.00',
            'description': 'Rent',
            'source_name': 'Checking',
            'destination_name': 'Landlord',
            'currency_code': 'EUR',
            'currency_symbol': '\u20ac',
          },
          {
            'transaction_journal_id': '812',
            'type': 'withdrawal',
            'date': '2026-02-01',
            'amount': '25.00',
            'description': 'Service fee',
            'source_name': 'Checking',
            'destination_name': 'Landlord',
            'currency_code': 'EUR',
            'currency_symbol': '\u20ac',
          },
        ],
      },
    });

    List<Object?> journalIds(Map<String, dynamic> payload) => [
      for (final leg in payload['transactions'] as List)
        (leg as Map<String, dynamic>)['transaction_journal_id'],
    ];

    test('an update addresses every leg by its journal id', () {
      // Firefly matches a leg to a journal by this id alone. Without it the id
      // reads as 0, the validator takes the leg for a new split, and the
      // group's own journals are deleted as no longer present: an edit to a
      // split group destroyed its legs and recreated them under new ids.
      expect(journalIds(group().toApiPayload(isUpdate: true)), ['811', '812']);
    });

    test('a create claims none of them', () {
      // A create or a duplicate carries legs copied from another group, and
      // claiming their ids would rewrite that group instead of writing a new
      // one.
      expect(journalIds(group().toApiPayload()), [null, null]);
    });

    test('a leg Firefly never numbered sends no id', () {
      final single = Transaction(
        id: '1',
        type: 'withdrawal',
        date: DateTime(2026, 2, 1),
        amount: 5,
        description: 'Coffee',
        sourceName: 'Checking',
        destinationName: 'Cafe',
        categoryName: '',
        currencySymbol: '\u20ac',
        currencyCode: 'EUR',
      );
      expect(
        single
            .toSplitJson(isUpdate: true)
            .containsKey('transaction_journal_id'),
        isFalse,
      );
    });
  });

  group('created_at', () {
    test('a leg carries the moment Firefly recorded it', () {
      final tx = Transaction.fromJson({
        'id': '9',
        'attributes': {
          'transactions': [
            {
              'type': 'withdrawal',
              'date': '2026-12-03T10:42:00+01:00',
              'amount': '412.00',
              'description': 'Weekly shop',
              'created_at': '2026-12-03T10:42:17+01:00',
            },
          ],
        },
      });
      expect(tx.createdAt, DateTime(2026, 12, 3, 10, 42, 17));
    });

    test('a transaction without created_at has none', () {
      final tx = Transaction.fromJson({
        'id': '9',
        'attributes': {
          'transactions': [
            {'type': 'withdrawal', 'date': '2026-12-03', 'amount': '1'},
          ],
        },
      });
      expect(tx.createdAt, isNull);
    });

    test('copyWith keeps createdAt unless given a new one', () {
      final tx = Transaction(
        id: '9',
        type: 'withdrawal',
        date: DateTime(2026, 12, 3),
        amount: 1,
        description: 'Coffee',
        sourceName: 'Wallet',
        destinationName: 'Cafe',
        categoryName: '',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
        createdAt: DateTime(2026, 12, 3, 8, 20),
      );
      expect(tx.copyWith(description: 'Latte').createdAt, tx.createdAt);
    });
  });
}
