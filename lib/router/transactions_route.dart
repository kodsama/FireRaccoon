import 'package:go_router/go_router.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../utils/locale_formatting.dart';
import '../providers/data_providers.dart';
import 'route_query.dart';

class TransactionsRouteFilters {
  /// Each keeps groups with a leg matching any one of its names.
  final Set<String> categories;
  final Set<String> tags;
  final Set<String> budgets;
  final TransactionTypeFilter type;
  final String? account;
  final List<String> accounts;
  final TransactionGroupType group;
  final bool reconcile;
  final ReconciledFilter reconciledFilter;

  /// Bookkeeping gaps the list is narrowed to, empty for no narrowing.
  final Set<TransactionField> missingFields;

  /// Narrows a missing-category list to the shared period. Off means all time.
  final bool inPeriod;

  const TransactionsRouteFilters({
    this.categories = const {},
    this.tags = const {},
    this.budgets = const {},
    this.type = TransactionTypeFilter.all,
    this.account,
    this.accounts = const [],
    this.group = TransactionGroupType.date,
    this.reconcile = false,
    this.reconciledFilter = ReconciledFilter.all,
    this.missingFields = const {},
    this.inPeriod = false,
  });

  bool get hasScopedFilters =>
      categories.isNotEmpty ||
      tags.isNotEmpty ||
      budgets.isNotEmpty ||
      type != TransactionTypeFilter.all;

  String localizedSummary(
    AppLocalizations l10n,
    LocaleFormatting format, {
    bool isRaccoon = false,
  }) {
    final parts = <String>[
      ...categories,
      ...tags,
      ...budgets,
      if (type != TransactionTypeFilter.all)
        type.localizedLabel(l10n, isRaccoon: isRaccoon),
      ?account,
    ];
    return parts.join(' · ');
  }
}

class TransactionsRoute {
  static const path = '/transactions';
  static const _accountsSeparator = ',';

  static String location({
    String? account,
    List<String>? accounts,
    TransactionGroupType group = TransactionGroupType.date,
    Iterable<String> categories = const [],
    Iterable<String> tags = const [],
    Iterable<String> budgets = const [],
    TransactionTypeFilter type = TransactionTypeFilter.all,
    bool reconcile = false,
    ReconciledFilter reconciledFilter = ReconciledFilter.all,
    Set<TransactionField> missingFields = const {},
    bool inPeriod = false,
  }) {
    final normalizedAccounts = (accounts ?? const <String>[])
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    return RouteQuery.build(path, {
      'account': account,
      'accounts': normalizedAccounts.isEmpty
          ? null
          : normalizedAccounts.join(_accountsSeparator),
      'group': group != TransactionGroupType.date ? group.name : null,
      'category': categories,
      'tag': tags,
      'budget': budgets,
      'type': type != TransactionTypeFilter.all ? type.name : null,
      'reconcile': reconcile ? '1' : null,
      'reconciled_filter': reconciledFilter != ReconciledFilter.all
          ? reconciledFilter.name
          : null,
      // Stable order so the same selection always makes the same link.
      'missing': missingFields.isEmpty
          ? null
          : (TransactionField.values
                    .where(missingFields.contains)
                    .map((field) => field.name)
                    .toList())
                .join(','),
      'in_period': inPeriod ? '1' : null,
    });
  }

  static TransactionsRouteFilters filtersFrom(GoRouterState state) =>
      filtersFromUri(state.uri);

  static TransactionsRouteFilters filtersFromUri(Uri uri) {
    return TransactionsRouteFilters(
      categories: RouteQuery.values(uri, 'category'),
      tags: RouteQuery.values(uri, 'tag'),
      budgets: RouteQuery.values(uri, 'budget'),
      type: RouteQuery.enumFrom(
        uri,
        'type',
        TransactionTypeFilter.values,
        TransactionTypeFilter.all,
      ),
      account: RouteQuery.param(uri, 'account'),
      accounts: accountsFromUri(uri),
      group: groupFromUri(uri),
      reconcile: RouteQuery.param(uri, 'reconcile') == '1',
      reconciledFilter: RouteQuery.enumFrom(
        uri,
        'reconciled_filter',
        ReconciledFilter.values,
        ReconciledFilter.all,
      ),
      missingFields: missingFieldsFromUri(uri),
      inPeriod: RouteQuery.param(uri, 'in_period') == '1',
    );
  }

  static String? accountFrom(GoRouterState state) =>
      RouteQuery.param(state.uri, 'account');

  static String? accountFromUri(Uri uri) => RouteQuery.param(uri, 'account');

  static List<String> accountsFrom(GoRouterState state) =>
      accountsFromUri(state.uri);

  /// Bookkeeping gaps named in `missing`, ignoring anything unrecognised.
  ///
  /// A stale link naming a field that no longer exists narrows the list less
  /// than asked rather than failing to open at all.
  static Set<TransactionField> missingFieldsFromUri(Uri uri) {
    final raw = RouteQuery.param(uri, 'missing');
    if (raw == null || raw.trim().isEmpty) return const {};
    final byName = {
      for (final field in TransactionField.values) field.name: field,
    };
    return {for (final name in raw.split(',')) ?byName[name.trim()]};
  }

  static List<String> accountsFromUri(Uri uri) {
    final raw = RouteQuery.param(uri, 'accounts');
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split(_accountsSeparator)
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
  }

  static TransactionGroupType groupFrom(GoRouterState state) =>
      groupFromUri(state.uri);

  static TransactionGroupType groupFromUri(Uri uri) {
    return RouteQuery.enumFrom(
      uri,
      'group',
      TransactionGroupType.values,
      TransactionGroupType.date,
    );
  }

  static String locationPreservingScope(
    TransactionsRouteFilters base, {
    String? account,
    List<String>? accounts,
    TransactionGroupType? group,
  }) {
    return location(
      account: account ?? base.account,
      accounts: accounts ?? base.accounts,
      group: group ?? base.group,
      categories: base.categories,
      tags: base.tags,
      budgets: base.budgets,
      type: base.type,
    );
  }

  /// [base] with its categories, tags or budgets replaced and every other
  /// filter kept; an empty set clears that filter.
  static String locationWithEntities(
    TransactionsRouteFilters base, {
    Set<String>? categories,
    Set<String>? tags,
    Set<String>? budgets,
  }) {
    return location(
      account: base.account,
      accounts: base.accounts,
      group: base.group,
      categories: categories ?? base.categories,
      tags: tags ?? base.tags,
      budgets: budgets ?? base.budgets,
      type: base.type,
      reconcile: base.reconcile,
      reconciledFilter: base.reconciledFilter,
      missingFields: base.missingFields,
      inPeriod: base.inPeriod,
    );
  }
}
