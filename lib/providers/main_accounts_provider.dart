import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/people_models.dart';
import '../utils/main_accounts.dart';
import 'dashboard_stats_providers.dart';
import 'data_providers.dart';
import 'people_providers.dart';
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

/// Active asset accounts a main account can be picked from. A person sees
/// only accounts they hold a share of, or that nobody holds; with people
/// present and nobody signed in there is nothing to pick from.
final mainAccountCandidatesProvider = Provider<List<Account>>((ref) {
  final assets = ref.watch(assetAccountsProvider);
  final peopleState = ref.watch(peopleProvider);
  final viewer = peopleState.currentPerson;
  if (viewer == null) return peopleState.isEnabled ? const [] : assets;
  final config = ref.watch(peopleSettingsProvider);
  return [
    for (final account in assets)
      if (config.getOwnershipRatio(account.id, viewer.id) > 0) account,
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

/// Combined balance of [mainAccountsProvider].
final mainAccountsBalanceProvider = Provider<double>((ref) {
  return ref
      .watch(mainAccountsProvider)
      .fold(0.0, (sum, account) => sum + account.currentBalance);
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
