import 'package:clock/clock.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../router/transactions_route.dart';
import '../theme/app_theme.dart';
import 'category_stats.dart';
import 'payee_monthly_bars.dart';

/// Detail for one category: this month against a usual month, the last six
/// months, where the money went, and the latest lines filed under it.
class CategoryDetailPanel extends StatelessWidget {
  final CategoryStats stats;
  final String currencySymbol;

  /// Closes the sheet or route this panel sits in, when it has one.
  final VoidCallback? onClose;

  const CategoryDetailPanel({
    super.key,
    required this.stats,
    required this.currencySymbol,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = context.format;
    final flow = stats.flow;
    final now = clock.now();

    String money(double v, {int digits = 0}) =>
        format.formatMoney(v, currencySymbol, decimalDigits: digits);

    Widget label(String text) => Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: colors.text2,
      ),
    );

    Widget fact(String key, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.pageBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                key,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.text2,
                ),
              ),
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );

    final peak = stats.payees.isEmpty ? 0.0 : stats.payees.first.total;
    final hasLines = stats.count > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.iconBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(LucideIcons.folder, color: colors.iconFg, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  stats.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontFamily: AppTypography.headingFont,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.categoryDetailThisMonth,
            style: TextStyle(color: colors.text2, fontSize: 14),
          ),
          Text(
            money(flow.spentMonth),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: flow.spentMonth == 0 ? colors.text3 : colors.moneyOutText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              fact(l10n.categoryDetailUsualMonth, money(flow.spentUsual)),
              const SizedBox(width: 10),
              fact(l10n.navTransactions, '${stats.count}'),
            ],
          ),
          const SizedBox(height: 16),
          label(l10n.categoryDetailSixMonths),
          const SizedBox(height: 6),
          PayeeMonthlyBars(monthly: stats.monthly, now: now),
          const SizedBox(height: 16),
          label(l10n.categoryDetailWhere),
          const SizedBox(height: 6),
          for (final payee in stats.payees)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          payee.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        money(payee.total),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colors.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: peak == 0 ? 0 : payee.total / peak,
                      minHeight: 8,
                      backgroundColor: colors.trackStrong,
                      color: colors.moneyOut,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.categoryDetailTrips(payee.trips),
                    style: TextStyle(color: colors.text2, fontSize: 13),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          label(l10n.categoryDetailLatest),
          const SizedBox(height: 4),
          if (!hasLines)
            Text(
              l10n.categoryDetailEmpty,
              style: TextStyle(color: colors.text2, fontSize: 14),
            )
          else
            for (final t in stats.recent)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            t.destinationName.isEmpty
                                ? t.description
                                : t.destinationName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: colors.text),
                          ),
                          Text(
                            format.formatMediumDate(t.date),
                            style: TextStyle(color: colors.text2, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${t.type == 'withdrawal' ? '−' : '+'}'
                      '${money(t.amount, digits: 2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: t.type == 'withdrawal'
                            ? colors.moneyOutText
                            : colors.moneyInText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                context.go(
                  TransactionsRoute.location(categories: [stats.name]),
                );
                onClose?.call();
              },
              icon: const Icon(LucideIcons.arrowRight, size: 18),
              label: Text(l10n.categoryDetailSeeAll(stats.count)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 44),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                backgroundColor: colors.accent.strong,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
