import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../models/account_prognosis.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// A pretend amount for the Ahead screen: never saved, only drawn.
class AheadWhatIf {
  final double amount;
  final bool monthly;

  const AheadWhatIf({required this.amount, required this.monthly});
}

/// Shifts every point of [timeline] by what [whatIf] would add up to by then.
///
/// The change starts tomorrow: today's balance is a fact, not a forecast. A
/// monthly amount lands on the same day of each following month.
List<PrognosisBalancePoint> applyWhatIf(
  List<PrognosisBalancePoint> timeline,
  AheadWhatIf whatIf, {
  DateTime? today,
}) {
  final now = today ?? clock.now();
  final start = DateTime(now.year, now.month, now.day);

  double deltaAt(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    if (!day.isAfter(start)) return 0;
    if (!whatIf.monthly) return whatIf.amount;
    var count = 0;
    while (!DateTime(
      start.year,
      start.month + count + 1,
      start.day,
    ).isAfter(day)) {
      count++;
    }
    return whatIf.amount * count;
  }

  return [
    for (final point in timeline)
      PrognosisBalancePoint(
        date: point.date,
        expected: point.expected + deltaAt(point.date),
        pessimistic: point.pessimistic + deltaAt(point.date),
        optimistic: point.optimistic + deltaAt(point.date),
      ),
  ];
}

/// Lowest expected balance on [timeline], or null when it is empty.
double? lowestExpected(List<PrognosisBalancePoint> timeline) => timeline.isEmpty
    ? null
    : timeline.map((p) => p.expected).reduce((a, b) => b < a ? b : a);

class AheadWhatIfCard extends StatefulWidget {
  final List<PrognosisBalancePoint> timeline;
  final String currency;
  final LocaleFormatting format;
  final ValueChanged<AheadWhatIf?> onChanged;

  const AheadWhatIfCard({
    super.key,
    required this.timeline,
    required this.currency,
    required this.format,
    required this.onChanged,
  });

  @override
  State<AheadWhatIfCard> createState() => _AheadWhatIfCardState();
}

class _AheadWhatIfCardState extends State<AheadWhatIfCard> {
  final _controller = TextEditingController();
  bool _monthly = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  AheadWhatIf? get _whatIf {
    final amount = double.tryParse(
      _controller.text.trim().replaceAll(',', '.'),
    );
    if (amount == null || amount == 0) return null;
    return AheadWhatIf(amount: amount, monthly: _monthly);
  }

  void _changed() {
    setState(() {});
    widget.onChanged(_whatIf);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final whatIf = _whatIf;
    final base = lowestExpected(widget.timeline);

    String? result;
    if (whatIf != null && base != null) {
      final shifted = applyWhatIf(widget.timeline, whatIf);
      String money(double v) => widget.format.formatMoney(v, widget.currency);
      result = l10n.aheadWhatIfResult(
        money(lowestExpected(shifted)!),
        money(base),
        money(shifted.last.expected),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.aheadWhatIfTitle,
            style: context.textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.aheadWhatIfHint,
            style: TextStyle(fontSize: 14, color: colors.text2, height: 1.35),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.aheadWhatIfAmount,
              helperText: l10n.aheadWhatIfSignHint,
              prefixText: '${widget.currency} ',
            ),
            onChanged: (_) => _changed(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.aheadWhatIfOnce),
                selected: !_monthly,
                onSelected: (_) {
                  _monthly = false;
                  _changed();
                },
              ),
              ChoiceChip(
                label: Text(l10n.aheadWhatIfMonthly),
                selected: _monthly,
                onSelected: (_) {
                  _monthly = true;
                  _changed();
                },
              ),
            ],
          ),
          if (result != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: colors.surface2,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                result,
                style: TextStyle(
                  fontSize: 16,
                  color: colors.text,
                  height: 1.35,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {
                  _controller.clear();
                  _changed();
                },
                child: Text(l10n.aheadWhatIfClear),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
