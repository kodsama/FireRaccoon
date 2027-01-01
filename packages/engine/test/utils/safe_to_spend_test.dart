import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

UpcomingMovement _m(
  int day,
  double amount,
  String what, {
  String accountId = 'everyday',
}) => UpcomingMovement(
  date: DateTime(2026, 12, day),
  description: what,
  accountId: accountId,
  accountName: 'Everyday',
  currencySymbol: 'kr',
  amount: amount,
  source: PrognosisEventSource.recurrence,
);

Transaction _flow(String type, double amount, DateTime date) => Transaction(
  id: '${date.toIso8601String()}-$type-$amount',
  type: type,
  date: date,
  amount: amount,
  description: type,
  sourceName: 'Source',
  destinationName: 'Destination',
  categoryName: '',
  currencySymbol: 'kr',
  currencyCode: 'SEK',
);

Account _account(
  String id,
  double balance, {
  String currencyCode = 'SEK',
  double? primaryCurrencyRate,
}) => Account(
  id: id,
  name: id,
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: balance,
  currencySymbol: 'kr',
  currencyCode: currencyCode,
  primaryCurrencyRate: primaryCurrencyRate,
);

PrimaryRates _rates(List<Account> accounts) => PrimaryRates(
  const FireflyCurrency(id: '1', code: 'SEK', name: 'Krona', symbol: 'kr'),
  accounts: accounts,
);

double? _whole(String accountId) => 1;

PiggyBank _jar(List<PiggyBankAccountLink> links) => PiggyBank(
  id: 'jar',
  name: 'Jar',
  targetAmount: 0,
  currentAmount: links.fold(0.0, (sum, link) => sum + link.currentAmount),
  currencyCode: 'SEK',
  currencySymbol: 'kr',
  startDate: DateTime(2026),
  accounts: links,
);

