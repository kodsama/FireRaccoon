import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../providers/main_accounts_provider.dart';
import '../providers/people_providers.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// Names a scenario and lists its changes. Pops the finished scenario.
class LongTermScenarioEditor extends ConsumerStatefulWidget {
  final String id;
  final LongTermScenario? initial;

  const LongTermScenarioEditor({super.key, required this.id, this.initial});

  @override
  ConsumerState<LongTermScenarioEditor> createState() =>
      _LongTermScenarioEditorState();
}

class _LongTermScenarioEditorState
    extends ConsumerState<LongTermScenarioEditor> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final List<ScenarioChange> _changes = [...?widget.initial?.changes];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _addChange() async {
    final change = await showDialog<ScenarioChange>(
      context: context,
      builder: (_) => const _ScenarioChangeForm(),
    );
    if (change == null) return;
    setState(() => _changes.add(change));
  }

  void _save() {
    Navigator.of(context).pop(
      LongTermScenario(
        id: widget.id,
        name: _name.text.trim(),
        changes: List.unmodifiable(_changes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final canSave = _name.text.trim().isNotEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.initial == null
                    ? l10n.scenarioNewTitle
                    : l10n.scenarioEditTitle,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _name,
                autofocus: widget.initial == null,
                decoration: InputDecoration(labelText: l10n.name),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.scenarioChangesTitle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              if (_changes.isEmpty)
                Text(
                  l10n.scenarioNoChanges,
                  style: TextStyle(fontSize: 14, color: colors.text2),
                ),
              for (var i = 0; i < _changes.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_titleOf(l10n, _changes[i])),
                  subtitle: Text(_detailOf(l10n, _changes[i])),
                  trailing: IconButton(
                    tooltip: l10n.delete,
                    onPressed: () => setState(() => _changes.removeAt(i)),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _addChange,
                icon: const Icon(LucideIcons.plus, size: 18),
                label: Text(l10n.scenarioAddChange),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: canSave ? _save : null,
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _titleOf(AppLocalizations l10n, ScenarioChange change) =>
      switch (change) {
        RecurringChange(kind: RecurringKind.income) => l10n.changeIncome,
        RecurringChange() => l10n.changeSpending,
        OneOffChange() => l10n.changeOneOff,
        NewLoanChange() => l10n.changeNewLoan,
        LoanRateChange() => l10n.changeLoanRate,
      };

  String _detailOf(AppLocalizations l10n, ScenarioChange change) {
    final format = ref.read(localeFormattingProvider);
    final currency = _currencyOf(ref);
    String money(double value) =>
        format.formatMoney(value, currency, decimalDigits: 0);
    String day(DateTime value) => format.formatIsoDate(value);
    return switch (change) {
      RecurringChange(:final from, :final amountPerMonth, :final months) =>
        months == null
            ? l10n.changeRecurringDetail(money(amountPerMonth), day(from))
            : l10n.changeRecurringDetailFor(
                money(amountPerMonth),
                day(from),
                '$months',
              ),
      OneOffChange(:final date, :final amount) => l10n.changeOneOffDetail(
        money(amount),
        day(date),
      ),
      NewLoanChange(
        :final start,
        :final principal,
        :final annualRatePercent,
        :final termMonths,
      ) =>
        l10n.changeNewLoanDetail(
          money(principal),
          _percent(annualRatePercent),
          '$termMonths',
          day(start),
        ),
      LoanRateChange(:final accountId, :final from, :final annualRatePercent) =>
        l10n.changeLoanRateDetail(
          _loanName(accountId),
          _percent(annualRatePercent),
          day(from),
        ),
    };
  }

  String _loanName(String accountId) {
    for (final account in ref.read(ownedAccountsProvider)) {
      if (account.id == accountId) return account.name;
    }
    return accountId;
  }

  static String _percent(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();

  static String _currencyOf(WidgetRef ref) {
    final main = ref.read(mainAccountsProvider);
    if (main.isNotEmpty) return main.first.currencySymbol;
    final owned = ref.read(ownedAccountsProvider);
    return owned.isEmpty ? '' : owned.first.currencySymbol;
  }
}

enum _ChangeKind { income, spending, oneOff, newLoan, loanRate }

/// One change to add to a scenario. Pops the [ScenarioChange] once the fields
/// hold valid figures.
class _ScenarioChangeForm extends ConsumerStatefulWidget {
  const _ScenarioChangeForm();

  @override
  ConsumerState<_ScenarioChangeForm> createState() =>
      _ScenarioChangeFormState();
}

class _ScenarioChangeFormState extends ConsumerState<_ScenarioChangeForm> {
  _ChangeKind _kind = _ChangeKind.income;
  final _amount = TextEditingController();
  final _rate = TextEditingController();
  final _term = TextEditingController();
  final _months = TextEditingController();
  String? _loanId;
  late DateTime _date = _firstOfNextMonth();

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _term.dispose();
    _months.dispose();
    super.dispose();
  }

  static DateTime _firstOfNextMonth() {
    final now = clock.now();
    return DateTime(now.year, now.month + 1, 1);
  }

  static double? _number(TextEditingController controller) =>
      double.tryParse(controller.text.trim().replaceAll(',', '.'));

  static int? _count(TextEditingController controller) =>
      int.tryParse(controller.text.trim());

  ScenarioChange? _change() {
    final amount = _number(_amount);
    final rate = _number(_rate);
    switch (_kind) {
      case _ChangeKind.income:
      case _ChangeKind.spending:
        if (amount == null) return null;
        final blank = _months.text.trim().isEmpty;
        final months = blank ? null : _count(_months);
        if (!blank && (months == null || months < 1)) return null;
        return RecurringChange(
          kind: _kind == _ChangeKind.income
              ? RecurringKind.income
              : RecurringKind.spending,
          from: _date,
          amountPerMonth: amount,
          months: months,
        );
      case _ChangeKind.oneOff:
        if (amount == null) return null;
        return OneOffChange(date: _date, amount: amount);
      case _ChangeKind.newLoan:
        final term = _count(_term);
        if (amount == null || amount <= 0 || rate == null || rate < 0) {
          return null;
        }
        if (term == null || term < 1) return null;
        return NewLoanChange(
          start: _date,
          principal: amount,
          annualRatePercent: rate,
          termMonths: term,
        );
      case _ChangeKind.loanRate:
        final loanId = _loanId;
        if (loanId == null || rate == null || rate < 0) return null;
        return LoanRateChange(
          accountId: loanId,
          from: _date,
          annualRatePercent: rate,
        );
    }
  }

  Future<void> _pickDate() async {
    final now = clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 12),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final format = ref.watch(localeFormattingProvider);
    final loans = [
      for (final account in ref.watch(ownedAccountsProvider))
        if (ExistingLoan.fromAccount(account) != null) account,
    ];
    final change = _change();

    final decimal = const TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    );
    final digits = FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]'));

    final (amountLabel, dateLabel) = switch (_kind) {
      _ChangeKind.income ||
      _ChangeKind.spending => (l10n.changeMonthlyAmount, l10n.changeFromDate),
      _ChangeKind.oneOff => (l10n.amount, l10n.changeDate),
      _ChangeKind.newLoan => (l10n.changePrincipal, l10n.changeStartDate),
      _ChangeKind.loanRate => ('', l10n.changeFromDate),
    };

    final hint = switch (_kind) {
      _ChangeKind.income => l10n.changeIncomeHint,
      _ChangeKind.spending => l10n.changeSpendingHint,
      _ChangeKind.oneOff => l10n.changeOneOffHint,
      _ChangeKind.newLoan || _ChangeKind.loanRate => null,
    };

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.scenarioChangeTitle,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.scenarioChangeKind,
                style: TextStyle(fontSize: 13, color: colors.text2),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kind in _ChangeKind.values)
                    ChoiceChip(
                      label: Text(_kindLabel(l10n, kind)),
                      selected: _kind == kind,
                      onSelected: (_) => setState(() => _kind = kind),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_kind == _ChangeKind.loanRate) ...[
                Text(
                  l10n.changeLoan,
                  style: TextStyle(fontSize: 13, color: colors.text2),
                ),
                const SizedBox(height: 6),
                if (loans.isEmpty)
                  Text(l10n.changeNoLoans)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final loan in loans)
                        ChoiceChip(
                          label: Text(loan.name),
                          selected: _loanId == loan.id,
                          onSelected: (_) => setState(() => _loanId = loan.id),
                        ),
                    ],
                  ),
                const SizedBox(height: 12),
              ],
              if (amountLabel.isNotEmpty) ...[
                TextField(
                  controller: _amount,
                  keyboardType: decimal,
                  inputFormatters: [digits],
                  decoration: InputDecoration(
                    labelText: amountLabel,
                    prefixText: _currencyOf(ref),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
              ],
              if (_kind == _ChangeKind.newLoan || _kind == _ChangeKind.loanRate)
                TextField(
                  controller: _rate,
                  keyboardType: decimal,
                  inputFormatters: [digits],
                  decoration: InputDecoration(
                    labelText: _kind == _ChangeKind.loanRate
                        ? l10n.changeNewRate
                        : l10n.changeRate,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              if (_kind == _ChangeKind.newLoan) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _term,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l10n.changeTerm),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              if (_kind == _ChangeKind.income ||
                  _kind == _ChangeKind.spending) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _months,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l10n.changeMonths),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(LucideIcons.chevronRight, size: 18),
                label: Text('$dateLabel: ${format.formatIsoDate(_date)}'),
              ),
              if (hint != null) ...[
                const SizedBox(height: 10),
                Text(hint, style: TextStyle(fontSize: 13, color: colors.text2)),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: change == null
                        ? null
                        : () => Navigator.of(context).pop(change),
                    child: Text(l10n.addButton),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _kindLabel(AppLocalizations l10n, _ChangeKind kind) =>
      switch (kind) {
        _ChangeKind.income => l10n.changeIncome,
        _ChangeKind.spending => l10n.changeSpending,
        _ChangeKind.oneOff => l10n.changeOneOff,
        _ChangeKind.newLoan => l10n.changeNewLoan,
        _ChangeKind.loanRate => l10n.changeLoanRate,
      };

  static String _currencyOf(WidgetRef ref) {
    final main = ref.watch(mainAccountsProvider);
    if (main.isNotEmpty) return main.first.currencySymbol;
    final owned = ref.watch(ownedAccountsProvider);
    return owned.isEmpty ? '' : owned.first.currencySymbol;
  }
}
