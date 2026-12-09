import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Account _loan({
  String direction = 'credit',
  double? opening,
  double balance = -700,
}) => Account(
  id: 'L',
  name: 'Loan',
  type: 'liability',
  role: 'defaultAsset',
  liabilityType: 'loan',
  liabilityDirection: direction,
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  openingBalance: opening,
);

Transaction _tx(
  String type,
  double amount,
  DateTime date, {
  required String sourceId,
  required String destinationId,
}) => Transaction(
  id: '${date.millisecondsSinceEpoch}$amount',
  type: type,
  date: date,
  amount: amount,
  description: 'row',
  sourceName: sourceId == 'L' ? 'Loan' : 'Other',
  destinationName: destinationId == 'L' ? 'Loan' : 'Other',
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  sourceId: sourceId,
  destinationId: destinationId,
);

Transaction _draw(double amount, DateTime date) =>
    _tx('withdrawal', amount, date, sourceId: 'L', destinationId: 'E');

Transaction _repay(double amount, DateTime date) =>
    _tx('deposit', amount, date, sourceId: 'R', destinationId: 'L');

void main() {
  final today = DateTime(2026, 12, 8);

  test(
    'no opening balance: draws and repayments over years, future skipped',
    () {
      final stats = liabilityStats(
        account: _loan(),
        today: today,
        transactions: [
          _draw(1000, DateTime(2021, 3, 1)),
          _draw(200, DateTime(2022, 5, 1)),
          _repay(300, DateTime(2023, 1, 1)),
          _repay(200, DateTime(2026, 12, 8)),
          _repay(300, DateTime(2026, 12, 9)),
        ],
      );
      expect(stats.borrowed, 1200);
      expect(stats.paidBack, 500);
      expect(stats.owed, 700);
      expect(stats.progress, closeTo(500 / 1200, 1e-9));
    },
  );

  test('opening balance counts as borrowed and its own journal is ignored', () {
    final stats = liabilityStats(
      account: _loan(opening: -1000, balance: -600),
      today: today,
      transactions: [
        _tx(
          'opening balance',
          1000,
          DateTime(2020, 1, 1),
          sourceId: 'O',
          destinationId: 'L',
        ),
        _repay(400, DateTime(2024, 1, 1)),
      ],
    );
    expect(stats.borrowed, 1000);
    expect(stats.paidBack, 400);
  });

  test('transfer from an asset is a repayment', () {
    final stats = liabilityStats(
      account: _loan(),
      today: today,
      transactions: [
        _draw(500, DateTime(2024, 1, 1)),
        _tx(
          'transfer',
          100,
          DateTime(2024, 2, 1),
          sourceId: 'A',
          destinationId: 'L',
        ),
      ],
    );
    expect(stats.paidBack, 100);
  });

  test('debit liability mirrors the direction', () {
    final stats = liabilityStats(
      account: _loan(direction: 'debit', balance: 700),
      today: today,
      transactions: [
        _repay(1000, DateTime(2024, 1, 1)),
        _draw(300, DateTime(2024, 6, 1)),
      ],
    );
    expect(stats.borrowed, 1000);
    expect(stats.paidBack, 300);
  });

  test('nothing paid gives no progress', () {
    final stats = liabilityStats(
      account: _loan(opening: -1000, balance: -1000),
      today: today,
      transactions: const [],
    );
    expect(stats.progress, isNull);
  });
}
