import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Account _asset(String id, String name, double balance) => Account(
  id: id,
  name: name,
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Transaction _tx({
  required String type,
  required DateTime date,
  required double amount,
  String source = 'Checking',
  String destination = 'Shop',
  String category = '',
  List<String> tags = const [],
  String? budgetId,
}) => Transaction(
  id: '${date.millisecondsSinceEpoch}-$amount-$type',
  type: type,
  date: date,
  amount: amount,
  description: 'x',
  sourceName: source,
  destinationName: destination,
  categoryName: category,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  tags: tags,
  budgetId: budgetId,
  budgetName: budgetId == null ? null : 'Food',
);

final _revalued = _tx(
  type: 'deposit',
  date: DateTime(2026, 7, 3),
  amount: 9000,
  source: 'Market changes',
  destination: 'Avanza ISK',
  tags: const [kRevaluationTag],
);

void main() {
  group('buildRevaluation', () {
    test('a gain is a deposit into the asset from the market account', () {
      final tx = buildRevaluation(
        asset: _asset('isk', 'Avanza ISK', 100),
        market: _asset('m', 'Market changes', 0),
        delta: 250.5,
        date: DateTime(2026, 12, 1),
      );

      expect(tx.type, 'deposit');
      expect(tx.amount, 250.5);
      expect(tx.sourceName, 'Market changes');
      expect(tx.destinationId, 'isk');
      expect(tx.tags, [kRevaluationTag]);
    });

    test('a loss is a withdrawal out of the asset to the market account', () {
      final tx = buildRevaluation(
        asset: _asset('isk', 'Avanza ISK', 100),
        market: _asset('m', 'Market changes', 0),
        delta: -40,
        date: DateTime(2026, 12, 1),
      );

      expect(tx.type, 'withdrawal');
      expect(tx.amount, 40);
      expect(tx.sourceId, 'isk');
      expect(tx.destinationName, 'Market changes');
    });
  });

  group('revaluation is kept out of flow figures', () {
    final period = DateRangeBounds(
      start: DateTime(2026, 7),
      end: DateTime(2026, 8),
    );

    test('isRevaluation reads the tag on any split', () {
      expect(isRevaluation(_revalued), isTrue);
      expect(
        isRevaluation(_tx(type: 'deposit', date: period.start!, amount: 1)),
        isFalse,
      );
    });

    test('dashboard KPIs ignore revaluations but the balance keeps them', () {
      final kpis = computeDashboardKpis(
        accounts: [_asset('isk', 'Avanza ISK', 9000)],
        transactions: [
          _tx(type: 'deposit', date: DateTime(2026, 7, 5), amount: 300),
          _revalued,
        ],
        periodRange: period,
        periodLabel: 'July',
      );

      expect(kpis.periodIncome, 300);
      expect(kpis.periodSaved, 300);
    });

    test('money flow leaves a revaluation out of income and kept', () {
      final flow = computeMoneyFlow([
        _tx(
          type: 'deposit',
          date: DateTime(2026, 7, 5),
          amount: 300,
          category: 'Salary',
        ),
        _tx(
          type: 'withdrawal',
          date: DateTime(2026, 7, 6),
          amount: 100,
          category: 'Food',
        ),
        _revalued,
        _tx(
          type: 'withdrawal',
          date: DateTime(2026, 7, 7),
          amount: 4000,
          source: 'Avanza ISK',
          destination: 'Market changes',
          tags: const [kRevaluationTag],
        ),
      ], period);

      expect(flow.totalIn, 300);
      expect(flow.totalOut, 100);
      final kept = flow.uses.firstWhere((s) => s.kind == MoneyFlowKind.kept);
      expect(kept.amount, 200);
    });

    test('month recap leaves revaluations out of spending', () {
      final plain = computeMonthRecap([
        _tx(
          type: 'withdrawal',
          date: DateTime(2026, 7, 6),
          amount: 100,
          category: 'Food',
        ),
      ], DateTime(2026, 7));
      final withReval = computeMonthRecap([
        _tx(
          type: 'withdrawal',
          date: DateTime(2026, 7, 6),
          amount: 100,
          category: 'Food',
        ),
        _tx(
          type: 'withdrawal',
          date: DateTime(2026, 7, 7),
          amount: 4000,
          source: 'Avanza ISK',
          destination: 'Market changes',
          tags: const [kRevaluationTag],
        ),
      ], DateTime(2026, 7));

      expect(withReval.spending, plain.spending);
    });

    test('budget spending ignores a revaluation carrying a budget', () {
      final spent = sumBudgetSpentInRange(
        [
          _tx(
            type: 'withdrawal',
            date: DateTime(2026, 7, 6),
            amount: 100,
            budgetId: 'b1',
          ),
          _tx(
            type: 'withdrawal',
            date: DateTime(2026, 7, 7),
            amount: 4000,
            budgetId: 'b1',
            tags: const [kRevaluationTag],
          ),
        ],
        period,
        budgetId: 'b1',
      );

      expect(spent, 100);
    });

    test('the net worth sparkline still counts revaluations', () {
      final range = DateRangeBounds(
        start: DateTime(2026, 7),
        end: DateTime(2026, 8),
      );
      final line = netWorthSparkline(
        accounts: [_asset('isk', 'Avanza ISK', 9300)],
        transactions: [_revalued],
        range: range,
        netWorth: 9300,
      );

      expect(line.first, 300);
      expect(line.last, 9300);
    });
  });
}
