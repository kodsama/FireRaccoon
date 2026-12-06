import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

void main() {
  group('HomeEquity', () {
    test('owner share is value less loan less association debt', () {
      const home = HomeEquity(
        value: 3000000,
        loan: 1800000,
        associationShare: 250000,
      );

      expect(home.equity, 950000);
    });

    test('split bar sums to one over the value', () {
      const home = HomeEquity(
        value: 4000000,
        loan: 2000000,
        associationShare: 1000000,
      );

      final split = home.split;

      expect(split.loan, closeTo(0.5, 1e-9));
      expect(split.association, closeTo(0.25, 1e-9));
      expect(split.yours, closeTo(0.25, 1e-9));
      expect(split.loan + split.association + split.yours, closeTo(1, 1e-9));
    });

    test('a home worth less than its debts gives the owner no share', () {
      const home = HomeEquity(
        value: 1000000,
        loan: 1500000,
        associationShare: 500000,
      );

      expect(home.equity, -1000000);

      final split = home.split;

      expect(split.yours, 0);
      expect(split.loan, closeTo(0.75, 1e-9));
      expect(split.association, closeTo(0.25, 1e-9));
    });

    test('a home with nothing against it is all the owner', () {
      const home = HomeEquity(value: 800000, loan: 0, associationShare: 0);

      expect(home.split.yours, 1);
      expect(home.split.loan, 0);
    });

    test('an empty home has no bar to draw', () {
      const home = HomeEquity(value: 0, loan: 0, associationShare: 0);

      expect(home.split.yours, 0);
      expect(home.split.loan, 0);
      expect(home.split.association, 0);
    });
  });
}
