import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/emergency_fund_provider.dart';
import '../theme/app_theme.dart';

/// How many months of essential spending the reachable money covers, and what
/// to set aside to reach the target.
class EmergencyFundCard extends ConsumerWidget {
  const EmergencyFundCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = context.format;
    final fund = ref.watch(emergencyFundProvider);
    final symbol = ref.watch(primaryCurrencyProvider).value?.symbol ?? '';

    final months = fund?.months;
    final String body;
    if (fund == null || months == null) {
      body = l10n.emergencyFundSetUp;
    } else if (fund.shortfall == 0) {
      body = l10n.emergencyFundReached(fund.targetMonths);
    } else {
      body = l10n.emergencyFundSaveAside(
        format.formatMoney(
          fund.monthlyToSave.ceilToDouble(),
          symbol,
          decimalDigits: 0,
        ),
        fund.targetMonths,
        format.formatMonthYear(fund.reachedBy(clock.now())),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.emergencyFundTitle,
              style: TextStyle(
                fontFamily: AppTypography.headingFont,
                fontSize: 13,
                color: colors.text3,
              ),
            ),
            if (fund != null && months != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.emergencyFundProgress(
                  format.formatNumber(months, decimalDigits: 1),
                  fund.targetMonths,
                ),
                style: TextStyle(
                  fontFamily: AppTypography.figureFont,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (months / fund.targetMonths).clamp(0.0, 1.0),
                  minHeight: 10,
                  color: colors.accent.acc,
                  backgroundColor: colors.border,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(body, style: TextStyle(fontSize: 13, color: colors.text2)),
          ],
        ),
      ),
    );
  }
}
