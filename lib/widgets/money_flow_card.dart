import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'money_flow_chart.dart';

/// How much came in, went out and was kept in a period, and the streams
/// between them, drawn as one picture with the same numbers listed beside it.
class MoneyFlowCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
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
    MoneyFlowEntry entry(MoneyFlowStream s, Color side) => MoneyFlowEntry(
      label: nameOf(s),
      amountText: money(s.amount),
      amount: s.amount,
      color: colorOf(s, side),
    );

    final sources = [for (final s in flow.sources) entry(s, colors.moneyIn)];
    final uses = [for (final s in flow.uses) entry(s, colors.moneyOut)];
    // What was kept is a tally of its own, not somewhere money went.
    final spent = [
      for (final s in flow.uses)
        if (s.kind != MoneyFlowKind.kept) entry(s, colors.moneyOut),
    ];
    final kept = flow.totalIn - flow.totalOut;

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
                  onTap: onOpenIncome,
                ),
                _Tally(
                  icon: LucideIcons.arrowUpRight,
                  label: l10n.moneyFlowWentOut,
                  value: money(flow.totalOut),
                  fg: colors.moneyOutText,
                  bg: colors.moneyOutSoft,
                  onTap: onOpenSpending,
                ),
                _Tally(
                  icon: LucideIcons.piggyBank,
                  label: kept >= 0
                      ? l10n.moneyFlowKept
                      : l10n.moneyFlowFromReserves,
                  value: money(kept.abs()),
                  fg: colors.moneyKeptText,
                  bg: colors.moneyKeptSoft,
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
                    height: wide ? 320 : 240,
                    semanticLabel: l10n.moneyFlowSummary(
                      money(flow.totalIn),
                      money(flow.totalOut),
                    ),
                  );
                  final lists = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StreamList(
                        title: l10n.moneyFlowWentOutTo,
                        entries: spent,
                        total: flow.total,
                        onTap: onOpenSpending,
                      ),
                      const SizedBox(height: 16),
                      _StreamList(
                        title: l10n.moneyFlowCameInFrom,
                        entries: sources,
                        total: flow.total,
                        onTap: onOpenIncome,
                      ),
                    ],
                  );
                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [chart, const SizedBox(height: 20), lists],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: chart),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: lists),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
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
  const _StreamList({
    required this.title,
    required this.entries,
    required this.total,
    this.onTap,
  });

  final String title;
  final List<MoneyFlowEntry> entries;
  final double total;
  final VoidCallback? onTap;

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
        for (final e in entries)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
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
                            e.label,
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
                          e.amountText,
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
                        value: total > 0 ? e.amount / total : 0,
                        minHeight: 6,
                        color: e.color,
                        backgroundColor: colors.track,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