void main() {
  final today = DateTime(2026, 12, 3, 9);

  test('bills before payday are set aside, the rest spread per day', () {
    final s = computeSafeToSpend(
      balance: 18940,
      reference: today,
      movements: [
        _m(5, -1120, 'Subscriptions'),
        _m(23, 38400, 'Salary'),
        _m(26, -5000, 'Into the jars'),
      ],
    );
    expect(s.until, DateTime(2026, 12, 23));
    expect(s.days, 20);
    expect(s.committed, 1120);
    expect(s.perDay, closeTo((18940 - 1120) / 20, 1e-9));
    expect(s.limit, SafeToSpendLimit.untilIncome);
  });

  test('a move between own accounts is neither income nor a bill', () {
    final s = computeSafeToSpend(
      balance: 10000,
      reference: today,
      movements: [
        _m(10, -5000, 'To savings'),
        _m(10, 5000, 'To savings'),
        _m(20, 30000, 'Salary'),
      ],
    );
    expect(s.until, DateTime(2026, 12, 20));
    expect(s.committed, 0);
  });

  test('without income in sight, the horizon bounds the spread', () {
    final s = computeSafeToSpend(
      balance: 3100,
      reference: today,
      horizonDays: 31,
      movements: [_m(4, -100, 'Phone'), _m(1, 999, 'Already past')],
    );
    expect(s.until, isNull);
    expect(s.days, 31);
    expect(s.perDay, closeTo(3000 / 31, 1e-9));
  });

  test('money arriving today does not count as the next payday', () {
    final s = computeSafeToSpend(
      balance: 100,
      reference: today,
      movements: [_m(3, 500, 'Refund'), _m(13, 900, 'Pay')],
    );
    expect(s.until, DateTime(2026, 12, 13));
  });

  test('when bills outrun the balance nothing is safe to spend', () {
    final s = computeSafeToSpend(
      balance: 500,
      reference: today,
      movements: [_m(4, -800, 'Rent'), _m(9, 900, 'Pay')],
    );
    expect(s.perDay, 0);
  });

  group('spendableBalance', () {
    test('savings and jar money stay out of what can be spent', () {
      final checking = _account('checking', 5000);
      final savings = _account('savings', 9000);
      final jar = _jar([
        const PiggyBankAccountLink(
          accountId: 'checking',
          name: 'Holiday',
          currentAmount: 1200,
        ),
        const PiggyBankAccountLink(
          accountId: 'savings',
          name: 'Car',
          currentAmount: 300,
        ),
      ]);

      expect(
        spendableBalance(everyday: [checking], jars: [jar], weigh: _whole),
        closeTo(3800, 1e-9),
      );
      expect(
        spendableBalance(everyday: [savings], jars: const [], weigh: _whole),
        9000,
      );
    });

    test('a jar on an everyday account reduces it, others leave it alone', () {
      expect(
        spendableBalance(
          everyday: [_account('checking', 500)],
          weigh: _whole,
          jars: [
            _jar([
              const PiggyBankAccountLink(
                accountId: 'other',
                name: 'Elsewhere',
                currentAmount: 800,
              ),
            ]),
          ],
        ),
        500,
      );
    });
  });

  group('weighing accounts', () {
    final sek = _account('sek', 10000);
    final eur = _account(
      'eur',
      100,
      currencyCode: 'EUR',
      primaryCurrencyRate: 11,
    );
    final usd = _account('usd', 500, currencyCode: 'USD');

    test('converts each balance to the primary currency at its rate', () {
      final weigh = accountWeight([sek, eur, usd], rates: _rates([eur]));

      expect(weigh('sek'), 1);
      expect(weigh('eur'), 11);
      // Firefly valued no USD balance, so there is nothing to convert at.
      expect(weigh('usd'), isNull);
      expect(
        spendableBalance(
          everyday: [sek, eur, usd],
          jars: const [],
          weigh: weigh,
        ),
        10000 + 1100,
      );
    });

    test('an empty account takes the rate of another in its currency', () {
      final empty = _account('empty-eur', 0, currencyCode: 'EUR');

      expect(
        accountWeight([empty, eur], rates: _rates([empty, eur]))('empty-eur'),
        11,
      );
    });

    test('counts only the share of a joint account, balance and bills', () {
      final joint = _account('joint', 4000);
      final weigh = accountWeight(
        [sek, joint],
        rates: _rates(const []),
        shareOf: (id) => id == 'joint' ? 0.5 : 1,
      );

      expect(
        spendableBalance(everyday: [sek, joint], jars: const [], weigh: weigh),
        12000,
      );
      final moved = weighedMovements([
        _m(5, -1000, 'Rent', accountId: 'joint'),
        _m(6, -100, 'Phone', accountId: 'sek'),
        _m(7, -50, 'Netflix', accountId: 'usd'),
      ], weigh);
      expect([for (final m in moved) m.amount], [-500, -100]);
    });
  });

  group('spendingPaceFrom', () {
    final reference = DateTime(2026, 12, 3);

    test('averages deposits and withdrawals over the full months before', () {
      final pace = spendingPaceFrom([
        _flow('deposit', 30000, DateTime(2026, 11, 25)),
        _flow('deposit', 30000, DateTime(2026, 10, 25)),
        _flow('withdrawal', 20000, DateTime(2026, 11, 26)),
        _flow('transfer', 5000, DateTime(2026, 11, 27)),
        _flow('withdrawal', 999, DateTime(2026, 12, 2)),
        _flow('withdrawal', 500, DateTime(2026, 1, 9)),
      ], reference: reference);
      expect(pace, isNotNull);
      expect(pace!.monthlyIncome, closeTo(60000 / 6, 1e-9));
      expect(pace.monthlyOutgoings, closeTo(20000 / 6, 1e-9));
    });

    test('a history that starts on the first of a month counts that month', () {
      final pace = spendingPaceFrom([
        _flow('deposit', 30000, DateTime(2026, 10, 1)),
        _flow('deposit', 30000, DateTime(2026, 11, 25)),
      ], reference: reference);
      expect(pace!.monthlyIncome, closeTo(60000 / 2, 1e-9));
    });

    test('under two full months of history there is no pace', () {
      expect(
        spendingPaceFrom([
          _flow('deposit', 30000, DateTime(2026, 10, 20)),
        ], reference: reference),
        isNull,
      );
      expect(spendingPaceFrom(const [], reference: reference), isNull);
    });
  });

  group('the per-day limit', () {
    final balance = 18940.0;
    final bill = [_m(5, -1120, 'Subscriptions'), _m(23, 38400, 'Salary')];
    const monthDays = kDaysPerMonth;

    test('income that leaves room above fixed costs keeps the until-income '
        'figure', () {
      // Income minus fixed costs supports about 1,278 a day here, more than
      // the balance gives, so the balance's figure stands.
      final s = computeSafeToSpend(
        balance: 5000,
        reference: today,
        movements: bill,
        pace: const SpendingPace(monthlyIncome: 40000, monthlyOutgoings: 20000),
      );
      expect(s.limit, SafeToSpendLimit.untilIncome);
      expect(s.perDay, closeTo((5000 - 1120) / 20, 1e-9));
      expect(s.monthlyShortfall, 0);
    });

    test('income minus fixed costs below the balance caps the figure', () {
      // Fixed costs in the month ahead are about 1,100, so 24,000 of income
      // leaves about 752 a day, under the 891 the balance gives.
      final s = computeSafeToSpend(
        balance: balance,
        reference: today,
        movements: bill,
        pace: const SpendingPace(monthlyIncome: 24000, monthlyOutgoings: 20000),
      );
      final fixedPerMonth = 1120 * monthDays / 31;
      expect(s.limit, SafeToSpendLimit.incomeSupports);
      expect(s.perDay, closeTo((24000 - fixedPerMonth) / monthDays, 1e-9));
      expect(s.perDay, lessThan((balance - 1120) / 20));
    });

    test('a small surplus with large discretionary room gets a day figure '
        'well above the surplus', () {
      // Income 40,000 against 38,000 spent leaves a surplus of 2,000 a month,
      // about 66 a day. The 15,000 of rent is the only fixed cost, so what
      // remains for day-to-day spending is far more than the surplus.
      final s = computeSafeToSpend(
        balance: 100000,
        reference: today,
        movements: [_m(15, -15000, 'Rent')],
        pace: const SpendingPace(monthlyIncome: 40000, monthlyOutgoings: 38000),
      );
      final fixedPerMonth = 15000 * monthDays / 31;
      expect(s.limit, SafeToSpendLimit.incomeSupports);
      expect(s.perDay, closeTo((40000 - fixedPerMonth) / monthDays, 1e-9));
      expect(s.perDay, greaterThan(2000 / monthDays * 5));
    });

    test('outgoings above income report the monthly shortfall whichever limit '
        'applies', () {
      final s = computeSafeToSpend(
        balance: balance,
        reference: today,
        movements: bill,
        pace: const SpendingPace(monthlyIncome: 30000, monthlyOutgoings: 36000),
      );
      expect(s.monthlyShortfall, 6000);
      expect(s.limit, SafeToSpendLimit.untilIncome);
    });

    test('without a pace the until-income figure stands alone', () {
      final alone = computeSafeToSpend(
        balance: balance,
        reference: today,
        movements: bill,
      );
      final withShortHistory = computeSafeToSpend(
        balance: balance,
        reference: today,
        movements: bill,
        pace: spendingPaceFrom([
          _flow('deposit', 30000, DateTime(2026, 11, 25)),
        ], reference: today),
      );
      expect(withShortHistory.perDay, alone.perDay);
      expect(withShortHistory.limit, SafeToSpendLimit.untilIncome);
      expect(withShortHistory.monthlyShortfall, 0);
    });

    test('the per-day figure never goes below zero', () {
      final overdrawn = computeSafeToSpend(
        balance: -300,
        reference: today,
        movements: bill,
        pace: const SpendingPace(monthlyIncome: 40000, monthlyOutgoings: 20000),
      );
      expect(overdrawn.perDay, 0);

      final burning = computeSafeToSpend(
        balance: balance,
        reference: today,
        movements: [_m(5, -5000, 'Loan'), _m(23, 38400, 'Salary')],
        pace: const SpendingPace(monthlyIncome: 1000, monthlyOutgoings: 5000),
      );
      expect(burning.perDay, 0);
      expect(burning.monthlyShortfall, 4000);
    });
  });
  // The clock changes in Europe/Stockholm on 2026-03-29, 2026-10-25 and
  // 2027-03-28, so these fail in a daylight saving zone and pass in UTC.
  group('across a clock change', () {
    test('a movement on the day the horizon ends is outside it', () {
      final result = computeSafeToSpend(
        balance: 1000,
        movements: [
          UpcomingMovement(
            date: DateTime(2026, 4, 28),
            description: 'Rent',
            accountId: '1',
            accountName: 'Checking',
            currencySymbol: '€',
            amount: -100,
            source: PrognosisEventSource.recurrence,
          ),
        ],
        reference: DateTime(2026, 3, 28),
      );

      expect(result.committed, 0);
    });
  });
}
