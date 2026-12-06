import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/fire_provider.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// How far the user is from living off their savings: the number, progress
/// towards it, the savings rate behind it and the years left.
class FireCard extends ConsumerWidget {
  const FireCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final fire = ref.watch(fireProvider);
    final settings = ref.watch(fireSettingsProvider);
    final notifier = ref.read(fireSettingsProvider.notifier);
    final currency =
        ref.watch(primaryCurrencyProvider).asData?.value.symbol ?? '';

    String money(double v) => format.formatMoney(v, currency, decimalDigits: 0);
    String percent(double v) => format.formatNumber(v, decimalDigits: 0);

    final yearsText = switch (fire.outlook) {
      FireOutlook.reached => l10n.fireYearsReached,
      FireOutlook.overCap => l10n.fireYearsOver,
      FireOutlook.never => l10n.fireYearsNever,
      FireOutlook.years => l10n.fireYearsLine(fire.yearsToFi!.ceil()),
    };
    final last = fire.months.last.savingsRate;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.fireTitle,
            style: context.textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.fireHint,
            style: TextStyle(fontSize: 14, color: colors.text2, height: 1.35),
          ),
          const SizedBox(height: 16),
          if (fire.fireNumber <= 0)
            Text(
              l10n.fireNoSpending,
              style: TextStyle(fontSize: 14, color: colors.text2),
            )
          else ...[
            Text(
              l10n.fireNumberLabel,
              style: TextStyle(fontSize: 13, color: colors.text2),
            ),
            Text(
              money(fire.fireNumber),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: fire.progress.clamp(0, 1).toDouble(),
                minHeight: 10,
                backgroundColor: colors.border,
                color: colors.accent.acc,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.fireAssetsLine(money(fire.assets)),
                    style: TextStyle(fontSize: 13, color: colors.text2),
                  ),
                ),
                Text(
                  l10n.fireProgress(percent(fire.progress * 100)),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.fireAssetsNote,
              style: TextStyle(fontSize: 12, color: colors.text3),
            ),
            const SizedBox(height: 16),
            Text(
              yearsText,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.accent.acc,
              ),
            ),
            if (fire.outlook != FireOutlook.reached)
              Text(
                l10n.fireYearsBasis(percent(settings.realReturn)),
                style: TextStyle(fontSize: 12, color: colors.text3),
              ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.fireSavingsRateTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                last == null
                    ? l10n.fireSavingsRateNone
                    : l10n.fireSavingsRateNow(percent(last * 100)),
                style: TextStyle(fontSize: 13, color: colors.text2),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: CustomPaint(
              painter: _RateBars(
                rates: [for (final m in fire.months) m.savingsRate],
                good: colors.accent.acc,
                bad: colors.warning,
                line: colors.border,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.fireSavingsRateHint,
            style: TextStyle(fontSize: 12, color: colors.text3),
          ),
          const SizedBox(height: 16),
          _RateSlider(
            label: l10n.fireWithdrawalRateLabel,
            value: settings.withdrawalRate,
            min: kFireMinWithdrawalRate,
            max: kFireMaxWithdrawalRate,
            divisions: 25,
            text:
                '${format.formatNumber(settings.withdrawalRate, decimalDigits: 1)}%',
            onChanged: notifier.setWithdrawalRate,
          ),
          _RateSlider(
            label: l10n.fireRealReturnLabel,
            value: settings.realReturn,
            min: 0,
            max: 10,
            divisions: 20,
            text:
                '${format.formatNumber(settings.realReturn, decimalDigits: 1)}%',
            onChanged: notifier.setRealReturn,
          ),
        ],
      ),
    );
  }
}

class _RateSlider extends StatelessWidget {
  const _RateSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.text,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String text;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: colors.text2, fontSize: 13),
              ),
            ),
            Text(text, style: TextStyle(color: colors.text3, fontSize: 12)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            divisions: divisions,
            label: text,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

/// One bar per month, oldest first. Kept money rises from the zero line and
/// overspending falls below it; a month without income has no bar.
class _RateBars extends CustomPainter {
  _RateBars({
    required this.rates,
    required this.good,
    required this.bad,
    required this.line,
  });

  final List<double?> rates;
  final Color good;
  final Color bad;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final values = [for (final r in rates) r?.clamp(-1, 1).toDouble()];
    final hasNegative = values.any((v) => v != null && v < 0);
    final zeroY = hasNegative ? size.height / 2 : size.height;
    // Bars share one scale so a month is comparable with the next.
    final top = values.fold(0.0, (m, v) => v != null && v > m ? v : m);
    final bottom = values.fold(0.0, (m, v) => v != null && v < m ? -v : m);
    final reach = top > bottom ? top : bottom;
    final scale = reach > 0 ? zeroY / reach : 0.0;

    canvas.drawLine(
      Offset(0, zeroY),
      Offset(size.width, zeroY),
      Paint()
        ..color = line
        ..strokeWidth = 1,
    );

    final slot = size.width / values.length;
    final barWidth = slot * 0.6;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null || v == 0) continue;
      final x = i * slot + (slot - barWidth) / 2;
      final h = v.abs() * scale;
      final rect = v > 0
          ? Rect.fromLTWH(x, zeroY - h, barWidth, h)
          : Rect.fromLTWH(x, zeroY, barWidth, h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        Paint()..color = v > 0 ? good : bad,
      );
    }
  }

  @override
  bool shouldRepaint(_RateBars old) =>
      old.rates != rates || old.good != good || old.bad != bad;
}
