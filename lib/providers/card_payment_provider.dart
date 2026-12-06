import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'people_providers.dart';
import 'theme_provider.dart';

const _overridesKey = 'cardPaymentOverrides';

/// What the user set for one card: the account that pays it, and whether the
/// projected payment counts in the forecast.
class CardPaymentOverride {
  const CardPaymentOverride({
    this.paybackAccountId,
    this.countInForecast = true,
  });

  final String? paybackAccountId;
  final bool countInForecast;

  CardPaymentOverride copyWith({
    String? paybackAccountId,
    bool? countInForecast,
  }) => CardPaymentOverride(
    paybackAccountId: paybackAccountId ?? this.paybackAccountId,
    countInForecast: countInForecast ?? this.countInForecast,
  );

  Map<String, Object?> toJson() => {
    'payback': paybackAccountId,
    'count': countInForecast,
  };

  factory CardPaymentOverride.fromJson(Map<String, dynamic> json) =>
      CardPaymentOverride(
        paybackAccountId: json['payback'] as String?,
        countInForecast: json['count'] as bool? ?? true,
      );
}

/// Per-card overrides, keyed by the card's account id.
///
/// Kept in SharedPreferences because they are one person's preferences about
/// this device's forecast, not something Firefly should hold.
class CardPaymentOverridesNotifier
    extends Notifier<Map<String, CardPaymentOverride>> {
  @override
  Map<String, CardPaymentOverride> build() {
    return _read(ref.watch(sharedPreferencesProvider));
  }

  static Map<String, CardPaymentOverride> _read(SharedPreferences prefs) {
    final raw = prefs.getString(_overridesKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          entry.key: CardPaymentOverride.fromJson(
            entry.value as Map<String, dynamic>,
          ),
      };
    } on Object {
      // A corrupt value falls back to the defaults rather than breaking the forecast.
      return const {};
    }
  }

  void setPaybackAccount(String cardId, String accountId) => _update(
    cardId,
    (override) => override.copyWith(paybackAccountId: accountId),
  );

  void setCountInForecast(String cardId, bool counted) => _update(
    cardId,
    (override) => override.copyWith(countInForecast: counted),
  );

  void _update(
    String cardId,
    CardPaymentOverride Function(CardPaymentOverride) change,
  ) {
    final current = state[cardId] ?? const CardPaymentOverride();
    state = {...state, cardId: change(current)};
    ref
        .read(sharedPreferencesProvider)
        .setString(
          _overridesKey,
          jsonEncode({
            for (final entry in state.entries) entry.key: entry.value.toJson(),
          }),
        );
  }
}

final cardPaymentOverridesProvider =
    NotifierProvider<
      CardPaymentOverridesNotifier,
      Map<String, CardPaymentOverride>
    >(CardPaymentOverridesNotifier.new);

/// One credit card: the account it is paid from, the choices, and what is
/// projected for its next statement.
class CardPaymentPlan {
  const CardPaymentPlan({
    required this.card,
    required this.paybackAccount,
    required this.choices,
    required this.countInForecast,
    required this.projection,
  });

  final Account card;

  /// Null until a payback is known: no earlier payment and no pick.
  final Account? paybackAccount;

  /// Every account the card can be paid from.
  final List<Account> choices;

  final bool countInForecast;

  /// Null when the statement is paid or nothing is owed on it.
  final CardPaymentProjection? projection;
}

/// A plan for each active credit card the person can see.
final cardPaymentPlansProvider = Provider<List<CardPaymentPlan>>((ref) {
  final accounts = ref.watch(ownedAccountsProvider);
  final transactions = ref.watch(filteredTransactionsProvider);
  final overrides = ref.watch(cardPaymentOverridesProvider);
  final today = clock.now();

  return [
    for (final card in accounts)
      if (card.active && isCreditCardAccount(card))
        _planFor(
          card: card,
          accounts: accounts,
          transactions: transactions,
          override: overrides[card.id],
          today: today,
        ),
  ];
});

CardPaymentPlan _planFor({
  required Account card,
  required List<Account> accounts,
  required List<Transaction> transactions,
  required CardPaymentOverride? override,
  required DateTime today,
}) {
  final counted = override?.countInForecast ?? true;
  final payback = cardPaybackAccount(
    card: card,
    accounts: accounts,
    transactions: transactions,
    chosenAccountId: override?.paybackAccountId,
  );
  return CardPaymentPlan(
    card: card,
    paybackAccount: payback,
    choices: paymentAccountsForCreditCard(card, accounts),
    countInForecast: counted,
    projection: payback == null
        ? null
        : projectCardPayment(
            card: card,
            paybackAccount: payback,
            transactions: transactions,
            today: today,
            countedInForecast: counted,
          ),
  );
}

/// The projected payments the forecast reads, one per card that has one.
final cardPaymentProjectionsProvider = Provider<List<CardPaymentProjection>>((
  ref,
) {
  return [
    for (final plan in ref.watch(cardPaymentPlansProvider)) ?plan.projection,
  ];
});
