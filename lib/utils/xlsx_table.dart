import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// As many columns as Excel itself allows.
const int _maxColumns = 16384;

/// Most one part of a workbook may unpack to. A bank export is a few hundred
/// kilobytes; past this the file is broken or was built to fill the memory.
const int _maxPartBytes = 64 * 1024 * 1024;

/// The first worksheet of an .xlsx file as rows of cell text.
///
/// Numbers come back as their stored text, so `46000` stays `46000` for the
/// bank parsers to read as a date serial or an amount. Empty cells in the
/// middle of a row are kept as empty strings so columns stay aligned. Throws a
/// [FormatException] when [bytes] is not a workbook.
List<List<String>> readXlsxTable(Uint8List bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);
  final sheet = archive.findFile('xl/worksheets/sheet1.xml');
  if (sheet == null) {
    throw const FormatException('workbook has no first worksheet');
  }
  final strings = _sharedStrings(archive);
  final document = XmlDocument.parse(_text(sheet));

  final rows = <List<String>>[];
  for (final row in _elements(document, 'row')) {
    final cells = <String>[];
    for (final cell in _elements(row, 'c')) {
      final column = _columnIndex(cell.getAttribute('r') ?? '');
      if (column >= _maxColumns) {
        throw const FormatException('workbook has a cell past the last column');
      }
      while (cells.length < column) {
        cells.add('');
      }
      cells.add(_cellText(cell, strings));
    }
    rows.add(cells);
  }
  return rows;
}

List<String> _sharedStrings(Archive archive) {
  final file = archive.findFile('xl/sharedStrings.xml');
  if (file == null) return const [];
  final document = XmlDocument.parse(_text(file));
  return [
    for (final item in _elements(document, 'si'))
      _elements(item, 't').map((t) => t.innerText).join(),
  ];
}

String _cellText(XmlElement cell, List<String> strings) {
  final type = cell.getAttribute('t');
  if (type == 'inlineStr') {
    return _elements(cell, 't').map((t) => t.innerText).join();
  }
  final value = _elements(cell, 'v').firstOrNull?.innerText ?? '';
  if (type == 's') {
    final index = int.tryParse(value);
    return index != null && index < strings.length ? strings[index] : '';
  }
  return value;
}

/// Zero-based column of an A1-style reference, `B7` giving 1.
int _columnIndex(String reference) {
  var column = 0;
  for (final unit in reference.codeUnits) {
    if (unit < 0x41 || unit > 0x5a) break;
    column = column * 26 + (unit - 0x40);
  }
  return column - 1;
}

String _text(ArchiveFile file) {
  if (file.size > _maxPartBytes) {
    throw const FormatException('workbook is too large');
  }
  return utf8.decode(file.content as List<int>);
}

/// SpreadsheetML puts its elements in one namespace, so they are matched on the
/// local name and any prefix the writer chose is ignored.
Iterable<XmlElement> _elements(XmlNode node, String localName) => node
    .descendants
    .whereType<XmlElement>()
    .where((element) => element.name.local == localName);
