import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/people_models.dart';
import '../utils/main_accounts.dart';
import 'account_classification_provider.dart';
import 'dashboard_stats_providers.dart';
import 'data_providers.dart';
import 'people_providers.dart';
import 'primary_rates_provider.dart';
import 'theme_provider.dart';

const String kDeviceMainAccountIdsKey = 'main_account_ids';

/// Main accounts kept on this device while no people exist. Once people do,
/// each person keeps their own in [PersonPreferences.mainAccountIds].
class DeviceMainAccountIdsNotifier extends Notifier<List<String>?> {
  @override
  List<String>? build() => ref
      .watch(sharedPreferencesProvider)
      .getStringList(kDeviceMainAccountIdsKey);

  void save(List<String> ids) {
    state = ids;
    ref
        .read(sharedPreferencesProvider)
        .setStringList(kDeviceMainAccountIdsKey, ids);
  }
}

final deviceMainAccountIdsProvider =
    NotifierProvider<DeviceMainAccountIdsNotifier, List<String>?>(
      DeviceMainAccountIdsNotifier.new,
    );

/// Whose main accounts are in use: the person the page is showing, else the
/// one signed in. Null while there are no people.
final mainAccountOwnerProvider = Provider<Person?>((ref) {
  final people = ref.watch(peopleProvider).people;
  final shownId = ref.watch(activePersonFilterProvider);
  if (shownId != null) {
    for (final person in people) {
      if (person.id == shownId) return person;
    }
  }
  return ref.watch(currentPersonProvider);
});

/// The picked ids for [mainAccountOwnerProvider], or null when none is picked.
final mainAccountIdsProvider = Provider<List<String>?>((ref) {
  final owner = ref.watch(mainAccountOwnerProvider);
  if (owner != null) return owner.preferences.mainAccountIds;
  if (ref.watch(peopleProvider).isEnabled) return null;
  return ref.watch(deviceMainAccountIdsProvider);
});

/// Active asset accounts a main account can be picked from: those
/// [mainAccountOwnerProvider] holds a share of, or that nobody holds. The
/// owner, not whoever is signed in, since the picks and the figures drawn from
/// them are the shown person's. With people present and nobody to show there
/// is nothing to pick from.
final mainAccountCandidatesProvider = Provider<List<Account>>((ref) {
  final assets = ref.watch(assetAccountsProvider);
  final owner = ref.watch(mainAccountOwnerProvider);
  if (owner == null) {
    return ref.watch(peopleProvider).isEnabled ? const [] : assets;
  }
  final config = ref.watch(peopleSettingsProvider);
  return [
    for (final account in assets)
      if (config.getOwnershipRatio(account.id, owner.id) > 0) account,
  ];
});

/// The accounts the overview, Ahead and Stats are drawn from.
final mainAccountsProvider = Provider<List<Account>>((ref) {
  return resolveMainAccounts(
    candidates: ref.watch(mainAccountCandidatesProvider),
    pickedIds: ref.watch(mainAccountIdsProvider),
    transactions: ref.watch(transactionsProvider).asData?.value ?? const [],
  );
});

/// Combined balance of [mainAccountsProvider], in the primary currency.
final mainAccountsBalanceProvider = Provider<double>((ref) {
  return accountsForTotals(
    ref,
    ref.watch(mainAccountsProvider),
  ).fold(0.0, (sum, account) => sum + account.currentBalance);
});

/// The accounts day-to-day money is drawn from: the picked main accounts when
/// any are picked, else every asset account that is not savings. Investments
/// and card accounts stay out too, since their money is not for spending and
/// a card's debt already reaches the forecast as dated payments.
final everydayAccountsProvider = Provider<List<Account>>((ref) {
  final candidates = ref.watch(mainAccountCandidatesProvider);
  final picked = {...?ref.watch(mainAccountIdsProvider)};
  final chosen = [
    for (final account in candidates)
      if (picked.contains(account.id)) account,
  ];
  if (chosen.isNotEmpty) return chosen;
  final classifications = ref.watch(accountClassificationProvider);
  return [
    for (final account in candidates)
      if (!getCategoryForAccount(account, classifications).keptOutOfSpending)
        account,
  ];
});

/// What can go on day-to-day spending each day: the lower of what the everyday
/// money covers until the next dated income, and what recent income supports.
///
/// Money counts in the primary currency, and only the shown person's share of
/// an account held jointly: half a joint account is the other person's to
/// spend. Until the primary currency is known nothing can be valued.
final safeToSpendProvider = Provider<SafeToSpend>((ref) {
  final now = clock.now();
  final config = ref.watch(peopleSettingsProvider);
  final shownId = ref.watch(activePersonFilterProvider);
  final rates = ref.watch(primaryRatesProvider);
  final AccountWeight weigh = rates == null
      ? (_) => null
      : accountWeight(
          ref.watch(ownedAccountsProvider),
          rates: rates,
          shareOf: (accountId) => config.getOwnershipRatio(accountId, shownId),
        );
  return computeSafeToSpend(
    balance: spendableBalance(
      everyday: ref.watch(everydayAccountsProvider),
      jars: ref.watch(piggyBanksProvider).asData?.value ?? const [],
      weigh: weigh,
    ),
    // Every dated movement counts here, not just the few the card lists.
    movements: weighedMovements(
      upcomingMovements(
        ref.watch(dashboardForecastProvider),
        reference: now,
        days: 31,
        limit: 1 << 20,
      ),
      weigh,
    ),
    reference: now,
    pace: spendingPaceFrom(
      transactionsForTotals(ref, ref.watch(filteredTransactionsProvider)),
      reference: now,
    ),
  );
});

/// Saves the picks for [mainAccountOwnerProvider].
class MainAccountsActions {
  MainAccountsActions(this._ref);

  final Ref _ref;

  Future<void> setPicked(List<String> ids) async {
    final owner = _ref.read(mainAccountOwnerProvider);
    if (owner == null) {
      _ref.read(deviceMainAccountIdsProvider.notifier).save(ids);
      return;
    }
    await _ref
        .read(peopleProvider.notifier)
        .updatePerson(
          owner.copyWith(
            preferences: owner.preferences.copyWith(mainAccountIds: ids),
          ),
        );
  }
}

final mainAccountsActionsProvider = Provider<MainAccountsActions>(
  MainAccountsActions.new,
);
