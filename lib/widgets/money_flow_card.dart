import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../router/route_navigation.dart';
import '../router/transactions_route.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'money_flow_chart.dart';

/// How much came in, went out and was kept in a period, and the streams
/// between them, drawn as one picture with the same numbers listed beside it.
/// Selecting a stream opens its detail in place of the lists.
class MoneyFlowCard extends StatefulWidget {
  const MoneyFlowCard({
    super.key,
    required this.flow,
    required this.currency,
    required this.format,
    this.onOpenIncome,
    this.onOpenSpending,
  });

  final MoneyFlow flow;
  final String currency;
  final LocaleFormatting format;
  final VoidCallback? onOpenIncome;
  final VoidCallback? onOpenSpending;

  @override
  State<MoneyFlowCard> createState() => _MoneyFlowCardState();
}

const _sideIn = 'in';
const _sideOut = 'out';

class _MoneyFlowCardState extends State<MoneyFlowCard> {
  /// The open detail, as [_keyOf] names it. It is looked up in the current
  /// flow on every build, so a change of period leaves no stale detail.
  String? _selectedKey;

  static String _keyOf(String side, MoneyFlowStream s) =>
      '$side|${s.kind.name}|${s.name}';

  MoneyFlowStream? _find(String side, List<MoneyFlowStream> streams) {
    for (final s in streams) {
      if (_keyOf(side, s) == _selectedKey) return s;
    }
    return null;
  }

  void _select(String side, MoneyFlowStream s) {
    setState(() => _selectedKey = _keyOf(side, s));
  }

  String? _changeText(MoneyFlowStream s) {
    final l10n = context.l10n;
    if (widget.flow.singleMonth) {
      final change = changeAgainst(s.amount, s.usual);
      if (change == null) return null;
      return switch (change.direction) {
        MoneyFlowDirection.same => l10n.moneyFlowVsUsualSame,
        MoneyFlowDirection.up => l10n.moneyFlowVsUsualUp(change.percent),
        MoneyFlowDirection.down => l10n.moneyFlowVsUsualDown(change.percent),
      };
    }
    final previous = s.previous;
    if (previous == null) return null;
    final change = changeAgainst(s.amount, previous);
    if (change == null) return null;
    return switch (change.direction) {
      MoneyFlowDirection.same => l10n.moneyFlowVsPreviousSame,
      MoneyFlowDirection.up => l10n.moneyFlowVsPreviousUp(change.percent),
      MoneyFlowDirection.down => l10n.moneyFlowVsPreviousDown(change.percent),
    };
  }

