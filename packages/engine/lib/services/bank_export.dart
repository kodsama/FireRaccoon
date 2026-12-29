import '../utils/bank_amount.dart';
import '../utils/name_matching.dart';
import 'statement_matching.dart';

enum BankExportFormat { handelsbanken, bankNorwegian, revolut, avanza }

/// One bank export read into statement rows, with the account it names when
/// the bank prints one.
class BankExport {
  const BankExport({
    required this.format,
    required this.grammar,
    required this.rows,
    required this.skipped,
    this.accountDigits,
  });

  final BankExportFormat format;

  /// Fixed by the bank's own format: Swedish banks print a decimal comma, and
  /// the card and Revolut exports print numeric cells with a dot.
  final AmountGrammar grammar;

  final List<RawStatementRow> rows;

  /// Rows that carried something but were not statement lines: pending or
  /// unfinished Revolut transfers, rows of another currency, rows without a
  /// date or amount.
  final int skipped;

  /// The account number the export prints, digits only.
  final String? accountDigits;
}

/// Reads [table] as a bank export, or returns null when no known header is
/// found.
///
/// The header row decides the format, not the file name, and columns are
/// looked up by their labels so a reordered export still reads. [currencyCode]
/// keeps only the rows of that currency on exports that carry one per row.
BankExport? readBankExport(List<List<String>> table, {String? currencyCode}) {
  for (var index = 0; index < table.length; index++) {
    final columns = _columnsOf(table[index]);
    final layout = _layoutFor(columns);
    if (layout == null) continue;
    return _read(table, index, columns, layout, currencyCode);
  }
  return null;
}

class _Layout {
  const _Layout({
    required this.format,
    required this.grammar,
    required this.date,
    required this.amount,
    required this.text,
    this.bookDate,
    this.fallbackDate,
    this.state,
    this.currency,
    this.fee,
    this.kind,
  });

  final BankExportFormat format;
  final AmountGrammar grammar;
  final String date;
  final String? fallbackDate;
  final String? bookDate;
  final String amount;
  final String text;
  final String? state;
  final String? currency;

  /// Charged on top of the amount, so the account moved by both.
  final String? fee;
  final String? kind;
}

/// A transfer's fee is a line of its own, as the ledger books it. Any other fee
/// is part of what the purchase cost. The import-bank-statement skill reads the
/// export the same way.
const _separateFeeKind = 'transfer';
const _separateFeeText = 'Bank transfer fee';

_Layout? _layoutFor(Map<String, int> columns) {
  bool has(String label) => columns.containsKey(label);

  if (has('TransactionDate') && has('Text') && has('Amount')) {
    return const _Layout(
      format: BankExportFormat.bankNorwegian,
      grammar: AmountGrammar.dotDecimal,
      date: 'TransactionDate',
      bookDate: 'BookDate',
      amount: 'Amount',
      text: 'Text',
    );
  }
  if (has('Completed Date') && has('Description') && has('Amount')) {
    return const _Layout(
      format: BankExportFormat.revolut,
      grammar: AmountGrammar.dotDecimal,
      date: 'Completed Date',
      amount: 'Amount',
      text: 'Description',
      state: 'State',
      currency: 'Currency',
      fee: 'Fee',
      kind: 'Type',
    );
  }
  if (has('Datum') && has('Belopp') && has('Värdepapper/beskrivning')) {
    return const _Layout(
      format: BankExportFormat.avanza,
      grammar: AmountGrammar.commaDecimal,
      date: 'Datum',
      amount: 'Belopp',
      text: 'Värdepapper/beskrivning',
    );
  }
  if (has('Belopp') && (has('Reskontradatum') || has('Text'))) {
    return const _Layout(
      format: BankExportFormat.handelsbanken,
      grammar: AmountGrammar.commaDecimal,
      date: 'Transaktionsdatum',
      fallbackDate: 'Reskontradatum',
      bookDate: 'Reskontradatum',
      amount: 'Belopp',
      text: 'Text',
    );
  }
  return null;
}

