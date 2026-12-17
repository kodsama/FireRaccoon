import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../store/legacy_rename_migration.dart';
import 'data_providers.dart';
import 'theme_provider.dart';

final _log = AppLogger.scoped('providers.accountClassification');

class AccountClassificationNotifier
    extends Notifier<Map<String, AccountCategory>> {
  late SharedPreferences _prefs;

  @override
  Map<String, AccountCategory> build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    // Same as the people config: this build runs before the credential read
    // answers, so the fetch it starts finds no service. Without a second
    // chance once the connection appears, classifications held in Firefly
    // never reached a fresh install.
    ref.listen(apiServiceProvider, (_, next) {
      if (next == null) return;
      unawaited(_fetchRemote());
    });
    _loadLocal();
    unawaited(_fetchRemote());
    return _readLocal();
  }

  Map<String, AccountCategory> _readLocal() => accountCategoriesFrom(
    _prefs.getString(kAccountClassificationPreferenceKey),
  );

  void _loadLocal() {
    state = _readLocal();
  }

  Future<void> _fetchRemote() async {
    try {
      final service = ref.read(apiServiceProvider);
      if (service == null) return;
      var remote = await service.getPreference(
        kAccountClassificationPreferenceKey,
      );
      // An install from before the raccoon spelling was corrected mirrored the
      // same map under the old name, and Firefly still holds it.
      final fromBeforeTheRename = remote == null;
      if (fromBeforeTheRename) {
        remote = await service.getPreference(
          legacyPreferenceName(kAccountClassificationPreferenceKey),
        );
      }
      if (remote != null) {
        final map = accountCategoriesFrom(remote);
        if (fromBeforeTheRename) {
          // Written back under the name in use, so the next launch is an
          // ordinary one rather than another recovery.
          await _persist(map);
          return;
        }
        state = map;
        await _prefs.setString(
          kAccountClassificationPreferenceKey,
          jsonEncode({
            for (final entry in map.entries) entry.key: entry.value.name,
          }),
        );
      }
    } on Object catch (error, stackTrace) {
      // The local cache still answers, so being offline costs nothing. Saying
      // nothing did: a refused read looked like having no connection yet.
      _log.warning(
        'Failed to read account classifications from Firefly',
        error,
        stackTrace,
      );
    }
  }

  Future<void> _persist(Map<String, AccountCategory> newMap) async {
    state = newMap;
    final jsonMap = {
      for (final entry in newMap.entries) entry.key: entry.value.name,
    };
    await _prefs.setString(
      kAccountClassificationPreferenceKey,
      jsonEncode(jsonMap),
    );
    try {
      final service = ref.read(apiServiceProvider);
      if (service == null) return;
      await service.setPreference(kAccountClassificationPreferenceKey, jsonMap);
    } catch (_) {
      // Saved locally, remote sync will retry
    }
  }

  Future<void> setClassification(
    String accountId,
    AccountCategory? category,
  ) async {
    final updated = Map<String, AccountCategory>.from(state);
    if (category == null) {
      updated.remove(accountId);
    } else {
      updated[accountId] = category;
    }
    await _persist(updated);
  }

  Future<void> clearAll() async {
    await _persist({});
  }

  /// Overwrites all classifications (settings import).
  Future<void> replaceAll(Map<String, AccountCategory> map) async {
    await _persist(Map<String, AccountCategory>.from(map));
  }
}

final accountClassificationProvider =
    NotifierProvider<
      AccountClassificationNotifier,
      Map<String, AccountCategory>
    >(AccountClassificationNotifier.new);
