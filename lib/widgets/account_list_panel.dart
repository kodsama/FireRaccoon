import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/column_config_provider.dart';
import '../providers/data_providers.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/people_providers.dart';
import '../theme/app_theme.dart';
import '../utils/layout_breakpoints.dart';
import '../utils/locale_formatting.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/entity_header_actions.dart';
import '../widgets/entity_list_layout.dart';
import '../widgets/expandable_entity_shell.dart';
import '../widgets/resize_handle.dart';
import '../widgets/simple_charts.dart';
import '../widgets/tight_rows_table_shell.dart';
import '../widgets/transactions_expanded_panel.dart';
import '../router/transactions_route.dart';
import 'account_edit_dialog.dart';
import 'accounts_detail_panel.dart';
import '../providers/account_classification_provider.dart';
import 'statement_import_dialog.dart';

Widget _inactiveAccountBadge(BuildContext context) {
  final colors = context.colors;
  final l10n = context.l10n;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: colors.text3.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      l10n.accountInactive,
      style: TextStyle(
        color: colors.text3,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

Widget _accountBalanceAmount({
  required String tooltip,
  required String text,
  required TextStyle style,
}) {
  return Tooltip(
    message: tooltip,
    child: Text(text, style: style, overflow: TextOverflow.ellipsis),
  );
}

/// The expanded panel's transaction preview.
///
/// The card, compact and tight layouts each held their own copy of these three
/// fields and the same loader, identical but for a comment, so a change to how
/// the preview loads had to be made three times or not at all.
mixin _AccountTransactionsPreview<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  /// Rows up to and including today.
  List<Transaction>? posted;

  /// Rows the ledger already holds for days that have not happened yet.
  List<Transaction>? upcoming;

  bool loadingTx = false;
  Object? loadError;

  /// Numbers the latest load, so an older answer landing late is dropped.
  int _generation = 0;

  /// The account whose rows to preview.
  Account get previewAccount;

  void resetPreview() {
    _generation++;
    posted = null;
    upcoming = null;
    loadingTx = false;
    loadError = null;
  }

  /// Follows the parent's rebuild. A failed load waits for a refresh or a
  /// reopen: retrying here would hit the server on every rebuild.
  void syncPreview({required bool expanded, required String previousId}) {
    if (!expanded || previousId != previewAccount.id) resetPreview();
    if (expanded && posted == null && !loadingTx && loadError == null) {
      loadTransactions();
    }
  }

  Future<void> loadTransactions() async {
    final generation = ++_generation;
    setState(() {
      loadingTx = true;
      loadError = null;
    });
    try {
      final service = ref.read(apiServiceProvider);
      if (service != null) {
        final now = DateTime.now();
        // _rangeQuery treats end as exclusive, so tomorrow is what includes
        // today on one side and excludes it on the other.
        final tomorrow = DateTime(now.year, now.month, now.day + 1);
        // Firefly returns nothing at all for a range with only one bound, so
        // "everything before" and "everything after" have to be spelled out.
        // Firefly refuses a window outside 32-bit time: the start must be after
        // 1970-01-02 and the end before 2038-01-17. A sentinel past either edge
        // made both of these reads a 422, and a 422 here reads as an account
        // with no transactions at all.
        final beforeAnyLedger = DateTime(1970, 1, 3);
        final beyondAnyForecast = DateTime(2038, 1, 16);
        // Two windows rather than one page. Firefly returns newest first, and a
        // ledger with write-ahead recurrences has its newest rows months in the
        // future: one page of twenty came back with eighteen future rows and
        // almost no history on it.
        final fetched = await Future.wait([
          service.getAccountTransactionsPage(
            previewAccount.id,
            page: 1,
            limit: 20,
            start: beforeAnyLedger,
            end: tomorrow,
          ),
          service.getAccountTransactionsPage(
            previewAccount.id,
            page: 1,
            limit: 50,
            start: tomorrow,
            end: beyondAnyForecast,
          ),
        ]);
        if (mounted && generation == _generation) {
          setState(() {
            posted = fetched[0].transactions;
            upcoming = fetched[1].transactions;
            loadingTx = false;
            loadError = null;
          });
        }
      }
    } catch (error) {
      if (mounted && generation == _generation) {
        setState(() {
          loadingTx = false;
          posted = null;
          upcoming = null;
          loadError = error;
        });
      }
    }
  }

  void patchTransaction(Transaction updated) {
    List<Transaction>? replaced(List<Transaction>? rows) {
      if (rows == null) return null;
      final index = rows.indexWhere((row) => row.id == updated.id);
      if (index == -1) return rows;
      return List<Transaction>.from(rows)..[index] = updated;
    }

    setState(() {
      posted = replaced(posted);
      upcoming = replaced(upcoming);
    });
  }
}

class AccountListPanel extends ConsumerWidget {
  final List<Account> accounts;
  final String? expandedAccountName;

  /// Account whose detail is open beside the list; its grid card gets the ring.
  final String? selectedAccountName;
  final LocaleFormatting format;
  final String emptyLabel;
  final String emptyTransactionsLabel;
  final void Function(Account account, bool isExpanded) onToggleExpand;
  final Future<void> Function(Account account) onDelete;

  const AccountListPanel({
    super.key,
    required this.accounts,
    required this.expandedAccountName,
    this.selectedAccountName,
    required this.format,
    required this.emptyLabel,
    required this.emptyTransactionsLabel,
    required this.onToggleExpand,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (accounts.isEmpty) {
      return Text(emptyLabel);
    }

    final prognosis = ref.watch(accountPrognosisProvider);
    final columnConfig = ref.watch(accountColumnConfigProvider);

    return EntityListLayout(
      tightMinContentWidth:
          columnConfig.preferredContentWidth + tightRowsHorizontalPadding * 2,
      gridItems: accounts
          .map(
            (acc) => AccountEntityCard(
              account: acc,
              prognosis: prognosis.forAccount(acc.id),
              isExpanded: expandedAccountName == acc.name,
              isSelected: selectedAccountName == acc.name,
              format: format,
              emptyTransactionsLabel: emptyTransactionsLabel,
              onToggleExpand: () =>
                  onToggleExpand(acc, expandedAccountName == acc.name),
              onEdit: () => showAccountEditDialog(
                context: context,
                ref: ref,
                account: acc,
              ),
              onDelete: () {
                onDelete(acc);
              },
              onReconcile: _reconcileCallback(context, acc),
            ),
          )
          .toList(),
      compactItems: accounts
          .map(
            (acc) => AccountEntityCompactRow(
              account: acc,
              prognosis: prognosis.forAccount(acc.id),
              isExpanded: expandedAccountName == acc.name,
              format: format,
              emptyTransactionsLabel: emptyTransactionsLabel,
              onToggleExpand: () =>
                  onToggleExpand(acc, expandedAccountName == acc.name),
              onEdit: () => showAccountEditDialog(
                context: context,
                ref: ref,
                account: acc,
              ),
              onDelete: () {
                onDelete(acc);
              },
              onReconcile: _reconcileCallback(context, acc),
            ),
          )
          .toList(),
      tightItems: accounts
          .map(
            (acc) => AccountEntityTightRow(
              account: acc,
              prognosis: prognosis.forAccount(acc.id),
              isExpanded: expandedAccountName == acc.name,
              format: format,
              emptyTransactionsLabel: emptyTransactionsLabel,
              onToggleExpand: () =>
                  onToggleExpand(acc, expandedAccountName == acc.name),
              onEdit: () => showAccountEditDialog(
                context: context,
                ref: ref,
                account: acc,
              ),
              onDelete: () {
                onDelete(acc);
              },
              onReconcile: _reconcileCallback(context, acc),
            ),
          )
          .toList(),
      tightHeader: const AccountTightRowsHeaderRow(),
    );
  }

  /// Reconcile action for a row, or null for accounts that cannot be
  /// balance-reconciled (non-asset or inactive). Jumps to the account's
  /// transactions filtered and pre-armed for reconciliation. Shared by the
  /// grid and compact layouts.
  VoidCallback? _reconcileCallback(BuildContext context, Account acc) {
    if (acc.type != 'asset' || !acc.active) return null;
    return () => context.go(
      TransactionsRoute.location(account: acc.name, reconcile: true),
    );
  }
}

bool _canReconcileAccount(Account account) =>
    account.type == 'asset' && account.active;

/// What sits at the top of an expanded account, or null when there is nothing
/// to put there.
Widget? _accountPanelHeader(
  BuildContext context, {
  required Account account,
  required double currentBalance,
  required LocaleFormatting format,
  required VoidCallback onDelete,
}) {
  final needsDetails =
      MediaQuery.sizeOf(context).width < kAccountsSidePanelBreakpoint;
  if (!needsDetails && !_canReconcileAccount(account)) return null;
  return _AccountPanelActions(
    account: account,
    currentBalance: currentBalance,
    format: format,
    onDetails: needsDetails
        ? () => showAccountDetailsSheet(
            context: context,
            account: account,
            onDelete: onDelete,
          )
        : null,
  );
}

/// The way into the account's details where the side panel does not fit, then
/// the reconcile tile with the statement import beneath it for an asset
/// account.
class _AccountPanelActions extends ConsumerWidget {
  const _AccountPanelActions({
    required this.account,
    required this.currentBalance,
    required this.format,
    required this.onDetails,
  });

  final Account account;
  final double currentBalance;
  final LocaleFormatting format;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canReconcile = _canReconcileAccount(account);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onDetails != null) ...[
          OutlinedButton.icon(
            onPressed: onDetails,
            icon: const Icon(LucideIcons.info, size: 16),
            label: Text(context.l10n.accountDetails),
          ),
          if (canReconcile) const SizedBox(height: 8),
        ],
        if (canReconcile) ...[
          _AccountReconcileTile(
            account: account,
            currentBalance: currentBalance,
            format: format,
          ),
          if (ref.watch(canWriteFinancialDataProvider)) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () =>
                  showStatementImportDialog(context: context, account: account),
              icon: const Icon(LucideIcons.fileUp, size: 16),
              label: Text(context.l10n.importStatement),
            ),
          ],
        ],
      ],
    );
  }
}