Map<String, int> _columnsOf(List<String> cells) => {
  for (var i = 0; i < cells.length; i++)
    if (cells[i].trim().isNotEmpty) cells[i].trim(): i,
};

BankExport _read(
  List<List<String>> table,
  int headerIndex,
  Map<String, int> columns,
  _Layout layout,
  String? currencyCode,
) {
  String cell(List<String> row, String? label) {
    if (label == null) return '';
    final index = columns[label];
    if (index == null || index >= row.length) return '';
    return row[index].trim();
  }

  final rows = <RawStatementRow>[];
  var skipped = 0;
  for (var index = headerIndex + 1; index < table.length; index++) {
    final line = table[index];
    if (line.every((value) => value.trim().isEmpty)) continue;

    final state = cell(line, layout.state);
    final currency = cell(line, layout.currency);
    final date =
        _readDate(cell(line, layout.date)) ??
        _readDate(cell(line, layout.fallbackDate));
    final rawAmount = _stripSpaces(cell(line, layout.amount));
    final wrongState = layout.state != null && state != 'COMPLETED';
    final wrongCurrency =
        currencyCode != null && currency.isNotEmpty && currency != currencyCode;
    if (date == null || rawAmount.isEmpty || wrongState || wrongCurrency) {
      skipped++;
      continue;
    }
    final fee = double.tryParse(_stripSpaces(cell(line, layout.fee))) ?? 0;
    final amount = double.tryParse(rawAmount);
    final separateFee =
        cell(line, layout.kind).toLowerCase() == _separateFeeKind;
    final bookDate = _readDate(cell(line, layout.bookDate));
    rows.add(
      RawStatementRow(
        rowId: '$index',
        date: date,
        bookDate: bookDate,
        rawAmount: fee == 0 || amount == null || separateFee
            ? rawAmount
            : (amount - fee).toStringAsFixed(2),
        text: cell(line, layout.text),
      ),
    );
    if (fee != 0 && separateFee) {
      rows.add(
        RawStatementRow(
          rowId: '$index-fee',
          date: date,
          bookDate: bookDate,
          rawAmount: (-fee).toStringAsFixed(2),
          text: _separateFeeText,
        ),
      );
    }
  }

  return BankExport(
    format: layout.format,
    grammar: layout.grammar,
    rows: rows,
    skipped: skipped,
    accountDigits: layout.format == BankExportFormat.handelsbanken
        ? _accountDigitsAbove(table, headerIndex)
        : null,
  );
}

final RegExp _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})');

/// ISO dates, as Handelsbanken prints them, or an Excel day serial, as the
/// Revolut and Bank Norwegian sheets store them. The serial's fraction is the
/// time of day, which a statement line does not carry.
DateTime? _readDate(String raw) {
  final iso = _isoDate.firstMatch(raw);
  if (iso != null) {
    return DateTime(
      int.parse(iso.group(1)!),
      int.parse(iso.group(2)!),
      int.parse(iso.group(3)!),
    );
  }
  final serial = double.tryParse(raw);
  if (serial == null || serial < 1) return null;
  return DateTime(1899, 12, 30 + serial.floor());
}

final RegExp _trailingAccountNumber = RegExp(r'([0-9][0-9 ]{6,}[0-9])$');

/// The account line sits above the column headers, as the bank's own name
/// followed by its number, `Joint Current 12 345 678`.
String? _accountDigitsAbove(List<List<String>> table, int headerIndex) {
  for (var index = 0; index < headerIndex; index++) {
    if (table[index].isEmpty) continue;
    final label = table[index].first.replaceAll(' ', ' ').trim();
    final match = _trailingAccountNumber.firstMatch(label);
    if (match != null) return digitsOnly(match.group(1)!);
  }
  return null;
}

final RegExp _whitespaceRun = RegExp(r'[\s  ]+');

/// Bank amounts group thousands with spaces, sometimes non-breaking ones.
String _stripSpaces(String raw) => raw.replaceAll(_whitespaceRun, '');
