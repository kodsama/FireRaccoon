import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

int _daysIn(int year, int month) => DateTime(year, month + 1, 0).day;

/// Months between two payments, or null for a weekly bill.
int? _monthStep(Bill bill) {
  final base = switch (bill.repeatFrequency) {
    BillRepeatFrequency.weekly => null,
    BillRepeatFrequency.monthly => 1,
    BillRepeatFrequency.quarterly => 3,
    BillRepeatFrequency.halfYear => 6,
    BillRepeatFrequency.yearly => 12,
  };
  return base == null ? null : base * (bill.skip + 1);
}

/// What the bill costs per month once its cycle is spread out evenly.
double monthlyEquivalent(Bill bill) {
  final step = _monthStep(bill);
  if (step == null) return bill.amountAvg * 52 / 12 / (bill.skip + 1);
  return bill.amountAvg / step;
}

/// Days of [month] on which [bill] is due.
List<int> paymentDaysIn(Bill bill, int year, int month) {
  final start = _day(bill.date);
  final end = bill.endDate == null ? null : _day(bill.endDate!);
  bool inRange(DateTime d) =>
      !d.isBefore(start) && (end == null || !d.isAfter(end));

  final step = _monthStep(bill);
  if (step != null) {
    final diff = (year - start.year) * 12 + month - start.month;
    if (diff < 0 || diff % step != 0) return const [];
    final last = _daysIn(year, month);
    final day = start.day < last ? start.day : last;
    return inRange(DateTime(year, month, day)) ? [day] : const [];
  }

  final stepDays = 7 * (bill.skip + 1);
  final first = DateTime(year, month);
  var d = start;
  if (first.isAfter(start)) {
    final gap = first.difference(start).inDays;
    d = start.add(Duration(days: (gap / stepDays).ceil() * stepDays));
  }
  final days = <int>[];
  while (d.month == month && d.year == year) {
    if (inRange(d)) days.add(d.day);
    d = d.add(Duration(days: stepDays));
  }
  return days;
}

/// The soonest payment on or after [from], looking two years ahead.
({Bill bill, DateTime date})? nextPayment(List<Bill> bills, DateTime from) {
  final today = _day(from);
  ({Bill bill, DateTime date})? best;
  for (final bill in bills) {
    for (var i = 0; i < 25; i++) {
      final month = DateTime(today.year, today.month + i);
      final hit = paymentDaysIn(bill, month.year, month.month)
          .map((d) => DateTime(month.year, month.month, d))
          .where((d) => !d.isBefore(today))
          .firstOrNull;
      if (hit == null) continue;
      if (best == null || hit.isBefore(best.date)) {
        best = (bill: bill, date: hit);
      }
      break;
    }
  }
  return best;
}

/// Monthly and yearly cost, the next payment and a day-by-day calendar of the
/// current month for the active subscriptions.
class SubscriptionSummary extends StatelessWidget {
  const SubscriptionSummary({
    super.key,
    required this.bills,
    required this.format,
    required this.now,
    this.rates,
  });

  final List<Bill> bills;

  /// Adds up subscriptions charged in different currencies in the primary one.
  final PrimaryRates? rates;
  final LocaleFormatting format;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final active = bills.where((b) => b.active).toList();
    if (active.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final l10n = context.l10n;
    final rates = this.rates;
    final shared = {for (final b in active) b.currencyCode}.length == 1;
    final symbol = shared || rates == null
        ? active.first.currencySymbol
        : rates.primary.symbol;
    final monthly = active.fold<double>(0, (sum, bill) {
      final cost = monthlyEquivalent(bill);
      if (shared || rates == null) return sum + cost;
      return sum + (rates.inPrimary(cost, bill.currencyCode) ?? 0);
    });
    String money(double v) => format.formatMoney(v, symbol, decimalDigits: 0);
    final next = nextPayment(active, now);

    final tiles = [
      _Tile(
        icon: LucideIcons.calendarDays,
        color: colors.moneyOutText,
        label: l10n.subscriptionsEveryMonth,
        value: money(monthly),
        note: l10n.subscriptionsActiveCount(active.length),
      ),
      _Tile(
        icon: LucideIcons.calendarRange,
        color: colors.moneyOutText,
        label: l10n.subscriptionsEveryYear,
        value: money(monthly * 12),
      ),
      _Tile(
        icon: LucideIcons.clock,
        color: colors.moneyKeptText,
        label: l10n.nextPayment,
        value: next == null ? '-' : format.formatDayMonth(next.date),
        note: next?.bill.name,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth >= 720) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < tiles.length; i++) ...[
                      if (i > 0) const SizedBox(width: 16),
                      Expanded(child: tiles[i]),
                    ],
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (var i = 0; i < tiles.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  tiles[i],
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _MonthCalendar(bills: active, format: format, now: now),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.note,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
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
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: colors.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (note != null)
            Text(
              note!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: colors.text3),
            ),
        ],
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.bills,
    required this.format,
    required this.now,
  });

  final List<Bill> bills;
  final LocaleFormatting format;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final count = _daysIn(now.year, now.month);
    final byDay = <int, List<Bill>>{};
    for (final b in bills) {
      for (final d in paymentDaysIn(b, now.year, now.month)) {
        byDay.putIfAbsent(d, () => []).add(b);
      }
    }

    Widget cell(int day) {
      final due = byDay[day];
      final label = due == null
          ? '$day'
          : '$day: ${due.map((b) => b.name).join(', ')}';
      return Tooltip(
        message: label,
        child: Semantics(
          label: label,
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: due == null ? null : colors.moneyOutSoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: day == now.day ? colors.accent.acc : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: due == null ? FontWeight.w400 : FontWeight.w700,
                    color: colors.text2,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  key: due == null ? null : ValueKey('subs-dot-$day'),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: due == null ? Colors.transparent : colors.moneyOut,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.subscriptionsCalendarTitle(format.formatMonth(now)),
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              // One row of 31 reads as a timeline on desktop; on a phone the
              // cells would be too thin to read, so they wrap by week.
              final columns = c.maxWidth >= 720 ? 31 : 7;
              const gap = 4.0;
              final width = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var d = 1; d <= count; d++)
                    SizedBox(width: width.floorToDouble(), child: cell(d)),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colors.moneyOut,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                l10n.subscriptionsCalendarLegend,
                style: TextStyle(fontSize: 14, color: colors.text2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
