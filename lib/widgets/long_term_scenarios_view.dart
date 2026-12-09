import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/long_term_scenarios_provider.dart';
import '../providers/main_accounts_provider.dart';
import '../providers/people_providers.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'chart_zero_line.dart';
import 'long_term_scenario_editor.dart';

/// Saved scenarios laid over today's baseline: one line each, a comparison
/// table, and the list to edit them from.
class LongTermScenariosView extends ConsumerStatefulWidget {
  const LongTermScenariosView({super.key});

  @override
  ConsumerState<LongTermScenariosView> createState() =>
      _LongTermScenariosViewState();
}

class _ScenarioRun {
  final LongTermScenario scenario;
  final Color color;
  final ScenarioSeries series;

  const _ScenarioRun({
    required this.scenario,
    required this.color,
    required this.series,
  });
}

class _LongTermScenariosViewState extends ConsumerState<LongTermScenariosView> {
  int _years = 5;

  Future<void> _openEditor(LongTermScenario? existing) async {
    final result = await showDialog<LongTermScenario>(
      context: context,
      builder: (_) => LongTermScenarioEditor(
        id: existing?.id ?? clock.now().microsecondsSinceEpoch.toString(),
        initial: existing,
      ),
    );
    if (result == null) return;
    final notifier = ref.read(longTermScenariosProvider.notifier);
    if (existing == null) {
      notifier.add(result);
    } else {
      notifier.replace(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final format = ref.watch(localeFormattingProvider);
    final scenarios = ref.watch(longTermScenariosProvider);
    final notifier = ref.read(longTermScenariosProvider.notifier);
    final baseline = ref.watch(longTermBaselineProvider);
    final cushion = ref.watch(aheadCushionProvider);
    final currency = _currencyOf(ref);

    final baselineRun = _ScenarioRun(
      scenario: const LongTermScenario(id: 'baseline', name: ''),
      color: colors.text3,
      series: LongTermScenarioService.project(
        const LongTermScenario(id: 'baseline', name: ''),
        baseline,
        years: _years,
      ),
    );
    final runs = [
      for (var i = 0; i < scenarios.length; i++)
        _ScenarioRun(
          scenario: scenarios[i],
          color: colors.categoryRamp[i % colors.categoryRamp.length],
          series: LongTermScenarioService.project(
            scenarios[i],
            baseline,
            years: _years,
          ),
        ),
    ];
    final comparisons = [
      for (final run in [baselineRun, ...runs])
        LongTermScenarioService.compare(run.series, cushion: cushion),
    ];

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.scenarioTitle,
            style: context.textTheme.titleLarge?.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.scenarioHint,
            style: TextStyle(fontSize: 14, color: colors.text2, height: 1.35),
          ),
          const SizedBox(height: 16),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(l10n.scenarioYears)),
                    Text(
                      l10n.scenarioYearsValue(_years),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Slider(
                  min: 1,
                  max: 10,
                  divisions: 9,
                  value: _years.toDouble(),
                  onChanged: (value) => setState(() => _years = value.round()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (scenarios.isEmpty)
            _Panel(child: Text(l10n.scenarioEmpty))
          else ...[
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.scenarioChartTitle,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 240,
                    child: LineChart(
                      _chartData(context, format, [
                        baselineRun,
                        ...runs,
                      ], _years),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _LegendItem(
                        color: colors.text3,
                        label: l10n.scenarioBaseline,
                      ),
                      for (final run in runs)
                        _LegendItem(color: run.color, label: run.scenario.name),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (runs.length < 2)
              _Panel(child: Text(l10n.scenarioNeedTwo))
            else
              _Panel(
                child: _ComparisonTable(
                  rows: [
                    for (var i = 0; i < runs.length + 1; i++)
                      (
                        label: i == 0
                            ? l10n.scenarioBaseline
                            : runs[i - 1].scenario.name,
                        color: i == 0 ? colors.text3 : runs[i - 1].color,
                        comparison: comparisons[i],
                      ),
                  ],
                  money: (value) =>
                      format.formatMoney(value, currency, decimalDigits: 0),
                  cushionKnown: cushion != null,
                  headers: (
                    scenario: l10n.scenarioColScenario,
                    end: l10n.scenarioColEnd,
                    lowest: l10n.scenarioColLowest,
                    below: l10n.scenarioColBelow,
                  ),
                  cushionHint: l10n.scenarioCushionMissing,
                ),
              ),
          ],
          const SizedBox(height: 16),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final run in runs) ...[
                  _ScenarioRow(
                    name: run.scenario.name,
                    color: run.color,
                    changeCount: run.scenario.changes.length,
                    onEdit: () => _openEditor(run.scenario),
                    onDelete: () => notifier.remove(run.scenario.id),
                  ),
                  const Divider(height: 1),
                ],
                const SizedBox(height: 8),
                if (notifier.canAdd)
                  FilledButton.icon(
                    onPressed: () => _openEditor(null),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: Text(l10n.scenarioAdd),
                  )
                else
                  Text(
                    l10n.scenarioFull,
                    style: TextStyle(color: colors.text2),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _currencyOf(WidgetRef ref) {
    final main = ref.watch(mainAccountsProvider);
    if (main.isNotEmpty) return main.first.currencySymbol;
    final owned = ref.watch(ownedAccountsProvider);
    return owned.isEmpty ? '' : owned.first.currencySymbol;
  }

  LineChartData _chartData(
    BuildContext context,
    LocaleFormatting format,
    List<_ScenarioRun> runs,
    int years,
  ) {
    final colors = context.colors;
    final labelStyle = TextStyle(color: colors.text3, fontSize: 11);
    final values = [for (final run in runs) ...run.series.netWorth];
    final bounds = values.isEmpty
        ? null
        : boundsWithZero(values.reduce(math.min), values.reduce(math.max));
    return LineChartData(
      minY: bounds?.low,
      maxY: bounds?.high,
      minX: 0,
      maxX: years.toDouble(),
      lineBarsData: [
        for (final run in runs)
          LineChartBarData(
            spots: [
              for (var m = 0; m < run.series.netWorth.length; m++)
                FlSpot(m / 12, run.series.netWorth[m]),
            ],
            color: run.color,
            barWidth: run.color == colors.text3 ? 2 : 3,
            dashArray: run.color == colors.text3 ? [6, 4] : null,
            dotData: const FlDotData(show: false),
          ),
      ],
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 56,
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              child: Text(format.formatCompactNumber(value), style: labelStyle),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              child: Text('${value.round()}', style: labelStyle),
            ),
          ),
        ),
      ),
      gridData: FlGridData(
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: colors.divider, strokeWidth: 1),
      ),
      extraLinesData: bounds == null
          ? const ExtraLinesData()
          : zeroLineData(
              bounds.low,
              bounds.high,
              colors.danger.withValues(alpha: 0.6),
            ),
      borderData: FlBorderData(show: false),
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.colors.border, width: 1.5),
      ),
      child: child,
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: context.colors.text2),
          ),
        ),
      ],
    );
  }
}

