import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'data_providers.dart';
import 'people_providers.dart';
import 'theme_provider.dart';

const _kClosedMonthsKey = 'monthReviewClosedOn';

/// Months closed in the monthly review, keyed by [monthReviewKey], each with
/// the day it was closed. Kept on the device, shared by everyone using it.
class MonthReviewClosuresNotifier extends Notifier<Map<String, DateTime>> {
  @override
  Map<String, DateTime> build() {
    final raw = ref
        .watch(sharedPreferencesProvider)
        .getString(_kClosedMonthsKey);
    return _decode(raw);
  }

  Future<void> close(DateTime month) {
    final today = clock.now();
    return _save({
      ...state,
      monthReviewKey(month): DateTime(today.year, today.month, today.day),
    });
  }

  Future<void> reopen(DateTime month) {
    final next = {...state}..remove(monthReviewKey(month));
    return _save(next);
  }

  Future<void> _save(Map<String, DateTime> next) async {
    state = next;
    final encoded = {
      for (final entry in next.entries)
        entry.key:
            '${entry.value.year.toString().padLeft(4, '0')}-'
            '${entry.value.month.toString().padLeft(2, '0')}-'
            '${entry.value.day.toString().padLeft(2, '0')}',
    };
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kClosedMonthsKey, jsonEncode(encoded));
  }

  /// Unreadable stored data reads as nothing closed rather than failing the page.
  static Map<String, DateTime> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final entry in decoded.entries)
          entry.key: DateTime.parse(entry.value as String),
      };
    } catch (_) {
      return const {};
    }
  }
}

final monthReviewClosuresProvider =
    NotifierProvider<MonthReviewClosuresNotifier, Map<String, DateTime>>(
      MonthReviewClosuresNotifier.new,
    );

/// Transactions a month review reads: the month itself, the usual before it
/// and the activity after it that a month-end balance has to undo. Narrowed to
/// the active person the same way the other views are.
final monthReviewTransactionsProvider = Provider.autoDispose
    .family<List<Transaction>, DateTime>((ref, month) {
      final start = DateTime(
        month.year,
        month.month - kUnusualLookbackMonths - 1,
      );
      final ranged = ref
          .watch(rangedTransactionsProvider((start: start, end: null)))
          .asData
          ?.value;
      if (ranged == null) return ref.watch(filteredTransactionsProvider);
      if (ref.watch(activePersonFilterProvider) == null) return ranged;
      final ownedIds = ref.watch(ownedAccountIdsProvider);
      return [
        for (final transaction in ranged)
          if (touchesPersonAccounts(transaction, ownedIds)) transaction,
      ];
    });
