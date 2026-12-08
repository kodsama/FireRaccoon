import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/app_feedback.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/investment_providers.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'revalue_dialog.dart';

/// Holdings and value of an investment account. The value is the account
/// balance, which Firefly holds; the table is the last export this device
/// imported, so it can lag the number when the value was updated by hand.
class InvestmentSection extends ConsumerWidget {
  const InvestmentSection({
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
    final colors = context.colors;
    final l10n = context.l10n;
    final symbol = account.currencySymbol;
    final snapshot = ref.watch(investmentHoldingsProvider)[account.id];
    final holdings = snapshot?.holdings;
    final paidIn = holdings?.paidIn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.investmentValues,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (holdings == null)
          Text(
            l10n.investmentNoHoldings,
            style: TextStyle(color: colors.text2, fontSize: 14),
          )
        else ...[
          _HoldingsTable(holdings: holdings, format: format, symbol: symbol),
          if (paidIn != null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.investmentPaidIn(format.formatMoney(paidIn, symbol)),
              style: TextStyle(color: colors.text2, fontSize: 14),
            ),
          ],
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () => _import(context, ref),
              icon: const Icon(LucideIcons.fileUp, size: 18),
              label: Text(l10n.investmentImportAvanza),
            ),
            OutlinedButton.icon(
              onPressed: () => _updateValue(context, ref),
              icon: const Icon(LucideIcons.pencil, size: 18),
              label: Text(l10n.investmentUpdateValue),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    const csv = XTypeGroup(label: 'csv', extensions: ['csv']);
    final file = await openFile(acceptedTypeGroups: [csv]);
    if (file == null || !context.mounted) return;

    final AvanzaHoldings holdings;
    try {
      holdings = parseAvanzaHoldings(await file.readAsString());
    } on AvanzaHoldingsFormatException catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, l10n.investmentImportFailed(error.message));
      return;
    }
    if (!context.mounted) return;

    final delta = holdings.value - account.currentBalance;
    final confirmed = await confirmRevaluation(
      context: context,
      title: l10n.investmentImportTitle,
      message: l10n.investmentImportMessage(
        '${holdings.holdings.length}',
        format.formatMoney(holdings.value, account.currencySymbol),
        format.formatMoney(delta, account.currencySymbol),
      ),
      confirmLabel: l10n.investmentPostChange,
    );
    if (!confirmed || !context.mounted) return;

    await ref
        .read(investmentHoldingsProvider.notifier)
        .save(account.id, holdings);
    if (!context.mounted) return;
    await postRevaluation(
      context: context,
      ref: ref,
      account: account,
      target: holdings.value,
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
}

class _HoldingsTable extends StatelessWidget {
  const _HoldingsTable({
    required this.holdings,
    required this.format,
    required this.symbol,
  });

  final AvanzaHoldings holdings;
  final LocaleFormatting format;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final header = TextStyle(
      color: colors.text2,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    );
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.investmentHoldingColumn, style: header)),
            Text(l10n.investmentValueColumn, style: header),
            const SizedBox(width: 12),
            SizedBox(
              width: 120,
              child: Text(
                l10n.investmentReturnColumn,
                style: header,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
        const Divider(height: 12),
        for (final holding in holdings.holdings)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    holding.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                Text(
                  format.formatMoney(holding.value, symbol),
                  style: const TextStyle(
                    fontFamily: AppTypography.figureFont,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 120,
                  child: _ReturnCell(
                    gain: holding.paidIn == null
                        ? null
                        : holding.value - holding.paidIn!,
                    format: format,
                    symbol: symbol,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReturnCell extends StatelessWidget {
  const _ReturnCell({
    required this.gain,
    required this.format,
    required this.symbol,
  });

  final double? gain;
  final LocaleFormatting format;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = gain;
    if (value == null) {
      return Text(
        '-',
        textAlign: TextAlign.right,
        style: TextStyle(color: colors.text3),
      );
    }
    final sign = value > 0 ? '+' : '';
    return Text(
      '$sign${format.formatMoney(value, symbol)}',
      textAlign: TextAlign.right,
      style: TextStyle(
        fontFamily: AppTypography.figureFont,
        fontSize: 14,
        color: value >= 0 ? colors.success : colors.danger,
      ),
    );
  }
}
