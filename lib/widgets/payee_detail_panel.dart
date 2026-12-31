import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/l10n_extensions.dart';
import '../router/transactions_route.dart';
import '../theme/app_theme.dart';
import '../utils/account_deletion.dart';
import '../utils/app_feedback.dart';
import 'confirmation_dialog.dart';
import 'entity_header_actions.dart';
import 'entity_linking_dialog.dart';
import 'payee_form_dialog.dart';
import 'payee_monthly_bars.dart';
import 'payee_stats.dart';
import 'payee_tile.dart';

Future<void> deletePayee(
  BuildContext context,
  WidgetRef ref,
  Account payee,
) async {
  final accept = askToLose(context);
  final confirmed = await showConfirmationDialog(
    context: context,
    title: context.l10n.deletePayeeTitle,
    message: context.l10n.deletePayeeConfirmBody(payee.name),
    confirmLabel: context.l10n.deletePayeeTitle,
  );
  if (confirmed != true) return;
  // Outlives the panel, which closes with the payee it shows.
  final container = ref.container;
  try {
    await deleteAccountWithUndo(
      container,
      payee,
      title: ref.container.l10n.undoActionTypeAccountDelete,
      details: ref.container.l10n.historyDetailAccountDeleted(payee.name),
      accept: accept,
    );
  } catch (e) {
    if (context.mounted) {
      reportError(context, context.l10n.failedToDeletePayee(readableError(e)));
    }
  }
}

/// Side panel for the selected payee: what has gone to it, what it is usually
/// filed under, the latest payments, and the link, edit and delete actions.
class PayeeDetailPanel extends ConsumerWidget {
  final Account payee;
  final PayeeStats? stats;

  /// Closes the sheet this panel sits in, when it is not a side panel.
  final VoidCallback? onClose;

  const PayeeDetailPanel({
    super.key,
    required this.payee,
    required this.stats,
    this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = context.format;
    final stats = this.stats;
    final lastPaid = stats?.lastPaid;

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

    String money(double v, String symbol, {int digits = 0}) =>
        format.formatMoney(v, symbol, decimalDigits: digits);

    final category = stats?.usualCategory;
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
              PayeeIconTile(
                needsCategory: stats != null && category == null,
                size: 56,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payee.name,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontFamily: AppTypography.headingFont,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (lastPaid != null)
                      Text(
                        l10n.payeeLastPaid(format.formatMediumDate(lastPaid)),
                        style: TextStyle(color: colors.text2, fontSize: 14),
                      )
                    else if (payee.iban != null && payee.iban!.isNotEmpty)
                      Text(
                        payee.iban!,
                        style: TextStyle(color: colors.text2, fontSize: 14),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (stats == null) ...[
            const SizedBox(height: 16),
            Text(
              l10n.payeeNoPayments,
              style: TextStyle(color: colors.text2, fontSize: 14),
            ),
          ] else ...[
            const SizedBox(height: 16),
            Row(
              children: [
                fact(l10n.spent, money(stats.total, stats.currencySymbol)),
                const SizedBox(width: 10),
                fact(
                  l10n.payeeEachTime,
                  money(stats.average, stats.currencySymbol),
                ),
                const SizedBox(width: 10),
                fact(l10n.navTransactions, '${stats.count}'),
              ],
            ),
            const SizedBox(height: 16),
            label(l10n.payeeMonthly),
            const SizedBox(height: 6),
            PayeeMonthlyBars(monthly: stats.monthly, now: DateTime.now()),
            const SizedBox(height: 16),
            label(l10n.payeeUsualCategory),
            const SizedBox(height: 6),
            Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: category == null ? colors.warning : colors.border,
                  width: 1.5,
                ),
              ),
              child: Text(
                category ?? l10n.payeeNeedsCategory,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
            ),
            const SizedBox(height: 16),
            label(l10n.payeeRecent),
            const SizedBox(height: 4),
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
                            t.description,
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
                      '−${money(t.amount, t.currencySymbol, digits: 2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.moneyOutText,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.go(TransactionsRoute.location(account: payee.name));
                    onClose?.call();
                  },
                  icon: const Icon(LucideIcons.arrowRight, size: 18),
                  label: Text(l10n.payeeSeeTransactions),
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
              const SizedBox(width: 8),
              EntityHeaderActions(
                onLink: () => showEntityLinkingDialog(
                  context: context,
                  ref: ref,
                  sourceType: EntityLinkingSourceType.payee,
                  sourceName: payee.name,
                ),
                onEdit: () => showPayeeFormDialog(
                  context: context,
                  ref: ref,
                  payee: payee,
                ),
                onDelete: () => deletePayee(context, ref, payee),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
