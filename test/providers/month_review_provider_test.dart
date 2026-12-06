import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/month_review_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, Object> stored) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final november = DateTime(2026, 11);
  final closedToday = Clock.fixed(DateTime(2026, 12, 5, 9, 30));

  test('nothing is closed until a month is closed', () async {
    final container = await _container({});

    expect(container.read(monthReviewClosuresProvider), isEmpty);
  });

  test('closing a month records the day it was closed', () async {
    final container = await _container({});

    await withClock(closedToday, () async {
      await container
          .read(monthReviewClosuresProvider.notifier)
          .close(november);
    });

    expect(
      container.read(monthReviewClosuresProvider)[monthReviewKey(november)],
      DateTime(2026, 12, 5),
    );
  });

  test('a closed month is kept on the device across launches', () async {
    final first = await _container({});
    await withClock(closedToday, () async {
      await first.read(monthReviewClosuresProvider.notifier).close(november);
    });

    final prefs = await SharedPreferences.getInstance();
    final relaunched = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(relaunched.dispose);

    expect(
      relaunched.read(monthReviewClosuresProvider)[monthReviewKey(november)],
      DateTime(2026, 12, 5),
    );
  });

  test('reopening a month forgets its closing day only', () async {
    final container = await _container({
      'monthReviewClosedOn': jsonEncode({
        '2026-10': '2026-11-03',
        '2026-11': '2026-12-05',
      }),
    });

    await container.read(monthReviewClosuresProvider.notifier).reopen(november);

    expect(container.read(monthReviewClosuresProvider), {
      '2026-10': DateTime(2026, 11, 3),
    });
  });

  test('unreadable stored data reads as nothing closed', () async {
    final container = await _container({'monthReviewClosedOn': '{not json'});

    expect(container.read(monthReviewClosuresProvider), isEmpty);
  });

  group('monthReviewTransactionsProvider', () {
    final month = DateTime(2026, 11);
    final window = (start: DateTime(2025, 10), end: null);

    Transaction tx(String id, {String? sourceId, String? destinationId}) {
      return Transaction(
        id: id,
        type: 'withdrawal',
        date: DateTime(2026, 11, 2),
        amount: 10,
        description: id,
        sourceName: 'Checking',
        destinationName: 'Shop',
        categoryName: 'Food',
        currencySymbol: 'kr',
        currencyCode: 'SEK',
        sourceId: sourceId,
        destinationId: destinationId,
      );
    }

    final mine = tx('mine', sourceId: 'checking', destinationId: 'shop');
    final theirs = tx('theirs', sourceId: 'joint', destinationId: 'shop');
    final cached = [tx('cached')];

    ProviderContainer containerWith(Future<List<Transaction>> ranged) {
      final container = ProviderContainer(
        overrides: [
          rangedTransactionsProvider.overrideWith((ref, key) => ranged),
          filteredTransactionsProvider.overrideWithValue(cached),
          ownedAccountIdsProvider.overrideWithValue({'checking'}),
        ],
      );
      addTearDown(container.dispose);
      container.listen(monthReviewTransactionsProvider(month), (_, _) {});
      return container;
    }

    test('falls back to the cached transactions while the window loads', () {
      final container = containerWith(Completer<List<Transaction>>().future);

      expect(container.read(monthReviewTransactionsProvider(month)), cached);
    });

    test('reads the whole window when no person is picked', () async {
      final container = containerWith(Future.value([mine, theirs]));
      await container.read(rangedTransactionsProvider(window).future);

      expect(container.read(monthReviewTransactionsProvider(month)), [
        mine,
        theirs,
      ]);
    });

    test('keeps only the picked person accounts within the window', () async {
      final container = containerWith(Future.value([mine, theirs]));
      container.read(activePersonFilterProvider.notifier).setPersonFilter('me');
      await container.read(rangedTransactionsProvider(window).future);

      expect(container.read(monthReviewTransactionsProvider(month)), [mine]);
    });
  });
}
