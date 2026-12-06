import 'package:fireraccoon/providers/account_classification_provider.dart';
import 'package:fireraccoon/utils/wealth_buckets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

Account _account(
  String name, {
  String type = 'asset',
  String role = 'defaultAsset',
}) {
  return Account(
    id: name,
    name: name,
    type: type,
    role: role,
    currentBalance: 0,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

void main() {
  group('wealthBucketFor', () {
    test('a liability is debt whatever its classification', () {
      final loan = _account('Mortgage', type: 'liability');

      expect(wealthBucketFor(loan, AccountCategory.asset), WealthBucket.debts);
    });

    test('a credit card is debt', () {
      expect(
        wealthBucketFor(
          _account('Visa', role: 'ccAsset'),
          AccountCategory.creditCard,
        ),
        WealthBucket.debts,
      );
    });

    test('a name with a pension word is pension, even when invested', () {
      expect(
        wealthBucketFor(_account('Tjänstepension'), AccountCategory.investment),
        WealthBucket.pension,
      );
    });

    test('a name with a home word is home', () {
      expect(
        wealthBucketFor(_account('Bostad Stockholm'), AccountCategory.asset),
        WealthBucket.home,
      );
    });

    test('an investment without a home or pension name is investments', () {
      expect(
        wealthBucketFor(_account('Index fund'), AccountCategory.investment),
        WealthBucket.investments,
      );
    });

    test('anything else is cash, savings included', () {
      expect(
        wealthBucketFor(_account('Everyday'), AccountCategory.asset),
        WealthBucket.cash,
      );
      expect(
        wealthBucketFor(_account('Buffer'), AccountCategory.savings),
        WealthBucket.cash,
      );
    });
  });

  group('wealthValueFor', () {
    test('a liability counts negative whatever sign Firefly reports', () {
      final loan = _account('Loan', type: 'liability');

      expect(wealthValueFor(loan, 300), -300);
      expect(wealthValueFor(loan, -300), -300);
    });

    test(
      'an asset keeps its sign, so an overdrawn account reduces the total',
      () {
        expect(wealthValueFor(_account('Checking'), -40), -40);
        expect(wealthValueFor(_account('Checking'), 40), 40);
      },
    );
  });
}
