import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../models/people_models.dart';
import '../providers/data_providers.dart';
import '../providers/household_split_providers.dart';
import '../providers/people_providers.dart';
import '../providers/undo_history_provider.dart';
import '../utils/app_feedback.dart';
import '../utils/household_split.dart';
import '../utils/locale_formatting.dart';
import '../widgets/transaction_entity_card.dart';

/// Shared costs between household members, shown under People settings.
class HouseholdSplitSection extends ConsumerStatefulWidget {
  const HouseholdSplitSection({super.key});

  @override
  ConsumerState<HouseholdSplitSection> createState() =>
      _HouseholdSplitSectionState();
}

class _HouseholdSplitSectionState extends ConsumerState<HouseholdSplitSection> {
  late DateTime _month = DateTime(clock.now().year, clock.now().month);

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final people = ref.watch(peopleProvider);
    final config = people.config;
    final canWrite = ref.watch(canWriteFinancialDataProvider);
    final format = ref.watch(localeFormattingProvider);
    final symbol =
        ref.watch(primaryCurrencyProvider).asData?.value.symbol ?? 'kr';
    String money(int kr) =>
        format.formatMoney(kr.toDouble(), symbol, decimalDigits: 0);

    final names = {for (final person in config.people) person.id: person.name};
    String nameOf(String id) => names[id] ?? '';

