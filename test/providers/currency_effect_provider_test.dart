import 'package:clock/clock.dart';
import 'package:fireraccoon/providers/currency_effect_provider.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/mock_firefly_service.dart';

final _today = DateTime(2026, 11, 18);

const _sek = FireflyCurrency(
  id: '1',
  code: 'SEK',
  name: 'Swedish krona',
  symbol: 'kr',
);

Transaction _spend(String id, double eur, double sek) => Transaction(
  id: id,
  type: 'withdrawal',
  date: DateTime(2026, 11, 5),
  amount: eur,
  description: 'Coffee',
  sourceName: 'Revolut',
  destinationName: 'Cafe',
  categoryName: '',
  currencySymbol: '€',
  currencyCode: 'EUR',
  sourceId: 'a',
  nativeAmount: sek,
  nativeCurrencyCode: 'SEK',
);

TransactionPageResult _page(List<Transaction> txs, int page, int of) =>
    TransactionPageResult(
      transactions: txs,
      currentPage: page,
      totalPages: of,
      total: txs.length,
    );

Future<ProviderContainer> _container(
  FakeFireflyService service, {
  Map<String, Object> prefs = const {
    'periodFrom': '2026-11-01',
    'periodTo': '2026-11-30',
  },
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      apiServiceProvider.overrideWithValue(service),
      sharedPreferencesProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<CurrencyEffectResult?> _read(ProviderContainer container) => withClock(
  Clock.fixed(_today),
  () => container.read(
    currencyEffectProvider((accountId: 'a', currencyCode: 'EUR')).future,
  ),
);

FakeFireflyService _service() => FakeFireflyService(
  primaryCurrency: _sek,
  accountTransactionPages: {
    'a': {
      1: _page([_spend('1', 100, 1080)], 1, 2),
      2: _page([_spend('2', 50, 540)], 2, 2),
    },
  },
  balancesByDate: {
    'a': {'2026-10-31': 1000, '2026-11-18': 850},
  },
)..exchangeRates['EUR>SEK'] = 11;

void main() {
  test('splits the change into money moved and exchange rate', () async {
    final service = _service();
    final result = (await _read(await _container(service)))!;

    final effect = result.effect!;
    // 150 EUR spent at 10.8 is 1620 kr gone; the rest is the rate at 11.
    expect(effect.moved, closeTo(-1620, 1e-9));
    expect(effect.totalChange, closeTo(850 * 11 - 1000 * 11, 1e-9));
    expect(effect.rateEffect, closeTo(-1650 + 1620, 1e-9));
    expect(result.primaryCurrencyCode, 'SEK');
    // Every page was read, and the window ends after today's last day.
    expect(service.accountPageWindows, hasLength(2));
    expect(service.accountPageWindows.first.start, DateTime(2026, 11, 1));
    expect(service.accountPageWindows.first.end, DateTime(2026, 11, 19));
  });

  test('an account in the primary currency has nothing to split', () async {
    final service = FakeFireflyService(primaryCurrency: _sek);
    final container = await _container(service);
    final result = await withClock(
      Clock.fixed(_today),
      () => container.read(
        currencyEffectProvider((accountId: 'a', currencyCode: 'SEK')).future,
      ),
    );
    expect(result, isNull);
  });

  test('a server without rates hides the split', () async {
    final service = _service()..exchangeRates.clear();
    final result = (await _read(await _container(service)))!;
    expect(result.effect, isNull);
    expect(service.accountPageWindows, isEmpty);
  });

  test('all time has no opening day, so no split', () async {
    final result = (await _read(
      await _container(_service(), prefs: {'defaultDashboardPeriod': 'all'}),
    ))!;
    expect(result.effect, isNull);
  });

  test('a period that has not started has no split', () async {
    final result = (await _read(
      await _container(
        _service(),
        prefs: {'periodFrom': '2026-12-01', 'periodTo': '2026-12-31'},
      ),
    ))!;
    expect(result.effect, isNull);
  });
}
