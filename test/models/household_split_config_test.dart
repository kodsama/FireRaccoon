import 'package:fireraccoon/models/people_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HouseholdSplitConfig', () {
    test('defaults to the shared tag and no ratio', () {
      const config = HouseholdSplitConfig();
      expect(config.sharedTag, 'shared');
      expect(config.weights, isEmpty);
    });

    test('a missing or blank tag falls back to the default', () {
      expect(
        HouseholdSplitConfig.fromJson({'sharedTag': '   '}).sharedTag,
        'shared',
      );
      expect(HouseholdSplitConfig.fromJson({}).sharedTag, 'shared');
    });

    test('round trips its tag and weights', () {
      const config = HouseholdSplitConfig(
        sharedTag: 'household',
        weights: {'a': 60, 'b': 40},
      );
      final restored = HouseholdSplitConfig.fromJson(config.toJson());
      expect(restored.sharedTag, 'household');
      expect(restored.weights, {'a': 60.0, 'b': 40.0});
    });

    test('ignores weights that are not numbers', () {
      final config = HouseholdSplitConfig.fromJson({
        'weights': {'a': 60, 'b': 'forty'},
      });
      expect(config.weights, {'a': 60.0});
    });
  });

  group('AccountOwnershipConfig household', () {
    test('is carried through the sync payload', () {
      const config = AccountOwnershipConfig(
        household: HouseholdSplitConfig(sharedTag: 'home', weights: {'a': 3}),
      );
      final restored = AccountOwnershipConfig.fromJson(config.toJson());
      expect(restored.household.sharedTag, 'home');
      expect(restored.household.weights, {'a': 3.0});
    });

    test('an older payload without a household section uses the defaults', () {
      final restored = AccountOwnershipConfig.fromJson({'version': 1});
      expect(restored.household.sharedTag, 'shared');
      expect(restored.household.weights, isEmpty);
    });

    test('copyWith replaces only the household', () {
      const config = AccountOwnershipConfig(version: 3);
      final updated = config.copyWith(
        household: const HouseholdSplitConfig(sharedTag: 'x'),
      );
      expect(updated.version, 3);
      expect(updated.household.sharedTag, 'x');
    });
  });
}
