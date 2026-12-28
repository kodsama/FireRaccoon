import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:fireraccoon/utils/xlsx_table.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a workbook in memory from invented sheet and string table XML.
Uint8List _workbook({required String sheet, String? sharedStrings}) {
  final archive = Archive()
    ..addFile(ArchiveFile.string('xl/worksheets/sheet1.xml', sheet));
  if (sharedStrings != null) {
    archive.addFile(ArchiveFile.string('xl/sharedStrings.xml', sharedStrings));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

const String _sheetNs =
    'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"';

void main() {
  test('reads shared, inline and numeric cells, keeping blank columns', () {
    final bytes = _workbook(
      sharedStrings:
          '<sst $_sheetNs><si><t>Date</t></si><si><t>Amount</t></si>'
          '<si><r><t>Ab</t></r><r><t>c</t></r></si></sst>',
      sheet:
          '<worksheet $_sheetNs><sheetData>'
          '<row r="1"><c r="A1" t="s"><v>0</v></c>'
          '<c r="C1" t="s"><v>1</v></c></row>'
          '<row r="2"><c r="A2"><v>46000</v></c>'
          '<c r="B2" t="inlineStr"><is><t>Äpple Shop</t></is></c>'
          '<c r="C2"><v>-99.5</v></c></row>'
          '<row r="3"><c r="A3" t="s"><v>2</v></c><c r="B3"/></row>'
          '</sheetData></worksheet>',
    );

    expect(readXlsxTable(bytes), [
      ['Date', '', 'Amount'],
      ['46000', 'Äpple Shop', '-99.5'],
      ['Abc', ''],
    ]);
  });

  test('a cell placed past the last column is refused, not padded to', () {
    final bytes = _workbook(
      sheet:
          '<worksheet $_sheetNs><sheetData>'
          '<row r="1"><c r="ZZZZZZ1"><v>1</v></c></row>'
          '</sheetData></worksheet>',
    );
    expect(() => readXlsxTable(bytes), throwsFormatException);
  });

  test('a part that unpacks to more than any export is refused', () {
    final bytes = _workbook(sheet: ' ' * (64 * 1024 * 1024 + 1));
    expect(bytes.length, lessThan(1024 * 1024));
    expect(() => readXlsxTable(bytes), throwsFormatException);
  });

  test('reads a workbook with no string table, numbers only', () {
    final bytes = _workbook(
      sheet:
          '<worksheet $_sheetNs><sheetData>'
          '<row r="1"><c r="A1"><v>1</v></c><c r="B1"><v>2</v></c></row>'
          '</sheetData></worksheet>',
    );

    expect(readXlsxTable(bytes), [
      ['1', '2'],
    ]);
  });

  test('a shared string index that is missing or not a number reads empty', () {
    final bytes = _workbook(
      sharedStrings: '<sst $_sheetNs><si><t>Only</t></si></sst>',
      sheet:
          '<worksheet $_sheetNs><sheetData>'
          '<row r="1"><c r="A1" t="s"><v>5</v></c>'
          '<c r="B1" t="s"><v>x</v></c></row>'
          '</sheetData></worksheet>',
    );

    expect(readXlsxTable(bytes), [
      ['', ''],
    ]);
  });

  test('a file that is not a zip is refused with a FormatException', () {
    expect(
      () => readXlsxTable(Uint8List.fromList([1, 2, 3, 4])),
      throwsFormatException,
    );
  });

  test('a workbook without a first worksheet is refused', () {
    final archive = Archive()
      ..addFile(ArchiveFile.string('xl/workbook.xml', '<workbook/>'));
    final bytes = Uint8List.fromList(ZipEncoder().encode(archive));

    expect(() => readXlsxTable(bytes), throwsFormatException);
  });

  test('a Revolut-shaped sheet reads through the bank export reader', () {
    final bytes = _workbook(
      sharedStrings:
          '<sst $_sheetNs><si><t>Type</t></si><si><t>Completed Date</t></si>'
          '<si><t>Description</t></si><si><t>Amount</t></si>'
          '<si><t>Currency</t></si><si><t>State</t></si>'
          '<si><t>Invented Cafe</t></si><si><t>COMPLETED</t></si>'
          '<si><t>CARD_PAYMENT</t></si><si><t>SEK</t></si></sst>',
      sheet:
          '<worksheet $_sheetNs><sheetData>'
          '<row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c>'
          '<c r="C1" t="s"><v>2</v></c><c r="D1" t="s"><v>3</v></c>'
          '<c r="E1" t="s"><v>4</v></c><c r="F1" t="s"><v>5</v></c></row>'
          '<row r="2"><c r="A2" t="s"><v>8</v></c><c r="B2"><v>45659.6</v></c>'
          '<c r="C2" t="s"><v>6</v></c><c r="D2"><v>-12.5</v></c>'
          '<c r="E2" t="s"><v>9</v></c><c r="F2" t="s"><v>7</v></c></row>'
          '</sheetData></worksheet>',
    );

    final export = readBankExport(readXlsxTable(bytes))!;

    expect(export.format, BankExportFormat.revolut);
    expect(export.rows.single.rawAmount, '-12.5');
    expect(export.rows.single.text, 'Invented Cafe');
    expect(export.rows.single.date, DateTime(2025, 1, 2));
  });
}
