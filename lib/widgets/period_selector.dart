import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/selected_period_provider.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// The periods the menu offers, in the order people reach for them.
const _menuPresets = [
  DashboardPeriod.thisMonth,
  DashboardPeriod.lastMonth,
  DashboardPeriod.thisQuarter,
  DashboardPeriod.lastQuarter,
  DashboardPeriod.thisYear,
  DashboardPeriod.lastYear,
  DashboardPeriod.thisWeek,
  DashboardPeriod.lastWeek,
  DashboardPeriod.last2Years,
  DashboardPeriod.last5Years,
  DashboardPeriod.last10Years,
  DashboardPeriod.all,
];

/// The menu entry that asks for dates rather than naming a preset.
enum _MenuAction { pickDates }

/// A preset in words. All time reads "All time", the wording the expense
/// screens already use for it.
String presetLabel(DashboardPeriod period, AppLocalizations l10n) =>
    period == DashboardPeriod.all
    ? l10n.expensePeriodAll
    : period.localizedLabel(l10n);

/// The selection in words. A custom range that is a whole month, quarter or
/// year reads as that unit, so stepping back once from this month says
/// "October 2026". Any other run of days reads as its dates.
String periodSelectionLabel(
  PeriodSelection selection,
  AppLocalizations l10n,
  LocaleFormatting format,
) => switch (selection) {
  PresetPeriod(:final period) => presetLabel(period, l10n),
  CustomPeriod(:final from, :final to, :final wholeUnit) => switch (wholeUnit) {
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
                for (final period in _menuPresets)
                  PopupMenuItem<Object>(
                    value: period,
                    child: _MenuRow(
                      label: presetLabel(period, l10n),
                      checked: selection == PeriodSelection.preset(period),
                    ),
                  ),
                const PopupMenuDivider(),
                PopupMenuItem<Object>(
                  value: _MenuAction.pickDates,
                  child: _MenuRow(
                    label: l10n.pickDates,
                    checked: selection is CustomPeriod,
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
