import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/payday_provider.dart';
import '../providers/selected_period_provider.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// The lengths the menu offers. A current length is the week, month, quarter or
/// year being lived in, and the arrows step by it. The multi-year spans step by
/// their own length.
const _menuLengths = [
  DashboardPeriod.thisWeek,
  DashboardPeriod.thisMonth,
  DashboardPeriod.thisQuarter,
  DashboardPeriod.thisYear,
  DashboardPeriod.last2Years,
  DashboardPeriod.last5Years,
  DashboardPeriod.last10Years,
  DashboardPeriod.all,
];

/// The menu entry that asks for dates rather than naming a length.
enum _MenuAction { payCycle, pickDates }

/// A preset in words. All time reads "All time", the wording the expense
/// screens already use for it.
String presetLabel(DashboardPeriod period, AppLocalizations l10n) =>
    period == DashboardPeriod.all
    ? l10n.expensePeriodAll
    : period.localizedLabel(l10n);

/// A length in the menu. The current ones read as their unit alone, since the
/// label shows which week, month, quarter or year is on screen.
String lengthLabel(DashboardPeriod period, AppLocalizations l10n) =>
    switch (period) {
      DashboardPeriod.thisWeek => l10n.periodLengthWeek,
      DashboardPeriod.thisMonth => l10n.periodLengthMonth,
      DashboardPeriod.thisQuarter => l10n.periodLengthQuarter,
      DashboardPeriod.thisYear => l10n.periodLengthYear,
      _ => presetLabel(period, l10n),
    };

/// The selection in words, as the period it covers today. The current week,
/// month, quarter and year read as their dates, so they keep saying which
/// period is on screen. A custom range that is a whole week, month, quarter or
/// year reads the same way, so stepping back once from this month says
/// "October 2026". Any other run of days reads as its dates.
String periodSelectionLabel(
  PeriodSelection selection,
  AppLocalizations l10n,
  LocaleFormatting format,
) {
  final now = clock.now();
  return switch (selection) {
    PresetPeriod(:final period) => switch (period) {
      DashboardPeriod.thisWeek => _weekLabel(
        l10n,
        DateTime(now.year, now.month, now.day - (now.weekday - 1)),
      ),
      DashboardPeriod.thisMonth => format.formatMonthYear(now),
      DashboardPeriod.thisQuarter => l10n.statsQuarterLabel(
        (now.month - 1) ~/ 3 + 1,
        now.year,
      ),
      DashboardPeriod.thisYear => '${now.year}',
      _ => presetLabel(period, l10n),
    },
    PayCyclePeriod() => _payCycleLabel(selection, l10n, format, now),
    CustomPeriod custom when custom.isWholeWeek => _weekLabel(
      l10n,
      custom.from,
    ),
    CustomPeriod(:final from, :final to, :final wholeUnit) =>
      switch (wholeUnit) {
        CalendarUnit.month => format.formatMonthYear(from),
        CalendarUnit.quarter => l10n.statsQuarterLabel(
          (from.month - 1) ~/ 3 + 1,
          from.year,
        ),
        CalendarUnit.year => '${from.year}',
        null => format.formatDateRange(
          from,
          to,
          ellipsis: l10n.dateEllipsis,
          separator: l10n.dateRangeSeparator,
        ),
      },
  };
}

/// The days of a pay cycle without a year, since a cycle is always about a
/// month long: the first and last day, as in "25 Nov – 24 Dec".
String _payCycleLabel(
  PayCyclePeriod cycle,
  AppLocalizations l10n,
  LocaleFormatting format,
  DateTime now,
) {
  final bounds = cycle.range(reference: now);
  final last = DateTime(
    bounds.end!.year,
    bounds.end!.month,
    bounds.end!.day - 1,
  );
  return '${format.formatDayMonth(bounds.start!)} '
      '${l10n.dateRangeSeparator} ${format.formatDayMonth(last)}';
}

