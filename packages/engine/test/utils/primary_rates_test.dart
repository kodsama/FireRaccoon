import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const _sek = FireflyCurrency(id: '1', code: 'SEK', name: 'Krona', symbol: 'kr');

Account _account(
  String id,
  double balance, {
  String code = 'SEK',
  String type = 'asset',
  double? rate,
  bool active = true,
}) => Account(
  id: id,
  name: id,
  type: type,
  role: 'defaultAsset',
  currentBalance: balance,
  currencySymbol: code,
  currencyCode: code,
  primaryCurrencyRate: rate,
  active: active,
);

Transaction _paid(
  double amount, {
  String code = 'SEK',
  String type = 'withdrawal',
  DateTime? date,
  double? foreign,
  String? foreignCode,
  double? converted,
  String source = 'a',
  String payee = 'Shop',
}) => Transaction(
  id: '$code$amount$date',
  type: type,
  date: date ?? DateTime(2026, 11, 10),
  amount: amount,
  description: 'x',
  sourceName: source,
  sourceId: source,
  destinationName: payee,
  destinationId: payee,
  categoryName: 'Food',
  currencySymbol: code,
  currencyCode: code,
  foreignAmount: foreign,
  foreignCurrencyCode: foreignCode,
  nativeAmount: converted,
  nativeCurrencyCode: converted == null ? null : 'SEK',
);

