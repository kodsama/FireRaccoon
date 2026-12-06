import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/fixed_rate.dart';
import 'theme_provider.dart';

const String kFixedRateTermsKey = 'fixed_rate_terms';

/// Fixed-rate end date and assumed rate per loan, by account id.
class FixedRateNotifier extends Notifier<Map<String, FixedRateTerms>> {
  @override
  Map<String, FixedRateTerms> build() {
    final raw = ref
        .watch(sharedPreferencesProvider)
        .getString(kFixedRateTermsKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      return {
        for (final e in decoded.entries)
          e.key as String: ?FixedRateTerms.tryParse(e.value),
      };
    } on FormatException {
      return const {};
    }
  }

  /// A null [terms] forgets the loan's fixed rate.
  void setTerms(String accountId, FixedRateTerms? terms) {
    final next = {...state};
    if (terms == null) {
      next.remove(accountId);
    } else {
      next[accountId] = terms;
    }
    state = next;
    ref
        .read(sharedPreferencesProvider)
        .setString(
          kFixedRateTermsKey,
          jsonEncode({for (final e in next.entries) e.key: e.value.toJson()}),
        );
  }
}

final fixedRateProvider =
    NotifierProvider<FixedRateNotifier, Map<String, FixedRateTerms>>(
      FixedRateNotifier.new,
    );