/// Tappable reconcile entry shown in an expanded asset-account row. Displays
/// today's ledger balance for context and jumps to the account's transactions
/// in reconcile mode — the amount you check against there is the balance of
/// selected (reconciled) transactions, not this figure.
class _AccountReconcileTile extends StatelessWidget {
  const _AccountReconcileTile({
    required this.account,
    required this.currentBalance,
    required this.format,
  });

  final Account account;
  final double currentBalance;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => context.go(
          TransactionsRoute.location(account: account.name, reconcile: true),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.listChecks, size: 18, color: colors.text2),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.reconcile,
                      style: TextStyle(
                        color: colors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.balance} ${format.formatMoney(currentBalance, account.currencySymbol)}',
                      style: TextStyle(color: colors.text3, fontSize: 12),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.reconcileClickHint,
                      style: TextStyle(color: colors.text3, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 16, color: colors.text3),
            ],
          ),
        ),
      ),
    );
  }
}

class AccountEntityCard extends ConsumerStatefulWidget {
  final Account account;
  final AccountPrognosis? prognosis;
  final bool isExpanded;
  final bool isSelected;
  final LocaleFormatting format;
  final String emptyTransactionsLabel;
  final VoidCallback onToggleExpand;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onReconcile;

  const AccountEntityCard({
    super.key,
    required this.account,
    required this.prognosis,
    required this.isExpanded,
    this.isSelected = false,
    required this.format,
    required this.emptyTransactionsLabel,
    required this.onToggleExpand,
    required this.onEdit,
    required this.onDelete,
    this.onReconcile,
  });