/// The ISO week number of the week starting on [monday]. The week belongs to
/// the year of its Thursday, so a week that starts in late December can be week
/// 1 of the next year.
String _weekLabel(AppLocalizations l10n, DateTime monday) {
  final thursday = DateTime(monday.year, monday.month, monday.day + 3);
  final dayOfYear = DateTime.utc(
    thursday.year,
    thursday.month,
    thursday.day,
  ).difference(DateTime.utc(thursday.year)).inDays;
  return l10n.periodWeekLabel(dayOfYear ~/ 7 + 1, thursday.year);
}

/// The one period picker, placed wherever a view depends on dates. The arrows
/// step to the neighbouring period and the label opens the menu.
class PeriodSelector extends ConsumerWidget {
  const PeriodSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(selectedPeriodProvider);
    final notifier = ref.read(selectedPeriodProvider.notifier);
    final l10n = context.l10n;
    final canStep = selection.canStep;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.colors.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _arrow(
            icon: LucideIcons.chevronLeft,
            tooltip: l10n.periodPrevious,
            onPressed: canStep ? () => notifier.step(-1) : null,
          ),
          // Flexible gives the label the room left after the arrows, so a long
          // date range ellipsizes instead of overflowing a phone-width pill.
          Flexible(
            child: PopupMenuButton<Object>(
              tooltip: l10n.periodChoose,
              onSelected: (choice) => _choose(context, ref, selection, choice),
              itemBuilder: (context) => [
                for (final period in _menuLengths)
                  PopupMenuItem<Object>(
                    value: period,
                    child: _MenuRow(
                      label: lengthLabel(period, l10n),
                      checked: selection.length == period,
                    ),
                  ),
                const PopupMenuDivider(),
                PopupMenuItem<Object>(
                  value: _MenuAction.payCycle,
                  child: _MenuRow(
                    label: l10n.periodLengthPayCycle,
                    checked: selection is PayCyclePeriod,
                  ),
                ),
                PopupMenuItem<Object>(
                  value: _MenuAction.pickDates,
                  child: _MenuRow(
                    label: l10n.pickDates,
                    checked:
                        selection is CustomPeriod && selection.length == null,
                  ),
                ),
              ],
              child: _PeriodLabel(
                text: periodSelectionLabel(selection, l10n, context.format),
              ),
            ),
          ),
          _arrow(
            icon: LucideIcons.chevronRight,
            tooltip: l10n.periodNext,
            onPressed: canStep ? () => notifier.step(1) : null,
          ),
        ],
      ),
    );
  }

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    PeriodSelection current,
    Object choice,
  ) async {
    final notifier = ref.read(selectedPeriodProvider.notifier);
    if (choice is DashboardPeriod) {
      await notifier.select(PeriodSelection.preset(choice));
      return;
    }

    if (choice == _MenuAction.payCycle) {
      await notifier.select(PeriodSelection.payCycle(ref.read(paydayProvider)));
      return;
    }

    final picked = await showDateRangePicker(
      context: context,
      firstDate: kFireflyLedgerStart,
      lastDate: kFireflyLedgerEnd,
      initialDateRange: _initialPickerRange(current, clock.now()),
    );
    if (!context.mounted || picked == null) return;
    await notifier.select(
      PeriodSelection.custom(from: picked.start, to: picked.end),
    );
  }

  static Widget _arrow({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );
  }
}

/// The range the picker opens on: the selection's own days, so the user sees
/// what they are changing. All time has no start to show, so the picker opens
/// on its default instead.
DateTimeRange? _initialPickerRange(PeriodSelection selection, DateTime now) {
  final bounds = selection.range(reference: now);
  final start = bounds.start;
  final end = bounds.end;
  if (start == null || end == null) return null;
  return DateTimeRange(
    start: start,
    end: DateTime(end.year, end.month, end.day - 1),
  );
}

class _PeriodLabel extends StatelessWidget {
  const _PeriodLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(LucideIcons.chevronDown, size: 16, color: colors.text2),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.label, required this.checked});

  final String label;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: checked ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        if (checked)
          Icon(
            LucideIcons.check,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
      ],
    );
  }
}
