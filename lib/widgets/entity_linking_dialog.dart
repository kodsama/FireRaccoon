import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/paginated_transactions_provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import 'confirmation_dialog.dart';
import 'rule_suggestion_card.dart';

enum EntityLinkingSourceType { payee, category, tag }

enum EntityLinkingTargetType { category, tag, budget }

extension EntityLinkingSourceTypeX on EntityLinkingSourceType {
  String label(AppLocalizations l10n) {
    switch (this) {
      case EntityLinkingSourceType.payee:
        return l10n.payee;
      case EntityLinkingSourceType.category:
        return l10n.category;
      case EntityLinkingSourceType.tag:
        return l10n.filterTag;
    }
  }
}

extension EntityLinkingTargetTypeX on EntityLinkingTargetType {
  String label(AppLocalizations l10n) {
    switch (this) {
      case EntityLinkingTargetType.category:
        return l10n.category;
      case EntityLinkingTargetType.tag:
        return l10n.filterTag;
      case EntityLinkingTargetType.budget:
        return l10n.budgetLabel;
    }
  }
}

void showEntityLinkingDialog({
  required BuildContext context,
  required WidgetRef ref,
  required EntityLinkingSourceType sourceType,
  required String sourceName,
}) {
  showDialog(
    context: context,
    builder: (ctx) =>
        _EntityLinkingDialog(sourceType: sourceType, sourceName: sourceName),
  );
}

class _EntityLinkingDialog extends ConsumerStatefulWidget {
  final EntityLinkingSourceType sourceType;
  final String sourceName;

  const _EntityLinkingDialog({
    required this.sourceType,
    required this.sourceName,
  });

  @override
  ConsumerState<_EntityLinkingDialog> createState() =>
      __EntityLinkingDialogState();
}

class __EntityLinkingDialogState extends ConsumerState<_EntityLinkingDialog> {
  EntityLinkingTargetType _targetType = EntityLinkingTargetType.category;
  String? _selectedTargetName;
  String? _selectedTargetId;
  bool _applyToRecurring = true;
  bool _isSaving = false;

  bool _matchesSource(Transaction tx) => tx.resolvedSplits().any(_legMatches);

  /// [tx] with [change] made to the legs that match. A split group is saved
  /// from its legs, so a change to the group alone never reaches Firefly.
  Transaction _changeMatching(
    Transaction tx,
    Transaction Function(Transaction leg) change,
  ) => tx.isSplitGroup
      ? tx.copyWith(
          splits: [
            for (final leg in tx.splits) _legMatches(leg) ? change(leg) : leg,
          ],
        )
      : change(tx);

  bool _legMatches(Transaction tx) {
    switch (widget.sourceType) {
      case EntityLinkingSourceType.payee:
        return tx.sourceName == widget.sourceName ||
            tx.destinationName == widget.sourceName;
      case EntityLinkingSourceType.category:
        return categoryGroupKey(tx.categoryName) ==
            categoryGroupKey(widget.sourceName);
      case EntityLinkingSourceType.tag:
        return tx.tags.contains(widget.sourceName);
    }
  }

  bool _matchesSourceRecurrence(Recurrence rec) =>
      rec.transactions.any(_lineMatches);

  bool _lineMatches(RecurrenceTransactionLine line) =>
      switch (widget.sourceType) {
        EntityLinkingSourceType.payee =>
          line.sourceName == widget.sourceName ||
              line.destinationName == widget.sourceName,
        EntityLinkingSourceType.category =>
          categoryGroupKey(line.categoryName) ==
              categoryGroupKey(widget.sourceName),
        EntityLinkingSourceType.tag => line.tags.contains(widget.sourceName),
      };

  /// [rec] with the target on the lines that match. Every line is sent, since
  /// Firefly deletes the ones an update leaves out.
  RecurrenceInput _linkedRecurrence(Recurrence rec, String targetName) {
    RecurrenceTransactionInput linked(RecurrenceTransactionLine line) {
      final kept = line.toInput();
      return RecurrenceTransactionInput(
        id: kept.id,
        description: kept.description,
        amount: kept.amount,
        currencyCode: kept.currencyCode,
        foreignAmount: kept.foreignAmount,
        foreignCurrencyCode: kept.foreignCurrencyCode,
        sourceId: kept.sourceId,
        destinationId: kept.destinationId,
        budgetId: _targetType == EntityLinkingTargetType.budget
            ? _selectedTargetId
            : kept.budgetId,
        categoryId: _targetType == EntityLinkingTargetType.category
            ? _selectedTargetId
            : kept.categoryId,
        billId: kept.billId,
        tags: _targetType == EntityLinkingTargetType.tag
            ? {...kept.tags, targetName}.toList()
            : kept.tags,
      );
    }

    final whole = rec.toInput();
    return RecurrenceInput(
      type: whole.type,
      title: whole.title,
      description: whole.description,
      firstDate: whole.firstDate,
      repeatUntil: whole.repeatUntil,
      nrOfRepetitions: whole.nrOfRepetitions,
      applyRules: whole.applyRules,
      active: whole.active,
      notes: whole.notes,
      repetitions: whole.repetitions,
      transactions: [
        for (final line in rec.transactions)
          _lineMatches(line) ? linked(line) : line.toInput(),
      ],
    );
  }

