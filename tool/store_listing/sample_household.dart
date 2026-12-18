import 'package:fireraccoon_engine/fireraccoon_engine.dart';

/// A made-up household for the store screenshots: a current account salary
/// and bills go through, savings, a card, jars and a few months of ordinary
/// spending, all dated around [today] so every "this month" view has
/// something in it.
class SampleHousehold {
  SampleHousehold(DateTime now, {this.tr = _same})
    : today = DateTime(now.year, now.month, now.day);

  final DateTime today;

  /// Puts the household's names and descriptions into the language shown.
  final String Function(String english) tr;

  static String _same(String english) => english;

  static const _eur = '€';

  Account _asset(
    String id,
    String name,
    double balance, {
    String role = 'defaultAsset',
  }) => Account(
    id: id,
    name: tr(name),
    type: 'asset',
    role: role,
    currentBalance: balance,
    currencySymbol: _eur,
    currencyCode: 'EUR',
  );

  late final List<Account> accounts = [
    _asset('1', 'Everyday account', 2864.35),
    _asset('2', 'Savings', 14250, role: 'savingAsset'),
    Account(
      id: '3',
      name: 'Visa',
      type: 'asset',
      role: 'ccAsset',
      currentBalance: -412.80,
      currencySymbol: _eur,
      currencyCode: 'EUR',
      interest: 19.9,
      interestPeriod: 'yearly',
    ),
    _asset('4', 'Holiday fund', 1180, role: 'savingAsset'),
    Account(
      id: '5',
      name: tr('Car loan'),
      type: 'liability',
      role: 'defaultAsset',
      liabilityType: 'loan',
      liabilityDirection: 'credit',
      currentBalance: -6420,
      currencySymbol: _eur,
      currencyCode: 'EUR',
      interest: 3.9,
      interestPeriod: 'yearly',
    ),
  ];

  DateTime _day(int monthsBack, int day) =>
      DateTime(today.year, today.month - monthsBack, day, 12);

  int _id = 100;

  Transaction _out(
    DateTime date,
    double amount,
    String description,
    String payee,
    String category, {
    String sourceId = '1',
    String? budget,
    String? billId,
    String? destinationId,
  }) => Transaction(
    id: '${_id++}',
    type: 'withdrawal',
    date: date,
    amount: amount,
    description: tr(description),
    sourceId: sourceId,
    sourceName: accounts.firstWhere((a) => a.id == sourceId).name,
    destinationId: destinationId,
    destinationName: tr(payee),
    categoryName: tr(category),
    budgetName: budget == null ? null : tr(budget),
    budgetId: budget == null ? null : _budgetIds[budget],
    billId: billId,
    currencySymbol: _eur,
    currencyCode: 'EUR',
  );

  Transaction _in(DateTime date, double amount, String description) =>
      Transaction(
        id: '${_id++}',
        type: 'deposit',
        date: date,
        amount: amount,
        description: tr(description),
        sourceName: 'Northwind Studio',
        destinationId: '1',
        destinationName: tr('Everyday account'),
        categoryName: tr('Salary'),
        currencySymbol: _eur,
        currencyCode: 'EUR',
      );

  Transaction _move(DateTime date, double amount, String to, String toId) =>
      Transaction(
        id: '${_id++}',
        type: 'transfer',
        date: date,
        amount: amount,
        description: tr('To $to'),
        sourceId: '1',
        sourceName: tr('Everyday account'),
        destinationId: toId,
        destinationName: tr(to),
        categoryName: tr('Savings'),
        currencySymbol: _eur,
        currencyCode: 'EUR',
      );

  static const _budgetIds = {
    'Groceries': 'b1',
    'Eating out': 'b2',
    'Transport': 'b3',
    'Fun': 'b4',
  };

