import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'account_balance_check_panel.dart';

/// The month review as a checklist: each check reads its own state, and the
/// month is closed from the foot of the list.
class MonthReviewChecklist extends StatefulWidget {
  const MonthReviewChecklist({
    super.key,
    required this.month,
    required this.format,
    required this.currency,
    required this.review,
    required this.entered,
    required this.onEnteredChanged,
    required this.onShowUncategorised,
    required this.onShowSpend,
    required this.onShowBudgets,
    required this.onShowNetWorth,
    required this.closedOn,
    required this.onClose,
    required this.onReopen,
  });

  final DateTime month;
  final LocaleFormatting format;
  final String currency;

  /// The checks as the engine reads them, shared with the MCP month review.
  final MonthReviewSummary review;

  /// Statement balance text typed so far, by account id.
  final Map<String, String> entered;
  final void Function(String accountId, String text) onEnteredChanged;

  final VoidCallback onShowUncategorised;
  final ValueChanged<UnusualSpend> onShowSpend;
  final VoidCallback onShowBudgets;
  final VoidCallback onShowNetWorth;

  /// Null while the month is open.
  final DateTime? closedOn;
  final VoidCallback onClose;
  final VoidCallback onReopen;

  @override
  State<MonthReviewChecklist> createState() => _MonthReviewChecklistState();
}

class _MonthReviewChecklistState extends State<MonthReviewChecklist> {
  bool _bankExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = widget.format;

    final review = widget.review;
    final bankStatus = review.bankState;
    final bankDetail = switch (bankStatus) {
      ReviewStatus.attention => l10n.reviewBankAttention(review.bankMismatches),
      ReviewStatus.pending => l10n.reviewBankPending(review.bankUnread),
      ReviewStatus.clear => l10n.reviewBankClear,
    };

    final uncategorised = review.uncategorised;
    final uncategorisedStatus = review.uncategorisedState;
    final unusual = review.unusual;
    final unusualStatus = review.unusualState;
    final budgets = review.budgets;
    final budgetsStatus = review.budgetsState;
    final netWorthState = review.netWorthState;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CheckRow(
            status: bankStatus,
            title: l10n.reviewBankTitle,
            detail: bankDetail,
            expanded: _bankExpanded,
            onTap: () => setState(() => _bankExpanded = !_bankExpanded),
            children: [
              if (_bankExpanded)
                for (final bank in review.bank)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: AccountBalanceCheckPanel(
                      key: ValueKey('${widget.month}-${bank.account.id}'),
                      expectedBalance: bank.expected,
                      currencySymbol: bank.account.currencySymbol,
                      format: format,
                      compact: true,
                      expectedBalanceLabel: bank.account.name,
                      onEnteredChanged: (text) =>
                          widget.onEnteredChanged(bank.account.id, text),
                    ),
                  ),
            ],
          ),
          _CheckRow(
            status: uncategorisedStatus,
            title: l10n.reviewUncategorisedTitle,
            detail: uncategorised.isEmpty
                ? l10n.reviewUncategorisedClear
                : l10n.reviewUncategorisedCount(uncategorised.length),
            action: uncategorised.isEmpty
                ? null
                : TextButton(
                    onPressed: widget.onShowUncategorised,
                    child: Text(l10n.reviewShowTransactions),
                  ),
          ),
          _CheckRow(
            status: unusualStatus,
            title: l10n.reviewUnusualTitle,
            detail: unusual.isEmpty
                ? l10n.reviewUnusualClear
                : l10n.reviewUnusualCount(unusual.length),
            children: [
              for (final spend in unusual)
                InkWell(
                  onTap: () => widget.onShowSpend(spend),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(44, 4, 16, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.reviewUnusualLine(
                              format.formatMoney(
                                spend.transaction.amount,
                                widget.currency,
                                decimalDigits: 0,
                              ),
                              spend.transaction.destinationName,
                              format.formatMoney(
                                spend.usual,
                                widget.currency,
                                decimalDigits: 0,
                              ),
                            ),
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.text2,
                            ),
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 16,
                          color: colors.text3,
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 4),
            ],
          ),
          _CheckRow(
            status: budgetsStatus,
            title: l10n.reviewBudgetsTitle,
            detail: switch (budgets) {
              null => l10n.reviewLoading,
              BudgetOutcome(counted: 0) => l10n.reviewBudgetsNone,
              _ => l10n.reviewBudgetsSummary(budgets.onTrack, budgets.counted),
            },
            onTap: widget.onShowBudgets,
          ),
          _CheckRow(
            status: netWorthState,
            title: l10n.reviewNetWorthTitle,
            detail: l10n.reviewNetWorthChange(
              format.formatSignedMoney(
                review.netWorthChange,
                widget.currency,
                decimalDigits: 0,
              ),
            ),
            onTap: widget.onShowNetWorth,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _CloseFooter(
              month: format.formatMonth(widget.month),
              closedOn: widget.closedOn,
              format: format,
              onClose: widget.onClose,
              onReopen: widget.onReopen,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.status,
    required this.title,
    required this.detail,
    this.action,
    this.expanded,
    this.onTap,
    this.children = const [],
  });

  final ReviewStatus status;
  final String title;
  final String detail;
  final Widget? action;
  final bool? expanded;
  final VoidCallback? onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = context.textTheme;
    final (icon, iconColor) = switch (status) {
      ReviewStatus.clear => (LucideIcons.circleCheck, colors.success),
      ReviewStatus.attention => (LucideIcons.circleAlert, colors.warning),
      ReviewStatus.pending => (LucideIcons.circle, colors.text3),
    };

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  detail,
                  style: textTheme.bodySmall?.copyWith(color: colors.text2),
                ),
              ],
            ),
          ),
          ?action,
          if (expanded != null)
            Icon(
              expanded! ? LucideIcons.chevronUp : LucideIcons.chevronDown,
              size: 18,
              color: colors.text3,
            )
          else if (onTap != null)
            Icon(LucideIcons.chevronRight, size: 18, color: colors.text3),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, color: colors.border),
        if (onTap != null) InkWell(onTap: onTap, child: header) else header,
        ...children,
      ],
    );
  }
}

class _CloseFooter extends StatelessWidget {
  const _CloseFooter({
    required this.month,
    required this.closedOn,
    required this.format,
    required this.onClose,
    required this.onReopen,
  });

  final String month;
  final DateTime? closedOn;
  final LocaleFormatting format;
  final VoidCallback onClose;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final closed = closedOn;
    if (closed == null) {
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton(
          onPressed: onClose,
          child: Text(l10n.reviewCloseMonth),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.reviewClosedOn(month, format.formatMediumDate(closed)),
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        TextButton(onPressed: onReopen, child: Text(l10n.reviewReopen)),
      ],
    );
  }
}
