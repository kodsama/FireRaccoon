import 'dart:math' as math;

import '../models/account.dart';
import '../models/transaction.dart';
import 'credit_card_payback.dart';
import 'money.dart';

/// The statement a card's next payment settles.
///
/// Firefly has no statement close of its own, so the close is the payment day:
/// purchases from the day after the previous payment up to and including the
/// next one belong to it.
class CardStatement {
  const CardStatement({required this.opensAfter, required this.paymentDate});

  /// The previous payment day. Rows dated on it belong to the statement before.
  final DateTime opensAfter;

  /// The payment day, which is also the close.
  final DateTime paymentDate;
}

/// A payment the card is expected to take from [paybackAccount] on its
/// statement's payment day.
class CardPaymentProjection {
  const CardPaymentProjection({
    required this.cardId,
    required this.cardName,
    required this.paybackAccountId,
    required this.paybackAccountName,
    required this.paymentDate,
    required this.amount,
    required this.countedInForecast,
  });

  final String cardId;
  final String cardName;
  final String paybackAccountId;
  final String paybackAccountName;
  final DateTime paymentDate;
  final double amount;

  /// False keeps the payment on screen but out of the balances the forecast
  /// and safe-to-spend read.
  final bool countedInForecast;
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _paymentDayIn(int year, int month, int? paymentDay) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(
    year,
    month,
    paymentDay == null ? lastDay : math.min(paymentDay, lastDay),
  );
}

/// The statement open on [today], which runs to the first payment day on or
/// after today.
///
/// [paymentDay] is the card's Firefly `monthly_payment_date` day. Without one,
/// the payment falls on each month's last day.
CardStatement cardStatementOn(DateTime today, {int? paymentDay}) {
  final day = _dayOf(today);
  var next = _paymentDayIn(day.year, day.month, paymentDay);
  if (next.isBefore(day)) {
    next = _paymentDayIn(day.year, day.month + 1, paymentDay);
  }
  final previous = _paymentDayIn(next.year, next.month - 1, paymentDay);
  return CardStatement(opensAfter: previous, paymentDate: next);
}

bool _inStatement(Transaction transaction, CardStatement statement) {
  final day = _dayOf(transaction.date);
  return day.isAfter(statement.opensAfter) &&
      !day.isAfter(statement.paymentDate);
}

/// What the card owes for [statement]: purchases less refunds, rounded to the
/// card's own decimals.
double cardStatementAmount({
  required Account card,
  required List<Transaction> transactions,
  required CardStatement statement,
}) {
  var owed = 0.0;
  for (final transaction in transactions) {
    if (!_inStatement(transaction, statement)) continue;
    if (isCreditCardPurchase(transaction, card.name)) {
      owed += creditCardPaybackAmount(transaction, card.name);
    } else if (isCreditCardRefund(transaction, card.name)) {
      owed -= creditCardPaybackAmount(transaction, card.name);
    }
  }
  return roundMoney(owed, decimals: card.currencyDecimalPlaces);
}

/// True when [transaction] is the real payment for [statement]: a transfer
/// from [paybackAccount] onto [card] dated inside the statement.
///
/// Firefly files a card payment as a transfer, so a withdrawal never counts.
bool settlesCardStatement({
  required Transaction transaction,
  required Account card,
  required Account paybackAccount,
  required CardStatement statement,
}) {
  if (!isCreditCardPayback(transaction, card)) return false;
  if (!_inStatement(transaction, statement)) return false;
  return transaction.sourceId == paybackAccount.id ||
      (transaction.sourceId == null &&
          transaction.sourceName == paybackAccount.name);
}

/// The account that paid [card] last, read from its most recent payback.
String? lastPaybackSourceId({
  required Account card,
  required List<Transaction> transactions,
}) {
  final paybacks =
      transactions
          .where((transaction) => isCreditCardPayback(transaction, card))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  return paybacks.isEmpty ? null : paybacks.first.sourceId;
}

/// The account that pays [card]: the one the user picked, else the account
/// behind the last payment. Null when neither names an eligible account.
Account? cardPaybackAccount({
  required Account card,
  required Iterable<Account> accounts,
  required List<Transaction> transactions,
  String? chosenAccountId,
}) {
  final wantedId =
      chosenAccountId ??
      lastPaybackSourceId(card: card, transactions: transactions);
  for (final account in paymentAccountsForCreditCard(card, accounts)) {
    if (account.id == wantedId) return account;
  }
  return null;
}

/// The payment [card] is expected to take from [paybackAccount] today, or
/// null when the statement is already paid or nothing is owed on it.
CardPaymentProjection? projectCardPayment({
  required Account card,
  required Account paybackAccount,
  required List<Transaction> transactions,
  required DateTime today,
  bool countedInForecast = true,
}) {
  final statement = cardStatementOn(
    today,
    paymentDay: card.monthlyPaymentDate?.day,
  );
  final settled = transactions.any(
    (transaction) => settlesCardStatement(
      transaction: transaction,
      card: card,
      paybackAccount: paybackAccount,
      statement: statement,
    ),
  );
  if (settled) return null;

  final amount = cardStatementAmount(
    card: card,
    transactions: transactions,
    statement: statement,
  );
  if (amount <= 0.005) return null;

  return CardPaymentProjection(
    cardId: card.id,
    cardName: card.name,
    paybackAccountId: paybackAccount.id,
    paybackAccountName: paybackAccount.name,
    paymentDate: statement.paymentDate,
    amount: amount,
    countedInForecast: countedInForecast,
  );
}
