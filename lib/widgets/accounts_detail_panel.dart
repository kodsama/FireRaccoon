import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/account_classification_provider.dart';
import '../providers/currency_effect_provider.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/data_providers.dart';
import '../providers/people_providers.dart';
import '../router/transactions_route.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'account_edit_dialog.dart';
import 'home_equity_section.dart';
import 'investment_section.dart';
import 'simple_charts.dart';

/// Glyph that tells an account's kind apart on its tile.
IconData accountCategoryIcon(AccountCategory category) => switch (category) {
  AccountCategory.asset => LucideIcons.wallet,
  AccountCategory.savings => LucideIcons.piggyBank,
  AccountCategory.creditCard => LucideIcons.creditCard,
  AccountCategory.investment => LucideIcons.trendingUp,
  AccountCategory.liability => LucideIcons.landmark,
};

/// The side panel as a sheet, for windows too narrow to hold it beside the
/// list.
Future<void> showAccountDetailsSheet({
  required BuildContext context,
  required Account account,
  required VoidCallback onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => Consumer(
      builder: (context, ref, _) {
        // Read again so an edit made from the sheet shows in it.
        final current =
            ref
                .watch(ownedAccountsProvider)
                .where((a) => a.id == account.id)
                .firstOrNull ??
            account;
        void close() => Navigator.of(sheetContext).pop();
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            12,
            0,
            12,
            12 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: AccountsDetailPanel(
            account: current,
            prognosis: ref
                .watch(accountPrognosisProvider)
                .forAccount(current.id),
            format: ref.watch(localeFormattingProvider),
            onEdit: () => showAccountEditDialog(
              context: context,
              ref: ref,
              account: current,
            ),
            onDelete: () {
              close();
              onDelete();
            },
            onLeave: close,
          ),
        );
      },
    ),
  );
}

/// The account picked on the board: balance, trend, the latest rows and the
/// account's actions.
class AccountsDetailPanel extends ConsumerStatefulWidget {
  final Account account;
  final AccountPrognosis? prognosis;
  final LocaleFormatting format;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Called before the panel navigates elsewhere, so a sheet can close.
  final VoidCallback? onLeave;