  @override
  Widget build(BuildContext context) {
    final flow = widget.flow;
    final colors = context.colors;
    final l10n = context.l10n;
    final format = widget.format;
    final currency = widget.currency;
    // Whole amounts: this card is for seeing proportions at a glance.
    String money(double v) => format.formatMoney(v, currency, decimalDigits: 0);

    String nameOf(MoneyFlowStream s) => switch (s.kind) {
      MoneyFlowKind.category => s.name,
      MoneyFlowKind.other => l10n.moneyFlowEverythingElse,
      MoneyFlowKind.kept => l10n.moneyFlowKept,
      MoneyFlowKind.fromReserves => l10n.moneyFlowFromReserves,
    };
    Color colorOf(MoneyFlowStream s, Color side) =>
        s.kind == MoneyFlowKind.kept || s.kind == MoneyFlowKind.fromReserves
        ? colors.moneyKept
        : side;

    final sources = [
      for (final s in flow.sources)
        MoneyFlowEntry(
          label: nameOf(s),
          amountText: money(s.amount),
          amount: s.amount,
          color: colorOf(s, colors.moneyIn),
        ),
    ];
    final uses = [
      for (final s in flow.uses)
        MoneyFlowEntry(
          label: nameOf(s),
          amountText: money(s.amount),
          amount: s.amount,
          color: colorOf(s, colors.moneyOut),
        ),
    ];
    // What was kept is a tally of its own, not somewhere money went.
    final spent = [
      for (final s in flow.uses)
        if (s.kind != MoneyFlowKind.kept) s,
    ];
    final kept = flow.totalIn - flow.totalOut;
    final keptStream = _keptStream(flow.uses);
    final selectedIn = _find(_sideIn, flow.sources);
    final selected = selectedIn ?? _find(_sideOut, flow.uses);

    List<_Row> rowsFor(
      String side,
      List<MoneyFlowStream> streams,
      Color sideColor,
      Color wash,
    ) => [
      for (final s in streams)
        _Row(
          label: nameOf(s),
          amountText: money(s.amount),
          bar: flow.total > 0 ? s.amount / flow.total : 0,
          color: colorOf(s, sideColor),
          wash: wash,
          change: _changeText(s),
          selected: _keyOf(side, s) == _selectedKey,
          onTap: () => _select(side, s),
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.moneyFlowTitle, style: context.textTheme.titleMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _Tally(
                  icon: LucideIcons.arrowDownLeft,
                  label: l10n.moneyFlowCameIn,
                  value: money(flow.totalIn),
                  fg: colors.moneyInText,
                  bg: colors.moneyInSoft,
                  onTap: widget.onOpenIncome,
                ),
                _Tally(
                  icon: LucideIcons.arrowUpRight,
                  label: l10n.moneyFlowWentOut,
                  value: money(flow.totalOut),
                  fg: colors.moneyOutText,
                  bg: colors.moneyOutSoft,
                  onTap: widget.onOpenSpending,
                ),
                _Tally(
                  icon: LucideIcons.piggyBank,
                  label: kept >= 0
                      ? l10n.moneyFlowKept
                      : l10n.moneyFlowFromReserves,
                  value: money(kept.abs()),
                  fg: colors.moneyKeptText,
                  bg: colors.moneyKeptSoft,
                  onTap: keptStream == null
                      ? null
                      : () => _select(_sideOut, keptStream),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (flow.isEmpty)
              Text(l10n.moneyFlowEmpty, style: context.textTheme.bodyMedium)
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 720;
                  final chart = MoneyFlowChart(
                    sources: sources,
                    uses: uses,
                    showLabels: constraints.maxWidth >= 520,
                    onSelect: (hit) {
                      final s = hit.fromSource
                          ? flow.sources[hit.index]
                          : flow.uses[hit.index];
                      _select(hit.fromSource ? _sideIn : _sideOut, s);
                    },
                    height: wide ? 320 : 240,
                    semanticLabel: l10n.moneyFlowSummary(
                      money(flow.totalIn),
                      money(flow.totalOut),
                    ),
                  );
                  final Widget side = selected != null
                      ? _StreamDetail(
                          stream: selected,
                          income: selectedIn != null,
                          flow: flow,
                          name: nameOf(selected),
                          shareText: _shareText(
                            selected,
                            income: selectedIn != null,
                          ),
                          money: money,
                          format: format,
                          onBack: () => setState(() => _selectedKey = null),
                          ctaLabel: _ctaLabel(selected),
                          onOpen: _ctaLabel(selected) == null
                              ? null
                              : _openStream(
                                  income: selectedIn != null,
                                  s: selected,
                                ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _StreamList(
                              title: l10n.moneyFlowWentOutTo,
                              rows: rowsFor(
                                _sideOut,
                                spent,
                                colors.moneyOut,
                                colors.moneyOutSoft,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _StreamList(
                              title: l10n.moneyFlowCameInFrom,
                              rows: rowsFor(
                                _sideIn,
                                flow.sources,
                                colors.moneyIn,
                                colors.moneyInSoft,
                              ),
                            ),
                          ],
                        );
                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [chart, const SizedBox(height: 20), side],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: chart),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: side),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  String _shareText(MoneyFlowStream s, {required bool income}) {
    final flow = widget.flow;
    final l10n = context.l10n;
    if (s.kind == MoneyFlowKind.kept) {
      return l10n.moneyFlowShareKept(_percent(s.amount, flow.totalIn));
    }
    if (s.kind == MoneyFlowKind.fromReserves) {
      return l10n.moneyFlowShareOut(_percent(s.amount, flow.totalOut));
    }
    if (income) {
      return l10n.moneyFlowShareIn(_percent(s.amount, flow.totalIn));
    }
    return l10n.moneyFlowShareOut(_percent(s.amount, flow.totalOut));
  }

  /// Money with no category is sorted, not looked up: the action opens the
  /// transactions still missing one. A bucket that mixes uncategorized money
  /// with named categories has no filter that finds just its own, so it has
  /// no action.
  String? _ctaLabel(MoneyFlowStream s) {
    final l10n = context.l10n;
    if (s.count == 0) return null;
    if (_isUncategorized(s)) return l10n.moneyFlowSortTransactions(s.count);
    if (s.categories.contains('')) return null;
    return l10n.moneyFlowSeeTransactions(s.count);
  }

  VoidCallback _openStream({required bool income, required MoneyFlowStream s}) {
    final type = income
        ? TransactionTypeFilter.income
        : TransactionTypeFilter.expense;
    if (_isUncategorized(s)) {
      return () => context.goPreservingSearch(
        TransactionsRoute.location(
          type: type,
          missingFields: {TransactionField.category},
        ),
      );
    }
    return () => context.goPreservingSearch(
      TransactionsRoute.location(categories: s.categories, type: type),
    );
  }
}

bool _isUncategorized(MoneyFlowStream s) =>
    s.categories.isNotEmpty && s.categories.every((c) => c.isEmpty);

int _percent(double part, double whole) =>
    whole > 0 ? (part / whole * 100).round() : 0;

MoneyFlowStream? _keptStream(List<MoneyFlowStream> uses) {
  for (final s in uses) {
    if (s.kind == MoneyFlowKind.kept) return s;
  }
  return null;
}

class _Row {
  const _Row({
    required this.label,
    required this.amountText,
    required this.bar,
    required this.color,
    required this.wash,
    required this.selected,
    required this.onTap,
    this.change,
  });

  final String label;
  final String amountText;

  /// Share of the flow's total, which the bar fills to.
  final double bar;
  final Color color;
  final Color wash;
  final bool selected;
  final VoidCallback onTap;
  final String? change;
}

class _Tally extends StatelessWidget {
  const _Tally({
    required this.icon,
    required this.label,
    required this.value,
    required this.fg,
    required this.bg,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color fg;
  final Color bg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 140),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: AppTypography.bodyFont,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: fg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTypography.figure.copyWith(
                    fontSize: 24,
                    color: colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StreamList extends StatelessWidget {
  const _StreamList({required this.title, required this.rows});

  final String title;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppTypography.bodyFont,
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 6),
        for (final row in rows)
          Semantics(
            button: true,
            selected: row.selected,
            child: InkWell(
              onTap: row.onTap,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: row.selected ? row.wash : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                row.label,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: AppTypography.bodyFont,
                                  fontWeight: FontWeight.w600,
                                  color: colors.text,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              row.amountText,
                              style: AppTypography.figure.copyWith(
                                fontSize: 15,
                                color: colors.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: row.bar,
                            minHeight: 6,
                            color: row.color,
                            backgroundColor: colors.track,
                          ),
                        ),
                        if (row.change != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            row.change!,
                            style: TextStyle(
                              fontFamily: AppTypography.bodyFont,
                              fontSize: 13,
                              color: colors.text2,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StreamDetail extends StatelessWidget {
  const _StreamDetail({
    required this.stream,
    required this.income,
    required this.flow,
    required this.name,
    required this.shareText,
    required this.money,
    required this.format,
    required this.onBack,
    required this.ctaLabel,
    required this.onOpen,
  });

  final MoneyFlowStream stream;
  final bool income;
  final MoneyFlow flow;
  final String name;
  final String shareText;
  final String Function(double) money;
  final LocaleFormatting format;
  final VoidCallback onBack;
  final String? ctaLabel;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final isKept = stream.kind == MoneyFlowKind.kept;
    final Color fg = isKept
        ? colors.moneyKeptText
        : income
        ? colors.moneyInText
        : colors.moneyOutText;
    final Color wash = isKept
        ? colors.moneyKeptSoft
        : income
        ? colors.moneyInSoft
        : colors.moneyOutSoft;
    final kindLabel = isKept
        ? l10n.moneyFlowKept
        : income
        ? l10n.moneyFlowCameIn
        : l10n.moneyFlowWentOut;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: onBack,
            icon: const Icon(LucideIcons.arrowLeft, size: 18),
            label: Text(l10n.moneyFlowEverything),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: wash,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isKept
                    ? LucideIcons.piggyBank
                    : income
                    ? LucideIcons.arrowDownLeft
                    : LucideIcons.arrowUpRight,
                color: fg,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kindLabel,
                    style: TextStyle(
                      fontFamily: AppTypography.bodyFont,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  Text(
                    name,
                    style: context.textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          money(stream.amount),
          style: AppTypography.figure.copyWith(
            fontSize: 32,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(shareText, style: context.textTheme.bodyMedium),
        if (stream.count > 0) ...[
          const SizedBox(height: 8),
          Text(
            l10n.moneyFlowAverageNote(
              stream.count,
              money(stream.amount / stream.count),
            ),
            style: context.textTheme.bodyMedium,
          ),
        ],
        if (stream.trend.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.moneyFlowLastSixMonths,
            style: TextStyle(
              fontFamily: AppTypography.bodyFont,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          _Trend(
            values: stream.trend,
            months: [
              for (final m in flow.trendMonths) format.formatShortMonth(m),
            ],
            fg: fg,
            track: colors.track,
            label: colors.text2,
          ),
        ],
        if (stream.payees.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l10n.moneyFlowWhatIsInside,
            style: TextStyle(
              fontFamily: AppTypography.bodyFont,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: colors.text,
            ),
          ),
          for (final payee in stream.payees)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(payee.key, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    money(payee.value),
                    style: AppTypography.figure.copyWith(
                      fontSize: 15,
                      color: colors.text,
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (ctaLabel != null) ...[
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(onPressed: onOpen, child: Text(ctaLabel!)),
          ),
        ],
      ],
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({
    required this.values,
    required this.months,
    required this.fg,
    required this.track,
    required this.label,
  });

  final List<double> values;
  final List<String> months;
  final Color fg;
  final Color track;
  final Color label;

  @override
  Widget build(BuildContext context) {
    final top = values.fold(1.0, (m, v) => v > m ? v : m);
    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 32),
                    child: Container(
                      height: 4 + (values[i].clamp(0, top) / top) * 70,
                      decoration: BoxDecoration(
                        color: i == values.length - 1 ? fg : track,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                          bottom: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    i < months.length ? months[i] : '',
                    style: TextStyle(fontSize: 13, color: label),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
