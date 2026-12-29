import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

const String _accountId = '1';
const String _currency = 'SEK';

Account _account() => Account(
  id: _accountId,
  name: 'Example Current',
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: 0,
  currencySymbol: 'kr',
  currencyCode: _currency,
);

/// A recorded payment or receipt on the test account, with [payee] on the
/// other side of it.
Transaction _payment({
  required String id,
  required DateTime date,
  required double amount,
  String payee = 'Example Shop',
  String description = 'Example Shop',
  String categoryName = 'Groceries',
  String? budgetId,
  List<String> tags = const [],
}) {
  final outgoing = amount < 0;
  return Transaction(
    id: id,
    type: outgoing ? 'withdrawal' : 'deposit',
    date: date,
    amount: amount.abs(),
    description: description,
    sourceName: outgoing ? 'Example Current' : payee,
    sourceId: outgoing ? _accountId : '7',
    destinationName: outgoing ? payee : 'Example Current',
    destinationId: outgoing ? '9' : _accountId,
    categoryName: categoryName,
    budgetId: budgetId,
    budgetName: budgetId == null ? null : 'Food',
    tags: tags,
    currencySymbol: 'kr',
    currencyCode: _currency,
  );
}

StatementRow _row({
  required String rowId,
  required DateTime date,
  required double amount,
  String? text,
}) => StatementRow(rowId: rowId, date: date, amount: amount, text: text);

