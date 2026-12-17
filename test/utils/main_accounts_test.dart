import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/utils/main_accounts.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

Account _plain(String id, {String role = 'savingAsset'}) => Account(
  id: id,
  name: id,
  type: 'asset',
  role: role,
  currentBalance: 0,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

Transaction _from(String id) => Transaction(
  id: 't-$id',
  type: 'withdrawal',
  date: DateTime(2026, 12, 1),
  amount: 1,
  description: 'x',
  sourceId: id,
  sourceName: id,
  destinationName: 'Shop',
  categoryName: 'Food',
  currencySymbol: '€',
  currencyCode: 'EUR',
);

void main() {
  group('defaultForecastAccount', () {
    test('picks the default account that moves the most money', () {
      final quiet = _plain('quiet', role: 'defaultAsset');
      final busy = _plain('busy', role: 'defaultAsset');
      final savings = _plain('savings');
      final txs = [
        _from('busy'),
        _from('busy'),
        _from('quiet'),
        ...List.filled(5, _from('savings')),
      ];
      expect(defaultForecastAccount([quiet, busy, savings], txs), busy);
    });

    test('prefers where income lands and bills leave over the busiest', () {
      final prepaid = _plain('prepaid', role: 'defaultAsset');
      final current = _plain('current', role: 'defaultAsset');
      Transaction into(String id, {required String type, String? billId}) =>
          Transaction(
            id: 't-$id-$type',
            type: type,
            date: DateTime(2026, 12, 1),
            amount: 1000,
            description: type,
            sourceId: type == 'deposit' ? null : id,
            sourceName: type == 'deposit' ? 'Employer' : id,
            destinationId: type == 'deposit' ? id : null,
            destinationName: type == 'deposit' ? id : 'Landlord',
            categoryName: 'x',
            currencySymbol: '€',
            currencyCode: 'EUR',
            billId: billId,
          );
      final txs = [
        ...List.filled(10, _from('prepaid')),
        into('current', type: 'deposit'),
        into('current', type: 'withdrawal', billId: 'rent'),
      ];

      expect(defaultForecastAccount([prepaid, current], txs), current);
    });

    test('without a default account, the busiest of all', () {
      final a = _plain('a');
      final b = _plain('b');
      expect(defaultForecastAccount([a, b], [_from('b')]), b);
    });

    test('nothing to choose from gives nothing', () {
      expect(defaultForecastAccount(const [], const []), isNull);
    });
  });

  group('resolveMainAccounts', () {
    final everyday = _plain('everyday', role: 'defaultAsset');
    final holiday = _plain('holiday');
    final rent = _plain('rent', role: 'defaultAsset');

    test('nothing picked falls back to the default account', () {
      final main = resolveMainAccounts(
        candidates: [everyday, holiday, rent],
        pickedIds: null,
        transactions: [_from('rent'), _from('rent')],
      );
      expect(main.map((a) => a.id), ['rent']);
    });

    test('picks come back in candidate order, however they were saved', () {
      final main = resolveMainAccounts(
        candidates: [everyday, holiday, rent],
        pickedIds: const ['rent', 'everyday'],
        transactions: const [],
      );
      expect(main.map((a) => a.id), ['everyday', 'rent']);
    });

    test('picks that are no longer offered fall back to the default', () {
      final main = resolveMainAccounts(
        candidates: [everyday, holiday],
        pickedIds: const ['gone', 'also-gone'],
        transactions: const [],
      );
      expect(main.map((a) => a.id), ['everyday']);
    });

    test('no accounts at all gives no main accounts', () {
      final main = resolveMainAccounts(
        candidates: const [],
        pickedIds: const ['gone'],
        transactions: const [],
      );
      expect(main, isEmpty);
    });
  });

  group('aheadOpeningAccount', () {
    final everyday = _plain('everyday', role: 'defaultAsset');
    final holiday = _plain('holiday');

    test('opens on the first main account it can forecast', () {
      final opened = aheadOpeningAccount(
        forecastable: [everyday, holiday],
        mainAccounts: [holiday, everyday],
        transactions: const [],
      );
      expect(opened, holiday);
    });

    test('skips a main account that has no forecast', () {
      final opened = aheadOpeningAccount(
        forecastable: [everyday],
        mainAccounts: [holiday, everyday],
        transactions: const [],
      );
      expect(opened, everyday);
    });

    test('with no main account, opens on the default account', () {
      final opened = aheadOpeningAccount(
        forecastable: [everyday, holiday],
        mainAccounts: const [],
        transactions: [_from('holiday')],
      );
      expect(opened, everyday);
    });
  });
}