typedef _ComparisonRow = ({
  String label,
  Color color,
  ScenarioComparison comparison,
});

typedef _ComparisonHeaders = ({
  String scenario,
  String end,
  String lowest,
  String below,
});

class _ComparisonTable extends StatelessWidget {
  final List<_ComparisonRow> rows;
  final String Function(double) money;
  final bool cushionKnown;
  final _ComparisonHeaders headers;
  final String cushionHint;

  const _ComparisonTable({
    required this.rows,
    required this.money,
    required this.cushionKnown,
    required this.headers,
    required this.cushionHint,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final headerStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: colors.text3,
    );
    final cellStyle = TextStyle(fontSize: 14, color: colors.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Table(
          columnWidths: const {
            0: FlexColumnWidth(1.6),
            1: FlexColumnWidth(1.2),
            2: FlexColumnWidth(1.2),
            3: FlexColumnWidth(1),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                _cell(headers.scenario, headerStyle),
                _cell(headers.end, headerStyle),
                _cell(headers.lowest, headerStyle),
                _cell(headers.below, headerStyle),
              ],
            ),
            for (final row in rows)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: row.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(child: Text(row.label, style: cellStyle)),
                      ],
                    ),
                  ),
                  _cell(money(row.comparison.endNetWorth), cellStyle),
                  _cell(money(row.comparison.lowestMainAccounts), cellStyle),
                  _cell(
                    row.comparison.monthsBelowCushion?.toString() ?? '-',
                    cellStyle,
                  ),
                ],
              ),
          ],
        ),
        if (!cushionKnown) ...[
          const SizedBox(height: 8),
          Text(
            cushionHint,
            style: TextStyle(fontSize: 13, color: colors.text2),
          ),
        ],
      ],
    );
  }

  static Widget _cell(String text, TextStyle style) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    child: Text(text, style: style),
  );
}

class _ScenarioRow extends StatelessWidget {
  final String name;
  final Color color;
  final int changeCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ScenarioRow({
    required this.name,
    required this.color,
    required this.changeCount,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                l10n.scenarioRowChanges(changeCount),
                style: TextStyle(fontSize: 13, color: colors.text2),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.editAction,
          onPressed: onEdit,
          icon: const Icon(LucideIcons.pencil, size: 18),
        ),
        IconButton(
          tooltip: l10n.delete,
          onPressed: onDelete,
          icon: const Icon(LucideIcons.trash2, size: 18),
        ),
      ],
    );
  }
}
