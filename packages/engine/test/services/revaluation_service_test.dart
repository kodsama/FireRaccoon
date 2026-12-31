import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

class _MarketApi implements FireflyService {
  _MarketApi({this.existing = const []});

  final List<Account> existing;
  final created = <({String name, String type})>[];
  final posted = <Transaction>[];
  final lookedUp = <String>[];

  @override
  Future<List<Account>> getAccounts({
    List<String> types = const ['asset', 'liability'],
  }) async {
    lookedUp.addAll(types);
    return [
      for (final a in existing)
        if (types.contains(a.type)) a,
    ];
  }

  @override
  Future<Account> createAccount({
    required String name,
    required String type,
    required String currencyCode,
    String? role,
    String? notes,
    DateTime? monthlyPaymentDate,
  }) async {
    created.add((name: name, type: type));
    return _account(id: 'new-$type', name: name, type: type, balance: 0);
  }

  @override
  Future<Transaction> createTransaction(Transaction transaction) async {
    posted.add(transaction);
    return transaction;
  }

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Account _account({
  required String id,
  required String name,
  required String type,
  required double balance,
}) => Account(
  id: id,
  name: name,
  type: type,
  role: 'defaultAsset',
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

final _date = DateTime(2026, 12, 1);

void main() {
  group('RevaluationService.store', () {
    test('a rise posts a deposit from the revenue market account', () async {
      final api = _MarketApi(
        existing: [
          _account(
            id: 'm1',
            name: kMarketChangesAccountName,
            type: 'revenue',
            balance: 0,
          ),
        ],
      );
      final isk = _account(
        id: 'isk',
        name: 'Avanza ISK',
        type: 'asset',
        balance: 10000,
      );

      final written = await RevaluationService(api)
          .store(account: isk, target: 12345.5, date: _date);

      expect(written, isNotNull);
      final tx = api.posted.single;
      expect(tx.type, 'deposit');
      expect(tx.amount, 2345.5);
      expect(tx.sourceId, 'm1');
      expect(tx.destinationId, 'isk');
      expect(tx.tags, [kRevaluationTag]);
      expect(api.created, isEmpty);
    });

    test('a fall posts a withdrawal to the expense market account', () async {
      final api = _MarketApi(
        existing: [
          _account(
            id: 'm2',
            name: kMarketChangesAccountName,
            type: 'expense',
            balance: 0,
          ),
        ],
      );
      final house = _account(
        id: 'house',
        name: 'Flat',
        type: 'asset',
        balance: 5000000,
      );

      await RevaluationService(api)
          .store(account: house, target: 4800000, date: _date);

      final tx = api.posted.single;
      expect(tx.type, 'withdrawal');
      expect(tx.amount, 200000);
      expect(tx.sourceId, 'house');
      expect(tx.destinationId, 'm2');
      expect(api.lookedUp, ['expense']);
    });

    test('the market account is created on first use under its name', () async {
      final api = _MarketApi();
      final isk = _account(
        id: 'isk',
        name: 'Avanza ISK',
        type: 'asset',
        balance: 0,
      );

      await RevaluationService(api)
          .store(account: isk, target: 500, date: _date);

      expect(api.created.single, (
        name: kMarketChangesAccountName,
        type: 'revenue',
      ));
      expect(api.posted.single.sourceId, 'new-revenue');
    });

    test(
      'nothing is posted when the value already matches the balance',
      () async {
        final api = _MarketApi();
        final isk = _account(
          id: 'isk',
          name: 'Avanza ISK',
          type: 'asset',
          balance: 900.001,
        );

        final written = await RevaluationService(api)
            .store(account: isk, target: 900, date: _date);

        expect(written, isNull);
        expect(api.posted, isEmpty);
        expect(api.lookedUp, isEmpty);
      },
    );
  });
}
