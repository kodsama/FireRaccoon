import 'package:fireraccoon/providers/account_classification_provider.dart';
import 'package:fireraccoon/utils/access_speed.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';

Account _account(
  String id, {
  String name = 'Account',
  String type = 'asset',
  String role = 'defaultAsset',
  double balance = 100,
}) => Account(
  id: id,
  name: name,
  type: type,
  role: role,
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

void main() {
  AccessSpeed? speed(
    Account account, {
    Map<String, AccountCategory> classifications = const {},
    Map<String, AccessSpeed> overrides = const {},
  }) => accessSpeedFor(account, classifications, overrides);

  group('accessSpeedFor', () {
    test('checking and savings are available now', () {
      expect(speed(_account('a')), AccessSpeed.now);
      expect(speed(_account('b', role: 'savingAsset')), AccessSpeed.now);
      expect(speed(_account('c', role: 'cashWalletAsset')), AccessSpeed.now);
    });

    test('investment accounts take days', () {
      expect(
        speed(_account('a', name: 'ISK Avanza', role: 'investment')),
        AccessSpeed.withinDays,
      );
      expect(
        speed(
          _account('b'),
          classifications: {'b': AccountCategory.investment},
        ),
        AccessSpeed.withinDays,
      );
    });

    test('pension and property are locked by name', () {
      expect(
        speed(_account('a', name: 'Tjänstepension Alecta (pension)')),
        AccessSpeed.locked,
      );
      expect(
        speed(_account('b', name: 'Property in Lyon')),
        AccessSpeed.locked,
      );
    });

    test('cards and loans are not money in hand', () {
      expect(speed(_account('a', role: 'ccAsset')), isNull);
      expect(speed(_account('b', type: 'liability')), isNull);
    });

    test('an override beats the classification and the name', () {
      expect(
        speed(
          _account('a', name: 'Pension', role: 'investment'),
          overrides: {'a': AccessSpeed.now},
        ),
        AccessSpeed.now,
      );
    });

    test('an override does not turn a loan into money', () {
      expect(
        speed(
          _account('a', type: 'liability'),
          overrides: {'a': AccessSpeed.now},
        ),
        isNull,
      );
    });
  });

  group('balanceBySpeed', () {
    test('sums each speed and skips what is not money in hand', () {
      final totals = balanceBySpeed(
        [
          _account('a', balance: 1000),
          _account('b', role: 'savingAsset', balance: 500),
          _account('c', name: 'Funds', role: 'investment', balance: 4000),
          _account('d', name: 'Pension', balance: 9000),
          _account('e', role: 'ccAsset', balance: -300),
          _account('f', balance: 250),
        ],
        const {},
        {'f': AccessSpeed.locked},
      );
      expect(totals, {
        AccessSpeed.now: 1500,
        AccessSpeed.withinDays: 4000,
        AccessSpeed.locked: 9250,
      });
    });
  });

  test('fromName reads a stored name and rejects junk', () {
    expect(AccessSpeed.fromName('withinDays'), AccessSpeed.withinDays);
    expect(AccessSpeed.fromName('soon'), isNull);
    expect(AccessSpeed.fromName(null), isNull);
  });
}
