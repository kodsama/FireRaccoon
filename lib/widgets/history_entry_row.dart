import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/undo_history_provider.dart' as undo;
import '../theme/app_theme.dart';

IconData historyTypeIcon(undo.UndoActionType type) {
  return switch (type) {
    undo.UndoActionType.themeMode ||
    undo.UndoActionType.themePalette ||
    undo.UndoActionType.themeAccent ||
    undo.UndoActionType.themeFunMode => LucideIcons.palette,
    undo.UndoActionType.locale => LucideIcons.languages,
    undo.UndoActionType.viewMode ||
    undo.UndoActionType.transactionPageSize ||
    undo.UndoActionType.prognosisHorizon ||
    undo.UndoActionType.prognosisInclusion ||
    undo.UndoActionType.prognosisMarginPercent => LucideIcons.slidersHorizontal,
    undo.UndoActionType.accountCreate ||
    undo.UndoActionType.accountUpdate ||
    undo.UndoActionType.accountDelete => LucideIcons.wallet,
    undo.UndoActionType.budgetCreate ||
    undo.UndoActionType.budgetUpdate ||
    undo.UndoActionType.budgetDelete => LucideIcons.target,
    undo.UndoActionType.transactionCreate ||
    undo.UndoActionType.transactionUpdate ||
    undo.UndoActionType.transactionDelete => LucideIcons.arrowLeftRight,
    undo.UndoActionType.billCreate ||
    undo.UndoActionType.billUpdate ||
    undo.UndoActionType.billDelete ||
    undo.UndoActionType.recurrenceCreate ||
    undo.UndoActionType.recurrenceUpdate ||
    undo.UndoActionType.recurrenceDelete => LucideIcons.repeat,
    undo.UndoActionType.piggyBankCreate ||
    undo.UndoActionType.piggyBankUpdate ||
    undo.UndoActionType.piggyBankDelete => LucideIcons.piggyBank,
    undo.UndoActionType.liabilityCreate => LucideIcons.creditCard,
  };
}

/// One change on the timeline. An undone entry is struck through and dimmed,
/// so the line between what stands and what Redo would bring back reads at a
/// glance.
class HistoryEntryRow extends StatelessWidget {
  const HistoryEntryRow({
    super.key,
    required this.entry,
    required this.time,
    required this.undone,
    required this.latest,
    required this.current,
    required this.onTap,
  });

  final undo.UndoEntry entry;
  final String time;
  final bool undone;
  final bool latest;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final destructive = entry.type.name.endsWith('Delete');
    final stateLabel = undone
        ? l10n.historyStateUndone
        : latest
        ? l10n.historyStateLatest
        : null;
    final stateColor = undone ? colors.warning : colors.accent.strong;

    final timeBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          time,
          style: TextStyle(
            color: colors.text2,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        if (stateLabel != null)
          Text(
            stateLabel,
            style: TextStyle(
              color: stateColor,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
      ],
    );
    // The full timestamp is too wide beside the text on a phone, so it drops
    // under the details there.
    final stacked = MediaQuery.sizeOf(context).width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (current)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Divider(
                    height: 2.5,
                    thickness: 2.5,
                    color: colors.accent.strong,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    l10n.historyYouAreHere,
                    style: TextStyle(
                      color: colors.accent.strong,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    height: 2.5,
                    thickness: 2.5,
                    color: colors.accent.strong,
                  ),
                ),
              ],
            ),
          ),
        InkWell(
          onTap: onTap,
          child: Opacity(
            opacity: undone ? 0.55 : 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.divider)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: destructive ? colors.dangerSoft : colors.iconBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      historyTypeIcon(entry.type),
                      size: 20,
                      color: destructive ? colors.danger : colors.iconFg,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.type.localizedLabel(l10n),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: undone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        Text(
                          entry.details,
                          style: TextStyle(color: colors.text2, fontSize: 14),
                        ),
                        if (stacked) ...[
                          const SizedBox(height: 2),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              Text(
                                time,
                                style: TextStyle(
                                  color: colors.text3,
                                  fontSize: 12,
                                ),
                              ),
                              if (stateLabel != null)
                                Text(
                                  stateLabel,
                                  style: TextStyle(
                                    color: stateColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!stacked) ...[const SizedBox(width: 14), timeBlock],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
