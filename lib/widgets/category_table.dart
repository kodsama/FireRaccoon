import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// What one category moved this month so far, and in a usual month.
class CategoryFlow {
  const CategoryFlow({
    this.spentMonth = 0,
    this.earnedMonth = 0,
    this.spentUsual = 0,
    this.earnedUsual = 0,
  });

  final double spentMonth;
  final double earnedMonth;
  final double spentUsual;
  final double earnedUsual;

  bool get hasSpending => spentMonth > 0 || spentUsual > 0;
  bool get hasIncome => earnedMonth > 0 || earnedUsual > 0;
}

/// Number of full months behind the usual-month average.
const kUsualMonths = 12;

/// Per category: the month containing [now] up to [now], and the average per
/// month over the [kUsualMonths] full months before it. Withdrawals count as
/// spent and deposits as earned; transfers move money between own accounts so
/// they count for neither.
Map<String, CategoryFlow> categoryFlowsFor(
  Iterable<Transaction> transactions,
  DateTime now,
) {
  final monthStart = DateTime(now.year, now.month);
  final usualStart = DateTime(now.year, now.month - kUsualMonths);
  final spentMonth = <String, double>{};
  final earnedMonth = <String, double>{};
  final spentPast = <String, double>{};
  final earnedPast = <String, double>{};

  void add(Map<String, double> into, String name, double amount) =>
      into.update(name, (v) => v + amount, ifAbsent: () => amount);

  for (final journal in transactions) {
    final inMonth =
        !journal.date.isBefore(monthStart) && !journal.date.isAfter(now);
    final inUsual =
        !journal.date.isBefore(usualStart) && journal.date.isBefore(monthStart);
    if (!inMonth && !inUsual) continue;
    for (final leg in journal.resolvedSplits()) {
      if (leg.categoryName.isEmpty) continue;
      final spent = leg.type == 'withdrawal';
      if (!spent && leg.type != 'deposit') continue;
      final target = switch ((spent, inMonth)) {
        (true, true) => spentMonth,
        (false, true) => earnedMonth,
        (true, false) => spentPast,
        (false, false) => earnedPast,
      };
      add(target, leg.categoryName, leg.amount);
    }
  }

  final names = {
    ...spentMonth.keys,
    ...earnedMonth.keys,
    ...spentPast.keys,
    ...earnedPast.keys,
  };
  return {
    for (final name in names)
      name: CategoryFlow(
        spentMonth: spentMonth[name] ?? 0,
        earnedMonth: earnedMonth[name] ?? 0,
        spentUsual: (spentPast[name] ?? 0) / kUsualMonths,
        earnedUsual: (earnedPast[name] ?? 0) / kUsualMonths,
      ),
  };
}

/// Per category, the monthly amount of the budget its spending is most often
/// booked against. Firefly keeps no category-to-budget field, so the link is
/// read off the withdrawal legs that name both. Only monthly budgets are
/// shown: any other period would need a conversion to a month that the
/// row does not state.
Map<String, double> categoryMonthlyBudgetsFor(
  Iterable<Transaction> transactions,
  Iterable<Budget> budgets,
) {
  final legsByCategory = <String, Map<String, int>>{};
  for (final journal in transactions) {
    for (final leg in journal.resolvedSplits()) {
      final budgetId = leg.budgetId;
      if (leg.type != 'withdrawal' || leg.categoryName.isEmpty) continue;
      if (budgetId == null || budgetId.isEmpty) continue;
      legsByCategory
          .putIfAbsent(leg.categoryName, () => {})
          .update(budgetId, (n) => n + 1, ifAbsent: () => 1);
    }
  }

  final byId = {for (final budget in budgets) budget.id: budget};
  final monthly = <String, double>{};
  legsByCategory.forEach((category, counts) {
    final budgetId = counts.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
    final budget = byId[budgetId];
    if (budget == null) return;
    if (budget.autoBudgetPeriod != AutoBudgetPeriod.monthly) return;
    if (budget.autoBudgetAmount <= 0) return;
    monthly[category] = budget.autoBudgetAmount;
  });
  return monthly;
}

/// Transactions that spend or earn money but name no category.
int uncategorisedCount(Iterable<Transaction> transactions) => transactions
    .where(
      (t) =>
          (t.type == 'withdrawal' || t.type == 'deposit') &&
          hasMissingFields(t, fields: const {TransactionField.category}),
    )
    .length;

