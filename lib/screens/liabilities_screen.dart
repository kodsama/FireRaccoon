import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/theme_provider.dart';
import '../router/liabilities_route.dart';
import '../router/route_navigation.dart';
import '../router/route_query.dart';
import '../utils/app_feedback.dart';
import '../utils/create_flows.dart';
import '../router/transactions_route.dart';
import '../widgets/account_edit_dialog.dart';
import '../widgets/account_list_panel.dart' show confirmDeleteAccount;
import '../widgets/debt_free_plan_card.dart';
import '../widgets/card_payment_section.dart';
import '../widgets/liability_card.dart';
import '../widgets/entity_screen_header.dart';
import '../widgets/show_inactive_accounts_toggle.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/account_classification_provider.dart';
import '../providers/data_providers.dart';
import '../providers/firefly_data_refresh.dart';
import '../providers/fixed_rate_provider.dart';
import '../providers/undo_history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import '../utils/search_filter.dart';
import '../widgets/transactions_expanded_panel.dart';

class LiabilitiesScreen extends ConsumerWidget {
  const LiabilitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final routeState = GoRouterState.of(context);
    final expandedAccount = LiabilitiesRoute.accountFrom(routeState);
    final showInactive = LiabilitiesRoute.showInactiveFrom(routeState);
    final searchQuery = RouteQuery.searchFrom(routeState.uri);
    final accountsAsync = ref.watch(accountsProvider);

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: accountsAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text(l10n.errorGeneric(e.toString()))),
        data: (accounts) {
          final customClassifications = ref.watch(
            accountClassificationProvider,
          );
          final liabilities = accounts
              .where(
                (a) =>
                    a.type == 'liability' ||
                    getCategoryForAccount(a, customClassifications) ==
                        AccountCategory.liability ||
                    getCategoryForAccount(a, customClassifications) ==
                        AccountCategory.creditCard,
              )
              .where((a) => showInactive || a.active)
              .where((a) => a.matchesSearch(searchQuery))
              .toList();
          final Account? selected = _selectedLiability(
            liabilities,
            expandedAccount,
          );
          final paidInFullMonths = {
            for (final a in liabilities)
              if (isCreditCardAccount(a))
                a.id: ref.watch(cardPaidInFullStreakProvider(a.id)).value ?? 0,
          };

          final fixedRates = ref.watch(fixedRateProvider);

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EntityScreenHeader(
                  title: fun.liabilitiesTitle,
                  createLabel: fun.newLiability,
                  onCreate: () => openCreateAccountDialog(
                    context,
                    ref,
                    accountType: 'liability',
                  ),
                  trailing: [
                    ShowInactiveAccountsToggle(
                      showInactive: showInactive,
                      onToggle: () => context.goPreservingSearch(
                        LiabilitiesRoute.location(
                          showInactive: !showInactive,
                          account: expandedAccount,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (liabilities.isNotEmpty) ...[
                  DebtFreePlanCard(accounts: liabilities, format: format),
                  const SizedBox(height: 24),
                ],
                if (liabilities.isEmpty)
                  Text(l10n.noLiabilitiesFound)
                else
                  LayoutBuilder(
                    builder: (context, box) {
                      const gap = 20.0;
                      final columns = box.maxWidth >= 780 ? 2 : 1;
                      final width =
                          (box.maxWidth - gap * (columns - 1)) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final account in liabilities)
                            SizedBox(
                              // The card holds the extra payment being tried,
                              // which belongs to this debt wherever it sits.
                              key: ValueKey(account.id),
                              width: width,
                              child: LiabilityCard(
                                account: account,
                                format: format,
                                fixedRate: fixedRates[account.id],
                                stats: isCreditCardAccount(account)
                                    ? null
                                    : ref
                                          .watch(
                                            liabilityStatsProvider(account.id),
                                          )
                                          .value,
                                paidInFullMonths:
                                    paidInFullMonths[account.id] ?? 0,
                                paymentSection: isCreditCardAccount(account)
                                    ? CardPaymentSection(
                                        card: account,
                                        format: format,
                                      )
                                    : null,
                                onEdit: () => showAccountEditDialog(
                                  context: context,
                                  ref: ref,
                                  account: account,
                                ),
                                onDelete: () =>
                                    _deleteAccount(context, ref, account),
                                onReconcile:
                                    account.type == 'asset' && account.active
                                    ? () => context.go(
                                        TransactionsRoute.location(
                                          account: account.name,
                                          reconcile: true,
                                        ),
                                      )
                                    : null,
                                onOpenTransactions: () =>
                                    context.goPreservingSearch(
                                      LiabilitiesRoute.location(
                                        showInactive: showInactive,
                                        account: expandedAccount == account.name
                                            ? null
                                            : account.name,
                                      ),
                                    ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                if (selected != null) ...[
                  const SizedBox(height: 24),
                  _LiabilityTransactions(
                    key: ValueKey(selected.id),
                    account: selected,
                    onSeeAll: () => context.go(
                      TransactionsRoute.location(account: selected.name),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static Account? _selectedLiability(List<Account> liabilities, String? name) {
    if (name == null) return null;
    for (final a in liabilities) {
      if (a.name == name) return a;
    }
    return null;
  }

  Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirmDeleteAccount(context, account);
    if (!confirmed || !context.mounted) return;

    try {
      // Outlives the screen, so leaving mid-request still records the undo.
      final container = ref.container;
      final service = container.read(apiServiceProvider);
      await service?.deleteAccount(account.id);
      container
          .read(undoHistoryProvider.notifier)
          .record(
            title: 'Liability deleted',
            details: 'Deleted liability "${account.name}"',
            type: UndoActionType.accountDelete,
            undoPayload: {
              'name': account.name,
              'type': account.type,
              'currencyCode': account.currencyCode,
            },
            redoPayload: {'accountId': account.id},
          );
      // The account took its transactions with it.
      refreshFireflyData(container).ignore();
      if (context.mounted) {
        showInfoToast(context, l10n.accountDeleted(account.name));
      }
    } catch (e) {
      if (context.mounted) {
        reportError(
          context,
          l10n.failedToDeleteAccount(readableError(e)),
          error: e,
        );
      }
    }
  }
}

/// Recent rows for the liability picked on its card. Only rows up to today:
/// the ledger can hold future recurrences, which belong to the planner, not
/// to what has happened.
class _LiabilityTransactions extends ConsumerStatefulWidget {
  const _LiabilityTransactions({
    super.key,
    required this.account,
    required this.onSeeAll,
  });

  final Account account;
  final VoidCallback onSeeAll;

  @override
  ConsumerState<_LiabilityTransactions> createState() =>
      _LiabilityTransactionsState();
}

class _LiabilityTransactionsState
    extends ConsumerState<_LiabilityTransactions> {
  List<Transaction>? _posted;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = ref.read(apiServiceProvider);
      if (service == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final now = DateTime.now();
      // Firefly treats end as exclusive, so tomorrow keeps today's rows and
      // drops the forecast.
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      final page = await service.getAccountTransactionsPage(
        widget.account.id,
        page: 1,
        limit: 20,
        // Firefly returns nothing for a range with only one bound.
        start: DateTime(1970, 1, 3),
        end: tomorrow,
      );
      if (mounted) {
        setState(() {
          _posted = page.transactions;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _posted = null;
          _loading = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.transactionsTitle, style: textTheme.titleMedium),
            ),
            TextButton(onPressed: widget.onSeeAll, child: Text(l10n.viewAll)),
          ],
        ),
        const SizedBox(height: 12),
        TransactionsExpandedPanel(
          loading: _loading,
          transactions: _posted,
          loadError: _error,
          emptyLabel: l10n.noTransactionsForAccount,
          filterAccount: widget.account.name,
          onTransactionMutated: _load,
          onRefresh: _load,
        ),
      ],
    );
  }
}
