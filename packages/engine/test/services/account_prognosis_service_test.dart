import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

Account _account({
  required String id,
  required String name,
  String type = 'asset',
  String role = 'defaultAsset',
  double balance = 0,
}) {
  return Account(
    id: id,
    name: name,
    type: type,
    role: role,
    currentBalance: balance,
    currencySymbol: '€',
    currencyCode: 'EUR',
  );
}

Transaction _tx({
  required String id,
  required String type,
  required DateTime date,
  double amount = 100,
  String sourceName = 'Checking',
  String destinationName = 'Groceries',
  String? sourceId,
  String? destinationId,
  String? billId,
  String? recurrenceId,
}) {
  return Transaction(
    id: id,
    type: type,
    date: date,
    amount: amount,
    description: 'Test $id',
    sourceName: sourceName,
    destinationName: destinationName,
    categoryName: 'Food',
    currencySymbol: '€',
    currencyCode: 'EUR',
    sourceId: sourceId ?? (sourceName == 'Checking' ? '1' : null),
    destinationId: destinationId,
    billId: billId,
    recurrenceId: recurrenceId,
  );
}

Recurrence _monthlyRecurrence({
  required String id,
  required int day,
  required double amount,
  String sourceId = '1',
  String sourceName = 'Checking',
  String destinationName = 'Rent',
  String destinationId = '99',
  DateTime? latestDate,
}) {
  return Recurrence(
    id: id,
    type: RecurrenceTransactionType.withdrawal,
    title: 'Rent',
    firstDate: DateTime(2025, 1, day),
    latestDate: latestDate,
    active: true,
    repetitions: [
      RecurrenceRepetition(
        type: RecurrenceRepetitionType.monthly,
        moment: '$day',
      ),
    ],
    transactions: [
      RecurrenceTransactionLine(
        description: 'Rent',
        amount: amount,
        currencyCode: 'EUR',
        sourceId: sourceId,
        sourceName: sourceName,
        destinationId: destinationId,
        destinationName: destinationName,
      ),
    ],
  );
}

Bill _monthlyBill({
  required String id,
  required String name,
  required int day,
  double amount = 50,
}) {
  return Bill(
    id: id,
    name: name,
    amountMin: amount,
    amountMax: amount,
    amountAvg: amount,
    currencyCode: 'EUR',
    currencySymbol: '€',
    date: DateTime(2025, 1, day),
    repeatFrequency: BillRepeatFrequency.monthly,
    active: true,
  );
}

