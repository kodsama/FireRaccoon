/// Splits a delimited text export into rows of cells.
///
/// The delimiter is whichever of `;` and `,` the first non-empty line uses more
/// often, because Swedish bank exports use `;` and their decimal comma, and a
/// fixed `,` would tear every amount in two. A quoted cell may hold the
/// delimiter, a line break, or a doubled quote.
List<List<String>> parseDelimitedTable(String input) {
  final text = input.startsWith('﻿') ? input.substring(1) : input;
  final delimiter = _sniffDelimiter(text);
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;

  void endCell() {
    row.add(cell.toString());
    cell.clear();
  }

  void endRow() {
    endCell();
    rows.add(row);
    row = <String>[];
  }

  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (quoted) {
      if (char == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(char);
      }
    } else if (char == '"') {
      quoted = true;
    } else if (char == delimiter) {
      endCell();
    } else if (char == '\n' || char == '\r') {
      if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      endRow();
    } else {
      cell.write(char);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) endRow();
  return rows;
}

String _sniffDelimiter(String text) {
  final firstLine = text
      .split(RegExp(r'\r\n|\r|\n'))
      .firstWhere((line) => line.trim().isNotEmpty, orElse: () => '');
  final semicolons = ';'.allMatches(firstLine).length;
  final commas = ','.allMatches(firstLine).length;
  return semicolons > commas ? ';' : ',';
}