  const AccountsDetailPanel({
    super.key,
    required this.account,
    required this.prognosis,
    required this.format,
    required this.onEdit,
    required this.onDelete,
    this.onLeave,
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

  void _leaveFor(String location) {
    final router = GoRouter.of(context);
    widget.onLeave?.call();
    router.go(location);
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
          // Money split over two lines reads as two amounts.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              format.formatMoney(balance, acc.currencySymbol),
              style: TextStyle(
                fontFamily: AppTypography.figureFont,
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: balance >= 0 ? colors.text : colors.danger,
              ),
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
          if (acc.type == 'asset' || acc.type == 'liability')
            _CurrencyEffectSection(account: acc, format: format),
          const SizedBox(height: 16),
          _BankCheckBox(
            key: ValueKey('bank-check-${acc.id}'),
            expectedBalance: _isOwed(category) ? balance.abs() : balance,
            currencySymbol: acc.currencySymbol,
            format: format,
          ),
          const SizedBox(height: 16),
          if (category == AccountCategory.investment) ...[
            InvestmentSection(account: acc, balance: balance, format: format),
            const SizedBox(height: 16),
          ],
          if (acc.type == 'asset' &&
              category != AccountCategory.creditCard) ...[
            HomeEquitySection(account: acc, balance: balance, format: format),
            const SizedBox(height: 16),
          ],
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
                _leaveFor(TransactionsRoute.location(account: acc.name)),
          ),
          if (canReconcile) ...[
            const SizedBox(height: 10),
            _PillButton(
              icon: LucideIcons.listChecks,
              label: l10n.reconcile,
              onPressed: () => _leaveFor(
                TransactionsRoute.location(account: acc.name, reconcile: true),
              ),
            ),
          ],
          if (ref.watch(canWriteFinancialDataProvider)) ...[
            const SizedBox(height: 16),
            _EditDeleteButtons(
              edit: _PillButton(
                icon: LucideIcons.pencil,
                label: l10n.editAction,
                onPressed: widget.onEdit,
              ),
              delete: _PillButton(
                icon: LucideIcons.trash2,
                label: l10n.delete,
                color: colors.danger,
                onPressed: widget.onDelete,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Splits a foreign-currency account's change in value into the money that
/// moved and the exchange rate. Draws nothing for an account in the primary
/// currency, and says why when the server has no rates to split with.
class _CurrencyEffectSection extends ConsumerWidget {
  final Account account;
  final LocaleFormatting format;

  const _CurrencyEffectSection({required this.account, required this.format});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref
        .watch(
          currencyEffectProvider((
            accountId: account.id,
            currencyCode: account.currencyCode,
          )),
        )
        .asData
        ?.value;
    if (result == null) return const SizedBox.shrink();
    final colors = context.colors;
    final l10n = context.l10n;
    final effect = result.effect;
    if (effect == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          l10n.currencyEffectUnavailable,
          key: const ValueKey('currency-effect-unavailable'),
          style: TextStyle(color: colors.text3, fontSize: 13),
        ),
      );
    }

    final primary = ref.watch(primaryCurrencyProvider).asData?.value;
    final symbol = primary?.symbol ?? result.primaryCurrencyCode;
    String nameOf(String code) {
      final known = ref.watch(currenciesProvider).asData?.value;
      for (final currency in known ?? const <FireflyCurrency>[]) {
        if (currency.code == code) return currency.name;
      }
      return code;
    }

    final movedShare = effect.moved.abs();
    final rateShare = effect.rateEffect.abs();
    final both = movedShare + rateShare;
    final percent = effect.rateChangePercent;
    final currency = nameOf(result.accountCurrencyCode);
    final primaryName = primary?.name ?? result.primaryCurrencyCode;
    final sentence = percent.abs() < 0.05
        ? l10n.currencyEffectSteady(currency, primaryName)
        : percent < 0
        ? l10n.currencyEffectFell(
            currency,
            format.formatPercent(percent.abs()),
            primaryName,
          )
        : l10n.currencyEffectRose(
            currency,
            format.formatPercent(percent),
            primaryName,
          );

    return Padding(
      key: const ValueKey('currency-effect'),
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.currencyEffectTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (both > 0)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    Expanded(
                      flex: (movedShare / both * 1000).round(),
                      child: ColoredBox(color: colors.accent.acc),
                    ),
                    Expanded(
                      flex: (rateShare / both * 1000).round(),
                      child: ColoredBox(color: colors.warning),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            [
              effect.moved < 0
                  ? l10n.currencyEffectSpent(
                      format.formatMoney(effect.moved.abs(), symbol),
                    )
                  : l10n.currencyEffectReceived(
                      format.formatMoney(effect.moved, symbol),
                    ),
              l10n.currencyEffectRate(
                format.formatSignedMoney(effect.rateEffect, symbol),
              ),
            ].join(' · '),
            style: TextStyle(
              color: colors.text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(sentence, style: TextStyle(color: colors.text2, fontSize: 14)),
        ],
      ),
    );
  }
}

bool _isOwed(AccountCategory category) =>
    category == AccountCategory.creditCard ||
    category == AccountCategory.liability;

/// Compares what the user reads off their bank app with the ledger balance.
/// Owed accounts are typed as a positive amount, the way a bank app shows them.
class _BankCheckBox extends StatefulWidget {
  final double expectedBalance;
  final String currencySymbol;
  final LocaleFormatting format;

  const _BankCheckBox({
    super.key,
    required this.expectedBalance,
    required this.currencySymbol,
    required this.format,
  });

  @override
  State<_BankCheckBox> createState() => _BankCheckBoxState();
}

class _BankCheckBoxState extends State<_BankCheckBox> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // The hint is dropped on focus so the web DOM placeholder cannot stack
    // on top of Flutter's hint, the same fix as the reconcile panel.
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final result = compareBalances(
      expected: widget.expectedBalance,
      enteredText: _controller.text,
    );
    final (IconData?, Color, String) status = switch (result) {
      BalanceCheckNoInput() => (
        null,
        colors.text3,
        l10n.balanceCheckEnterBalance,
      ),
      BalanceCheckInvalidInput() => (
        LucideIcons.circleAlert,
        colors.warning,
        l10n.balanceCheckInvalidAmount,
      ),
      BalanceCheckMatch() => (
        LucideIcons.circleCheck,
        colors.success,
        l10n.balanceCheckMatch,
      ),
      BalanceCheckMismatch(:final difference) => (
        LucideIcons.circleAlert,
        colors.warning,
        l10n.balanceCheckDifference(
          widget.format.formatMoney(difference.abs(), widget.currencySymbol),
        ),
      ),
    };
    final (icon, statusColor, statusText) = status;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.border, width: 1.5),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.accountsBankCheckTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.accountsBankCheckHint,
            style: TextStyle(color: colors.text2, fontSize: 14),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,\s]')),
            ],
            onChanged: (_) => setState(() {}),
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
            decoration: InputDecoration(
              hintText: _focusNode.hasFocus
                  ? null
                  : l10n.balanceCheckStatementHint,
              isDense: true,
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              prefixText: widget.currencySymbol,
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: colors.accent.acc, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: statusColor),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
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

/// Side by side, or stacked once large text leaves the second one no room.
class _EditDeleteButtons extends StatelessWidget {
  const _EditDeleteButtons({required this.edit, required this.delete});

  final Widget edit;
  final Widget delete;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [edit, const SizedBox(height: 10), delete],
      );
    }
    return Row(
      children: [
        Expanded(child: edit),
        const SizedBox(width: 10),
        delete,
      ],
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
