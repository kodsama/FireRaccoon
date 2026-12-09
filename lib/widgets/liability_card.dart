import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../utils/fixed_rate.dart';
import '../utils/locale_formatting.dart';

/// One loan or card: what is owed, how much is paid back, and for a loan with
/// a known rate, a slider that shows what a little extra each month changes.
class LiabilityCard extends StatefulWidget {
  const LiabilityCard({
    super.key,
    required this.account,
    required this.format,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenTransactions,
    this.onReconcile,
    this.paidInFullMonths = 0,
    this.fixedRate,
    this.paymentSection,
    this.stats,
  });

  /// Whole-life borrowed and paid back. Null until loaded, which hides the
  /// progress rather than guessing it from the opening balance.
  final LiabilityStats? stats;

  /// The card's expected next payment, shown under the streak. Null where the
  /// account is not a credit card.
  final Widget? paymentSection;

  /// Null where the account cannot be balance-reconciled.
  final VoidCallback? onReconcile;

  /// Consecutive past months the card was paid in full. Zero hides the note.
  final int paidInFullMonths;

  /// When the loan's fixed rate ends and the rate to assume after it.
  final FixedRateTerms? fixedRate;

  final Account account;
  final LocaleFormatting format;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onOpenTransactions;

  @override
  State<LiabilityCard> createState() => _LiabilityCardState();
}

class _LiabilityCardState extends State<LiabilityCard> {
  double _extra = 0;

  Account get _a => widget.account;
  bool get _isCard => _a.liabilityType == 'creditCard' || _a.type == 'asset';
  double get _owed => _a.currentBalance.abs();

  String _money(double v) =>
      widget.format.formatMoney(v, _a.currencySymbol, decimalDigits: 0);

  // The slider range follows the size of the debt: ten steps of about 1%.
  double get _step {
    final raw = math.max(_owed / 100, 10);
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    return mag;
  }

