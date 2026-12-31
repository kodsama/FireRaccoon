import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/selected_period_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/wealth_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../widgets/entity_screen_header.dart';
import '../widgets/wealth_charts.dart';

class WealthScreen extends ConsumerWidget {
  const WealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final colors = context.colors;
    final format = context.format;
    final period = ref.watch(selectedPeriodProvider);
    final window = ref.watch(wealthWindowProvider(period));
    final history = ref.watch(wealthHistoryProvider(window));
    final symbol =
        ref.watch(primaryCurrencyProvider).asData?.value.symbol ?? '';
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final padding = narrow ? 16.0 : 30.0;

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EntityScreenHeader(title: fun.navWealth),
            const SizedBox(height: 20),
            history.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text(l10n.errorGeneric(readableError(error)))),
              data: (overTime) {
                if (overTime.months.length < 2) {
                  return Text(
                    l10n.wealthNoHistory,
                    style: TextStyle(color: colors.text2),
                  );
                }
                final latest = overTime.months.last;
                final change = overTime.change;
                final changeColor = change >= 0
                    ? colors.success
                    : colors.danger;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Panel(
                      colors: colors,
                      children: [
                        Text(
                          l10n.netWorth,
                          style: TextStyle(color: colors.text2, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          format.formatMoney(
                            latest.netWorth,
                            symbol,
                            decimalDigits: 0,
                          ),
                          style: TextStyle(
                            color: colors.text,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.wealthChangeOverPeriod(
                            format.formatSignedMoney(
                              change,
                              symbol,
                              decimalDigits: 0,
                            ),
                          ),
                          style: TextStyle(color: changeColor, fontSize: 14),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.wealthChartTitle,
                          style: TextStyle(
                            color: colors.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _Legend(colors: colors, l10n: l10n),
                        const SizedBox(height: 12),
                        WealthStackChart(
                          months: overTime.months,
                          labelFor: format.formatShortMonthYear,
                          colors: colors,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MovePanel(moves: overTime.moves, symbol: symbol),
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

class _Panel extends StatelessWidget {
  final AppColors colors;
  final List<Widget> children;

  const _Panel({required this.colors, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final AppColors colors;
  final AppLocalizations l10n;

  const _Legend({required this.colors, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final labels = {
      WealthBucket.cash: l10n.wealthLegendCash,
      WealthBucket.investments: l10n.wealthLegendInvestments,
      WealthBucket.home: l10n.wealthLegendHome,
      WealthBucket.pension: l10n.wealthLegendPension,
      WealthBucket.debts: l10n.wealthLegendDebts,
    };
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final entry in labels.entries)
          _Swatch(
            color: wealthBucketColor(colors, entry.key),
            label: entry.value,
          ),
      ],
    );
  }
}

/// The window's months as bars, with the picked one spelled out above them.
/// The latest month is picked until another is tapped.
class _MovePanel extends StatefulWidget {
  final List<({DateTime month, MonthMove move})> moves;
  final String symbol;

  const _MovePanel({required this.moves, required this.symbol});

  @override
  State<_MovePanel> createState() => _MovePanelState();
}

class _MovePanelState extends State<_MovePanel> {
  int? _picked;

  @override
  void didUpdateWidget(covariant _MovePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moves.length != widget.moves.length) _picked = null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = context.format;
    final moves = widget.moves;
    final index = _picked ?? moves.length - 1;
    final picked = moves[index];
    String money(double v) =>
        format.formatMoney(v, widget.symbol, decimalDigits: 0);
    String signed(double v) =>
        format.formatSignedMoney(v, widget.symbol, decimalDigits: 0);

    return _Panel(
      colors: colors,
      children: [
        Text(
          l10n.wealthMoveTitle,
          style: TextStyle(color: colors.text, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.wealthMoveIntro,
          style: TextStyle(color: colors.text3, fontSize: 12),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.wealthMoveSentence(
            signed(picked.move.change),
            money(picked.move.start),
            money(picked.move.end),
            format.formatMonthYear(picked.month),
            signed(picked.move.saved),
            signed(picked.move.market),
          ),
          style: TextStyle(color: colors.text, fontSize: 15),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          children: [
            _Swatch(color: colors.moneyKept, label: l10n.wealthMoveKept),
            _Swatch(color: colors.chartLine, label: l10n.wealthMoveMarket),
          ],
        ),
        const SizedBox(height: 12),
        WealthMoveBars(
          moves: moves,
          selected: index,
          onSelect: (i) => setState(() => _picked = i),
          labelFor: format.formatShortMonth,
          colors: colors,
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  final String label;

  const _Swatch({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: colors.text2, fontSize: 12)),
      ],
    );
  }
}
