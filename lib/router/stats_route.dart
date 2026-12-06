import 'package:go_router/go_router.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'route_query.dart';

extension TransactionTypeFilterX on TransactionTypeFilter {
  String get label => switch (this) {
    TransactionTypeFilter.all => 'All Types',
    TransactionTypeFilter.expense => 'Expenses',
    TransactionTypeFilter.income => 'Income',
    TransactionTypeFilter.transfer => 'Transfers',
  };
}

/// The kinds of movement Stats can show, in the order the page lists them.
const statsTypes = [
  TransactionTypeFilter.expense,
  TransactionTypeFilter.income,
  TransactionTypeFilter.transfer,
];

/// What the page lays its totals out along: one of the ways to break a
/// total down, or time.
enum StatsGrouping { category, tag, budget, account, payee, time }

/// How the totals are drawn. A breakdown takes a donut or ranked bars, a
/// series over time bars or lines.
enum StatsChart { donut, bars, line }

/// What a series over time is cut into when shown below the types.
enum StatsSplit { category, tag, budget }

const _breakdownCharts = [StatsChart.donut, StatsChart.bars];
const _timeCharts = [StatsChart.bars, StatsChart.line];

class StatsRouteFilters {
  static const defaultTypes = {
    TransactionTypeFilter.expense,
    TransactionTypeFilter.income,
  };

  /// Which of [statsTypes] are shown; never empty and never holds `all`.
  final Set<TransactionTypeFilter> types;

  /// Each narrows to legs matching any one of its names; empty narrows
  /// nothing.
  final Set<String> categories;
  final Set<String> tags;
  final Set<String> budgets;

  /// Explicit account picks. Empty leaves the account scope to [allAccounts]
  /// or to the main accounts, see [scopedAccounts].
  final Set<String> accounts;

  /// Set from the link when the page should count every account rather than
  /// the main ones. Ignored once [accounts] names some.
  final bool allAccounts;

  /// Names of the main accounts, resolved from the signed-in person's picks
  /// by the page rather than read from the link. The default account scope.
  final Set<String> mainAccounts;

  /// How the page is laid out rather than what it counts, so clearing the
  /// filters leaves these alone. A `null` [interval] follows the period.
  final StatsGrouping grouping;
  final StatsInterval? interval;

  /// As the link named it; [effectiveChart] is what is drawn.
  final StatsChart? chart;
  final StatsSplit split;
  final bool showNet;

  const StatsRouteFilters({
    this.types = defaultTypes,
    this.categories = const {},
    this.tags = const {},
    this.budgets = const {},
    this.accounts = const {},
    this.allAccounts = false,
    this.mainAccounts = const {},
    this.grouping = StatsGrouping.category,
    this.interval,
    this.chart,
    this.split = StatsSplit.category,
    this.showNet = false,
  });

  bool get overTime => grouping == StatsGrouping.time;

  /// The account names the page counts: the explicit picks, else every
  /// account when asked for, else the main accounts.
  Set<String> get scopedAccounts {
    if (accounts.isNotEmpty) return accounts;
    return allAccounts ? const {} : mainAccounts;
  }

  /// This view with the main account names it should default to.
  StatsRouteFilters withMainAccounts(Set<String> names) => StatsRouteFilters(
    types: types,
    categories: categories,
    tags: tags,
    budgets: budgets,
    accounts: accounts,
    allAccounts: allAccounts,
    mainAccounts: names,
    grouping: grouping,
    interval: interval,
    chart: chart,
    split: split,
    showNet: showNet,
  );

  /// The charts [grouping] can be drawn as, the default first.
  List<StatsChart> get charts => overTime ? _timeCharts : _breakdownCharts;

  /// [chart] when it suits [grouping], else that grouping's default.
  StatsChart get effectiveChart =>
      chart != null && charts.contains(chart) ? chart! : charts.first;

  /// [types] in page order, whatever order the link named them in.
  List<TransactionTypeFilter> get orderedTypes =>
      statsTypes.where(types.contains).toList();

  /// The one type shown, or `null` when several are.
  TransactionTypeFilter? get singleType =>
      types.length == 1 ? types.first : null;

  bool get hasActiveFilters =>
      categories.isNotEmpty ||
      tags.isNotEmpty ||
      budgets.isNotEmpty ||
      accounts.isNotEmpty ||
      allAccounts ||
      !_sameTypes(types, defaultTypes);

  /// This view with the named filters changed and the rest kept.
  ///
  /// A filter passed as an empty set is cleared.
  String location({
    Set<TransactionTypeFilter>? types,
    Set<String>? categories,
    Set<String>? tags,
    Set<String>? budgets,
    Set<String>? accounts,
    bool? allAccounts,
    StatsGrouping? grouping,
    StatsInterval? interval,
    bool autoInterval = false,
    StatsChart? chart,
    StatsSplit? split,
    bool? showNet,
  }) {
    // Crossing between a breakdown and time leaves the chart behind, since
    // no chart suits both.
    final nextGrouping = grouping ?? this.grouping;
    final crossed =
        (nextGrouping == StatsGrouping.time) !=
        (this.grouping == StatsGrouping.time);
    return StatsRoute.location(
      types: types ?? this.types,
      categories: categories ?? this.categories,
      tags: tags ?? this.tags,
      budgets: budgets ?? this.budgets,
      accounts: accounts ?? this.accounts,
      allAccounts: allAccounts ?? this.allAccounts,
      grouping: grouping ?? this.grouping,
      interval: autoInterval ? null : (interval ?? this.interval),
      chart: chart ?? (crossed ? null : this.chart),
      split: split ?? this.split,
      showNet: showNet ?? this.showNet,
    );
  }