  String _duration(int months) {
    final l10n = context.l10n;
    final years = months ~/ 12;
    final rest = months % 12;
    if (years == 0) return l10n.liabilityMonths(rest);
    if (rest == 0) return l10n.liabilityYears(years);
    return '${l10n.liabilityYears(years)} ${l10n.liabilityMonths(rest)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final progress = _isCard ? null : widget.stats?.progress;
    final showProgress = progress != null;
    final rate = (_a.interest ?? 0) > 0
        ? monthlyRate(_a.interest!, _a.interestPeriod)
        : null;
    // Firefly keeps a credit card's limit in virtual_balance.
    final limit = isCreditCardAccount(_a) ? _a.virtualBalance : null;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _isCard ? LucideIcons.creditCard : LucideIcons.landmark,
                  color: colors.iconFg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_a.name, style: textTheme.titleMedium),
                    if (!_a.active)
                      Text(
                        l10n.accountInactive,
                        style: TextStyle(color: colors.text3, fontSize: 14),
                      )
                    else if (rate != null)
                      Text(
                        l10n.liabilityInterestAbout(
                          '${widget.format.formatNumber(_a.interest!, decimalDigits: 1)}%',
                        ),
                        style: TextStyle(color: colors.text3, fontSize: 14),
                      ),
                  ],
                ),
              ),
              if (widget.onReconcile != null)
                IconButton(
                  tooltip: l10n.reconcile,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: widget.onReconcile,
                  icon: Icon(
                    LucideIcons.listChecks,
                    size: 18,
                    color: colors.text2,
                  ),
                ),
              IconButton(
                tooltip: l10n.editAccount,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: widget.onEdit,
                icon: Icon(LucideIcons.pencil, size: 18, color: colors.text2),
              ),
              IconButton(
                tooltip: l10n.delete,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: widget.onDelete,
                icon: Icon(
                  LucideIcons.trash2,
                  size: 18,
                  color: colors.moneyOutText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _Figure(label: l10n.liabilityOwe, value: _money(_owed)),
              if (limit != null && limit > 0)
                _Figure(
                  label: l10n.liabilityLimit,
                  value: _money(limit),
                  color: colors.text2,
                ),
              if (showProgress)
                _Figure(
                  label: l10n.liabilityPaidBack,
                  value: _money(widget.stats!.paidBack),
                  color: colors.moneyKeptText,
                ),
            ],
          ),
          if (showProgress) ...[
            const SizedBox(height: 16),
            _Progress(
              fraction: progress,
              label: l10n.liabilityPaidBackOf(
                // Rounded down so a loan never reads as further along than it is.
                (progress * 100).floor().toString(),
                _money(widget.stats!.borrowed),
              ),
            ),
          ],
          if (_isCard && widget.paidInFullMonths > 0) ...[
            const SizedBox(height: 16),
            _StreakPill(
              label: l10n.liabilityPaidInFullStreak(widget.paidInFullMonths),
            ),
          ],
          if (widget.paymentSection != null) ...[
            const SizedBox(height: 16),
            widget.paymentSection!,
          ],
          if (!_isCard && _owed > 0) ...[
            const SizedBox(height: 16),
            if (rate == null)
              Text(
                l10n.liabilityNoRate,
                style: TextStyle(color: colors.text2, fontSize: 14),
              )
            else ...[
              if (widget.fixedRate case final terms?
                  when !fixedRateEnded(clock.now(), terms.endsOn)) ...[
                _buildFixedRate(context, rate, terms),
                const SizedBox(height: 16),
              ],
              _buildPlanner(context, rate),
            ],
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: widget.onOpenTransactions,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 48),
                shape: const StadiumBorder(),
                side: BorderSide(color: colors.border, width: 1.5),
              ),
              child: Text(l10n.transactionsTitle),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFixedRate(
    BuildContext context,
    double rate,
    FixedRateTerms terms,
  ) {
    final colors = context.colors;
    final l10n = context.l10n;
    final payments = fixedRatePayments(
      owed: _owed,
      currentRate: rate,
      assumedYearlyPercent: terms.assumedRate,
    );
    final change = payments.change;
    final changeText = '${change < 0 ? '-' : '+'}${_money(change.abs())}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showFixedRateChip(clock.now(), terms.endsOn))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colors.moneyOutSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                l10n.liabilityFixedRateEnds(
                  widget.format.formatDayMonth(terms.endsOn),
                ),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.moneyOutText,
                ),
              ),
            ),
          ),
        Text(
          l10n.liabilityFixedRatePayment(
            _money(payments.now),
            '${widget.format.formatNumber(terms.assumedRate, decimalDigits: 1)}%',
            _money(payments.after),
            changeText,
          ),
          style: TextStyle(color: colors.text2, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildPlanner(BuildContext context, double rate) {
    final colors = context.colors;
    final l10n = context.l10n;
    final base = baselinePayment(_owed, rate);
    final plain = steadyPayoff(_owed, rate);
    final plan = payoff(_owed, rate, base + _extra);
    final step = _step;
    final labelStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: colors.text2,
    );
    final valueStyle = AppTypography.figure.copyWith(
      fontSize: 22,
      color: colors.text,
    );
    final now = clock.now();

    Widget stat(String label, String value, {Color? color}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        Text(value, style: valueStyle.copyWith(color: color)),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.pageBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.liabilityExtraTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '+${_money(_extra)}',
                style: AppTypography.figure.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          Slider(
            value: _extra,
            min: 0,
            max: step * 10,
            divisions: 10,
            label: _money(_extra),
            semanticFormatterCallback: _money,
            onChanged: (v) => setState(() => _extra = v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _money(0),
                style: TextStyle(fontSize: 13, color: colors.text3),
              ),
              Text(
                _money(step * 10),
                style: TextStyle(fontSize: 13, color: colors.text3),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.liabilityBaselineNote(_money(base)),
            style: TextStyle(fontSize: 13, color: colors.text3),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 20,
            runSpacing: 10,
            children: [
              stat(
                l10n.liabilityPaidOff,
                plan == null
                    ? l10n.liabilityNeverPaidOff
                    : widget.format.formatShortMonthYear(
                        DateTime(now.year, now.month + plan.months),
                      ),
              ),
              if (plan != null)
                stat(l10n.liabilityInterestLeft, _money(plan.interest)),
              if (plan != null && plain != null)
                stat(
                  l10n.liabilitySoonerBy,
                  _duration(plain.months - plan.months),
                  color: colors.moneyKeptText,
                ),
            ],
          ),
          if (plan != null) ...[
            const SizedBox(height: 16),
            Text(l10n.liabilityYearByYear, style: labelStyle),
            const SizedBox(height: 8),
            _YearBars(balances: plan.balances, firstYear: now.year),
          ],
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: colors.text2,
          ),
        ),
        Text(
          value,
          style: AppTypography.figure.copyWith(
            fontSize: 30,
            color: color ?? colors.text,
          ),
        ),
      ],
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: colors.moneyKeptSoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.check, size: 18, color: colors.moneyKeptText),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: colors.moneyKeptText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.fraction, required this.label});

  final double fraction;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: fraction.clamp(0, 1),
            minHeight: 16,
            backgroundColor: colors.track,
            color: colors.moneyKept,
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontSize: 14, color: colors.text2)),
      ],
    );
  }
}

class _YearBars extends StatelessWidget {
  const _YearBars({required this.balances, required this.firstYear});

  final List<double> balances;
  final int firstYear;

  static const _height = 120.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Keeps the chart readable on a 30 year loan: sample down to ten bars.
    final stride = (balances.length / 10).ceil();
    final shown = [
      for (var i = 0; i < balances.length; i += stride) (i, balances[i]),
    ];
    final top = balances.first;
    return SizedBox(
      height: _height + 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, b) in shown)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: math.max(3, _height * b / top),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                          bottom: Radius.circular(3),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${firstYear + i}',
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: TextStyle(fontSize: 11, color: colors.text2),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