void main() {
  group('planStatementImport', () {
    test('marks an exact match as already in Firefly and a gap as new', () {
      final history = [
        _payment(id: '1', date: DateTime(2026, 8, 3), amount: -120),
      ];

      final lines = planStatementImport(
        accountId: _accountId,
        currencyCode: _currency,
        rows: [
          _row(
            rowId: 'a',
            date: DateTime(2026, 8, 3),
            amount: -120,
            text: 'EXAMPLE SHOP',
          ),
          _row(
            rowId: 'b',
            date: DateTime(2026, 8, 20),
            amount: -55,
            text: 'EXAMPLE SHOP',
          ),
        ],
        history: history,
      );

      expect(lines.map((l) => l.row.rowId), ['a', 'b']);
      expect(lines.map((l) => l.alreadyInFirefly), [true, false]);
    });

    test('treats a near match as already in Firefly, not as new', () {
      final history = [
        _payment(id: '1', date: DateTime(2026, 7, 30), amount: -491),
      ];

      final lines = planStatementImport(
        accountId: _accountId,
        currencyCode: _currency,
        rows: [
          _row(
            rowId: 'a',
            date: DateTime(2026, 8, 2),
            amount: -481,
            text: 'EXAMPLE SHOP',
          ),
        ],
        history: history,
      );

      expect(lines.single.alreadyInFirefly, isTrue);
      expect(lines.single.suggestion, isNull);
    });

    test('suggests the similar past payment for a new line', () {
      final past = _payment(
        id: '1',
        date: DateTime(2026, 7, 3),
        amount: -120,
        budgetId: '4',
        tags: const ['food'],
      );

      final lines = planStatementImport(
        accountId: _accountId,
        currencyCode: _currency,
        rows: [
          _row(
            rowId: 'a',
            date: DateTime(2026, 8, 3),
            amount: -125,
            text: 'EXAMPLE SHOP',
          ),
        ],
        history: [past],
      );

      expect(lines.single.alreadyInFirefly, isFalse);
      expect(lines.single.suggestion?.id, '1');
    });
  });

  group('suggestPastTransaction', () {
    test('ignores a payment on the other side of the account', () {
      final refund = _payment(id: '1', date: DateTime(2026, 7, 3), amount: 120);

      final suggestion = suggestPastTransaction(
        row: _row(
          rowId: 'a',
          date: DateTime(2026, 8, 3),
          amount: -120,
          text: 'EXAMPLE SHOP',
        ),
        accountId: _accountId,
        history: [refund],
      );

      expect(suggestion, isNull);
    });

    test('prefers the payee the line names over a closer amount', () {
      final sameAmountOtherPayee = _payment(
        id: 'other',
        date: DateTime(2026, 7, 10),
        amount: -100,
        payee: 'Elsewhere',
        description: 'Elsewhere',
      );
      final samePayee = _payment(
        id: 'same',
        date: DateTime(2026, 6, 10),
        amount: -108,
      );

      final suggestion = suggestPastTransaction(
        row: _row(
          rowId: 'a',
          date: DateTime(2026, 8, 3),
          amount: -100,
          text: 'EXAMPLE SHOP',
        ),
        accountId: _accountId,
        history: [sameAmountOtherPayee, samePayee],
      );

      expect(suggestion?.id, 'same');
    });

    test('takes the closer amount when no payee is named', () {
      final far = _payment(
        id: 'far',
        date: DateTime(2026, 7, 10),
        amount: -109,
        payee: 'Far',
        description: 'Far',
      );
      final near = _payment(
        id: 'near',
        date: DateTime(2026, 6, 10),
        amount: -101,
        payee: 'Near',
        description: 'Near',
      );

      final suggestion = suggestPastTransaction(
        row: _row(rowId: 'a', date: DateTime(2026, 8, 3), amount: -100),
        accountId: _accountId,
        history: [far, near],
      );

      expect(suggestion?.id, 'near');
    });

    test('a line like a past transfer is written as a transfer', () {
      final past = _payment(
        id: '1',
        date: DateTime(2026, 7, 3),
        amount: -500,
        payee: 'Savings',
      ).copyWith(type: 'transfer');
      final row = _row(
        rowId: 'a',
        date: DateTime(2026, 8, 3),
        amount: -500,
        text: 'Savings',
      );
      final suggestion = suggestPastTransaction(
        row: row,
        accountId: _accountId,
        history: [past],
      );

      final written = newTransactionForStatementRow(
        row: row,
        account: _account(),
        suggestion: suggestion,
      );

      // Firefly refuses a withdrawal into an account of one's own.
      expect(written.type, 'transfer');
      expect(written.destinationId, '9');
    });

    test('never models a line on a reconciliation entry', () {
      expect(
        suggestPastTransaction(
          row: _row(rowId: 'a', date: DateTime(2026, 8, 3), amount: -500),
          accountId: _accountId,
          history: [
            _payment(
              id: '1',
              date: DateTime(2026, 7, 3),
              amount: -500,
            ).copyWith(type: 'reconciliation'),
          ],
        ),
        isNull,
      );
    });

    test('returns null when nothing is close enough', () {
      final distant = _payment(
        id: '1',
        date: DateTime(2026, 7, 3),
        amount: -500,
      );

      final suggestion = suggestPastTransaction(
        row: _row(
          rowId: 'a',
          date: DateTime(2026, 8, 3),
          amount: -100,
          text: 'Unrelated',
        ),
        accountId: _accountId,
        history: [distant],
      );

      expect(suggestion, isNull);
    });
  });

  group('newTransactionForStatementRow', () {
    test('copies the payee, category, budget and tags of the suggestion', () {
      final suggestion = _payment(
        id: '1',
        date: DateTime(2026, 7, 3),
        amount: -120,
        budgetId: '4',
        tags: const ['food'],
      );

      final created = newTransactionForStatementRow(
        row: _row(
          rowId: 'a',
          date: DateTime(2026, 8, 3),
          amount: -125,
          text: 'EXAMPLE SHOP 42',
        ),
        account: _account(),
        suggestion: suggestion,
      );

      expect(created.id, '');
      expect(created.type, 'withdrawal');
      expect(created.amount, 125);
      expect(created.date, DateTime(2026, 8, 3));
      expect(created.sourceId, _accountId);
      expect(created.sourceName, 'Example Current');
      expect(created.destinationId, '9');
      expect(created.destinationName, 'Example Shop');
      expect(created.categoryName, 'Groceries');
      expect(created.budgetId, '4');
      expect(created.tags, ['food']);
      expect(created.description, 'Example Shop');
      expect(created.notes, 'EXAMPLE SHOP 42');
      expect(created.currencyCode, _currency);
    });

    test('takes the bank text as payee when there is no suggestion', () {
      final created = newTransactionForStatementRow(
        row: _row(
          rowId: 'a',
          date: DateTime(2026, 8, 3),
          amount: -40,
          text: 'Invented Cafe',
        ),
        account: _account(),
      );

      expect(created.destinationName, 'Invented Cafe');
      expect(created.description, 'Invented Cafe');
      expect(created.categoryName, '');
      expect(created.budgetId, isNull);
      expect(created.tags, isEmpty);
    });

    test('writes an incoming line as a deposit into the account', () {
      final suggestion = _payment(
        id: '1',
        date: DateTime(2026, 7, 25),
        amount: 2000,
        payee: 'Example Employer',
        description: 'Salary',
        categoryName: 'Salary',
      );

      final created = newTransactionForStatementRow(
        row: _row(
          rowId: 'a',
          date: DateTime(2026, 8, 25),
          amount: 2100,
          text: 'EXAMPLE EMPLOYER',
        ),
        account: _account(),
        suggestion: suggestion,
      );

      expect(created.type, 'deposit');
      expect(created.amount, 2100);
      expect(created.sourceName, 'Example Employer');
      expect(created.sourceId, '7');
      expect(created.destinationId, _accountId);
      expect(created.destinationName, 'Example Current');
      expect(created.description, 'Salary');
      expect(created.categoryName, 'Salary');
    });

    test('serialises the withdrawal for the create call', () {
      final created = newTransactionForStatementRow(
        row: _row(
          rowId: 'a',
          date: DateTime(2026, 8, 3),
          amount: -40,
          text: 'Invented Cafe',
        ),
        account: _account(),
      );

      final split = created.toApiPayload()['transactions'] as List;
      final json = split.single as Map<String, dynamic>;
      expect(json['type'], 'withdrawal');
      expect(json['description'], 'Invented Cafe');
      expect(json['source_id'], _accountId);
      expect(json['amount'], '40.00');
    });
  });

  group('preselectStatementAccount', () {
    Account named(
      String id,
      String name, {
      String type = 'asset',
      String? accountNumber,
      String? iban,
    }) => Account(
      id: id,
      name: name,
      type: type,
      role: 'defaultAsset',
      currentBalance: 0,
      currencySymbol: 'kr',
      currencyCode: _currency,
      accountNumber: accountNumber,
      iban: iban,
    );

    test('picks the account whose number the export prints', () {
      final accounts = [
        named('1', 'Example Current', accountNumber: '98 765 432'),
        named('2', 'Example Savings', accountNumber: '11 222 333'),
      ];

      final picked = preselectStatementAccount(
        accounts: accounts,
        fileName: 'export.xlsx',
        accountDigits: '98765432',
      );

      expect(picked?.id, '1');
    });

    test(
      'matches the tail of an IBAN, where a Swedish account number sits',
      () {
        final accounts = [
          named('1', 'Example Current', iban: 'SE00 0000 0000 0000 9876 5432'),
        ];

        final picked = preselectStatementAccount(
          accounts: accounts,
          fileName: 'export.xlsx',
          accountDigits: '98765432',
        );

        expect(picked?.id, '1');
      },
    );

    test('gives up when two accounts answer to the same number', () {
      final accounts = [
        named('1', 'Example Current', accountNumber: '98765432'),
        named('2', 'Example Other', accountNumber: '98765432'),
      ];

      expect(
        preselectStatementAccount(
          accounts: accounts,
          fileName: 'Example Current export.xlsx',
          accountDigits: '98765432',
        ),
        isNull,
      );
    });

    test('falls back to an account named in the file name', () {
      final accounts = [
        named('1', 'Common Allkonto'),
        named('2', 'Personal Sparkonto'),
        named('3', 'Revolut Card', type: 'expense'),
      ];

      final picked = preselectStatementAccount(
        accounts: accounts,
        fileName: 'Handelsbanken_Common_Allkonto_Account_Transactions_2026-12-01.xlsx',
      );

      expect(picked?.id, '1');
    });

    test('returns null when nothing settles the account', () {
      expect(
        preselectStatementAccount(
          accounts: [named('1', 'Example Current')],
          fileName: 'export.csv',
        ),
        isNull,
      );
    });
  });
}
