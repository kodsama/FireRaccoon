import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Account _createAccount({
  required String id,
  required String name,
  required String type,
  required String role,
}) {
  return Account(
    id: id,
    name: name,
    type: type,
    role: role,
    currentBalance: 100.0,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

void main() {
  group('getCategoryForAccount', () {
    test('unknown stored category names fall back to asset', () {
      expect(AccountCategory.fromName('unknown'), AccountCategory.asset);
    });

    test('defaults to asset for standard asset account', () {
      final acc = _createAccount(
        id: '1',
        name: 'Checking',
        type: 'asset',
        role: 'defaultAsset',
      );
      expect(getCategoryForAccount(acc, {}), AccountCategory.asset);
    });

    test('defaults to creditCard for ccAsset role', () {
      final acc = _createAccount(
        id: '2',
        name: 'Visa',
        type: 'asset',
        role: 'ccAsset',
      );
      expect(getCategoryForAccount(acc, {}), AccountCategory.creditCard);
    });

    test('defaults to liability for liability account', () {
      final acc = _createAccount(
        id: '3',
        name: 'Mortgage',
        type: 'liability',
        role: 'defaultAsset',
      );
      expect(getCategoryForAccount(acc, {}), AccountCategory.liability);
    });

    test('defaults to savings for savingAsset role or savings name', () {
      final accRole = _createAccount(
        id: '10',
        name: 'Emergency Fund',
        type: 'asset',
        role: 'savingAsset',
      );
      expect(getCategoryForAccount(accRole, {}), AccountCategory.savings);

      final accName = _createAccount(
        id: '11',
        name: 'High Yield Savings',
        type: 'asset',
        role: 'defaultAsset',
      );
      expect(getCategoryForAccount(accName, {}), AccountCategory.savings);
    });

    test('reads Scandinavian savings and investment names', () {
      AccountCategory of(String name) => getCategoryForAccount(
        _createAccount(
          id: name,
          name: name,
          type: 'asset',
          role: 'defaultAsset',
        ),
        const {},
      );

      expect(of('Gemensamt Sparkonto'), AccountCategory.savings);
      expect(of('Buffert spar'), AccountCategory.savings);
      expect(of('BSU Sparekonto'), AccountCategory.savings);
      expect(of('Avanza ISK'), AccountCategory.investment);
      expect(of('Investeringssparkonto'), AccountCategory.investment);
      expect(of('Nordnet Fond'), AccountCategory.investment);
      expect(of('Indexfonds'), AccountCategory.investment);
      // Banks named for saving still hold current accounts, and "isk" inside a
      // word is not the account type.
      expect(of('Sparbanken lönekonto'), AccountCategory.asset);
      expect(of('Sparkasse Girokonto'), AccountCategory.asset);
      expect(of('Risk buffer'), AccountCategory.asset);
    });

    test('uses custom classification override when present', () {
      final acc = _createAccount(
        id: '4',
        name: 'My Custom Brokerage',
        type: 'asset',
        role: 'defaultAsset',
      );
      final customMap = {'4': AccountCategory.investment};
      expect(getCategoryForAccount(acc, customMap), AccountCategory.investment);
    });
  });

  group('accountCategoriesFrom', () {
    test('reads the map Firefly returns and the JSON the device keeps', () {
      const stored = {'1': 'savings', '2': 'investment'};
      const expected = {
        '1': AccountCategory.savings,
        '2': AccountCategory.investment,
      };

      expect(accountCategoriesFrom(stored), expected);
      expect(
        accountCategoriesFrom('{"1":"savings","2":"investment"}'),
        expected,
      );
    });

    test('anything unreadable is none set', () {
      expect(accountCategoriesFrom(null), isEmpty);
      expect(accountCategoriesFrom('{bad'), isEmpty);
      // Firefly keeps an empty map as an empty PHP array.
      expect(accountCategoriesFrom(const []), isEmpty);
    });
  });

  test('savings, investments and cards are kept out of spending', () {
    expect(
      [
        for (final category in AccountCategory.values)
          if (category.keptOutOfSpending) category,
      ],
      [
        AccountCategory.savings,
        AccountCategory.creditCard,
        AccountCategory.investment,
      ],
    );
  });
}
