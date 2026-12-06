import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  group('parseAvanzaHoldings', () {
    test('reads name, market value and cost per holding', () {
      const csv =
          'Konto;Värdepapper;Antal;Anskaffningsvärde;Marknadsvärde\n'
          'ISK;Fund Alpha;10;1 000,50;1 234,00\n'
          'ISK;Stock Beta;3;500,00;410,25\n';

      final holdings = parseAvanzaHoldings(csv);

      expect(holdings.holdings.map((h) => h.name), [
        'Fund Alpha',
        'Stock Beta',
      ]);
      expect(holdings.holdings.first.value, 1234.0);
      expect(holdings.holdings.first.paidIn, 1000.5);
      expect(holdings.value, 1644.25);
      expect(holdings.paidIn, 1500.5);
    });

    test('leaves out total rows and rows without a number', () {
      const csv =
          'Värdepapper;Marknadsvärde\n'
          'Fund Alpha;100,00\n'
          'Ingen kurs;-\n'
          'Summa;100,00\n';

      final holdings = parseAvanzaHoldings(csv);

      expect(holdings.holdings, hasLength(1));
      expect(holdings.value, 100.0);
      expect(holdings.paidIn, isNull);
    });

    test('reads a byte-order mark, CRLF lines and kr suffixes', () {
      const csv =
          '﻿Värdepapper;Marknadsvärde\r\n'
          'Fund Gamma;2 500,00 kr\r\n';

      expect(parseAvanzaHoldings(csv).value, 2500.0);
    });

    test('finds columns by header, whatever their order', () {
      const csv =
          'Marknadsvärde;Värdepapper;Anskaffningsvärde\n'
          '75,5;Fund Delta;50\n';

      final holdings = parseAvanzaHoldings(csv);

      expect(holdings.holdings.single.name, 'Fund Delta');
      expect(holdings.holdings.single.value, 75.5);
      expect(holdings.holdings.single.paidIn, 50.0);
    });

    test('a header with no value column is refused', () {
      expect(
        () => parseAvanzaHoldings('Värdepapper;Antal\nFund;3\n'),
        throwsA(isA<AvanzaHoldingsFormatException>()),
      );
    });

    test('an export with no valued holdings is refused', () {
      expect(
        () => parseAvanzaHoldings('Värdepapper;Marknadsvärde\n'),
        throwsA(isA<AvanzaHoldingsFormatException>()),
      );
      expect(
        () => parseAvanzaHoldings(''),
        throwsA(isA<AvanzaHoldingsFormatException>()),
      );
    });

    test('paid in is null when no row states a cost', () {
      const csv = 'Värdepapper;Marknadsvärde\nFund Alpha;10\n';

      expect(parseAvanzaHoldings(csv).paidIn, isNull);
    });
  });
}
