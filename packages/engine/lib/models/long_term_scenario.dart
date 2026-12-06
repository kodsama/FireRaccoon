/// One change laid over today's baseline. Recurring kinds take effect by
/// calendar month; [OneOffChange] and [NewLoanChange] by the day given.
sealed class ScenarioChange {
  const ScenarioChange();

  Map<String, dynamic> toJson();

  static ScenarioChange fromJson(Map<String, dynamic> json) {
    final kind = json['kind'] as String;
    return switch (kind) {
      'income' => RecurringChange.fromJson(json, RecurringKind.income),
      'spending' => RecurringChange.fromJson(json, RecurringKind.spending),
      'oneOff' => OneOffChange(
        date: DateTime.parse(json['date'] as String),
        amount: (json['amount'] as num).toDouble(),
      ),
      'newLoan' => NewLoanChange(
        start: DateTime.parse(json['start'] as String),
        principal: (json['principal'] as num).toDouble(),
        annualRatePercent: (json['annualRatePercent'] as num).toDouble(),
        termMonths: json['termMonths'] as int,
      ),
      'loanRate' => LoanRateChange(
        accountId: json['accountId'] as String,
        from: DateTime.parse(json['from'] as String),
        annualRatePercent: (json['annualRatePercent'] as num).toDouble(),
      ),
      _ => throw FormatException('Unknown scenario change kind: $kind'),
    };
  }
}

enum RecurringKind { income, spending }

/// A monthly amount added to the cash flow from [from] on, for [months]
/// months or to the end of the projection when null. An income change is
/// signed as income: negative is a cut. A spending change is the extra spend,
/// so a positive amount takes money away.
class RecurringChange extends ScenarioChange {
  final RecurringKind kind;
  final DateTime from;
  final double amountPerMonth;
  final int? months;

  const RecurringChange({
    required this.kind,
    required this.from,
    required this.amountPerMonth,
    this.months,
  });

  factory RecurringChange.fromJson(
    Map<String, dynamic> json,
    RecurringKind kind,
  ) => RecurringChange(
    kind: kind,
    from: DateTime.parse(json['from'] as String),
    amountPerMonth: (json['amountPerMonth'] as num).toDouble(),
    months: json['months'] as int?,
  );

  @override
  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'from': _ymd(from),
    'amountPerMonth': amountPerMonth,
    if (months != null) 'months': months,
  };
}

/// A single amount on [date]. Negative takes money out, as for a down payment.
class OneOffChange extends ScenarioChange {
  final DateTime date;
  final double amount;

  const OneOffChange({required this.date, required this.amount});

  @override
  Map<String, dynamic> toJson() => {
    'kind': 'oneOff',
    'date': _ymd(date),
    'amount': amount,
  };
}

/// A loan taken on [start]: the principal lands in the baseline accounts and
/// is repaid in [termMonths] equal payments at [annualRatePercent].
class NewLoanChange extends ScenarioChange {
  final DateTime start;
  final double principal;
  final double annualRatePercent;
  final int termMonths;

  const NewLoanChange({
    required this.start,
    required this.principal,
    required this.annualRatePercent,
    required this.termMonths,
  });

  @override
  Map<String, dynamic> toJson() => {
    'kind': 'newLoan',
    'start': _ymd(start),
    'principal': principal,
    'annualRatePercent': annualRatePercent,
    'termMonths': termMonths,
  };
}

/// Re-prices the existing loan on [accountId] from [from]. The remaining
/// balance is re-amortised over the months left in the baseline plan.
class LoanRateChange extends ScenarioChange {
  final String accountId;
  final DateTime from;
  final double annualRatePercent;

  const LoanRateChange({
    required this.accountId,
    required this.from,
    required this.annualRatePercent,
  });

  @override
  Map<String, dynamic> toJson() => {
    'kind': 'loanRate',
    'accountId': accountId,
    'from': _ymd(from),
    'annualRatePercent': annualRatePercent,
  };
}

class LongTermScenario {
  final String id;
  final String name;
  final List<ScenarioChange> changes;

  const LongTermScenario({
    required this.id,
    required this.name,
    this.changes = const [],
  });

  LongTermScenario copyWith({String? name, List<ScenarioChange>? changes}) =>
      LongTermScenario(
        id: id,
        name: name ?? this.name,
        changes: changes ?? this.changes,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'changes': [for (final change in changes) change.toJson()],
  };

  factory LongTermScenario.fromJson(Map<String, dynamic> json) =>
      LongTermScenario(
        id: json['id'] as String,
        name: json['name'] as String,
        changes: [
          for (final change in json['changes'] as List)
            ScenarioChange.fromJson(Map<String, dynamic>.from(change as Map)),
        ],
      );
}

String _ymd(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
