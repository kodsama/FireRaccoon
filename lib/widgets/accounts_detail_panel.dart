import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n_extensions.dart';
import '../models/account.dart';
import '../models/account_prognosis.dart';
import '../models/transaction.dart';
import '../providers/account_classification_provider.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/data_providers.dart';
import '../router/transactions_route.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'simple_charts.dart';

/// Glyph that tells an account's kind apart on its tile.
IconData accountCategoryIcon(AccountCategory category) => switch (category) {
  AccountCategory.asset => LucideIcons.wallet,
  AccountCategory.savings => LucideIcons.piggyBank,
  AccountCategory.creditCard => LucideIcons.creditCard,
  AccountCategory.investment => LucideIcons.trendingUp,
  AccountCategory.liability => LucideIcons.landmark,
};

/// Desktop side panel for the account picked on the board: balance, trend,
/// the latest rows and the account's actions.
class AccountsDetailPanel extends ConsumerStatefulWidget {
  final Account account;
  final AccountPrognosis? prognosis;
  final LocaleFormatting format;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AccountsDetailPanel({
    super.key,
    required this.account,
    required this.prognosis,
    required this.format,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  ConsumerState<AccountsDetailPanel> createState() =>
      _AccountsDetailPanelState();
}

class _AccountsDetailPanelState extends ConsumerState<AccountsDetailPanel> {
  static const _latestCount = 5;

  List<Transaction>? _latest;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AccountsDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account.id != widget.account.id) {
      _latest = null;
      _load();
    }
  }

  Future<void> _load() async {
    final id = widget.account.id;
    final service = ref.read(apiServiceProvider);
    if (service == null) {
      setState(() => _latest = []);
      return;
    }
    final now = DateTime.now();
    try {
      // Firefly needs both bounds and a start after 1970-01-02, and the end
      // is exclusive, so tomorrow is what keeps today's rows in.
      final page = await service.getAccountTransactionsPage(
        id,
        page: 1,
        limit: _latestCount,
        start: DateTime(1970, 1, 3),
        end: DateTime(now.year, now.month, now.day + 1),
      );
      if (mounted && widget.account.id == id) {
        setState(() => _latest = page.transactions);
      }
    } catch (_) {
      // The list is a preview; the full ledger is one tap away.
      if (mounted && widget.account.id == id) setState(() => _latest = []);
    }
  }

  List<double> _sparkline(double balance) {
    final histories = ref.watch(accountBalanceHistoriesProvider).value;
    final history = [
      ...(histories?[widget.account.name] ?? [balance, balance]),
    ];
    final prognosis = widget.prognosis;
    if (prognosis != null) history.add(prognosis.endOfMonth.expected);
    return history;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final acc = widget.account;
    final format = widget.format;
    final balance = widget.prognosis?.currentBalance ?? acc.currentBalance;
    final category = getCategoryForAccount(
      acc,
      ref.watch(accountClassificationProvider),
    );
    final canReconcile = acc.type == 'asset' && acc.active;

    return Container(
      key: const ValueKey('accounts-detail-panel'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  accountCategoryIcon(category),
                  size: 24,
                  color: colors.iconFg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      acc.name,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      localizedAccountRole(l10n, acc.role),
                      style: TextStyle(color: colors.text2, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.balance,
            style: TextStyle(
              color: colors.text2,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            format.formatMoney(balance, acc.currencySymbol),
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: balance >= 0 ? colors.text : colors.danger,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) => SimpleSparkline(
              values: _sparkline(balance),
              color: balance >= 0 ? colors.success : colors.danger,
              width: box.maxWidth,
              height: 64,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.recentActivity,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          if (_latest == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_latest!.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                l10n.noTransactionsForAccount,
                style: TextStyle(color: colors.text2),
              ),
            )
          else
            for (final tx in _latest!) _LatestRow(tx: tx, format: format),
          const SizedBox(height: 10),
          _PillButton(
            icon: LucideIcons.list,
            label: l10n.viewAll,
            onPressed: () =>
                context.go(TransactionsRoute.location(account: acc.name)),
          ),
          if (canReconcile) ...[
            const SizedBox(height: 10),
            _PillButton(
              icon: LucideIcons.listChecks,
              label: l10n.reconcile,
              onPressed: () => context.go(
                TransactionsRoute.location(account: acc.name, reconcile: true),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _PillButton(
                  icon: LucideIcons.pencil,
                  label: l10n.editAction,
                  onPressed: widget.onEdit,
                ),
              ),
              const SizedBox(width: 10),
              _PillButton(
                icon: LucideIcons.trash2,
                label: l10n.delete,
                color: colors.danger,
                onPressed: widget.onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LatestRow extends StatelessWidget {
  final Transaction tx;
  final LocaleFormatting format;

  const _LatestRow({required this.tx, required this.format});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final amountColor = switch (tx.type) {
      'deposit' => colors.moneyInText,
      'withdrawal' => colors.moneyOutText,
      _ => colors.text,
    };
    final sign = switch (tx.type) {
      'deposit' => '+',
      'withdrawal' => '-',
      _ => '',
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              '${tx.date.day} ${format.formatShortMonth(tx.date)}',
              style: TextStyle(
                color: colors.text2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              tx.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$sign${format.formatMoney(tx.amount.abs(), tx.currencySymbol)}',
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontWeight: FontWeight.w700,
              color: amountColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  const _PillButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: const StadiumBorder(),
        foregroundColor: color ?? colors.text,
        side: BorderSide(color: color ?? colors.border, width: 1.5),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }
}
