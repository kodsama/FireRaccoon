import 'package:clock/clock.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/household_split_providers.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/utils/household_split.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../helpers/mock_firefly_service.dart';

class _People extends PeopleNotifier {
  _People(this._config);

  final AccountOwnershipConfig _config;

  @override
  PeopleState build() =>
      PeopleState(config: _config, loggedInPersonId: 'a', isHydrated: true);
}

class _WindowedService extends FakeFireflyService {
  _WindowedService(List<Transaction> rows) : super(transactions: rows);

  DateTime? askedFrom;

  @override
  Future<List<Transaction>> getTransactions({
    DateTime? start,
    DateTime? end,
    String? type,
    void Function(List<Transaction> firstPage)? onFirstPage,
    void Function(int loadedPages, int totalPages)? onPageProgress,
  }) async {
    askedFrom = start;
    return [...transactions];
  }
}

Person _person(String id) => Person(
  id: id,
  name: id,
  colorValue: 0xFF000000,
  createdAtIso: '2026-01-01T00:00:00.000Z',
);

Account _account(String id, {String type = 'asset'}) => Account(
  id: id,
  name: id,
  type: type,
  role: 'defaultAsset',
  currentBalance: 0,
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Transaction _tx({
  required String id,
  required double amount,
  required String sourceId,
}) => Transaction(
  id: id,
  type: 'withdrawal',
  date: DateTime(2026, 3, 4),
  amount: amount,
  description: 'Rent',
  sourceName: sourceId,
  destinationName: 'Landlord',
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
  sourceId: sourceId,
  tags: const ['shared'],
);

AccountOwnershipConfig _config() => AccountOwnershipConfig(
  people: [_person('a'), _person('b')],
  accountOwnerships: {
    'acc-a': AccountOwnership(accountId: 'acc-a', personShares: {'a': 1.0}),
    'acc-b': AccountOwnership(accountId: 'acc-b', personShares: {'b': 1.0}),
  },
);

void main() {
  test(
    'the split for a month comes from the signed-in person point of view',
    () async {
      final service = _WindowedService([
        _tx(id: 'rent', amount: 1000, sourceId: 'acc-a'),
        _tx(
          id: 'hotel',
          amount: 90,
          sourceId: 'acc-a',
        ).copyWith(currencyCode: 'EUR', currencySymbol: '€'),
      ]);
      final container = ProviderContainer(
        overrides: [
          peopleProvider.overrideWith(() => _People(_config())),
          apiServiceProvider.overrideWithValue(service),
          primaryCurrencyProvider.overrideWith(
            (_) async => const FireflyCurrency(
              id: '1',
              code: 'SEK',
              name: 'Krona',
              symbol: 'kr',
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(primaryCurrencyProvider.future);
      final provider = householdSplitProvider((year: 2026, month: 3));
      container.listen(provider, (_, _) {});
      expect(container.read(provider).isLoading, isTrue);
      await container.read(rangedTransactionsProvider(householdWindow).future);

      final split = container.read(provider).requireValue;
      // A debt does not lapse with the year the lists show.
      expect(service.askedFrom, kFireflyLedgerStart);
      expect(split.monthOtherCurrency, 1);
      expect(split.monthExpenses.map((e) => e.id), ['rent']);
      expect(split.outstanding, [
        const Transfer(fromId: 'b', toId: 'a', amountKr: 500),
      ]);
    },
  );

  test('recordSettlement books a settlement transfer dated now', () async {
    final service = FakeFireflyService();
    final accounts = [_account('acc-a'), _account('acc-b')];

    final created = await withClock(
      Clock.fixed(DateTime(2026, 4, 1, 9)),
      () => recordSettlement(
        service: service,
        config: _config(),
        accounts: accounts,
        transfer: const Transfer(fromId: 'a', toId: 'b', amountKr: 500),
        description: 'Settle up',
      ),
    );

    expect(created, isNotNull);
    expect(created!.type, 'transfer');
    expect(created.sourceId, 'acc-a');
    expect(created.destinationId, 'acc-b');
    expect(created.amount, 500);
    expect(created.tags, [kSettlementTag]);
    expect(created.date, DateTime(2026, 4, 1, 9));
  });

  test(
    'recordSettlement books nothing when a side has no asset account',
    () async {
      final service = FakeFireflyService();
      final created = await recordSettlement(
        service: service,
        config: _config(),
        accounts: [_account('acc-a', type: 'liability')],
        transfer: const Transfer(fromId: 'a', toId: 'b', amountKr: 500),
        description: 'Settle up',
      );

      expect(created, isNull);
    },
  );
}
