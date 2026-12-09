import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// Every active loan and card on one plan: how far a monthly budget gets the
/// debts, under highest-interest-first and smallest-balance-first.
class DebtFreePlanCard extends ConsumerStatefulWidget {
  const DebtFreePlanCard({
    super.key,
    required this.accounts,
    required this.format,
  });

  final List<Account> accounts;
  final LocaleFormatting format;

  @override
  ConsumerState<DebtFreePlanCard> createState() => _DebtFreePlanCardState();
}

class _DebtFreePlanCardState extends ConsumerState<DebtFreePlanCard> {
  /// Null while the budget is the suggested one.
  int? _budget;

  /// Bumped on reset so the field takes the suggested amount again.
  int _fieldRevision = 0;

  List<Account> get _open => [
    for (final a in widget.accounts)
      if (a.active && a.currentBalance.abs() > 0) a,
  ];

  static double _monthlyRate(Account a) =>
      (a.interest ?? 0) > 0 ? monthlyRate(a.interest!, a.interestPeriod) : 0;

  static DebtPlanDebt _planDebt(Account a, double usualPayment) {
    final balance = a.currentBalance.abs();
    final rate = _monthlyRate(a);
    return DebtPlanDebt(
      id: a.id,
      balance: balance,
      monthlyRate: rate,
      minimumPayment: minimumPaymentFor(
        usualPayment: usualPayment,
        balance: balance,
        monthlyRate: rate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open.isEmpty) return const SizedBox.shrink();

    final usual = {
      for (final a in open) a.id: ref.watch(usualMonthlyPaymentProvider(a.id)),
    };
    final colors = context.colors;
    if (usual.values.any((u) => !u.hasValue && !u.hasError)) {
      return _shell(child: const Center(child: CircularProgressIndicator()));
    }

    final debts = [for (final a in open) _planDebt(a, usual[a.id]?.value ?? 0)];
    final minimums = debts.fold(0.0, (sum, d) => sum + d.minimumPayment);
    final suggested = minimums.ceil();
    final budget = _budget ?? suggested;
    final avalanche = planDebtFree(
      debts: debts,
      budget: budget.toDouble(),
      strategy: DebtStrategy.avalanche,
    );
    final snowball = planDebtFree(
      debts: debts,
      budget: budget.toDouble(),
      strategy: DebtStrategy.snowball,
    );
    final unrated = [
      for (final a in open)
        if ((a.interest ?? 0) <= 0) a,
    ];
    // Without every rate the interest is unknown and both strategies tie, so
    // comparing them would only mislead.
    final single =
        unrated.isNotEmpty ||
        (avalanche.months == snowball.months &&
            avalanche.totalInterest == snowball.totalInterest);
    final recommended = single
        ? null
        : recommendedStrategy(avalanche: avalanche, snowball: snowball);
    final symbol = open.first.currencySymbol;
    final l10n = context.l10n;
    final textTheme = context.textTheme;

    return _shell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.debtFreeTitle, style: textTheme.titleMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: TextFormField(
                  key: ValueKey(_fieldRevision),
                  initialValue: '$suggested',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l10n.debtFreeBudgetLabel,
                    suffixText: symbol,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) =>
                      setState(() => _budget = int.tryParse(value) ?? 0),
                ),
              ),
              if (_budget != null)
                TextButton(
                  onPressed: () => setState(() {
                    _budget = null;
                    _fieldRevision++;
                  }),
                  child: Text(l10n.debtFreeBudgetReset),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.debtFreeBudgetHint(
              widget.format.formatMoney(
                suggested.toDouble(),
                symbol,
                decimalDigits: 0,
              ),
            ),
            style: TextStyle(fontSize: 13, color: colors.text3),
          ),
          if (budget < minimums) ...[
            const SizedBox(height: 8),
            Text(
              l10n.debtFreeBelowMinimums,
              style: TextStyle(fontSize: 14, color: colors.moneyOutText),
            ),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _StrategyTile(
                title: single ? null : l10n.debtFreeAvalanche,
                plan: avalanche,
                recommended: recommended == DebtStrategy.avalanche,
                interestKnown: unrated.isEmpty,
                format: widget.format,
                symbol: symbol,
              ),
              if (!single)
                _StrategyTile(
                  title: l10n.debtFreeSnowball,
                  plan: snowball,
                  recommended: recommended == DebtStrategy.snowball,
                  interestKnown: true,
                  format: widget.format,
                  symbol: symbol,
                ),
            ],
          ),
          if (unrated.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              l10n.debtFreeNeedsRate(unrated.map((a) => a.name).join(', ')),
              style: TextStyle(fontSize: 14, color: colors.moneyOutText),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            l10n.debtFreeDebtsTitle,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.text2,
            ),
          ),
          const SizedBox(height: 8),
          for (final a in open)
            _DebtRow(
              account: a,
              format: widget.format,
              avalanchePayoff: avalanche.payoffMonths[a.id],
              snowballPayoff: snowball.payoffMonths[a.id],
              compare: !single,
            ),
        ],
      ),
    );
  }

  Widget _shell({required Widget child}) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: child,
    );
  }
}

