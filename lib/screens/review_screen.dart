import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/primary_rates_provider.dart';
import '../providers/budget_period_providers.dart';
import '../providers/data_providers.dart';
import '../providers/month_review_provider.dart';
import '../providers/people_providers.dart';
import '../providers/selected_period_provider.dart';
import '../router/budgets_route.dart';
import '../router/review_route.dart';
import '../router/transactions_route.dart';
import '../router/wealth_route.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import '../widgets/entity_screen_header.dart';
import '../widgets/month_recap_card.dart';
import '../widgets/month_review_checklist.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key, this.month});

  /// The month to review. Left out, the last month that has ended.
  final DateTime? month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final lastClosed = lastClosedMonth(clock.now());
    final reviewed = month ?? lastClosed;
    final narrow = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(narrow ? 16 : 30),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EntityScreenHeader(title: l10n.navReview),
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.recapEarlierMonth,
                      onPressed: () => context.go(
                        ReviewRoute.location(
                          month: DateTime(reviewed.year, reviewed.month - 1),
                        ),
                      ),
                      icon: const Icon(LucideIcons.chevronLeft),
                    ),
                    Expanded(
                      child: Text(
                        format.formatMonthYear(reviewed),
                        textAlign: TextAlign.center,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.recapLaterMonth,
                      onPressed: reviewed.isBefore(lastClosed)
                          ? () => context.go(
                              ReviewRoute.location(
                                month: DateTime(
                                  reviewed.year,
                                  reviewed.month + 1,
                                ),
                              ),
                            )
                          : null,
                      icon: const Icon(LucideIcons.chevronRight),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _ReviewBody(
                  key: ValueKey(monthReviewKey(reviewed)),
                  month: reviewed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

PeriodSelection _monthSelection(DateTime month) => PeriodSelection.custom(
  from: DateTime(month.year, month.month),
  to: DateTime(month.year, month.month + 1, 0),
);

class _ReviewBody extends ConsumerStatefulWidget {
  const _ReviewBody({super.key, required this.month});

  final DateTime month;

  @override
  ConsumerState<_ReviewBody> createState() => _ReviewBodyState();
}

class _ReviewBodyState extends ConsumerState<_ReviewBody> {
  /// Statement balances typed for this month only. Keyed by the month so a
  /// figure typed for one month never answers for another.
  final _entered = <String, String>{};

  void _showUncategorised() => _openForMonth(
    TransactionsRoute.location(
      missingFields: const {TransactionField.category},
    ),
  );

  /// Opens [location] with the reviewed month as the shared period, so the
  /// page lands on the same month the check read.
  void _openForMonth(String location) {
    ref
        .read(selectedPeriodProvider.notifier)
        .select(_monthSelection(widget.month));
    context.go(location);
  }

  @override
  Widget build(BuildContext context) {
    final month = widget.month;
    final format = ref.watch(localeFormattingProvider);
    final currency = ref.watch(primaryCurrencyProvider).value?.symbol ?? '';
    final transactions = ref.watch(monthReviewTransactionsProvider(month));
    final accounts = ref.watch(ownedAccountsProvider);
    final rates = ref.watch(primaryRatesProvider);
    final budgetMetrics = ref.watch(
      budgetPeriodMetricsProvider(_monthSelection(month)),
    );
    final closedOn = ref.watch(
      monthReviewClosuresProvider,
    )[monthReviewKey(month)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonthReviewChecklist(
          month: month,
          format: format,
          currency: currency,
          review: monthReviewSummary(
            month: month,
            accounts: accounts,
            transactions: transactions,
            statementBalances: _entered,
            rates: rates,
            budgets: budgetMetrics.value == null
                ? null
                : budgetOutcome(budgetMetrics.value!.values),
          ),
          entered: _entered,
          onEnteredChanged: (id, text) => setState(() => _entered[id] = text),
          onShowUncategorised: _showUncategorised,
          onShowSpend: (spend) => _openForMonth(
            TransactionsRoute.location(
              accounts: [spend.transaction.destinationName],
            ),
          ),
          onShowBudgets: () => _openForMonth(BudgetsRoute.path),
          onShowNetWorth: () => _openForMonth(WealthRoute.path),
          closedOn: closedOn,
          onClose: () =>
              ref.read(monthReviewClosuresProvider.notifier).close(month),
          onReopen: () =>
              ref.read(monthReviewClosuresProvider.notifier).reopen(month),
        ),
        const SizedBox(height: 24),
        Text(
          context.l10n.reviewRecapTitle,
          style: context.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        MonthRecapCard(
          transactions: rates?.transactions(transactions) ?? transactions,
          month: month,
          currency: currency,
          format: format,
        ),
      ],
    );
  }
}