void main() {
  final rates = PrimaryRates(
    _sek,
    accounts: [_account('e', 10, code: 'EUR', rate: 11)],
    lookedUp: const {'USD': 10},
  );

  group('what one payment came to', () {
    test('is what the ledger states in the primary currency', () {
      expect(rates.valueOf(_paid(50)), 50);
      expect(
        rates.valueOf(
          _paid(5, code: 'EUR', foreign: 56, foreignCode: 'SEK', converted: 55),
        ),
        56,
      );
      expect(rates.valueOf(_paid(5, code: 'EUR', converted: 54)), 54);
      expect(rates.valueOf(_paid(-5, code: 'EUR', converted: 54)), -54);
    });

    test('is its amount at the known rate when the ledger states none', () {
      expect(rates.valueOf(_paid(5, code: 'EUR')), 55);
      expect(rates.valueOf(_paid(5, code: 'USD')), 50);
      expect(rates.valueOf(_paid(5, code: 'JPY')), isNull);
    });

    test('does not take one to one for a rate', () {
      // What Firefly answers for a currency it has no rate for.
      expect(rates.valueOf(_paid(5, code: 'JPY', converted: 5)), isNull);
      final unknown = PrimaryRates(
        _sek,
        accounts: [_account('j', 900, code: 'JPY', rate: 1)],
      );
      expect(unknown.rateOf('JPY'), isNull);
    });
  });

  group('restating for a total', () {
    test('leaves a ledger in one currency untouched', () {
      final payments = [_paid(1), _paid(2)];
      final accounts = [_account('a', 1)];
      expect(rates.transactions(payments), same(payments));
      expect(rates.accounts(accounts), same(accounts));
    });

    test('converts balances and leaves out what has no rate', () {
      final held = rates.accounts([
        _account('a', 100),
        _account('e', 10, code: 'EUR'),
        _account('j', 900, code: 'JPY'),
      ]);
      expect(computeNetWorth(held), 210);
      expect({for (final account in held) account.currencyCode}, {'SEK'});
    });

    test('converts each leg of a split, and drops the one it cannot', () {
      final group = _paid(0).copyWith(
        splits: [
          _paid(100),
          _paid(5, code: 'EUR', foreign: 7, foreignCode: 'USD'),
          _paid(900, code: 'JPY'),
        ],
      );
      final restated = rates.transaction(group)!;
      expect(restated.totalAmount, 155);
      expect(restated.resolvedSplits().last.foreignAmount, isNull);
      expect(rates.transactions([group, _paid(3, code: 'JPY')]), hasLength(1));
    });

    test('a list in one foreign currency keeps it', () {
      final euros = [
        _paid(1, code: 'EUR', foreign: 11, foreignCode: 'SEK'),
        _paid(2, code: 'EUR'),
      ];
      final shared = rates.addable(euros);
      expect(shared.symbol, 'EUR');
      // Seen from the payee, not eleven of something and two euro.
      expect(
        shared.transactions.map((t) => signedAmountForAccount(t, 'Shop')),
        [1, 2],
      );

      final mixed = rates.addable([...euros, _paid(10)]);
      expect(mixed.symbol, 'kr');
      expect(mixed.transactions.fold(0.0, (s, t) => s + t.totalAmount), 43);
    });

    test('names the money no total can count', () {
      expect(
        rates.uncounted([
          _account('e', 5, code: 'EUR'),
          _account('j', 900, code: 'JPY'),
          _account('n', 0, code: 'NOK'),
          _account('closed', 5, code: 'DKK', active: false),
          _account('shop', 5, code: 'PLN', type: 'expense'),
        ]),
        {'JPY'},
      );
    });
  });

  group('figures in the primary currency', () {
    final month = DateTime(2026, 11);
    final range = DateRangeBounds(start: month, end: DateTime(2026, 12));

    test('income and spending convert before they are added up', () {
      final kpis = computeDashboardKpis(
        accounts: const [],
        transactions: rates.transactions([
          _paid(1000, type: 'deposit'),
          _paid(10, code: 'EUR'),
        ]),
        periodRange: range,
        periodLabel: '',
      );
      expect(kpis.periodSpending, 110);
      expect(kpis.periodSaved, 890);
    });

    test('budgets convert before they are added up', () {
      Budget budget(String id, String? code, double spent) => Budget(
        id: id,
        name: id,
        active: true,
        spent: spent,
        currencyCode: code,
        autoBudgetAmount: 100,
        autoBudgetType: AutoBudgetType.reset,
        autoBudgetPeriod: AutoBudgetPeriod.monthly,
      );
      final health = budgetHealth(
        [budget('a', null, 50), budget('e', 'EUR', 20), budget('j', 'JPY', 1)],
        reference: month,
        rates: rates,
      );
      expect(health.spent, 50 + 220);
      expect(health.budgeted, 100 + 1100);
      expect(health.within, 3);
    });

    test('a month in review winds back in euro and adds up in kronor', () {
      final review = monthReviewSummary(
        month: month,
        accounts: [
          _account('a', 100),
          _account('e', 10, code: 'EUR'),
        ],
        transactions: [_paid(5, code: 'EUR', source: 'e')],
        statementBalances: const {},
        budgets: null,
        rates: rates,
      );
      expect(review.netWorthChange, -55);
      expect(review.bank.last.expected, 10);
    });

    test('a payment in euro is not unusual for its number alone', () {
      final payments = [
        for (var m = 7; m <= 9; m++)
          _paid(100, code: 'EUR', date: DateTime(2026, m, 5)),
        _paid(1100, date: DateTime(2026, 11, 5)),
      ];
      expect(unusualSpending(payments, month), hasLength(1));
      expect(
        monthReviewSummary(
          month: month,
          accounts: const [],
          transactions: payments,
          statementBalances: const {},
          budgets: null,
          rates: rates,
        ).unusual,
        isEmpty,
      );
    });

    test('the outlook and the ten-year baseline weigh each account', () {
      final accounts = [
        _account('a', 100),
        _account('e', 10, code: 'EUR'),
        _account('j', 900, code: 'JPY'),
      ];
      final now = DateTime(2026, 11, 10);
      final prognosis = AccountPrognosisService.compute(
        accounts: accounts,
        transactions: const [],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: now),
      );
      final weigh = accountWeight(accounts, rates: rates);
      expect(
        projectionOutlook(prognosis, reference: now, weigh: weigh).today,
        210,
      );
      expect(
        ScenarioBaseline.fromPrognosis(
          prognosis: prognosis,
          accounts: accounts,
          mainAccountIds: const {'e'},
          reference: now,
          weigh: weigh,
        ),
        isA<ScenarioBaseline>()
            .having((b) => b.netWorth.first, 'netWorth', 210)
            .having((b) => b.mainAccounts.first, 'mainAccounts', 110),
      );
    });
  });

  test('looks up only what neither a balance nor a payment values', () async {
    final asked = <String>[];
    final service = FireflyApiService(
      serverUrl: 'https://firefly.test',
      apiToken: 't',
      readMaxAttempts: 1,
      client: MockClient((request) async {
        asked.add(request.url.path.split('exchange-rates/').last);
        if (request.url.path.endsWith('NOK/SEK')) {
          throw http.ClientException('gone');
        }
        return http.Response(
          '{"data":[{"attributes":{"from_currency_code":"USD",'
          '"date":"2026-11-02T00:00:00+00:00","rate":"10"}}]}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final loaded = await loadPrimaryRates(
      service,
      primary: _sek,
      accounts: [
        _account('e', 10, code: 'EUR', rate: 11),
        _account('u', 10, code: 'USD'),
      ],
      transactions: [
        _paid(5, code: 'NOK'),
        _paid(5, code: 'EUR'),
      ],
      day: DateTime(2026, 11, 10),
    );

    expect(asked, unorderedEquals(['USD/SEK', 'NOK/SEK']));
    expect(loaded.rateOf('USD'), 10);
    // A lookup that failed leaves the currency unknown, not the page empty.
    expect(loaded.rateOf('NOK'), isNull);
  });
}