class _StrategyTile extends StatelessWidget {
  const _StrategyTile({
    required this.title,
    required this.plan,
    required this.recommended,
    required this.interestKnown,
    required this.format,
    required this.symbol,
  });

  final String? title;
  final DebtFreePlan plan;
  final bool recommended;
  final bool interestKnown;
  final LocaleFormatting format;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final now = clock.now();
    final months = plan.months;
    final interest = plan.totalInterest;
    final labelStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: colors.text2,
    );

    return SizedBox(
      width: 260,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.pageBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (recommended)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.moneyKeptSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.debtFreeRecommended,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.moneyKeptText,
                        ),
                      ),
                    ),
                ],
              ),
            if (title != null) const SizedBox(height: 12),
            Text(l10n.debtFreeBy, style: labelStyle),
            Text(
              months == null
                  ? l10n.liabilityNeverPaidOff
                  : format.formatShortMonthYear(
                      DateTime(now.year, now.month + months),
                    ),
              style: AppTypography.figure.copyWith(
                fontSize: 22,
                color: colors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.debtFreeInterest, style: labelStyle),
            Text(
              !interestKnown
                  ? l10n.debtFreeInterestUnknown
                  : interest == null
                  ? l10n.liabilityNeverPaidOff
                  : format.formatMoney(interest, symbol, decimalDigits: 0),
              style: AppTypography.figure.copyWith(
                fontSize: 22,
                color: colors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DebtRow extends StatelessWidget {
  const _DebtRow({
    required this.account,
    required this.format,
    required this.avalanchePayoff,
    required this.snowballPayoff,
    required this.compare,
  });

  final Account account;
  final LocaleFormatting format;
  final int? avalanchePayoff;
  final int? snowballPayoff;

  /// False when both strategies give the same result, so one date is shown.
  final bool compare;

  String _when(BuildContext context, int? month) {
    if (month == null) return context.l10n.liabilityNeverPaidOff;
    final now = clock.now();
    return format.formatShortMonthYear(DateTime(now.year, now.month + month));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final rate = account.interest;
    final hasRate = rate != null && rate > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  account.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                format.formatMoney(
                  account.currentBalance.abs(),
                  account.currencySymbol,
                  decimalDigits: 0,
                ),
                style: TextStyle(color: colors.text2),
              ),
            ],
          ),
          Text(
            hasRate
                ? '${format.formatNumber(rate, decimalDigits: 1)}%'
                : l10n.debtFreeAddRate,
            style: TextStyle(
              fontSize: 14,
              color: hasRate ? colors.text3 : colors.moneyOutText,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 16,
            children: [
              if (!compare)
                Text(
                  _when(context, avalanchePayoff),
                  style: TextStyle(fontSize: 14, color: colors.text2),
                )
              else ...[
                Text(
                  '${l10n.debtFreeAvalancheShort}: ${_when(context, avalanchePayoff)}',
                  style: TextStyle(fontSize: 14, color: colors.text2),
                ),
                Text(
                  '${l10n.debtFreeSnowballShort}: ${_when(context, snowballPayoff)}',
                  style: TextStyle(fontSize: 14, color: colors.text2),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
