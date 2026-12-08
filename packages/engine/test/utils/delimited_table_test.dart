import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  group('parseDelimitedTable', () {
    test('splits on semicolons when the header uses them', () {
      final table = parseDelimitedTable('Datum;Belopp\n2026-01-02;-12,50\n');

      expect(table, [
        ['Datum', 'Belopp'],
        ['2026-01-02', '-12,50'],
      ]);
    });

    test('splits on commas when the header uses them', () {
      final table = parseDelimitedTable('Date,Amount\n2026-01-02,-12.50\n');

      expect(table, [
        ['Date', 'Amount'],
        ['2026-01-02', '-12.50'],
      ]);
    });

    test(
      'keeps a delimiter, a doubled quote and a line break inside quotes',
      () {
        final table = parseDelimitedTable(
          'Text;Belopp\r\n"Shop; Annex ""A""\nline";-1,00\r\n',
        );

        expect(table, [
          ['Text', 'Belopp'],
          ['Shop; Annex "A"\nline', '-1,00'],
        ]);
      },
    );

    test('ignores a byte order mark at the start', () {
      final table = parseDelimitedTable('﻿Datum;Belopp\n');

      expect(table.first.first, 'Datum');
    });
  });
}
