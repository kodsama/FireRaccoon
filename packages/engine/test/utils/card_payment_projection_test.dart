import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

final _today = DateTime(2026, 12, 5);

Account _account({
  required String id,
  required String name,
  String role = 'defaultAsset',
  double balance = 1000,
  int? paymentDay,
}) {
  return Account(
    id: id,
    name: name,
    type: 'asset',
    role: role,
    currentBalance: balance,
    currencySymbol: 'kr',
    currencyCode: 'SEK',
    monthlyPaymentDate: paymentDay == null
        ? null
        : DateTime(2026, 1, paymentDay),
  );
}

final _checking = _account(id: '1', name: 'Everyday');
final _savings = _account(id: '2', name: 'Savings');

Account _card({int? paymentDay = 28}) => _account(
  id: '3',
  name: 'Visa',
  role: 'ccAsset',
  balance: -310,
  paymentDay: paymentDay,
);

Transaction _tx({
  required String id,
  required DateTime date,
  required double amount,
  String type = 'withdrawal',
  String sourceName = 'Visa',
  String? sourceId = '3',
  String destinationName = 'Groceries',
  String? destinationId,
}) {
  return Transaction(
    id: id,
    type: type,
    date: date,
    amount: amount,
    description: 'Row $id',
    sourceName: sourceName,
    destinationName: destinationName,
    sourceId: sourceId,
    destinationId: destinationId,
    categoryName: '',
    currencySymbol: 'kr',
    currencyCode: 'SEK',
  );
}

Transaction _purchase(String id, DateTime date, double amount) =>
    _tx(id: id, date: date, amount: amount);

Transaction _refund(String id, DateTime date, double amount) => _tx(
  id: id,
  date: date,
  amount: amount,
  type: 'deposit',
  sourceName: 'Shop',
  sourceId: null,
  destinationName: 'Visa',
  destinationId: '3',
);

Transaction _payback(
  String id,
  DateTime date, {
  double amount = 310,
  String sourceName = 'Everyday',
  String sourceId = '1',
}) => _tx(
  id: id,
  date: date,
  amount: amount,
  type: 'transfer',
  sourceName: sourceName,
  sourceId: sourceId,
  destinationName: 'Visa',
  destinationId: '3',
);

/// Two purchases inside the December statement and one just before it.
final _spending = [
  _purchase('before', DateTime(2026, 11, 28), 999),
  _purchase('early', DateTime(2026, 11, 29), 100),
  _purchase('later', DateTime(2026, 12, 3), 250),
  _refund('return', DateTime(2026, 12, 4), 40),
];

