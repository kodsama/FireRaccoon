import 'dart:convert';

import '../models/transaction.dart';

/// Which side of a transaction names the payee.
enum PayeeKind {
  withdrawal,
  deposit;

  /// The payee a transaction is with, or null for transfers and rows with no
  /// real counterparty.
  static ({PayeeKind kind, String name})? of(Transaction transaction) {
    final kind = switch (transaction.type) {
      'withdrawal' => PayeeKind.withdrawal,
      'deposit' => PayeeKind.deposit,
      _ => null,
    };
    if (kind == null) return null;
    final name =
        (kind == PayeeKind.withdrawal
                ? transaction.destinationName
                : transaction.sourceName)
            .trim();
    if (name.isEmpty || name == 'Unknown') return null;
    return (kind: kind, name: name);
  }
}

/// Lowercased, trimmed and with runs of whitespace collapsed, so "ICA  Maxi "
/// and "ica maxi" are the same payee.
String normalizePayee(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// The "contains" text to offer for [names], which are payees the user filed
/// under one category.
///
/// Identical names keep their full text. Different names default to the words
/// they start with in common ("ICA Maxi" and "ICA Kvantum" give "ICA"), and
/// fall back to the first word of the latest name when nothing is shared.
String defaultStem(List<String> names) {
  final cleaned = [
    for (final name in names)
      if (name.trim().isNotEmpty) name.trim().replaceAll(RegExp(r'\s+'), ' '),
  ];
  if (cleaned.isEmpty) return '';
  final distinct = {for (final name in cleaned) normalizePayee(name)};
  if (distinct.length == 1) return cleaned.last;

  final words = [for (final name in cleaned) name.split(' ')];
  final shared = <String>[];
  for (var i = 0; i < words.first.length; i++) {
    final word = words.first[i].toLowerCase();
    final everywhere = words.every(
      (list) => list.length > i && list[i].toLowerCase() == word,
    );
    if (!everywhere) break;
    shared.add(words.first[i]);
  }
  return shared.isEmpty ? cleaned.last.split(' ').first : shared.join(' ');
}

/// What the app offers once a payee has been filed the same way twice.
class RuleSuggestion {
  const RuleSuggestion({
    required this.key,
    required this.kind,
    required this.category,
    required this.stem,
    required this.payees,
  });

  /// Identifies the tally behind the offer, for [RuleSuggestionLedger.settle].
  final String key;
  final PayeeKind kind;
  final String category;

  /// The editable default for the "contains" text.
  final String stem;

  /// The payee names that led to the offer.
  final List<String> payees;
}

class _Tally {
  _Tally({
    required this.kind,
    required this.category,
    required this.count,
    required this.payees,
    this.settledStem,
  });

  factory _Tally.fromJson(Map<String, dynamic> json) => _Tally(
    kind: PayeeKind.values.byName(json['kind'] as String),
    category: json['category'] as String,
    count: json['count'] as int,
    payees: [...(json['payees'] as List<dynamic>).cast<String>()],
    settledStem: json['settledStem'] as String?,
  );

  final PayeeKind kind;
  final String category;
  int count;
  final List<String> payees;

  /// Set once the offer was made or turned down, which ends it for good.
  String? settledStem;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'category': category,
    'count': count,
    'payees': payees,
    if (settledStem != null) 'settledStem': settledStem,
  };
}

/// Counts how often each payee was filed under each category and decides when
/// to offer a rule.
///
/// Payees group by their first word so "ICA Maxi" and "ICA Kvantum" build up
/// the same tally, which is what lets the offer name a stem rather than one
/// shop. Pure and serialisable so the app can keep it between launches.
class RuleSuggestionLedger {
  RuleSuggestionLedger() : _tallies = {};

  RuleSuggestionLedger._(this._tallies);

  /// Reads what [toJson] wrote; anything unreadable starts a fresh ledger,
  /// since losing a few tallies costs one offer and nothing else.
  factory RuleSuggestionLedger.fromJson(String? source) {
    if (source == null || source.isEmpty) return RuleSuggestionLedger();
    try {
      final decoded = jsonDecode(source) as Map<String, dynamic>;
      return RuleSuggestionLedger._({
        for (final entry in decoded.entries)
          entry.key: _Tally.fromJson(entry.value as Map<String, dynamic>),
      });
    } on Object {
      return RuleSuggestionLedger();
    }
  }

  static const _maxPayees = 6;

  final Map<String, _Tally> _tallies;

  String toJson() => jsonEncode({
    for (final entry in _tallies.entries) entry.key: entry.value.toJson(),
  });

  static String _key(PayeeKind kind, String payee, String category) =>
      '${kind.name}|${normalizePayee(payee).split(' ').first}|'
      '${normalizePayee(category)}';

  /// Records one action that filed [payees] under [category], each payee once
  /// however many of its rows the action touched, and returns the offer that
  /// action earned, if any.
  ///
  /// Only the first offer from a batch is returned; the rest wait for a later
  /// action rather than stacking prompts.
  RuleSuggestion? record(
    Iterable<({PayeeKind kind, String name})> payees,
    String category,
  ) {
    final cleanCategory = category.trim();
    if (cleanCategory.isEmpty) return null;
    RuleSuggestion? offer;
    final seen = <String>{};
    for (final payee in payees) {
      final key = _key(payee.kind, payee.name, cleanCategory);
      if (!seen.add(key)) continue;
      final tally = _tallies.putIfAbsent(
        key,
        () => _Tally(
          kind: payee.kind,
          category: cleanCategory,
          count: 0,
          payees: [],
        ),
      );
      tally.count++;
      final known = tally.payees.map(normalizePayee);
      if (!known.contains(normalizePayee(payee.name))) {
        tally.payees.add(payee.name);
        if (tally.payees.length > _maxPayees) tally.payees.removeAt(0);
      }
      if (tally.count >= 2 && tally.settledStem == null) {
        offer ??= RuleSuggestion(
          key: key,
          kind: tally.kind,
          category: tally.category,
          stem: defaultStem(tally.payees),
          payees: List.of(tally.payees),
        );
      }
    }
    return offer;
  }

  /// Ends the offer for [suggestion] as [stem], whether it was made a rule or
  /// turned down, so the same (stem, category) pair is not shown again.
  void settle(RuleSuggestion suggestion, String stem) {
    _tallies[suggestion.key]?.settledStem = stem;
  }
}