  late final List<Transaction> transactions = () {
    final rows = <Transaction>[];
    for (var back = 3; back >= 0; back--) {
      final last = back == 0 ? today.day : 28;
      DateTime d(int day) => _day(back, day);
      bool upTo(int day) => day <= last;

      if (upTo(1)) {
        rows.add(_out(d(1), 1150, 'Rent', 'Oak Street Homes', 'Housing'));
      }
      if (upTo(3)) {
        rows.add(
          _out(d(3), 39, 'Gym', 'Pulse Fitness', 'Health', billId: 'bill3'),
        );
      }
      if (upTo(5)) {
        rows.add(
          _out(
            d(5),
            64.20 + back * 3,
            'Electricity',
            'Brightgrid',
            'Utilities',
            billId: 'bill1',
          ),
        );
      }
      if (upTo(8)) {
        rows.add(
          _out(
            d(8),
            34.99,
            'Home internet',
            'Fibrelink',
            'Utilities',
            billId: 'bill2',
          ),
        );
      }
      if (upTo(12)) {
        rows.add(_out(d(12), 11.99, 'Music', 'Tunebox', 'Subscriptions'));
      }
      final groceries = [
        (2, 82.40, 'Weekly shop'),
        (9, 67.15, 'Weekly shop'),
        (16, 91.30, 'Weekly shop'),
        (23, 58.75, 'Weekly shop'),
      ];
      for (final (day, amount, what) in groceries) {
        if (upTo(day)) {
          rows.add(
            _out(
              d(day),
              amount - back * 2,
              what,
              'Green Basket',
              'Groceries',
              budget: 'Groceries',
              sourceId: day == 16 ? '3' : '1',
            ),
          );
        }
      }
      final eatingOut = [
        (4, 18.50, 'Lunch with Sam', 'Noodle Bar'),
        (11, 42.00, 'Pizza night', 'Forno Rosso'),
        (19, 9.80, 'Coffee and cake', 'Bean There'),
        (26, 36.40, 'Dinner out', 'The Olive'),
      ];
      for (final (day, amount, what, where) in eatingOut) {
        if (upTo(day)) {
          rows.add(
            _out(
              d(day),
              amount,
              what,
              where,
              'Eating out',
              budget: 'Eating out',
              sourceId: '3',
            ),
          );
        }
      }
      final transport = [
        (6, 45.00, 'Fuel', 'Petrol Plus'),
        (14, 28.00, 'Train tickets', 'City Rail'),
        (21, 40.00, 'Fuel', 'Petrol Plus'),
      ];
      for (final (day, amount, what, where) in transport) {
        if (upTo(day)) {
          rows.add(
            _out(d(day), amount, what, where, 'Transport', budget: 'Transport'),
          );
        }
      }
      if (upTo(15)) {
        rows.add(
          _out(
            d(15),
            24.90,
            'Cinema',
            'Starlight Cinema',
            'Fun',
            budget: 'Fun',
            sourceId: '3',
          ),
        );
      }
      if (upTo(17)) {
        rows.add(
          _out(d(17), 210, 'Car loan', 'Car loan', 'Car', destinationId: '5'),
        );
      }
      if (upTo(20)) {
        rows.add(
          _out(
            d(20),
            54.00,
            'Book club',
            'Paper Lantern Books',
            'Fun',
            budget: 'Fun',
          ),
        );
      }
      if (upTo(10)) {
        rows.add(_in(d(10), 3420, 'Salary'));
        rows.add(_move(d(10), 400, 'Savings', '2'));
        rows.add(_move(d(10), 120, 'Holiday fund', '4'));
      }
    }
    // Written ahead: the forecast picks these up.
    rows.add(
      _out(
        today.add(const Duration(days: 6)),
        129,
        'Car insurance',
        'Shieldline',
        'Car',
      ),
    );
    return rows;
  }();

  late final List<Budget> budgets = () {
    final thisMonth = DateTime(today.year, today.month);
    double spent(String budget) => transactions
        .where((t) => t.budgetName == tr(budget) && !t.date.isBefore(thisMonth))
        .fold(0.0, (sum, t) => sum + t.amount);
    Budget budget(String name, double amount) => Budget(
      id: _budgetIds[name]!,
      name: tr(name),
      active: true,
      spent: spent(name),
      autoBudgetAmount: amount,
      autoBudgetType: AutoBudgetType.reset,
      autoBudgetPeriod: AutoBudgetPeriod.monthly,
      currencySymbol: _eur,
      currencyCode: 'EUR',
    );
    return [
      budget('Groceries', 380),
      budget('Eating out', 120),
      budget('Transport', 130),
      budget('Fun', 80),
    ];
  }();