/// Categories split into Money out and Money in, each row showing this
/// month so far and the usual month, with the row's own actions at the end.
class CategoryTable extends StatelessWidget {
  const CategoryTable({
    super.key,
    required this.categories,
    required this.flows,
    required this.monthlyBudgets,
    required this.currencySymbol,
    required this.format,
    required this.onOpen,
    required this.actionsFor,
  });

  final List<Category> categories;
  final Map<String, CategoryFlow> flows;

  /// From [categoryMonthlyBudgetsFor]. Only Money out rows draw a budget line.
  final Map<String, double> monthlyBudgets;
  final String currencySymbol;
  final LocaleFormatting format;
  final void Function(Category category) onOpen;
  final Widget Function(Category category) actionsFor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    CategoryFlow flowOf(Category c) => flows[c.name] ?? const CategoryFlow();
    String? budgetLine(Category c, bool show) {
      final monthly = show ? monthlyBudgets[c.name] : null;
      if (monthly == null) return null;
      return l10n.categoriesBudgetMonthly(
        format.formatMoney(monthly, currencySymbol, decimalDigits: 0),
      );
    }

    // A category with no history yet sits under Money out, where new ones
    // are most often created.
    final incomeOnly = [
      for (final c in categories)
        if (flowOf(c).hasIncome && !flowOf(c).hasSpending) c,
    ];
    final bothSides = [
      for (final c in categories)
        if (flowOf(c).hasIncome && flowOf(c).hasSpending) c,
    ];
    final out = [
      for (final c in categories)
        if (!incomeOnly.contains(c)) c,
    ]..sort((a, b) => flowOf(b).spentMonth.compareTo(flowOf(a).spentMonth));
    final inn = [...incomeOnly, ...bothSides]
      ..sort((a, b) => flowOf(b).earnedMonth.compareTo(flowOf(a).earnedMonth));

    Widget section(
      String title,
      Color color,
      IconData icon,
      List<Category> rows,
      double Function(CategoryFlow) month,
      double Function(CategoryFlow) usual,
      Color amountColor, {
      bool showBudgets = false,
    }) {
      if (rows.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          for (final category in rows)
            _CategoryRow(
              key: ValueKey('$title-${category.id}'),
              category: category,
              month: month(flowOf(category)),
              usual: usual(flowOf(category)),
              amountColor: amountColor,
              money: (v) =>
                  format.formatMoney(v, currencySymbol, decimalDigits: 0),
              usualLabel: l10n.categoriesUsual,
              budgetLine: budgetLine(category, showBudgets),
              onOpen: () => onOpen(category),
              actions: actionsFor(category),
            ),
        ],
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          section(
            l10n.categoriesMoneyOut,
            colors.moneyOutText,
            LucideIcons.arrowUpRight,
            out,
            (f) => f.spentMonth,
            (f) => f.spentUsual,
            colors.moneyOutText,
            showBudgets: true,
          ),
          section(
            l10n.categoriesMoneyIn,
            colors.moneyInText,
            LucideIcons.arrowDownLeft,
            inn,
            (f) => f.earnedMonth,
            (f) => f.earnedUsual,
            colors.moneyInText,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// The nudge above the table when transactions still lack a category.
class UncategorisedBanner extends StatelessWidget {
  const UncategorisedBanner({
    super.key,
    required this.count,
    required this.onSort,
  });

  final int count;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Material(
      color: colors.warningSoft,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSort,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.warning, width: 1.5),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.triangleAlert, size: 22, color: colors.text),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  l10n.categoriesNeedCategory(count),
                  style: TextStyle(
                    color: colors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.categoriesSortIt,
                style: TextStyle(
                  color: colors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18, color: colors.text),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.category,
    required this.month,
    required this.usual,
    required this.amountColor,
    required this.money,
    required this.usualLabel,
    required this.budgetLine,
    required this.onOpen,
    required this.actions,
  });

  final Category category;
  final double month;
  final double usual;
  final Color amountColor;
  final String Function(double) money;
  final String Function(String amount) usualLabel;
  final String? budgetLine;
  final VoidCallback onOpen;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onOpen,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.divider)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(LucideIcons.folder, color: colors.iconFg, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    category.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: colors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (budgetLine case final line?)
                    Row(
                      children: [
                        Icon(LucideIcons.target, size: 14, color: colors.text2),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            line,
                            style: TextStyle(color: colors.text2, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  money(month),
                  style: TextStyle(
                    color: month == 0 ? colors.text3 : amountColor,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  usualLabel(money(usual)),
                  style: TextStyle(color: colors.text2, fontSize: 13),
                ),
              ],
            ),
            actions,
          ],
        ),
      ),
    );
  }
}
