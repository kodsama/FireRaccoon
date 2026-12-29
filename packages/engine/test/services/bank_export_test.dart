import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

/// Invented rows in each bank's header shape. Nothing here is a real export.

List<List<String>> _handelsbanken() => [
  ['Testbank'],
  ['Example Current 98 765 432'],
  ['Saldo: 13 345,00'],
  ['Reskontradatum', 'Transaktionsdatum', 'Text', 'Belopp', 'Saldo'],
  ['2026-01-05', '2026-01-04', 'EXAMPLE SHOP', '-123,45', '1 000,00'],
  ['2026-01-06', '2026-01-06', 'Salary AB', '12 345,00', '13 345,00'],
  ['', '', '', '', ''],
];

List<List<String>> _norwegian() => [
  [
    'TransactionDate',
    'Text',
    'Type',
    'Currency Amount',
    'Currency Rate',
    'Currency',
    'Amount',
    'Merchant Area',
    'Merchant Category',
    'BookDate',
    'ValueDate',
  ],
  [
    '46000',
    'SHOP *1234',
    'Purchase',
    '-99.00',
    '1',
    'SEK',
    '-99.00',
    'Stockholm',
    'Groceries',
    '46001',
    '46001',
  ],
  [
    '46003.75',
    'REFUND CO',
    'Refund',
    '20',
    '1',
    'SEK',
    '20',
    '',
    '',
    '46004',
    '46004',
  ],
];

List<List<String>> _revolut() => [
  [
    'Type',
    'Product',
    'Started Date',
    'Completed Date',
    'Description',
    'Amount',
    'Fee',
    'Currency',
    'State',
    'Balance',
  ],
  [
    'CARD_PAYMENT',
    'Current',
    '45658.5',
    '45659.6',
    'Invented Cafe',
    '-12.50',
    '0',
    'SEK',
    'COMPLETED',
    '100',
  ],
  [
    'TRANSFER',
    'Current',
    '45660',
    '',
    'Pending transfer',
    '-5',
    '0',
    'SEK',
    'PENDING',
    '95',
  ],
  [
    'EXCHANGE',
    'Current',
    '45661',
    '45661',
    'Other currency',
    '-3',
    '0',
    'EUR',
    'COMPLETED',
    '92',
  ],
];

List<List<String>> _avanza() => parseDelimitedTable(
  'Datum;Konto;Typ av transaktion;Värdepapper/beskrivning;Antal;Kurs;Belopp\n'
  '2026-02-03;Example ISK;Insättning;;;;1000,50\n'
  '2026-02-04;Example ISK;Köp;Example fund;3,5;100,25;-351,00\n',
);

void main() {
  group('readBankExport', () {
    test('reads a Handelsbanken account export with its account number', () {
      final export = readBankExport(_handelsbanken())!;

      expect(export.format, BankExportFormat.handelsbanken);
      expect(export.grammar, AmountGrammar.commaDecimal);
      expect(export.accountDigits, '98765432');
      expect(export.rows.map((r) => r.rawAmount), ['-123,45', '12345,00']);
      expect(export.rows.first.date, DateTime(2026, 1, 4));
      expect(export.rows.first.bookDate, DateTime(2026, 1, 5));
      expect(export.rows.first.text, 'EXAMPLE SHOP');
      expect(export.skipped, 0);
    });

    test('reads Bank Norwegian serial dates and dot amounts', () {
      final export = readBankExport(_norwegian())!;

      expect(export.format, BankExportFormat.bankNorwegian);
      expect(export.grammar, AmountGrammar.dotDecimal);
      expect(export.accountDigits, isNull);
      expect(export.rows.first.date, DateTime(2025, 12, 9));
      expect(export.rows.first.bookDate, DateTime(2025, 12, 10));
      expect(export.rows.first.rawAmount, '-99.00');
      expect(export.rows[1].date, DateTime(2025, 12, 12));
      expect(export.rows[1].rawAmount, '20');
    });

    test(
      'reads Revolut completed rows and skips pending and other currency',
      () {
        final export = readBankExport(_revolut(), currencyCode: 'SEK')!;

        expect(export.format, BankExportFormat.revolut);
        expect(export.grammar, AmountGrammar.dotDecimal);
        expect(export.rows.map((r) => r.text), ['Invented Cafe']);
        expect(export.rows.single.date, DateTime(2025, 1, 2));
        expect(export.skipped, 2);
      },
    );

    test('counts the fee Revolut charges on top of the amount', () {
      List<String> row(String type, String text) => [
        type,
        'Current',
        '45660',
        '45660',
        text,
        '-100.00',
        '2.50',
        'SEK',
        'COMPLETED',
        '0',
      ];
      final export = readBankExport([
        _revolut().first,
        row('Card Payment', 'Shop abroad'),
        row('Transfer', 'To a friend'),
      ])!;

      // Part of a purchase's price, a line of its own beside a transfer.
      expect(export.rows.map((r) => (r.text, r.rawAmount)), [
        ('Shop abroad', '-102.50'),
        ('To a friend', '-100.00'),
        ('Bank transfer fee', '-2.50'),
      ]);
      expect(export.rows.map((r) => r.rowId).toSet(), hasLength(3));
    });

    test('keeps every currency when none is asked for', () {
      final export = readBankExport(_revolut())!;

      expect(export.rows.length, 2);
      expect(export.skipped, 1);
    });

    test('reads Avanza semicolon exports with decimal commas', () {
      final export = readBankExport(_avanza())!;

      expect(export.format, BankExportFormat.avanza);
      expect(export.grammar, AmountGrammar.commaDecimal);
      expect(export.rows.map((r) => r.rawAmount), ['1000,50', '-351,00']);
      expect(export.rows.last.text, 'Example fund');
      expect(export.rows.first.date, DateTime(2026, 2, 3));
    });

    test('returns null for a table with no known header', () {
      expect(
        readBankExport([
          ['Foo', 'Bar'],
          ['1', '2'],
        ]),
        isNull,
      );
    });

    test('counts a dated row with no amount as skipped', () {
      final export = readBankExport([
        ['Reskontradatum', 'Text', 'Belopp'],
        ['2026-01-05', 'NO AMOUNT', ''],
      ])!;

      expect(export.rows, isEmpty);
      expect(export.skipped, 1);
    });
  });

  test('parsed amounts read under the format grammar', () {
    final export = readBankExport(_handelsbanken())!;
    final parsed = parseStatementRows(
      rows: export.rows,
      amountFormat: export.grammar,
    );

    final statement = parsed as StatementParsed;
    expect(statement.rows.map((r) => r.amount), [-123.45, 12345.0]);
    expect(statement.needsInput, isEmpty);
  });
}