  Future<void> _applyLink(
    List<Transaction> impactedTxs,
    List<Recurrence> impactedRecs,
  ) async {
    final targetName = _selectedTargetName?.trim();
    if (targetName == null || targetName.isEmpty) return;

    final confirmed = await showConfirmationDialog(
      context: context,
      title: context.l10n.bulkLinkConfirmTitle,
      message: _applyToRecurring && impactedRecs.isNotEmpty
          ? context.l10n.bulkLinkConfirmBodyRecurring(
              impactedRecs.length,
              widget.sourceName,
              widget.sourceType.label(context.l10n),
              targetName,
              _targetType.label(context.l10n),
              impactedTxs.length,
            )
          : context.l10n.bulkLinkConfirmBody(
              widget.sourceName,
              widget.sourceType.label(context.l10n),
              targetName,
              _targetType.label(context.l10n),
              impactedTxs.length,
            ),
      confirmLabel: context.l10n.bulkLinkApplyAction,
    );

    if (confirmed != true) return;

    setState(() => _isSaving = true);
    // The dialog can be gone before Firefly has answered for every row.
    final container = ref.container;
    final service = ref.read(apiServiceProvider);
    if (service == null) {
      if (mounted) setState(() => _isSaving = false);
      return;
    }

    try {
      int txUpdatedCount = 0;
      final categoryChanges = <({Transaction previous, Transaction updated})>[];
      for (final tx in impactedTxs) {
        Transaction updated;
        switch (_targetType) {
          case EntityLinkingTargetType.category:
            updated = _changeMatching(
              tx,
              (leg) => leg.copyWith(
                categoryName: targetName,
                categoryId: _selectedTargetId,
              ),
            );
            break;
          case EntityLinkingTargetType.tag:
            updated = _changeMatching(
              tx,
              (leg) => leg.copyWith(tags: {...leg.tags, targetName}.toList()),
            );
            break;
          case EntityLinkingTargetType.budget:
            updated = _changeMatching(
              tx,
              (leg) => leg.copyWith(
                budgetName: targetName,
                budgetId: _selectedTargetId,
              ),
            );
            break;
        }
        await service.updateTransaction(updated);
        categoryChanges.add((previous: tx, updated: updated));
        txUpdatedCount++;
      }

      int recUpdatedCount = 0;
      if (_applyToRecurring) {
        for (final rec in impactedRecs) {
          await service.updateRecurrence(
            rec.id,
            _linkedRecurrence(rec, targetName),
            current: rec,
          );
          recUpdatedCount++;
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
        showInfoToast(
          context,
          recUpdatedCount > 0
              ? context.l10n.bulkLinkSuccessRecurring(
                  recUpdatedCount,
                  txUpdatedCount,
                )
              : context.l10n.bulkLinkSuccess(txUpdatedCount),
        );
        if (_targetType == EntityLinkingTargetType.category) {
          offerRuleSuggestion(context, ref, categoryChanges);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        reportError(context, context.l10n.failedToApplyLink(readableError(e)));
      }
    } finally {
      // The rows before one that failed were saved all the same.
      container.invalidate(transactionsProvider);
      container.invalidate(uncategorisedLedgerProvider);
      container.invalidate(paginatedTransactionsProvider);
      container.invalidate(counterpartyAccountsProvider);
      container.invalidate(payeesProvider);
      container.invalidate(categoriesProvider);
      container.invalidate(tagsProvider);
      container.invalidate(budgetsProvider);
      container.invalidate(recurrencesProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final transactionsAsync = ref.watch(transactionsProvider);
    final recurrencesAsync = ref.watch(recurrencesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final tagsAsync = ref.watch(tagsProvider);
    final budgetsAsync = ref.watch(budgetsProvider);

    final allTransactions = transactionsAsync.value ?? const <Transaction>[];
    final allRecurrences = recurrencesAsync.value ?? const <Recurrence>[];

    final matchingTransactions = allTransactions.where(_matchesSource).toList();
    final matchingRecurrences = allRecurrences
        .where(_matchesSourceRecurrence)
        .toList();

    return Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.accent.acc.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      LucideIcons.link2,
                      color: colors.accent.acc,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.linkEntityTitle(
                            widget.sourceName,
                            widget.sourceType.label(context.l10n),
                          ),
                          style: TextStyle(
                            fontFamily: AppTypography.headingFont,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: colors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.linkDialogHint,
                          style: TextStyle(color: colors.text3, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),

              // Target Type Selection
              Text(
                context.l10n.targetAttributeToAssign,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: colors.text2,
                ),
              ),
              SizedBox(height: 8),
              SegmentedButton<EntityLinkingTargetType>(
                segments: [
                  ButtonSegment(
                    value: EntityLinkingTargetType.category,
                    label: Text(context.l10n.category),
                    icon: Icon(LucideIcons.folder, size: 16),
                  ),
                  ButtonSegment(
                    value: EntityLinkingTargetType.tag,
                    label: Text(context.l10n.filterTag),
                    icon: Icon(LucideIcons.tag, size: 16),
                  ),
                  ButtonSegment(
                    value: EntityLinkingTargetType.budget,
                    label: Text(context.l10n.budgetLabel),
                    icon: Icon(LucideIcons.piggyBank, size: 16),
                  ),
                ],
                selected: {_targetType},
                onSelectionChanged: (selection) {
                  setState(() {
                    _targetType = selection.first;
                    _selectedTargetName = null;
                    _selectedTargetId = null;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? colors.accent.acc
                        : colors.surface,
                  ),
                  foregroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? Colors.white
                        : colors.text2,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Target Selection Dropdown
              Text(
                context.l10n.linkSelectTarget(_targetType.label(context.l10n)),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: colors.text2,
                ),
              ),
              const SizedBox(height: 8),
              if (_targetType == EntityLinkingTargetType.category)
                categoriesAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text(
                    context.l10n.failedToLoadCategories(readableError(e)),
                  ),
                  data: (categories) {
                    return DropdownButtonFormField<String>(
                      initialValue: _selectedTargetName,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border),
                        ),
                      ),
                      items: categories.map((c) {
                        return DropdownMenuItem(
                          value: c.name,
                          child: Text(c.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedTargetName = val;
                          _selectedTargetId = categories
                              .where((c) => c.name == val)
                              .firstOrNull
                              ?.id;
                        });
                      },
                      hint: Text(context.l10n.linkChooseCategory),
                    );
                  },
                )
              else if (_targetType == EntityLinkingTargetType.tag)
                tagsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) =>
                      Text(context.l10n.failedToLoadTags(readableError(e))),
                  data: (tags) {
                    return DropdownButtonFormField<String>(
                      initialValue: _selectedTargetName,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border),
                        ),
                      ),
                      items: tags.map((t) {
                        return DropdownMenuItem(
                          value: t.name,
                          child: Text('#${t.name}'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedTargetName = val;
                          _selectedTargetId = tags
                              .where((t) => t.name == val)
                              .firstOrNull
                              ?.id;
                        });
                      },
                      hint: Text(context.l10n.linkChooseTag),
                    );
                  },
                )
              else
                budgetsAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) =>
                      Text(context.l10n.failedToLoadBudgets(readableError(e))),
                  data: (budgets) {
                    return DropdownButtonFormField<String>(
                      initialValue: _selectedTargetName,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: colors.border),
                        ),
                      ),
                      items: budgets.map((b) {
                        return DropdownMenuItem(
                          value: b.name,
                          child: Text(b.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedTargetName = val;
                          _selectedTargetId = budgets
                              .where((b) => b.name == val)
                              .firstOrNull
                              ?.id;
                        });
                      },
                      hint: Text(context.l10n.linkChooseBudget),
                    );
                  },
                ),
              const SizedBox(height: 16),

              // Apply to recurring transactions toggle
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  context.l10n.linkApplyToRecurring,
                  style: TextStyle(fontSize: 14),
                ),
                value: _applyToRecurring,
                onChanged: (val) =>
                    setState(() => _applyToRecurring = val ?? true),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: colors.accent.acc,
              ),
              const SizedBox(height: 16),

              // Impact Analysis Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.accent.acc.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.accent.acc.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.info,
                          color: colors.accent.acc,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.l10n.linkImpactSummary,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: colors.accent.acc,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.linkMatchingTransactions,
                          style: TextStyle(fontSize: 13, color: colors.text2),
                        ),
                        Text(
                          '${matchingTransactions.length}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: colors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.linkMatchingRecurring,
                          style: TextStyle(fontSize: 13, color: colors.text2),
                        ),
                        Text(
                          _applyToRecurring
                              ? '${matchingRecurrences.length}'
                              : context.l10n.linkRecurringDisabled,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: colors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.linkTargetToAssign,
                          style: TextStyle(fontSize: 13, color: colors.text2),
                        ),
                        Text(
                          _selectedTargetName != null
                              ? '${_targetType.label(context.l10n)}: "$_selectedTargetName"'
                              : context.l10n.linkNotSelected,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: _selectedTargetName != null
                                ? colors.text
                                : colors.danger,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(context.l10n.cancel),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(LucideIcons.link2, size: 16),
                    label: Text(
                      _isSaving
                          ? context.l10n.linkApplyingAction
                          : context.l10n.linkApplyAction,
                    ),
                    onPressed:
                        (_isSaving ||
                            _selectedTargetName == null ||
                            _selectedTargetName!.trim().isEmpty)
                        ? null
                        : () => _applyLink(
                            matchingTransactions,
                            matchingRecurrences,
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.accent.acc,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