  /// Every filter back to its default, the layout kept.
  String get clearedLocation => StatsRoute.location(
    grouping: grouping,
    interval: interval,
    chart: chart,
    split: split,
    showNet: showNet,
  );
}

bool _sameTypes(Set<TransactionTypeFilter> a, Set<TransactionTypeFilter> b) =>
    a.length == b.length && a.containsAll(b);

class StatsRoute {
  static const path = '/stats';

  static String location({
    Set<TransactionTypeFilter> types = StatsRouteFilters.defaultTypes,
    Iterable<String> categories = const [],
    Iterable<String> tags = const [],
    Iterable<String> budgets = const [],
    Iterable<String> accounts = const [],
    bool allAccounts = false,
    StatsGrouping grouping = StatsGrouping.category,
    StatsInterval? interval,
    StatsChart? chart,
    StatsSplit split = StatsSplit.category,
    bool showNet = false,
  }) {
    final shown = statsTypes.where(types.contains);
    return RouteQuery.build(path, {
      'types':
          _sameTypes(types, StatsRouteFilters.defaultTypes) || shown.isEmpty
          ? null
          : shown.map((type) => type.name).join(','),
      'category': categories,
      'tag': tags,
      'budget': budgets,
      'account': accounts,
      'accountScope': allAccounts ? 'all' : null,
      'view': grouping == StatsGrouping.category ? null : grouping.name,
      'interval': interval?.name,
      'chart': chart?.name,
      'split': split == StatsSplit.category ? null : split.name,
      'net': showNet ? '1' : null,
    });
  }

  /// The paths Stats replaced, each with the type it showed by default.
  static const retiredPaths = {
    '/expenses': TransactionTypeFilter.expense,
    '/income': TransactionTypeFilter.income,
    '/transfers': TransactionTypeFilter.transfer,
  };

  /// Where a link to one of [retiredPaths] lands now. Its filters come along,
  /// and its single `type` becomes `types`, with `all` meaning all three.
  /// None of those is the two-type default, so `types` is always written.
  static String fromRetiredLink(Uri uri) {
    final named = RouteQuery.enumFrom(
      uri,
      'type',
      TransactionTypeFilter.values,
      retiredPaths[uri.path] ?? TransactionTypeFilter.expense,
    );
    final types = named == TransactionTypeFilter.all
        ? statsTypes.toSet()
        : {named};
    final params = Map<String, Object?>.from(uri.queryParametersAll)
      ..remove('type');
    params['types'] = statsTypes
        .where(types.contains)
        .map((type) => type.name)
        .join(',');
    return RouteQuery.build(path, params);
  }

  static StatsRouteFilters filtersFrom(GoRouterState state) =>
      filtersFromUri(state.uri);

  static StatsRouteFilters filtersFromUri(Uri uri) {
    return StatsRouteFilters(
      types: typesFromUri(uri),
      categories: RouteQuery.values(uri, 'category'),
      tags: RouteQuery.values(uri, 'tag'),
      budgets: RouteQuery.values(uri, 'budget'),
      accounts: RouteQuery.values(uri, 'account'),
      allAccounts: RouteQuery.param(uri, 'accountScope') == 'all',
      grouping: RouteQuery.enumFrom(
        uri,
        'view',
        StatsGrouping.values,
        StatsGrouping.category,
      ),
      interval: _intervalFrom(uri),
      chart: _enumOrNull(uri, 'chart', StatsChart.values),
      split: RouteQuery.enumFrom(
        uri,
        'split',
        StatsSplit.values,
        StatsSplit.category,
      ),
      showNet: RouteQuery.param(uri, 'net') == '1',
    );
  }

  static StatsInterval? _intervalFrom(Uri uri) =>
      _enumOrNull(uri, 'interval', StatsInterval.values);

  static T? _enumOrNull<T extends Enum>(Uri uri, String key, List<T> values) {
    final raw = RouteQuery.param(uri, key);
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return null;
  }

  /// The types named in `types`, skipping anything unrecognised; a link
  /// that names none of them shows the default rather than an empty page.
  static Set<TransactionTypeFilter> typesFromUri(Uri uri) {
    final raw = RouteQuery.param(uri, 'types');
    if (raw == null) return StatsRouteFilters.defaultTypes;
    final named = raw.split(',').map((name) => name.trim()).toSet();
    final types = statsTypes.where((type) => named.contains(type.name)).toSet();
    return types.isEmpty ? StatsRouteFilters.defaultTypes : types;
  }
}
