import 'package:fireraccoon/providers/fixed_rate_provider.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/utils/fixed_rate.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final ends = DateTime(2027, 3, 1);

  group('showFixedRateChip', () {
    test('hidden more than six months out', () {
      expect(showFixedRateChip(DateTime(2026, 8, 31), ends), isFalse);
    });
    test('shown on the first day of the window', () {
      expect(showFixedRateChip(DateTime(2026, 9, 1), ends), isTrue);
    });
    test('shown on the end date itself', () {
      expect(showFixedRateChip(DateTime(2027, 3, 1, 18), ends), isTrue);
    });
    test('hidden once the rate has ended', () {
      expect(showFixedRateChip(DateTime(2027, 3, 2), ends), isFalse);
      expect(fixedRateEnded(DateTime(2027, 3, 2), ends), isTrue);
      expect(fixedRateEnded(DateTime(2027, 3, 1), ends), isFalse);
    });
  });

  test('payment rises when the assumed rate is higher', () {
    final p = fixedRatePayments(
      owed: 1000000,
      currentRate: monthlyRate(2, 'yearly'),
      assumedYearlyPercent: 5,
    );
    expect(p.now, closeTo(baselinePayment(1000000, 0.02 / 12), 0.001));
    expect(p.after, closeTo(baselinePayment(1000000, 0.05 / 12), 0.001));
    expect(p.change, greaterThan(0));
  });

  test('FixedRateTerms round trips and rejects junk', () {
    final t = FixedRateTerms(endsOn: ends, assumedRate: 4.5);
    final back = FixedRateTerms.tryParse(t.toJson())!;
    expect(back.endsOn, ends);
    expect(back.assumedRate, 4.5);
    expect(FixedRateTerms.tryParse('x'), isNull);
    expect(FixedRateTerms.tryParse({'endsOn': 'no', 'assumedRate': 1}), isNull);
    expect(
      FixedRateTerms.tryParse({'endsOn': '2027-03-01', 'assumedRate': 'a'}),
      isNull,
    );
  });

  group('fixedRateProvider', () {
    Future<ProviderContainer> make(Map<String, Object> initial) async {
      SharedPreferences.setMockInitialValues(initial);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('saves, reloads and clears terms per account', () async {
      final c = await make({});
      expect(c.read(fixedRateProvider), isEmpty);
      c
          .read(fixedRateProvider.notifier)
          .setTerms('7', FixedRateTerms(endsOn: ends, assumedRate: 4));
      final saved = c
          .read(sharedPreferencesProvider)
          .getString(kFixedRateTermsKey)!;
      final c2 = await make({kFixedRateTermsKey: saved});
      expect(c2.read(fixedRateProvider)['7']!.assumedRate, 4);
      c2.read(fixedRateProvider.notifier).setTerms('7', null);
      expect(c2.read(fixedRateProvider), isEmpty);
    });

    test('ignores corrupt storage', () async {
      final bad = await make({kFixedRateTermsKey: '{oops'});
      expect(bad.read(fixedRateProvider), isEmpty);
      final list = await make({kFixedRateTermsKey: '[]'});
      expect(list.read(fixedRateProvider), isEmpty);
    });
  });
}