    final header = Row(
      children: [
        Expanded(
          child: Text(
            l10n.householdSplitTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IconButton(
          icon: const Icon(LucideIcons.slidersHorizontal, size: 16),
          tooltip: l10n.householdSplitSettings,
          onPressed: canWrite ? () => _editSplit(config.household) : null,
        ),
      ],
    );

    if (config.people.length < 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [header, Text(l10n.householdSplitNeedsTwo)],
      );
    }

    final reading = ref.watch(
      householdSplitProvider((year: _month.year, month: _month.month)),
    );
    final split = reading.value;
    if (split == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          if (reading.hasError)
            Text(readableError(reading.error!))
          else
            const LinearProgressIndicator(),
        ],
      );
    }
    final viewerId = people.loggedInPersonId;
    final mine = viewerId == null
        ? const <Transfer>[]
        : split.outstanding
              .where((t) => t.fromId == viewerId || t.toId == viewerId)
              .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        Text(l10n.householdSplitSubtitle),
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              icon: const Icon(LucideIcons.chevronLeft, size: 18),
              tooltip: l10n.householdSplitMonthPrevious,
              onPressed: () => _shiftMonth(-1),
            ),
            Expanded(
              child: Text(
                format.formatMonthYear(_month),
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              icon: const Icon(LucideIcons.chevronRight, size: 18),
              tooltip: l10n.householdSplitMonthNext,
              onPressed: () => _shiftMonth(1),
            ),
          ],
        ),
        for (final person in config.people)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              '${person.name}: ${l10n.householdSplitTotals(money(split.monthPaidKr[person.id] ?? 0), money(split.monthShareKr[person.id] ?? 0))}',
            ),
          ),
        const Divider(),
        if (split.monthExpenses.isEmpty)
          Text(l10n.householdSplitEmptyMonth)
        else
          for (final expense in split.monthExpenses)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(expense.description),
              subtitle: Text(
                expense.hasPayer
                    ? l10n.householdSplitPaidBy(
                        expense.paidBy.keys.map(nameOf).join(', '),
                      )
                    : l10n.householdSplitNoPayer,
              ),
              trailing: Text(money(expense.amountKr)),
            ),
        if (split.monthOtherCurrency > 0)
          Text(l10n.householdSplitOtherCurrency(split.monthOtherCurrency)),
        const Divider(),
        if (viewerId == null)
          const SizedBox.shrink()
        else if (split.outstanding.isEmpty)
          Text(l10n.householdSplitSettled)
        else
          for (final transfer in mine)
            _BalanceRow(
              text: transfer.fromId == viewerId
                  ? l10n.householdSplitYouOwe(
                      nameOf(transfer.toId),
                      money(transfer.amountKr),
                    )
                  : l10n.householdSplitOwesYou(
                      nameOf(transfer.fromId),
                      money(transfer.amountKr),
                    ),
              onSettle: canWrite
                  ? () => _settle(
                      transfer,
                      counterpart: nameOf(
                        transfer.fromId == viewerId
                            ? transfer.toId
                            : transfer.fromId,
                      ),
                      names: names,
                      money: money,
                    )
                  : null,
              settleLabel: l10n.householdSplitSettleUp,
            ),
      ],
    );
  }

  Future<void> _settle(
    Transfer transfer, {
    required String counterpart,
    required Map<String, String> names,
    required String Function(int kr) money,
  }) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.householdSplitSettleConfirmTitle(counterpart)),
        content: Text(
          l10n.householdSplitSettleConfirmBody(
            money(transfer.amountKr),
            names[transfer.fromId] ?? '',
            names[transfer.toId] ?? '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.householdSplitSettleUp),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final service = ref.read(apiServiceProvider);
    if (service == null) {
      showErrorToast(context, l10n.householdSplitSettleFailed);
      return;
    }
    try {
      final created = await recordSettlement(
        service: service,
        config: ref.read(peopleProvider).config,
        accounts: ref.read(accountsProvider).asData?.value ?? const [],
        transfer: transfer,
        description: l10n.householdSplitSettleUp,
      );
      if (!mounted) return;
      if (created == null) {
        showErrorToast(context, l10n.householdSplitNoSettleAccount);
        return;
      }
      final summary = l10n.householdSplitSettledSnack(money(transfer.amountKr));
      ref
          .read(undoHistoryProvider.notifier)
          .record(
            title: l10n.householdSplitSettleUp,
            details: summary,
            type: UndoActionType.transactionCreate,
            undoPayload: {'transactionId': created.id},
            redoPayload: transactionUndoPayload(created),
          );
      ref.invalidate(transactionsProvider);
      ref.invalidate(rangedTransactionsProvider);
      ref.invalidate(uncategorisedLedgerProvider);
      ref.invalidate(accountsProvider);
      showInfoToast(context, summary);
    } on Object catch (error, stackTrace) {
      if (!mounted) return;
      reportError(
        context,
        l10n.householdSplitSettleFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _editSplit(HouseholdSplitConfig current) async {
    final l10n = context.l10n;
    final people = ref.read(peopleProvider).config.people;
    final tagController = TextEditingController(text: current.sharedTag);
    final weightControllers = {
      for (final person in people)
        person.id: TextEditingController(
          text: _formatWeight(
            current.weights.isEmpty ? 1.0 : current.weights[person.id] ?? 0.0,
          ),
        ),
    };

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.householdSplitSettings),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: tagController,
                decoration: InputDecoration(
                  labelText: l10n.householdSplitTagLabel,
                ),
              ),
              const SizedBox(height: 12),
              Text(l10n.householdSplitRatioHint),
              for (final person in people)
                TextField(
                  controller: weightControllers[person.id],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.householdSplitRatioLabel(person.name),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );

    final weights = {
      for (final person in people)
        person.id:
            double.tryParse(
              weightControllers[person.id]!.text.trim().replaceAll(',', '.'),
            ) ??
            0,
    };
    final tag = tagController.text.trim();
    for (final controller in [tagController, ...weightControllers.values]) {
      controller.dispose();
    }

    if (saved != true || !mounted) return;
    if (!weights.values.any((w) => w > 0)) return;
    await ref
        .read(peopleProvider.notifier)
        .setHouseholdSplit(
          HouseholdSplitConfig(
            sharedTag: tag.isEmpty
                ? HouseholdSplitConfig.defaultSharedTag
                : tag,
            weights: normalizeHouseholdWeights(weights),
          ),
        );
  }

  static String _formatWeight(double weight) => weight == weight.roundToDouble()
      ? weight.toInt().toString()
      : weight.toString();
}

class _BalanceRow extends StatelessWidget {
  const _BalanceRow({
    required this.text,
    required this.onSettle,
    required this.settleLabel,
  });

  final String text;
  final VoidCallback? onSettle;
  final String settleLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text)),
        TextButton(onPressed: onSettle, child: Text(settleLabel)),
      ],
    );
  }
}
