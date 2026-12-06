import 'money.dart';

/// One line of an Avanza holdings export. [paidIn] is what was spent acquiring
/// the holding, when the export states it.
class AvanzaHolding {
  const AvanzaHolding({required this.name, required this.value, this.paidIn});

  final String name;
  final double value;
  final double? paidIn;
}

class AvanzaHoldings {
  const AvanzaHoldings(this.holdings);

  final List<AvanzaHolding> holdings;

  double get value =>
      roundMoney(holdings.fold(0.0, (sum, holding) => sum + holding.value));

  /// Null when the export did not state what anything cost.
  double? get paidIn {
    final stated = holdings.where((holding) => holding.paidIn != null);
    if (stated.isEmpty) return null;
    return roundMoney(
      stated.fold(0.0, (sum, holding) => sum + holding.paidIn!),
    );
  }
}

class AvanzaHoldingsFormatException implements Exception {
  const AvanzaHoldingsFormatException(this.message);

  final String message;

  @override
  String toString() => 'AvanzaHoldingsFormatException: $message';
}

const _nameHeaders = ['värdepapper', 'namn', 'instrument'];
const _valueHeaders = ['marknadsvärde', 'market value'];
const _paidInHeaders = ['anskaffningsvärde', 'anskaffat', 'köpvärde'];

/// Reads a holdings export in the semicolon form Avanza writes, with a comma
/// for the decimal and possibly a space between thousands. Columns are found
/// by their headers, so a reordered export still reads. Total rows are left
/// out, and a row whose value is not a number is skipped rather than guessed.
AvanzaHoldings parseAvanzaHoldings(String csv) {
  final lines = csv
      .replaceFirst('﻿', '')
      .split(RegExp(r'\r?\n'))
      .where((line) => line.trim().isNotEmpty)
      .toList();
  if (lines.isEmpty) {
    throw const AvanzaHoldingsFormatException('the export is empty');
  }

  final header = [
    for (final cell in lines.first.split(';')) cell.trim().toLowerCase(),
  ];
  final nameColumn = _column(header, _nameHeaders);
  final paidInColumn = _column(header, _paidInHeaders);
  final valueColumn = _column(header, _valueHeaders) ?? header.indexOf('värde');
  if (nameColumn == null || valueColumn < 0) {
    throw const AvanzaHoldingsFormatException(
      'no name or market value column in the header',
    );
  }

  final holdings = <AvanzaHolding>[];
  for (final line in lines.skip(1)) {
    final row = line.split(';');
    if (row.length <= valueColumn || row.length <= nameColumn) continue;
    final name = row[nameColumn].trim();
    if (name.isEmpty || _isTotal(name)) continue;
    final value = _number(row[valueColumn]);
    if (value == null) continue;
    final paidIn = paidInColumn == null || row.length <= paidInColumn
        ? null
        : _number(row[paidInColumn]);
    holdings.add(AvanzaHolding(name: name, value: value, paidIn: paidIn));
  }
  if (holdings.isEmpty) {
    throw const AvanzaHoldingsFormatException('no holdings with a value');
  }
  return AvanzaHoldings(holdings);
}

/// The first column whose header contains the earliest candidate, or null.
int? _column(List<String> header, List<String> candidates) {
  for (final candidate in candidates) {
    final index = header.indexWhere((cell) => cell.contains(candidate));
    if (index >= 0) return index;
  }
  return null;
}

bool _isTotal(String name) {
  final lower = name.toLowerCase();
  return lower.startsWith('summa') || lower.startsWith('total');
}

double? _number(String raw) {
  final cleaned = raw
      .replaceAll(RegExp(r'[\s  ]'), '')
      .replaceAll(RegExp('kr', caseSensitive: false), '')
      .replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}
