import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:test/test.dart';

final _checking = Account(
  id: 'checking',
  name: 'Checking',
  type: 'asset',
  role: 'defaultAsset',
  currentBalance: 1000,
  currencySymbol: '€',
  currencyCode: 'EUR',
);

Transaction _withdrawal(String id, DateTime date) => Transaction(
  id: id,
  type: 'withdrawal',
  date: date,
  amount: 20,
  description: id,
  sourceName: 'Checking',
  destinationName: 'Shop',
  categoryName: '',
  currencySymbol: '€',
  currencyCode: 'EUR',
);

void main() {
  final november = DateTime(2026, 11);

  test('a typed statement balance that agrees clears the bank check', () {
    final review = monthReviewSummary(
      month: november,
      accounts: [_checking],
      transactions: const [],
      statementBalances: const {'checking': '1000'},
      budgets: null,
    );

    expect(review.bank.single.expected, 1000);
    expect(review.bankState, ReviewStatus.clear);
  });

  test('a statement balance that differs flags the bank check', () {
    final review = monthReviewSummary(
      month: november,
      accounts: [_checking],
      transactions: const [],
      statementBalances: const {'checking': '990'},
      budgets: null,
    );

    expect(review.bankState, ReviewStatus.attention);
    expect(review.bankMismatches, 1);
  });

  test('a bank check with nothing typed is pending', () {
    final review = monthReviewSummary(
      month: november,
      accounts: [_checking],
      transactions: const [],
      statementBalances: const {},
      budgets: null,
    );

    expect(review.bankState, ReviewStatus.pending);
    expect(review.bankUnread, 1);
    expect(review.budgetsState, ReviewStatus.pending);
  });

  test('uncategorised rows count only within the month', () {
    final review = monthReviewSummary(
      month: november,
      accounts: [_checking],
      transactions: [
        _withdrawal('nov', DateTime(2026, 11, 5)),
        _withdrawal('oct', DateTime(2026, 10, 28)),
      ],
      statementBalances: const {},
      budgets: const BudgetOutcome(onTrack: 1, over: 0),
    );

    expect(review.uncategorised.map((t) => t.id), ['nov']);
    expect(review.uncategorisedState, ReviewStatus.attention);
    expect(review.budgetsState, ReviewStatus.clear);
  });

  test('a statement balance that is not a number counts as unread', () {
    final review = monthReviewSummary(
      month: november,
      accounts: [_checking],
      transactions: const [],
      statementBalances: const {'checking': 'abc'},
      budgets: null,
    );

    expect(review.bankUnread, 1);
    expect(review.bankMismatches, 0);
    expect(review.unusualState, ReviewStatus.clear);
  });

  test('the window reaches back over the usual and one month more', () {
    expect(
      monthReviewWindowStart(november),
      DateTime(2026, 11 - kUnusualLookbackMonths - 1),
    );
  });
}