void main() {
  final reference = DateTime(2026, 7, 7);

  // Firefly reports balances as of today: future-dated transactions are
  // excluded server-side, so the reported balance IS the true balance.
  double fireflyReportedBalance(
    double trueBalance,
    Iterable<Transaction> transactions,
    String accountName,
  ) {
    return trueBalance;
  }

  group('RecurrenceScheduler', () {
    test('expands monthly recurrence in remaining month days', () {
      final recurrence = _monthlyRecurrence(id: 'r1', day: 15, amount: 800);
      final dates = expandRecurrenceOccurrences(
        recurrence: recurrence,
        rangeStart: DateTime(2026, 7, 8),
        rangeEnd: DateTime(2026, 8, 1),
      );

      expect(dates, [DateTime(2026, 7, 15)]);
    });

    test('skips recurrence occurrences already materialized', () {
      final recurrence = _monthlyRecurrence(
        id: 'r1',
        day: 15,
        amount: 800,
        latestDate: DateTime(2026, 7, 15),
      );
      final dates = expandRecurrenceOccurrences(
        recurrence: recurrence,
        rangeStart: DateTime(2026, 7, 8),
        rangeEnd: DateTime(2026, 8, 1),
      );

      expect(dates, isEmpty);
    });

    test('expands weekly bill occurrences', () {
      final bill = Bill(
        id: 'b1',
        name: 'Weekly',
        amountMin: 10,
        amountMax: 10,
        amountAvg: 10,
        currencyCode: 'EUR',
        currencySymbol: '€',
        date: DateTime(2026, 7, 3),
        repeatFrequency: BillRepeatFrequency.weekly,
        active: true,
      );
      final dates = expandBillOccurrences(
        bill: bill,
        rangeStart: DateTime(2026, 7, 8),
        rangeEnd: DateTime(2026, 7, 20),
      );

      expect(dates, [DateTime(2026, 7, 10), DateTime(2026, 7, 17)]);
    });
  });

  group('AccountPrognosisService', () {
    test('projects asset balance from scheduled future withdrawal', () {
      final transactions = [
        _tx(
          id: 't1',
          type: 'withdrawal',
          date: DateTime(2026, 7, 20),
          amount: 300,
          sourceId: '1',
          sourceName: 'Checking',
        ),
      ];
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(
            id: '1',
            name: 'Checking',
            balance: fireflyReportedBalance(2000, transactions, 'Checking'),
          ),
        ],
        transactions: transactions,
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      final checking = result.forAccount('1');
      expect(checking, isNotNull);
      expect(checking!.currentBalance, 2000);
      expect(checking.endOfMonth.expected, 1700);
      expect(checking.delta, -300);
    });

    test('income stops at its repeat_until date', () {
      Recurrence income(DateTime? until) => Recurrence(
        id: 'inc',
        type: RecurrenceTransactionType.deposit,
        title: 'Benefit',
        firstDate: DateTime(2025, 1, 25),
        repeatUntil: until,
        repetitions: const [
          RecurrenceRepetition(
            type: RecurrenceRepetitionType.monthly,
            moment: '25',
          ),
        ],
        transactions: const [
          RecurrenceTransactionLine(
            description: 'Benefit',
            amount: 1000,
            currencyCode: 'EUR',
            sourceName: 'Employer',
            destinationId: '1',
            destinationName: 'Checking',
          ),
        ],
      );
      double endBalance(DateTime? until) => AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 0)],
        transactions: const [],
        bills: const [],
        recurrences: [income(until)],
        options: PrognosisOptions(
          reference: reference,
          horizon: PrognosisHorizon.customDate,
          customHorizonDate: DateTime(2026, 10, 31),
        ),
      ).forAccount('1')!.timeline.last.expected;

      // 25 Jul, Aug, Sep, Oct pay out without an end; two do with one.
      expect(endBalance(null), 4000);
      expect(endBalance(DateTime(2026, 8, 31)), 2000);
    });

    test('includes monthly recurrence withdrawal', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 2000)],
        transactions: const [],
        bills: const [],
        recurrences: [_monthlyRecurrence(id: 'r1', day: 15, amount: 500)],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1500);
    });

    test('a recurrence goes by what it last drew, not its stored amount', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 2000)],
        transactions: [
          _tx(
            id: 'older',
            type: 'withdrawal',
            date: DateTime(2026, 5, 15),
            amount: 590,
            recurrenceId: 'r1',
          ),
          _tx(
            id: 'last',
            type: 'withdrawal',
            date: DateTime(2026, 6, 15),
            amount: 620,
            recurrenceId: 'r1',
          ),
        ],
        bills: const [],
        recurrences: [_monthlyRecurrence(id: 'r1', day: 15, amount: 500)],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1380);
    });

    test('a row split up since still counts whole, a bill only its part', () {
      Transaction split(String id, {String? recurrenceId, String? billId}) {
        Transaction leg(double amount, String? billId) => _tx(
          id: id,
          type: 'withdrawal',
          date: DateTime(2026, 6, 15),
          amount: amount,
          billId: billId,
          recurrenceId: recurrenceId,
        );
        final legs = [leg(400, billId), leg(220, null)];
        return legs.first.copyWith(splits: legs);
      }

      double endOfMonth({
        required Transaction last,
        List<Bill> bills = const [],
        List<Recurrence> recurrences = const [],
      }) => AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 2000)],
        transactions: [last],
        bills: bills,
        recurrences: recurrences,
        options: PrognosisOptions(reference: reference),
      ).forAccount('1')!.endOfMonth.expected;

      expect(
        endOfMonth(
          last: split('rent', recurrenceId: 'r1'),
          recurrences: [_monthlyRecurrence(id: 'r1', day: 15, amount: 500)],
        ),
        1380,
      );
      expect(
        endOfMonth(
          last: split('phone', billId: 'b1'),
          bills: [_monthlyBill(id: 'b1', name: 'Phone', day: 15, amount: 40)],
        ),
        1600,
      );
    });

    test('a bill goes by what it last drew, not its average', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: [
          _tx(
            id: 'past',
            type: 'withdrawal',
            date: DateTime(2026, 6, 10),
            amount: 55,
            sourceId: '1',
            billId: 'b1',
          ),
        ],
        bills: [_monthlyBill(id: 'b1', name: 'Netflix', day: 10, amount: 40)],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 945);
    });

    test('infers bill account from historical transactions', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: [
          _tx(
            id: 'past',
            type: 'withdrawal',
            date: DateTime(2026, 6, 5),
            amount: 40,
            sourceId: '1',
            sourceName: 'Checking',
            billId: 'b1',
          ),
        ],
        bills: [_monthlyBill(id: 'b1', name: 'Netflix', day: 10, amount: 40)],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 960);
    });

    test('excludes credit card payments when toggle is off', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(id: '1', name: 'Checking', balance: 3000),
          _account(
            id: '2',
            name: 'Visa',
            type: 'liability',
            role: 'ccAsset',
            balance: 500,
          ),
        ],
        transactions: const [],
        bills: const [],
        recurrences: [
          Recurrence(
            id: 'cc-pay',
            type: RecurrenceTransactionType.transfer,
            title: 'CC payment',
            firstDate: DateTime(2026, 1, 25),
            active: true,
            repetitions: [
              const RecurrenceRepetition(
                type: RecurrenceRepetitionType.monthly,
                moment: '25',
              ),
            ],
            transactions: [
              const RecurrenceTransactionLine(
                description: 'CC payment',
                amount: 500,
                currencyCode: 'EUR',
                sourceId: '1',
                sourceName: 'Checking',
                destinationId: '2',
                destinationName: 'Visa',
              ),
            ],
          ),
        ],
        options: PrognosisOptions(
          reference: reference,
          inclusion: const PrognosisInclusionOptions(includeCreditCards: false),
        ),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 3000);
      expect(result.forAccount('2')!.endOfMonth.expected, 500);
    });

    group('cards and liabilities each have their own switch', () {
      AccountPrognosisResult payLoanAndCard(
        PrognosisInclusionOptions inclusion,
      ) {
        Recurrence payment(
          String id,
          String to,
          String toName,
          double amount,
        ) => Recurrence(
          id: id,
          type: RecurrenceTransactionType.transfer,
          title: id,
          firstDate: DateTime(2026, 1, 25),
          active: true,
          repetitions: [
            const RecurrenceRepetition(
              type: RecurrenceRepetitionType.monthly,
              moment: '25',
            ),
          ],
          transactions: [
            RecurrenceTransactionLine(
              description: id,
              amount: amount,
              currencyCode: 'EUR',
              sourceId: '1',
              sourceName: 'Checking',
              destinationId: to,
              destinationName: toName,
            ),
          ],
        );
        return AccountPrognosisService.compute(
          accounts: [
            _account(id: '1', name: 'Checking', balance: 3000),
            _account(id: '2', name: 'Visa', role: 'ccAsset', balance: -500),
            _account(
              id: '3',
              name: 'Car loan',
              type: 'liability',
              role: '',
              balance: -9000,
            ),
          ],
          transactions: const [],
          bills: const [],
          recurrences: [
            payment('card', '2', 'Visa', 500),
            payment('loan', '3', 'Car loan', 300),
          ],
          options: PrognosisOptions(reference: reference, inclusion: inclusion),
        );
      }

      test('leaving cards out keeps the loan repayment', () {
        final result = payLoanAndCard(
          const PrognosisInclusionOptions(includeCreditCards: false),
        );
        expect(result.forAccount('1')!.endOfMonth.expected, 2700);
      });

      test('leaving liabilities out keeps the card payment', () {
        final result = payLoanAndCard(
          const PrognosisInclusionOptions(includeLiabilities: false),
        );
        expect(result.forAccount('1')!.endOfMonth.expected, 2500);
      });

      test('both in counts both', () {
        final result = payLoanAndCard(const PrognosisInclusionOptions());
        expect(result.forAccount('1')!.endOfMonth.expected, 2200);
      });
    });

    test('includes credit card payments when toggle is on', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(id: '1', name: 'Checking', balance: 3000),
          _account(
            id: '2',
            name: 'Visa',
            type: 'liability',
            role: 'ccAsset',
            balance: 500,
          ),
        ],
        transactions: const [],
        bills: const [],
        recurrences: [
          Recurrence(
            id: 'cc-pay',
            type: RecurrenceTransactionType.transfer,
            title: 'CC payment',
            firstDate: DateTime(2026, 1, 25),
            active: true,
            repetitions: [
              const RecurrenceRepetition(
                type: RecurrenceRepetitionType.monthly,
                moment: '25',
              ),
            ],
            transactions: [
              const RecurrenceTransactionLine(
                description: 'CC payment',
                amount: 500,
                currencyCode: 'EUR',
                sourceId: '1',
                sourceName: 'Checking',
                destinationId: '2',
                destinationName: 'Visa',
              ),
            ],
          ),
        ],
        options: PrognosisOptions(
          reference: reference,
          inclusion: const PrognosisInclusionOptions(includeCreditCards: true),
        ),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 2500);
      expect(result.forAccount('2')!.endOfMonth.expected, 0);
    });

    test('dedupes recurrence when matching scheduled transaction exists', () {
      final transactions = [
        _tx(
          id: 'scheduled',
          type: 'withdrawal',
          date: DateTime(2026, 7, 15),
          amount: 500,
          sourceId: '1',
          sourceName: 'Checking',
        ),
      ];
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(
            id: '1',
            name: 'Checking',
            balance: fireflyReportedBalance(2000, transactions, 'Checking'),
          ),
        ],
        transactions: transactions,
        bills: const [],
        recurrences: [_monthlyRecurrence(id: 'r1', day: 15, amount: 500)],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1500);
      expect(
        result.forAccount('1')!.events.where((event) => event.date.month == 7),
        hasLength(1),
      );
    });

    test('flags warning when asset projected below zero', () {
      final transactions = [
        _tx(
          id: 't1',
          type: 'withdrawal',
          date: DateTime(2026, 7, 25),
          amount: 500,
          sourceId: '1',
          sourceName: 'Checking',
        ),
      ];
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(
            id: '1',
            name: 'Checking',
            balance: fireflyReportedBalance(200, transactions, 'Checking'),
          ),
        ],
        transactions: transactions,
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      final checking = result.forAccount('1');
      expect(checking!.showWarning, isTrue);
      expect(checking.endOfMonth.expected, -300);
      expect(checking.firstNegativeDate, isNotNull);
      expect(
        checking.endOfMonth.pessimistic,
        lessThan(checking.endOfMonth.expected),
      );
    });

    test(
      'records first negative date when balance crosses zero mid-horizon',
      () {
        final transactions = [
          _tx(
            id: 't1',
            type: 'withdrawal',
            date: DateTime(2026, 7, 10),
            amount: 500,
            sourceId: '1',
            sourceName: 'Checking',
          ),
        ];
        final result = AccountPrognosisService.compute(
          accounts: [
            _account(
              id: '1',
              name: 'Checking',
              balance: fireflyReportedBalance(400, transactions, 'Checking'),
            ),
          ],
          transactions: transactions,
          bills: const [],
          recurrences: const [],
          options: PrognosisOptions(
            reference: reference,
            horizon: PrognosisHorizon.endOfNextMonth,
          ),
        );

        final checking = result.forAccount('1')!;
        expect(checking.firstNegativeDate, DateTime(2026, 7, 10));
        expect(
          checking.milestones[PrognosisMilestone.endOfMonth]!.expected,
          -100,
        );
      },
    );

    test('a picked horizon date is where the forecast stops', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: const [],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(
          reference: reference,
          horizon: PrognosisHorizon.customDate,
          customHorizonDate: DateTime(2026, 7, 23),
        ),
      );

      expect(result.horizonEnd, DateTime(2026, 7, 23));
      expect(result.forAccount('1')!.timeline.last.date, DateTime(2026, 7, 23));
    });

    test('a long forecast answers for every day, the lowest one too', () {
      // Rent leaves the day before pay arrives, so the low lasts one day.
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: [
          _tx(
            id: 'rent',
            type: 'withdrawal',
            date: DateTime(2027, 2, 10),
            amount: 900,
          ),
          _tx(
            id: 'pay',
            type: 'deposit',
            date: DateTime(2027, 2, 11),
            amount: 900,
            sourceName: 'Employer',
            destinationName: 'Checking',
            destinationId: '1',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(
          reference: reference,
          horizon: PrognosisHorizon.oneYear,
        ),
      );
      final account = result.forAccount('1')!;

      expect(account.snapshotOn(DateTime(2027, 2, 9)).expected, 1000);
      expect(account.snapshotOn(DateTime(2027, 2, 10)).expected, 100);
      expect(account.snapshotOn(DateTime(2027, 2, 11)).expected, 1000);
      expect(
        account.timeline.map((p) => p.expected).reduce((a, b) => a < b ? a : b),
        100,
      );
    });

    test('excludes income when toggle is off', () {
      final transactions = [
        _tx(
          id: 't1',
          type: 'deposit',
          date: DateTime(2026, 7, 20),
          amount: 400,
          sourceName: 'Employer',
          destinationName: 'Checking',
          destinationId: '1',
        ),
      ];
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(
            id: '1',
            name: 'Checking',
            balance: fireflyReportedBalance(1000, transactions, 'Checking'),
          ),
        ],
        transactions: transactions,
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(
          reference: reference,
          inclusion: const PrognosisInclusionOptions(includeIncome: false),
        ),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1000);
    });

    test('widens pessimistic band with higher margin', () {
      final lowMargin = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 2000)],
        transactions: [
          _tx(
            id: 't1',
            type: 'withdrawal',
            date: DateTime(2026, 7, 20),
            amount: 200,
            sourceId: '1',
            sourceName: 'Checking',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference, marginPercent: 5),
      );
      final highMargin = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 2000)],
        transactions: [
          _tx(
            id: 't1',
            type: 'withdrawal',
            date: DateTime(2026, 7, 20),
            amount: 200,
            sourceId: '1',
            sourceName: 'Checking',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference, marginPercent: 30),
      );

      final low = lowMargin.forAccount('1')!;
      final high = highMargin.forAccount('1')!;
      expect(high.endOfMonth.pessimistic, lessThan(low.endOfMonth.pessimistic));
    });

    test('prognosisEndOfNextMonth returns first day of month after next', () {
      expect(
        prognosisEndOfNextMonth(DateTime(2026, 7, 7)),
        DateTime(2026, 9, 1),
      );
    });

    test('forwardAccountBalanceSparkline exposes timeline expected values', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: [
          _tx(
            id: 't1',
            type: 'withdrawal',
            date: DateTime(2026, 7, 20),
            amount: 100,
            sourceId: '1',
            sourceName: 'Checking',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      final checking = result.forAccount('1')!;
      expect(
        forwardAccountBalanceSparkline(checking),
        checking.forwardSparkline,
      );
      expect(forwardAccountBalanceSparkline(checking), isNotEmpty);
    });

    test('includes scheduled deposit income', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: [
          _tx(
            id: 'pay',
            type: 'deposit',
            date: DateTime(2026, 7, 20),
            amount: 500,
            sourceName: 'Employer',
            destinationName: 'Checking',
            destinationId: '1',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1500);
    });

    test('excludes non-credit-card transfers when toggle is off', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(id: '1', name: 'Checking', balance: 3000),
          _account(id: '2', name: 'Savings', role: 'savingAsset', balance: 0),
        ],
        transactions: [
          _tx(
            id: 'xfer',
            type: 'transfer',
            date: DateTime(2026, 7, 20),
            amount: 400,
            sourceName: 'Checking',
            destinationName: 'Savings',
            sourceId: '1',
            destinationId: '2',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(
          reference: reference,
          inclusion: const PrognosisInclusionOptions(includeTransfers: false),
        ),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 3000);
      expect(result.forAccount('2')!.endOfMonth.expected, 0);
    });

    test('excludes scheduled transactions when toggle is off', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: [
          _tx(
            id: 't1',
            type: 'withdrawal',
            date: DateTime(2026, 7, 20),
            amount: 200,
            sourceId: '1',
            sourceName: 'Checking',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(
          reference: reference,
          inclusion: const PrognosisInclusionOptions(
            includeScheduledTransactions: false,
          ),
        ),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1000);
    });

    test('excludes bills and recurring flows when toggles are off', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: const [],
        bills: [_monthlyBill(id: 'b1', name: 'Netflix', day: 10, amount: 40)],
        recurrences: [_monthlyRecurrence(id: 'r1', day: 15, amount: 500)],
        options: PrognosisOptions(
          reference: reference,
          inclusion: const PrognosisInclusionOptions(
            includeBills: false,
            includeRecurringTransactions: false,
          ),
        ),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1000);
    });

    test('leaves out flows by category, tag and every word', () {
      final rent = _monthlyRecurrence(id: 'r1', day: 15, amount: 500);
      final housingRent = Recurrence(
        id: rent.id,
        type: rent.type,
        title: rent.title,
        firstDate: rent.firstDate,
        active: true,
        repetitions: rent.repetitions,
        transactions: [
          RecurrenceTransactionLine(
            description: 'Rent',
            amount: 500,
            currencyCode: 'EUR',
            sourceId: '1',
            sourceName: 'Checking',
            destinationId: '99',
            destinationName: 'Rent',
            categoryName: 'Housing',
          ),
        ],
      );
      final hotel = _tx(
        id: 't1',
        type: 'withdrawal',
        date: DateTime(2026, 7, 20),
        amount: 200,
        sourceId: '1',
        sourceName: 'Checking',
      ).copyWith(tags: ['Holiday'], notes: 'Samarkand hotel');

      double endOfMonth(PrognosisInclusionOptions inclusion) =>
          AccountPrognosisService.compute(
            accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
            transactions: [hotel],
            bills: const [],
            recurrences: [housingRent],
            options: PrognosisOptions(
              reference: reference,
              inclusion: inclusion,
            ),
          ).forAccount('1')!.endOfMonth.expected;

      expect(endOfMonth(const PrognosisInclusionOptions()), 300);
      expect(
        endOfMonth(const PrognosisInclusionOptions(excludedTags: {'Holiday'})),
        500,
      );
      expect(
        endOfMonth(
          const PrognosisInclusionOptions(excludedCategories: {'Housing'}),
        ),
        800,
      );
      expect(
        endOfMonth(
          const PrognosisInclusionOptions(excludedWords: 'samarkand HOLIDAY'),
        ),
        500,
      );
      expect(
        endOfMonth(
          const PrognosisInclusionOptions(excludedWords: 'rent hotel'),
        ),
        300,
      );
    });

    test('a bill carries the category and tags of the row it is read from', () {
      double endOfMonth(
        PrognosisInclusionOptions inclusion,
      ) => AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 500)],
        transactions: [
          _tx(
            id: 'past',
            type: 'withdrawal',
            date: DateTime(2026, 6, 10),
            amount: 40,
            sourceId: '1',
            sourceName: 'Checking',
            destinationName: 'Netflix',
            billId: 'b1',
          ).copyWith(tags: ['Streaming']),
        ],
        bills: [_monthlyBill(id: 'b1', name: 'Netflix', day: 10, amount: 40)],
        recurrences: const [],
        options: PrognosisOptions(reference: reference, inclusion: inclusion),
      ).forAccount('1')!.endOfMonth.expected;

      expect(endOfMonth(const PrognosisInclusionOptions()), 460);
      expect(
        endOfMonth(
          const PrognosisInclusionOptions(excludedTags: {'Streaming'}),
        ),
        500,
      );
      expect(
        endOfMonth(
          const PrognosisInclusionOptions(excludedCategories: {'Food'}),
        ),
        500,
      );
    });

    test('infers deposit bill template from historical salary bill', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 500)],
        transactions: [
          _tx(
            id: 'past',
            type: 'deposit',
            date: DateTime(2026, 6, 5),
            amount: 200,
            sourceName: 'Employer',
            destinationName: 'Checking',
            destinationId: '1',
            billId: 'b1',
          ),
        ],
        bills: [_monthlyBill(id: 'b1', name: 'Bonus', day: 10, amount: 200)],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 700);
    });

    test('liability showWarning when optimistic balance worsens', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(
            id: '2',
            name: 'Visa',
            type: 'liability',
            role: 'ccAsset',
            balance: 200,
          ),
        ],
        transactions: [
          _tx(
            id: 'purchase',
            type: 'withdrawal',
            date: DateTime(2026, 7, 20),
            amount: 300,
            sourceName: 'Visa',
            destinationName: 'Store',
            sourceId: '2',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('2')!.showWarning, isTrue);
    });

    test('infers transfer bill template from historical transactions', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(id: '1', name: 'Checking', balance: 2000),
          _account(id: '2', name: 'Savings', role: 'savingAsset', balance: 0),
        ],
        transactions: [
          _tx(
            id: 'past',
            type: 'transfer',
            date: DateTime(2026, 6, 5),
            amount: 100,
            sourceName: 'Checking',
            destinationName: 'Savings',
            sourceId: '1',
            destinationId: '2',
            billId: 'b1',
          ),
        ],
        bills: [
          _monthlyBill(id: 'b1', name: 'Allowance', day: 10, amount: 100),
        ],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 1900);
      expect(result.forAccount('2')!.endOfMonth.expected, 100);
    });

    test('ignores expense accounts in prognosis output', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(id: '1', name: 'Checking', balance: 1000),
          _account(id: '9', name: 'Groceries', type: 'expense', balance: 0),
        ],
        transactions: const [],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.accounts.map((a) => a.accountId), ['1']);
    });

    test('dedupes unusual scheduled transaction types', () {
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: [
          Transaction(
            id: 'adj',
            type: 'reconciliation',
            date: DateTime(2026, 7, 20),
            amount: 50,
            description: 'Adjustment',
            sourceName: 'Checking',
            destinationName: 'Reconciliation',
            categoryName: '',
            currencySymbol: '€',
            currencyCode: 'EUR',
            sourceId: '1',
          ),
        ],
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1'), isNotNull);
    });

    test('matches credit card destination by account name', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(id: '1', name: 'Checking', balance: 3000),
          _account(
            id: '2',
            name: 'Visa',
            type: 'liability',
            role: 'ccAsset',
            balance: 500,
          ),
        ],
        transactions: const [],
        bills: const [],
        recurrences: [
          Recurrence(
            id: 'cc-pay',
            type: RecurrenceTransactionType.transfer,
            title: 'CC payment',
            firstDate: DateTime(2026, 1, 25),
            active: true,
            repetitions: [
              const RecurrenceRepetition(
                type: RecurrenceRepetitionType.monthly,
                moment: '25',
              ),
            ],
            transactions: [
              RecurrenceTransactionLine(
                description: 'CC payment',
                amount: 500,
                currencyCode: 'EUR',
                sourceId: '1',
                sourceName: 'Checking',
                destinationName: 'Visa',
              ),
            ],
          ),
        ],
        options: PrognosisOptions(
          reference: reference,
          inclusion: const PrognosisInclusionOptions(includeCreditCards: true),
        ),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, 2500);
    });

    test('infers bill templates from name-only historical transactions', () {
      final result = AccountPrognosisService.compute(
        accounts: [
          _account(id: '1', name: 'Checking', balance: 1000),
          _account(id: '2', name: 'Savings', role: 'savingAsset', balance: 0),
        ],
        transactions: [
          Transaction(
            id: 'past',
            type: 'transfer',
            date: DateTime(2026, 6, 5),
            amount: 75,
            description: 'Allowance',
            sourceName: 'Checking',
            destinationName: 'Savings',
            categoryName: '',
            currencySymbol: '€',
            currencyCode: 'EUR',
            billId: 'b1',
          ),
          Transaction(
            id: 'salary',
            type: 'deposit',
            date: DateTime(2026, 6, 1),
            amount: 200,
            description: 'Bonus bill',
            sourceName: 'Employer',
            destinationName: 'Checking',
            categoryName: '',
            currencySymbol: '€',
            currencyCode: 'EUR',
            billId: 'b2',
          ),
          Transaction(
            id: 'bill-withdrawal',
            type: 'withdrawal',
            date: DateTime(2026, 6, 2),
            amount: 40,
            description: 'Streaming',
            sourceName: 'Checking',
            destinationName: 'Netflix',
            categoryName: '',
            currencySymbol: '€',
            currencyCode: 'EUR',
            billId: 'b3',
          ),
        ],
        bills: [
          _monthlyBill(id: 'b1', name: 'Allowance', day: 10, amount: 75),
          _monthlyBill(id: 'b2', name: 'Bonus', day: 5, amount: 200),
          _monthlyBill(id: 'b3', name: 'Streaming', day: 12, amount: 40),
        ],
        recurrences: const [],
        options: PrognosisOptions(reference: reference),
      );

      expect(result.forAccount('1')!.endOfMonth.expected, lessThan(1000));
      expect(result.forAccount('2')!.endOfMonth.expected, greaterThan(0));
    });
  });

  group('AccountPrognosisService across a clock change', () {
    test('every event after the change reaches the forecast', () {
      final transactions = [
        _tx(
          id: 't1',
          type: 'withdrawal',
          date: DateTime(2026, 3, 30),
          amount: 100,
          sourceId: '1',
          sourceName: 'Checking',
        ),
        _tx(
          id: 't2',
          type: 'withdrawal',
          date: DateTime(2026, 4, 10),
          amount: 200,
          sourceId: '1',
          sourceName: 'Checking',
        ),
      ];
      final result = AccountPrognosisService.compute(
        accounts: [_account(id: '1', name: 'Checking', balance: 1000)],
        transactions: transactions,
        bills: const [],
        recurrences: const [],
        options: PrognosisOptions(reference: DateTime(2026, 3, 29, 9)),
      );

      final checking = result.forAccount('1')!;
      expect(checking.endOfNextMonth.expected, 700);
      expect(checking.timeline.last.expected, 700);
    });
  });

  group('payments ahead', () {
    double balanceAfter({
      List<Account>? accounts,
      List<Transaction> transactions = const [],
      List<Recurrence> recurrences = const [],
      String account = '1',
    }) =>
        AccountPrognosisService.compute(
              accounts:
                  accounts ??
                  [_account(id: '1', name: 'Checking', balance: 1000)],
              transactions: transactions,
              bills: const [],
              recurrences: recurrences,
              options: PrognosisOptions(reference: reference),
            ).accounts
            .firstWhere((row) => row.accountId == account)
            .endOfMonth
            .expected;

    test('two equal payments on one day are two payments', () {
      expect(
        balanceAfter(
          transactions: [
            for (final (id, payee) in [('a', 'Gym'), ('b', 'Library')])
              _tx(
                id: id,
                type: 'withdrawal',
                date: DateTime(2026, 7, 20),
                destinationName: payee,
              ),
          ],
        ),
        800,
      );
    });

    test('a split payment counts every line', () {
      final line = _tx(
        id: 'a',
        type: 'withdrawal',
        date: DateTime(2026, 7, 20),
      );
      expect(
        balanceAfter(
          transactions: [
            line.copyWith(splits: [line, line.copyWith(amount: 250)]),
          ],
        ),
        650,
      );
    });

    test('a row its rule already wrote stands for it at any amount', () {
      expect(
        balanceAfter(
          transactions: [
            _tx(
              id: 'a',
              type: 'withdrawal',
              date: DateTime(2026, 7, 15),
              amount: 820,
              destinationName: 'Rent',
              destinationId: '99',
              recurrenceId: 'r1',
            ),
          ],
          recurrences: [_monthlyRecurrence(id: 'r1', day: 15, amount: 800)],
        ),
        180,
      );
    });

    test('a transfer abroad arrives in the money it becomes', () {
      final accounts = [
        _account(id: '1', name: 'Checking', balance: 1000),
        _account(id: '2', name: 'Dollars', balance: 50),
      ];
      final sent = _tx(
        id: 'a',
        type: 'transfer',
        date: DateTime(2026, 7, 20),
        destinationName: 'Dollars',
        destinationId: '2',
      ).copyWith(foreignAmount: 110, foreignCurrencyCode: 'USD');

      expect(balanceAfter(accounts: accounts, transactions: [sent]), 900);
      expect(
        balanceAfter(accounts: accounts, transactions: [sent], account: '2'),
        160,
      );
    });
  });
}