void main() {
  group('cardStatementOn', () {
    test('runs from the previous payment day to the next one', () {
      final statement = cardStatementOn(_today, paymentDay: 28);
      expect(statement.opensAfter, DateTime(2026, 11, 28));
      expect(statement.paymentDate, DateTime(2026, 12, 28));
    });

    test('still counts the payment day itself as the close', () {
      final statement = cardStatementOn(DateTime(2026, 12, 28), paymentDay: 28);
      expect(statement.paymentDate, DateTime(2026, 12, 28));
    });

    test('moves on to next month the day after the payment day', () {
      final statement = cardStatementOn(DateTime(2026, 12, 29), paymentDay: 28);
      expect(statement.opensAfter, DateTime(2026, 12, 28));
      expect(statement.paymentDate, DateTime(2027, 1, 28));
    });

    test('falls on month end without a payment day', () {
      final statement = cardStatementOn(_today);
      expect(statement.opensAfter, DateTime(2026, 11, 30));
      expect(statement.paymentDate, DateTime(2026, 12, 31));
    });

    test('pulls a day past a short month back to its last day', () {
      final statement = cardStatementOn(DateTime(2026, 2, 5), paymentDay: 31);
      expect(statement.opensAfter, DateTime(2026, 1, 31));
      expect(statement.paymentDate, DateTime(2026, 2, 28));
    });
  });

  group('cardStatementAmount', () {
    test('adds purchases inside the statement and takes off refunds', () {
      final amount = cardStatementAmount(
        card: _card(),
        transactions: _spending,
        statement: cardStatementOn(_today, paymentDay: 28),
      );
      expect(amount, 310);
    });

    test('leaves out rows dated on the previous payment day', () {
      final amount = cardStatementAmount(
        card: _card(),
        transactions: [_purchase('edge', DateTime(2026, 11, 28), 500)],
        statement: cardStatementOn(_today, paymentDay: 28),
      );
      expect(amount, 0);
    });

    test('counts a purchase on the payment day in this statement', () {
      final amount = cardStatementAmount(
        card: _card(),
        transactions: [_purchase('due', DateTime(2026, 12, 28), 75)],
        statement: cardStatementOn(_today, paymentDay: 28),
      );
      expect(amount, 75);
    });

    test('ignores paybacks, which are transfers onto the card', () {
      final amount = cardStatementAmount(
        card: _card(),
        transactions: [_payback('pay', DateTime(2026, 12, 1))],
        statement: cardStatementOn(_today, paymentDay: 28),
      );
      expect(amount, 0);
    });
  });

  group('projectCardPayment', () {
    test('projects what the statement owes on its payment day', () {
      final projection = projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: _spending,
        today: _today,
      );
      expect(projection, isNotNull);
      expect(projection!.amount, 310);
      expect(projection.paymentDate, DateTime(2026, 12, 28));
      expect(projection.paybackAccountId, '1');
      expect(projection.cardName, 'Visa');
      expect(projection.countedInForecast, isTrue);
    });

    test('nothing is projected once a payment from the account lands', () {
      final projection = projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: [..._spending, _payback('paid', DateTime(2026, 12, 1))],
        today: _today,
      );
      expect(projection, isNull);
    });

    test('a payment from another account does not settle it', () {
      final projection = projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: [
          ..._spending,
          _payback(
            'other',
            DateTime(2026, 12, 1),
            sourceName: 'Savings',
            sourceId: '2',
          ),
        ],
        today: _today,
      );
      expect(projection, isNotNull);
    });

    test('a payment dated on the previous payment day is last statement', () {
      final projection = projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: [..._spending, _payback('old', DateTime(2026, 11, 28))],
        today: _today,
      );
      expect(projection, isNotNull);
    });

    test('a payment after the payment day is the next statement', () {
      final projection = projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: [..._spending, _payback('next', DateTime(2026, 12, 29))],
        today: _today,
      );
      expect(projection, isNotNull);
    });

    test('nothing owed means nothing projected', () {
      final projection = projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: const [],
        today: _today,
      );
      expect(projection, isNull);
    });

    test('keeps the toggle the user set on the projection', () {
      final projection = projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: _spending,
        today: _today,
        countedInForecast: false,
      );
      expect(projection!.countedInForecast, isFalse);
    });
  });

  group('cardPaybackAccount and lastPaybackSourceId', () {
    test('reads the account behind the most recent payback', () {
      final transactions = [
        _payback(
          'old',
          DateTime(2026, 10, 28),
          sourceName: 'Savings',
          sourceId: '2',
        ),
        _payback('new', DateTime(2026, 11, 28)),
      ];
      expect(
        lastPaybackSourceId(card: _card(), transactions: transactions),
        '1',
      );
    });

    test('a pick overrides the account behind the last payment', () {
      final account = cardPaybackAccount(
        card: _card(),
        accounts: [_checking, _savings, _card()],
        transactions: [_payback('old', DateTime(2026, 11, 28))],
        chosenAccountId: '2',
      );
      expect(account?.id, '2');
    });

    test('a pick the card cannot be paid from is ignored', () {
      final account = cardPaybackAccount(
        card: _card(),
        accounts: [_checking, _card()],
        transactions: const [],
        chosenAccountId: '3',
      );
      expect(account, isNull);
    });

    test('no history and no pick means no payback account', () {
      final account = cardPaybackAccount(
        card: _card(),
        accounts: [_checking, _card()],
        transactions: const [],
      );
      expect(account, isNull);
    });
  });

  group('forecast', () {
    CardPaymentProjection projectionFor({required bool counted}) {
      return projectCardPayment(
        card: _card(),
        paybackAccount: _checking,
        transactions: _spending,
        today: _today,
        countedInForecast: counted,
      )!;
    }

    AccountPrognosisResult forecast({required bool counted}) {
      return AccountPrognosisService.compute(
        accounts: [_checking, _savings, _card()],
        transactions: _spending,
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: _today),
        cardPayments: [projectionFor(counted: counted)],
      );
    }

    test('a counted projection is taken off the payback account', () {
      final prognosis = forecast(counted: true).forAccount('1')!;
      final projected = prognosis.events.singleWhere((e) => e.isProjected);
      expect(projected.expectedDelta, -310);
      expect(projected.counted, isTrue);
      expect(prognosis.timeline.last.expected, 1000 - 310);
    });

    test('an uncounted projection stays listed but leaves the balance be', () {
      final prognosis = forecast(counted: false).forAccount('1')!;
      final projected = prognosis.events.singleWhere((e) => e.isProjected);
      expect(projected.counted, isFalse);
      expect(projected.expectedDelta, -310);
      expect(prognosis.timeline.last.expected, 1000);
    });

    test('safe-to-spend nets the projection out either way', () {
      // The card's debt already sits in the total balance, so paying it from
      // the payback account moves money between two rows of one total.
      SafeToSpend spendable({required bool counted}) {
        final movements = upcomingMovements(
          forecast(counted: counted),
          reference: _today,
          days: 31,
          limit: 1 << 20,
        );
        return computeSafeToSpend(
          balance: 690,
          movements: movements,
          reference: _today,
        );
      }

      expect(spendable(counted: true).committed, 0);
      expect(spendable(counted: false).committed, 0);
    });

    test('the projection is listed as a movement either way', () {
      final movements = upcomingMovements(
        forecast(counted: false),
        reference: _today,
        days: 31,
        limit: 1 << 20,
      );
      final projected = movements.singleWhere(
        (m) =>
            m.source == PrognosisEventSource.cardPayment &&
            m.accountName == 'Everyday',
      );
      expect(projected.counted, isFalse);
      expect(projected.amount, -310);
    });
  });
}
