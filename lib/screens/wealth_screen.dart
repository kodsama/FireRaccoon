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
                  Center(child: Text(l10n.errorGeneric(error.toString()))),
              data: (overTime) {
                if (overTime.months.length < 2) {
                  return Text(
                    l10n.wealthNoHistory,
                    style: TextStyle(color: colors.text2),
                  );
                }
                final latest = overTime.months.last;
                final change = overTime.change;
                final move = overTime.latestMove!;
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
                    _Panel(
                      colors: colors,
                      children: [
                        Text(
                          l10n.wealthMoveTitle,
                          style: TextStyle(
                            color: colors.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.wealthMoveSentence(
                            format.formatSignedMoney(
                              move.change,
                              symbol,
                              decimalDigits: 0,
                            ),
                            format.formatMonth(latest.month),
                            format.formatSignedMoney(
                              move.saved,
                              symbol,
                              decimalDigits: 0,
                            ),
                            format.formatSignedMoney(
                              move.market,
                              symbol,
                              decimalDigits: 0,
                            ),
                          ),
                          style: TextStyle(color: colors.text, fontSize: 15),
                        ),
                        const SizedBox(height: 16),
                        WealthWaterfall(
                          move: move,
                          colors: colors,
                          formatAmount: (v) =>
                              format.formatMoney(v, symbol, decimalDigits: 0),
                          formatSignedAmount: (v) => format.formatSignedMoney(
                            v,
                            symbol,
                            decimalDigits: 0,
                          ),
                          labels: [
                            l10n.wealthWaterfallStart,
                            l10n.wealthWaterfallSaved,
                            l10n.wealthWaterfallMarket,
                            l10n.wealthWaterfallNow,
                          ],
                        ),
                      ],
                    ),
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: wealthBucketColor(colors, entry.key),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                entry.value,
                style: TextStyle(color: colors.text2, fontSize: 12),
              ),
            ],
          ),
      ],
    );
  }
}