  Bill _bill(String id, String name, double amount, int day) => Bill(
    id: id,
    name: tr(name),
    amountMin: amount,
    amountMax: amount,
    amountAvg: amount,
    currencyCode: 'EUR',
    currencySymbol: _eur,
    date: DateTime(today.year - 1, 1, day),
    repeatFrequency: BillRepeatFrequency.monthly,
  );

  late final List<Bill> bills = [
    _bill('bill1', 'Electricity', 64.20, 5),
    _bill('bill2', 'Home internet', 34.99, 8),
    _bill('bill3', 'Gym', 39, 3),
  ];

  Recurrence _monthly(
    String id,
    String title,
    int day,
    double amount, {
    RecurrenceTransactionType type = RecurrenceTransactionType.withdrawal,
    String sourceId = '1',
    String? sourceName,
    String? destinationId,
    String destinationName = '',
  }) => Recurrence(
    id: id,
    type: type,
    title: tr(title),
    firstDate: DateTime(today.year - 1, 1, day),
    repetitions: [
      RecurrenceRepetition(
        type: RecurrenceRepetitionType.monthly,
        moment: '$day',
      ),
    ],
    transactions: [
      RecurrenceTransactionLine(
        description: tr(title),
        amount: amount,
        currencyCode: 'EUR',
        sourceId: sourceId,
        sourceName: sourceName ?? tr('Everyday account'),
        destinationId: destinationId,
        destinationName: tr(destinationName),
      ),
    ],
  );

  late final List<Recurrence> recurrences = [
    _monthly('r1', 'Rent', 1, 1150, destinationName: 'Oak Street Homes'),
    _monthly(
      'r2',
      'Salary',
      10,
      3420,
      type: RecurrenceTransactionType.deposit,
      sourceId: '',
      sourceName: 'Northwind Studio',
      destinationId: '1',
      destinationName: 'Everyday account',
    ),
    _monthly('r3', 'Music', 12, 11.99, destinationName: 'Tunebox'),
    _monthly(
      'r4',
      'Car loan',
      17,
      210,
      destinationId: '5',
      destinationName: 'Car loan',
    ),
  ];

  late final List<PiggyBank> piggyBanks = [
    PiggyBank(
      id: 'p1',
      name: tr('Summer in Lisbon'),
      targetAmount: 1500,
      currentAmount: 1180,
      currencyCode: 'EUR',
      currencySymbol: _eur,
      startDate: DateTime(today.year, today.month - 5),
      targetDate: DateTime(today.year, today.month + 5, 1),
      accounts: [
        PiggyBankAccountLink(
          accountId: '4',
          name: tr('Holiday fund'),
          currentAmount: 1180,
        ),
      ],
    ),
    PiggyBank(
      id: 'p2',
      name: tr('New bike'),
      targetAmount: 900,
      currentAmount: 610,
      currencyCode: 'EUR',
      currencySymbol: _eur,
      startDate: DateTime(today.year, today.month - 3),
      accounts: [
        PiggyBankAccountLink(
          accountId: '2',
          name: tr('Savings'),
          currentAmount: 610,
        ),
      ],
    ),
    PiggyBank(
      id: 'p3',
      name: tr('Rainy day'),
      targetAmount: 6000,
      currentAmount: 4200,
      currencyCode: 'EUR',
      currencySymbol: _eur,
      startDate: DateTime(today.year - 1, today.month),
      accounts: [
        PiggyBankAccountLink(
          accountId: '2',
          name: tr('Savings'),
          currentAmount: 4200,
        ),
      ],
    ),
  ];

  List<Category> get categories => [
    for (final (i, name) in {
      for (final t in transactions) t.categoryName,
    }.indexed)
      Category(id: 'c$i', name: name),
  ];
}
