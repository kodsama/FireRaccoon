import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

final _today = DateTime(2026, 12, 16, 9);

PrognosisEvent _event(
  int day,
  double delta,
  String what, {
  String accountId = 'main',
  bool counted = true,
}) => PrognosisEvent(
  date: DateTime(2026, 12, day),
  accountId: accountId,
  expectedDelta: delta,
  pessimisticDelta: delta,
  optimisticDelta: delta,
  description: what,
  source: PrognosisEventSource.recurrence,
  counted: counted,
);

const _flat = PrognosisBalanceSnapshot(
  expected: 0,
  pessimistic: 0,
  optimistic: 0,
);

AccountPrognosis _account(
  String id,
  double balance,
  List<PrognosisEvent> events,
) => AccountPrognosis(
  accountId: id,
  accountName: 'Account $id',
  accountType: 'asset',
  currencySymbol: 'kr',
  currentBalance: balance,
  endOfMonth: _flat,
  endOfNextMonth: _flat,
  milestones: const {},
  showWarning: false,
  events: events,
  timeline: const [],
);

AccountPrognosisResult _prognosis(List<AccountPrognosis> accounts) =>
    AccountPrognosisResult(
      reference: _today,
      endOfThisMonth: DateTime(2026, 12, 31),
      endOfNextMonth: DateTime(2027, 1, 31),
      horizonEnd: DateTime(2027, 3, 16),
      horizon: PrognosisHorizon.customDate,
      accounts: accounts,
    );

CashForecast _single(double balance, List<PrognosisEvent> events) =>
    cashForecasts(
      _prognosis([_account('main', balance, events)]),
      accountIds: {'main'},
      reference: _today,
    ).single;

void main() {
  test('follows the balance day by day to its lowest end of day', () {
    final forecast = _single(5000, [
      _event(20, -3000, 'Rent'),
      _event(28, -4200, 'Visa payback'),
      // Salary and a bill on the same day: only the day's end counts.
      _event(30, -800, 'Phone'),
      _event(30, 20000, 'Salary'),
    ]);

    expect(
      [for (final m in forecast.movements) m.balanceAfter],
      [2000, -2200, -3000, 17000],
    );
    expect(forecast.lowBalance, -2200);
    expect(forecast.lowDate, DateTime(2026, 12, 28));
  });

  test('a top-up covers the lowest day and is due by the first short one', () {
    final need = _single(5000, [
      _event(20, -6000, 'Rent'),
      _event(22, 500, 'Refund'),
      _event(28, -3700, 'Visa payback'),
      _event(30, 20000, 'Salary'),
    ]).topUp()!;

    expect(need.amount, 4200);
    expect(need.shortOn, DateTime(2026, 12, 20));
    expect(
      [for (final c in need.causes) c.description],
      ['Rent', 'Visa payback'],
    );
    expect(need.nextInflow?.description, 'Salary');
  });

  test('an account that stays above the floor needs nothing', () {
    final forecast = _single(5000, [_event(20, -4999.999, 'Rent')]);

    expect(forecast.topUp(), isNull);
    expect(forecast.topUp(floor: 1000), isNotNull);
  });

  test('an account already under the floor is short today', () {
    final need = _single(-100, const []).topUp()!;

    expect(need.amount, 100);
    expect(need.shortOn, DateTime(2026, 12, 16));
    expect(need.nextInflow, isNull);
  });

  test('leaves out what the forecast does not count and what lies past it', () {
    final forecast = cashForecasts(
      _prognosis([
        _account('main', 1000, [
          _event(20, -5000, 'Visa payback', counted: false),
          PrognosisEvent(
            date: DateTime(2027, 2, 20),
            accountId: 'main',
            expectedDelta: -5000,
            pessimisticDelta: -5000,
            optimisticDelta: -5000,
            description: 'Insurance',
            source: PrognosisEventSource.bill,
          ),
        ]),
        _account('other', 0, [_event(18, -50, 'Fee', accountId: 'other')]),
      ]),
      accountIds: {'main'},
      reference: _today,
    );

    expect(forecast, hasLength(1));
    expect(forecast.single.movements, isEmpty);
    expect(forecast.single.topUp(), isNull);
  });

  test('raccoon notes lead with the account short soonest', () {
    final later = _single(0, [_event(28, -10, 'Late')]).topUp()!;
    final sooner = _single(0, [_event(18, -10, 'Soon')]).topUp()!;

    final notes = raccoonNotes(
      uncategorisedCount: 1,
      piggyBanks: const [],
      budgets: budgetHealth(const [], reference: _today),
      topUps: [later, sooner],
    );

    expect(notes[0], isA<TopUpNote>());
    expect((notes[0] as TopUpNote).need, same(sooner));
    expect((notes[1] as TopUpNote).need, same(later));
    expect(notes.last, isA<UncategorisedNote>());
  });
}
