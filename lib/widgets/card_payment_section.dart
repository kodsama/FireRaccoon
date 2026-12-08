import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/card_payment_provider.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// A credit card's expected next payment, the account it comes from, and the
/// switch that decides whether that payment counts in the forecast.
class CardPaymentSection extends ConsumerWidget {
  const CardPaymentSection({
    super.key,
    required this.card,
    required this.format,
  });

  final Account card;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = _planFor(ref.watch(cardPaymentPlansProvider));
    if (plan == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final colors = context.colors;
    final payback = plan.paybackAccount;
    if (payback == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: () => _pickPaybackAccount(context, ref, plan),
          child: Text(l10n.cardPaymentChoose),
        ),
      );
    }

    final projection = plan.projection;
    final line = projection == null
        ? l10n.cardPaymentNothingYet(payback.name)
        : l10n.cardPaymentExpected(
            format.formatMoney(
              projection.amount,
              card.currencySymbol,
              decimalDigits: 0,
            ),
            format.formatDayMonth(projection.paymentDate),
            payback.name,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(line)),
            TextButton(
              onPressed: () => _pickPaybackAccount(context, ref, plan),
              child: Text(l10n.cardPaymentChange),
            ),
          ],
        ),
        if (projection != null) ...[
          if (card.monthlyPaymentDate == null)
            Text(
              l10n.cardPaymentMonthEnd,
              style: TextStyle(color: colors.text3, fontSize: 13),
            ),
          Row(
            children: [
              Expanded(child: Text(l10n.cardPaymentCount)),
              Switch(
                value: plan.countInForecast,
                onChanged: (counted) => ref
                    .read(cardPaymentOverridesProvider.notifier)
                    .setCountInForecast(card.id, counted),
              ),
            ],
          ),
        ],
      ],
    );
  }

  CardPaymentPlan? _planFor(List<CardPaymentPlan> plans) {
    for (final plan in plans) {
      if (plan.card.id == card.id) return plan;
    }
    return null;
  }

  Future<void> _pickPaybackAccount(
    BuildContext context,
    WidgetRef ref,
    CardPaymentPlan plan,
  ) async {
    final chosen = await showDialog<Account>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: Text(context.l10n.cardPaymentPickTitle),
        children: [
          for (final account in plan.choices)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(account),
              child: Text(account.name),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    ref
        .read(cardPaymentOverridesProvider.notifier)
        .setPaybackAccount(plan.card.id, chosen.id);
  }
}