  @override
  ConsumerState<AccountEntityCard> createState() => _AccountEntityCardState();
}

class _AccountEntityCardState extends ConsumerState<AccountEntityCard>
    with _AccountTransactionsPreview<AccountEntityCard> {
  @override
  Account get previewAccount => widget.account;

  @override
  void initState() {
    super.initState();
    if (widget.isExpanded) loadTransactions();
  }

  @override
  void didUpdateWidget(covariant AccountEntityCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncPreview(expanded: widget.isExpanded, previousId: oldWidget.account.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final acc = widget.account;
    final currentBalance =
        widget.prognosis?.currentBalance ?? acc.currentBalance;
    final isPositive = currentBalance >= 0;
    final currentBalanceText = widget.format.formatMoney(
      currentBalance,
      acc.currencySymbol,
    );
    final atDate = _balanceAtDate(
      ref: ref,
      l10n: l10n,
      account: acc,
      prognosis: widget.prognosis,
      format: widget.format,
    );

    return ExpandableEntityCard(
      expanded: widget.isExpanded,
      highlighted: widget.isSelected,
      onToggleExpand: widget.onToggleExpand,
      width: 320,
      expandedChild: TransactionsExpandedPanel(
        loading: loadingTx,
        transactions: posted,
        futureTransactions: upcoming,
        onRefresh: loadTransactions,
        loadError: loadError,
        emptyLabel: widget.emptyTransactionsLabel,
        filterAccount: acc.name,
        currencySymbol: acc.currencySymbol,
        onTransactionMutated: loadTransactions,
        onTransactionPatched: patchTransaction,
        headerWidget: _accountPanelHeader(
          context,
          account: acc,
          currentBalance: currentBalance,
          format: widget.format,
          onDelete: widget.onDelete,
        ),
      ),
      header: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    accountCategoryIcon(
                      getCategoryForAccount(
                        acc,
                        ref.watch(accountClassificationProvider),
                      ),
                    ),
                    size: 22,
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
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        localizedAccountRole(l10n, acc.role),
                        style: TextStyle(color: colors.text2, fontSize: 14),
                      ),
                      () {
                        final peopleConfig = ref.watch(peopleSettingsProvider);
                        final ownership =
                            peopleConfig.accountOwnerships[acc.id];
                        final assignedPeople = peopleConfig.getOwnersForAccount(
                          acc.id,
                        );
                        final isShared = assignedPeople.length > 1;

                        if (assignedPeople.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: assignedPeople.map((person) {
                              final share = ownership?.personShares[person.id];
                              final label = (share != null && isShared)
                                  ? '${person.name} ${(share * 100).toStringAsFixed(0)}%'
                                  : person.name;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: person.color.withValues(alpha: 0.15),
                                  border: Border.all(
                                    color: person.color.withValues(alpha: 0.4),
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: person.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: person.color,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      }(),
                    ],
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: EntityHeaderActions(
                    leading: [if (!acc.active) _inactiveAccountBadge(context)],
                    onEdit: widget.onEdit,
                    onDelete: widget.onDelete,
                    onReconcile: widget.onReconcile,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _accountBalanceAmount(
              tooltip: l10n.tooltipAccountCurrentBalance,
              text: currentBalanceText,
              style: TextStyle(
                fontFamily: AppTypography.figureFont,
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: isPositive ? colors.text : colors.danger,
              ),
            ),
            if (atDate != null) ...[
              const SizedBox(height: 8),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${atDate.label}: ',
                    style: TextStyle(
                      color: widget.prognosis!.showWarning
                          ? colors.warning
                          : colors.text3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  _accountBalanceAmount(
                    tooltip: atDate.tooltip,
                    text: atDate.forecast,
                    style: TextStyle(
                      color: widget.prognosis!.showWarning
                          ? colors.warning
                          : colors.text3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (atDate.recorded != null) ...[
                    Text(
                      '  ·  ${l10n.recordedBalance}: ',
                      style: TextStyle(
                        color: colors.text3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    _accountBalanceAmount(
                      tooltip: l10n.tooltipRecordedBalance,
                      text: atDate.recorded!,
                      style: TextStyle(
                        color: colors.text3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            const SizedBox(height: 16),
            SimpleSparkline(
              values: _balanceSparkline(acc.name, currentBalance),
              color: isPositive ? colors.success : colors.danger,
              width: 272,
              height: 40,
            ),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [ExpandChevron(expanded: widget.isExpanded)],
            ),
          ],
        ),
      ),
    );
  }

  List<double> _balanceSparkline(String accountName, double currentBalance) {
    final histories = ref.watch(accountBalanceHistoriesProvider).value;
    final history = [
      ...(histories?[accountName] ?? [currentBalance, currentBalance]),
    ];
    final prognosis = widget.prognosis;
    if (prognosis != null) {
      history.add(prognosis.endOfMonth.expected);
    }
    return history;
  }
}

class AccountEntityCompactRow extends ConsumerStatefulWidget {
  final Account account;
  final AccountPrognosis? prognosis;
  final bool isExpanded;
  final LocaleFormatting format;
  final String emptyTransactionsLabel;
  final VoidCallback onToggleExpand;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onReconcile;

  const AccountEntityCompactRow({
    super.key,
    required this.account,
    required this.prognosis,
    required this.isExpanded,
    required this.format,
    required this.emptyTransactionsLabel,
    required this.onToggleExpand,
    required this.onEdit,
    required this.onDelete,
    this.onReconcile,
  });

  @override
  ConsumerState<AccountEntityCompactRow> createState() =>
      _AccountEntityCompactRowState();
}

class _AccountEntityCompactRowState
    extends ConsumerState<AccountEntityCompactRow>
    with _AccountTransactionsPreview<AccountEntityCompactRow> {
  @override
  Account get previewAccount => widget.account;

  @override
  void initState() {
    super.initState();
    if (widget.isExpanded) loadTransactions();
  }

  @override
  void didUpdateWidget(covariant AccountEntityCompactRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncPreview(expanded: widget.isExpanded, previousId: oldWidget.account.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final acc = widget.account;
    final currentBalance =
        widget.prognosis?.currentBalance ?? acc.currentBalance;
    final isPositive = currentBalance >= 0;
    final currentBalanceText = widget.format.formatMoney(
      currentBalance,
      acc.currencySymbol,
    );
    final atDate = _balanceAtDate(
      ref: ref,
      l10n: l10n,
      account: acc,
      prognosis: widget.prognosis,
      format: widget.format,
    );

    return ExpandableEntityCompactRow(
      expanded: widget.isExpanded,
      onToggleExpand: widget.onToggleExpand,
      expandedChild: TransactionsExpandedPanel(
        loading: loadingTx,
        transactions: posted,
        futureTransactions: upcoming,
        onRefresh: loadTransactions,
        loadError: loadError,
        emptyLabel: widget.emptyTransactionsLabel,
        filterAccount: acc.name,
        currencySymbol: acc.currencySymbol,
        onTransactionMutated: loadTransactions,
        onTransactionPatched: patchTransaction,
        headerWidget: _accountPanelHeader(
          context,
          account: acc,
          currentBalance: currentBalance,
          format: widget.format,
          onDelete: widget.onDelete,
        ),
      ),
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                Icon(LucideIcons.landmark, color: colors.text2),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        acc.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        localizedAccountRole(l10n, acc.role),
                        style: TextStyle(color: colors.text3),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _accountBalanceAmount(
                          tooltip: l10n.tooltipAccountCurrentBalance,
                          text: currentBalanceText,
                          style: TextStyle(
                            fontFamily: AppTypography.figureFont,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isPositive ? colors.text : colors.danger,
                          ),
                        ),
                        if (atDate != null) ...[
                          const SizedBox(width: 12),
                          _accountBalanceAmount(
                            tooltip: atDate.tooltip,
                            text: atDate.forecast,
                            style: TextStyle(
                              fontFamily: AppTypography.figureFont,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: widget.prognosis!.showWarning
                                  ? colors.warning
                                  : colors.text3,
                            ),
                          ),
                          if (atDate.recorded != null) ...[
                            const SizedBox(width: 8),
                            _accountBalanceAmount(
                              tooltip: l10n.tooltipRecordedBalance,
                              text: atDate.recorded!,
                              style: TextStyle(
                                fontFamily: AppTypography.figureFont,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.text3,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                EntityHeaderActions(
                  leading: [if (!acc.active) _inactiveAccountBadge(context)],
                  iconSize: 16,
                  onEdit: widget.onEdit,
                  onDelete: widget.onDelete,
                  onReconcile: widget.onReconcile,
                ),
                const SizedBox(width: 4),
                ExpandChevron(expanded: widget.isExpanded, size: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AccountTightRowsHeaderRow extends ConsumerStatefulWidget {
  const AccountTightRowsHeaderRow({super.key});

  @override
  ConsumerState<AccountTightRowsHeaderRow> createState() =>
      _AccountTightRowsHeaderRowState();
}

class _AccountTightRowsHeaderRowState
    extends ConsumerState<AccountTightRowsHeaderRow> {
  // Track which column index is currently being dragged for reorder.
  int? _draggingIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final config = ref.watch(accountColumnConfigProvider);
    final notifier = ref.read(accountColumnConfigProvider.notifier);

    Widget columnLabel(AccountColumn col) {
      final isRight =
          col == AccountColumn.balance || col == AccountColumn.endOfMonth;
      final label = switch (col) {
        AccountColumn.account => l10n.filterAccount,
        AccountColumn.role => 'Role',
        AccountColumn.balance => l10n.balance,
        // The column reports whichever date the header picked, so the label
        // has to say which one rather than claim the end of the month.
        AccountColumn.endOfMonth =>
          ref
              .watch(localeFormattingProvider)
              .formatMediumDate(ref.watch(resolvedAccountBalanceDateProvider)),
      };
      final icon = switch (col) {
        AccountColumn.account => LucideIcons.landmark,
        AccountColumn.role => LucideIcons.shapes,
        AccountColumn.balance => LucideIcons.wallet,
        AccountColumn.endOfMonth => LucideIcons.calendar,
      };
      return Row(
        mainAxisAlignment: isRight
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          Icon(icon, size: 12, color: colors.text3),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.text3,
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: isRight ? TextAlign.right : TextAlign.left,
            ),
          ),
        ],
      );
    }

    final columns = config.order;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface2.withValues(alpha: 0.5),
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final fitted = config.fittedWidths(constraints.maxWidth);
            return Row(
              children: [
                for (int i = 0; i < columns.length; i++) ...[
                  DragTarget<int>(
                    onWillAcceptWithDetails: (details) => details.data != i,
                    onAcceptWithDetails: (details) {
                      notifier.reorderColumn(details.data, i);
                      setState(() => _draggingIndex = null);
                    },
                    builder: (context, candidateData, rejectedData) {
                      final isDropTarget =
                          candidateData.isNotEmpty && candidateData.first != i;
                      final col = columns[i];
                      final width = fitted[col]!;
                      return SizedBox(
                        width: width,
                        height: 36,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              top: 0,
                              bottom: 0,
                              right: tightRowResizeGutter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                decoration: BoxDecoration(
                                  color: isDropTarget
                                      ? colors.surface2.withValues(alpha: 0.8)
                                      : Colors.transparent,
                                  border: isDropTarget
                                      ? Border(
                                          left: BorderSide(
                                            color: colors.text2,
                                            width: 2,
                                          ),
                                        )
                                      : null,
                                ),
                                alignment:
                                    (col == AccountColumn.balance ||
                                        col == AccountColumn.endOfMonth)
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.grab,
                                  child: Draggable<int>(
                                    data: i,
                                    feedback: Material(
                                      elevation: 4,
                                      borderRadius: BorderRadius.circular(6),
                                      color: colors.surface2,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        child: columnLabel(col),
                                      ),
                                    ),
                                    onDragStarted: () =>
                                        setState(() => _draggingIndex = i),
                                    onDragEnd: (_) =>
                                        setState(() => _draggingIndex = null),
                                    child: Opacity(
                                      opacity: _draggingIndex == i ? 0.3 : 1.0,
                                      child: columnLabel(col),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              width: tightRowResizeGutter,
                              child: ResizeHandle(
                                onDrag: (dx) => notifier.resizeColumn(col, dx),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                const Spacer(),
                const SizedBox(width: AccountColumnConfig.actionWidth),
              ],
            );
          },
        ),
      ),
    );
  }
}

class AccountEntityTightRow extends ConsumerStatefulWidget {
  final Account account;
  final AccountPrognosis? prognosis;
  final bool isExpanded;
  final LocaleFormatting format;
  final String emptyTransactionsLabel;
  final VoidCallback onToggleExpand;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onReconcile;

  const AccountEntityTightRow({
    super.key,
    required this.account,
    required this.prognosis,
    required this.isExpanded,
    required this.format,
    required this.emptyTransactionsLabel,
    required this.onToggleExpand,
    required this.onEdit,
    required this.onDelete,
    this.onReconcile,
  });

  @override
  ConsumerState<AccountEntityTightRow> createState() =>
      _AccountEntityTightRowState();
}

class _AccountEntityTightRowState extends ConsumerState<AccountEntityTightRow>
    with _AccountTransactionsPreview<AccountEntityTightRow> {
  @override
  Account get previewAccount => widget.account;

  @override
  void initState() {
    super.initState();
    if (widget.isExpanded) loadTransactions();
  }

  @override
  void didUpdateWidget(covariant AccountEntityTightRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncPreview(expanded: widget.isExpanded, previousId: oldWidget.account.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final acc = widget.account;
    final currentBalance =
        widget.prognosis?.currentBalance ?? acc.currentBalance;
    final isPositive = currentBalance >= 0;
    final currentBalanceText = widget.format.formatMoney(
      currentBalance,
      acc.currencySymbol,
    );
    final atDate = _balanceAtDate(
      ref: ref,
      l10n: l10n,
      account: acc,
      prognosis: widget.prognosis,
      format: widget.format,
    );

    return ExpandableEntityCompactRow(
      expanded: widget.isExpanded,
      onToggleExpand: widget.onToggleExpand,
      expandedChild: TransactionsExpandedPanel(
        loading: loadingTx,
        transactions: posted,
        futureTransactions: upcoming,
        onRefresh: loadTransactions,
        loadError: loadError,
        emptyLabel: widget.emptyTransactionsLabel,
        filterAccount: acc.name,
        currencySymbol: acc.currencySymbol,
        onTransactionMutated: loadTransactions,
        onTransactionPatched: patchTransaction,
        headerWidget: _accountPanelHeader(
          context,
          account: acc,
          currentBalance: currentBalance,
          format: widget.format,
          onDelete: widget.onDelete,
        ),
      ),
      header: Consumer(
        builder: (context, ref, _) {
          final config = ref.watch(accountColumnConfigProvider);

          Widget cellForColumn(AccountColumn col) {
            switch (col) {
              case AccountColumn.account:
                return Row(
                  children: [
                    Icon(LucideIcons.landmark, size: 14, color: colors.text2),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        acc.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              case AccountColumn.role:
                return Text(
                  localizedAccountRole(l10n, acc.role),
                  style: TextStyle(color: colors.text3, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                );
              case AccountColumn.balance:
                return Align(
                  alignment: Alignment.centerRight,
                  child: _accountBalanceAmount(
                    tooltip: l10n.tooltipAccountCurrentBalance,
                    text: currentBalanceText,
                    style: TextStyle(
                      fontFamily: AppTypography.figureFont,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isPositive ? colors.text : colors.danger,
                    ),
                  ),
                );
              case AccountColumn.endOfMonth:
                return Align(
                  alignment: Alignment.centerRight,
                  child: atDate != null
                      ? _accountBalanceAmount(
                          tooltip: atDate.tooltip,
                          text: atDate.forecast,
                          style: TextStyle(
                            fontFamily: AppTypography.figureFont,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: widget.prognosis!.showWarning
                                ? colors.warning
                                : colors.text3,
                          ),
                        )
                      : const SizedBox.shrink(),
                );
            }
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final fitted = config.fittedWidths(constraints.maxWidth);
                return Row(
                  children: [
                    for (final col in config.order)
                      SizedBox(
                        width: fitted[col],
                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: tightRowResizeGutter,
                          ),
                          child: cellForColumn(col),
                        ),
                      ),
                    const Spacer(),
                    SizedBox(
                      width: AccountColumnConfig.actionWidth,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          EntityHeaderActions(
                            leading: [
                              if (!acc.active) _inactiveAccountBadge(context),
                            ],
                            iconSize: 14,
                            onEdit: widget.onEdit,
                            onDelete: widget.onDelete,
                            onReconcile: widget.onReconcile,
                          ),
                          const SizedBox(width: 4),
                          ExpandChevron(expanded: widget.isExpanded, size: 14),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

Future<bool> confirmDeleteAccount(BuildContext context, Account account) {
  return showConfirmationDialog(
    context: context,
    title: context.l10n.deleteAccount,
    message: context.l10n.deleteAccountConfirmBody(account.name),
    confirmLabel: context.l10n.delete,
  ).then((value) => value == true);
}

/// The two figures the accounts view reports for the selected date.
///
/// The forecast is what the projection expects by then, including scheduled and
/// recurring activity that is not written down yet. The recorded figure is what
/// the ledger actually holds through that day, future-dated rows included. They
/// answer different questions and a divergence between them is the interesting
/// part, so both are shown rather than one standing in for the other.
class _BalanceAtDate {
  const _BalanceAtDate({
    required this.label,
    required this.forecast,
    required this.recorded,
    required this.tooltip,
  });

  final String label;
  final String forecast;
  final String? recorded;

  /// Says what the figure is, what the ledger already holds, and when the
  /// forecast stopped modelling. The tight rows have no room for a second
  /// number, so the tooltip is where they say it.
  final String tooltip;
}

_BalanceAtDate? _balanceAtDate({
  required WidgetRef ref,
  required AppLocalizations l10n,
  required Account account,
  required AccountPrognosis? prognosis,
  required LocaleFormatting format,
}) {
  if (prognosis == null) return null;
  final date = ref.watch(resolvedAccountBalanceDateProvider);
  final recorded = ref.watch(
    accountBalanceAtDateProvider(
      AccountBalanceDateKey(
        accountId: account.id,
        date: DateTime(date.year, date.month, date.day),
      ),
    ),
  );
  final recordedText = recorded.hasValue
      ? format.formatMoney(recorded.value!, account.currencySymbol)
      : null;
  return _BalanceAtDate(
    label: format.formatMediumDate(date),
    forecast: format.formatMoney(
      prognosis.snapshotOn(date).expected,
      account.currencySymbol,
    ),
    recorded: recordedText,
    tooltip: [
      l10n.tooltipAccountEndOfMonthBalance,
      if (recordedText != null) '${l10n.recordedBalance}: $recordedText',
      if (prognosis.reachesBeyondForecast(date))
        l10n.tooltipBalanceBeyondForecast,
    ].join('\n'),
  );
}
