import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/investment_providers.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'revalue_dialog.dart';

/// Equity in a home: its value less the mortgage linked to it and the
/// association's share of the debt, drawn as one bar split three ways.
class HomeEquitySection extends ConsumerWidget {
  const HomeEquitySection({
    super.key,
    required this.account,
    required this.balance,
    required this.format,
  });

  final Account account;
  final double balance;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(homeSettingsProvider)[account.id];
    if (settings == null) {
      return OutlinedButton.icon(
        onPressed: () => ref
            .read(homeSettingsProvider.notifier)
            .save(account.id, const HomeSettings()),
        icon: const Icon(LucideIcons.house, size: 18),
        label: Text(l10n.homeTrack),
      );
    }

    final liabilities = [
      for (final a
          in ref.watch(accountsProvider).asData?.value ?? const <Account>[])
        if (a.type == 'liability' && a.active) a,
    ];
    final loanId = settings.loanId;
    final loan = loanId == null
        ? null
        : liabilities.where((a) => a.id == loanId).firstOrNull;
    final home = HomeEquity(
      value: balance,
      loan: (loan?.currentBalance ?? 0).abs(),
      associationShare: settings.associationDebt,
    );
    final symbol = account.currencySymbol;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeEquity,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.homeEquityAmount(format.formatMoney(home.equity, symbol)),
          style: TextStyle(
            fontFamily: AppTypography.figureFont,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: home.equity >= 0
                ? context.colors.text
                : context.colors.danger,
          ),
        ),
        const SizedBox(height: 10),
        _SplitBar(home: home),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            _Legend(
              color: context.colors.warning,
              label: l10n.homeLoanPart,
              amount: format.formatMoney(home.loan, symbol),
            ),
            _Legend(
              color: context.colors.text3,
              label: l10n.homeAssociationPart,
              amount: format.formatMoney(home.associationShare, symbol),
            ),
            _Legend(
              color: context.colors.success,
              label: l10n.homeYourPart,
              amount: format.formatMoney(
                home.equity > 0 ? home.equity : 0,
                symbol,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () => _updateValue(context, ref),
              icon: const Icon(LucideIcons.pencil, size: 18),
              label: Text(l10n.investmentUpdateValue),
            ),
            OutlinedButton.icon(
              onPressed: () => _settings(context, ref, liabilities, settings),
              icon: const Icon(LucideIcons.settings, size: 18),
              label: Text(l10n.homeSettings),
            ),
            OutlinedButton.icon(
              onPressed: () => ref
                  .read(homeSettingsProvider.notifier)
                  .stopTracking(account.id),
              icon: const Icon(LucideIcons.x, size: 18),
              label: Text(l10n.homeStopTracking),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _updateValue(BuildContext context, WidgetRef ref) async {
    final target = await showValueDialog(
      context: context,
      title: context.l10n.investmentUpdateValue,
      current: account.currentBalance,
    );
    if (target == null || !context.mounted) return;
    await postRevaluation(
      context: context,
      ref: ref,
      account: account,
      target: target,
    );
  }

  Future<void> _settings(
    BuildContext context,
    WidgetRef ref,
    List<Account> liabilities,
    HomeSettings current,
  ) async {
    final saved = await showDialog<HomeSettings>(
      context: context,
      builder: (ctx) =>
          _HomeSettingsDialog(liabilities: liabilities, current: current),
    );
    if (saved == null) return;
    await ref.read(homeSettingsProvider.notifier).save(account.id, saved);
  }
}

class _SplitBar extends StatelessWidget {
  const _SplitBar({required this.home});

  final HomeEquity home;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final split = home.split;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 14,
            width: width,
            child: Row(
              children: [
                _Segment(width: width * split.loan, color: colors.warning),
                _Segment(width: width * split.association, color: colors.text3),
                _Segment(width: width * split.yours, color: colors.success),
                Expanded(child: ColoredBox(color: colors.track)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: ColoredBox(color: color),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    required this.amount,
  });

  final Color color;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text('$label $amount', style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

class _HomeSettingsDialog extends StatefulWidget {
  const _HomeSettingsDialog({required this.liabilities, required this.current});

  final List<Account> liabilities;
  final HomeSettings current;

  @override
  State<_HomeSettingsDialog> createState() => _HomeSettingsDialogState();
}

class _HomeSettingsDialogState extends State<_HomeSettingsDialog> {
  late String? _loanId = widget.current.loanId;
  late final TextEditingController _association = TextEditingController(
    text: widget.current.associationDebt == 0
        ? ''
        : widget.current.associationDebt.toStringAsFixed(2),
  );
  String? _error;

  @override
  void dispose() {
    _association.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _association.text.trim();
    final debt = text.isEmpty ? 0.0 : parseBalanceAmount(text);
    if (debt == null || debt < 0) {
      setState(() => _error = context.l10n.balanceCheckInvalidAmount);
      return;
    }
    Navigator.of(context)
        .pop(HomeSettings(loanId: _loanId, associationDebt: debt));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.homeSettings),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String?>(
              initialValue: _loanId,
              decoration: InputDecoration(labelText: l10n.homeMortgage),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.homeNoMortgage),
                ),
                for (final loan in widget.liabilities)
                  DropdownMenuItem<String?>(
                    value: loan.id,
                    child: Text(loan.name),
                  ),
              ],
              onChanged: (value) => setState(() => _loanId = value),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _association,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.homeAssociationDebt,
                errorText: _error,
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}
