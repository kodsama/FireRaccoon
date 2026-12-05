import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../models/account_prognosis.dart';
import '../theme/app_theme.dart';
import 'ahead_what_if.dart';

/// Where the user sets the safety floor the Ahead chart draws and checks.
class AheadCushionCard extends StatefulWidget {
  final double? cushion;
  final String currency;
  final List<PrognosisBalancePoint> timeline;
  final ValueChanged<double?> onChanged;

  const AheadCushionCard({
    super.key,
    required this.cushion,
    required this.currency,
    required this.timeline,
    required this.onChanged,
  });

  @override
  State<AheadCushionCard> createState() => _AheadCushionCardState();
}

class _AheadCushionCardState extends State<AheadCushionCard> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.cushion == null ? '' : _plain(widget.cushion!),
  );

  static String _plain(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final cushion = widget.cushion;
    final low = lowestExpected(widget.timeline);
    final below = cushion != null && low != null && low < cushion;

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
            l10n.aheadCushionTitle,
            style: context.textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.aheadCushionHint,
            style: TextStyle(fontSize: 14, color: colors.text2, height: 1.35),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: l10n.aheadCushionField,
              prefixText: '${widget.currency} ',
            ),
            onChanged: (text) {
              final value = double.tryParse(text.trim().replaceAll(',', '.'));
              widget.onChanged(value == null || value <= 0 ? null : value);
            },
          ),
          if (cushion != null && low != null) ...[
            const SizedBox(height: 12),
            Text(
              below ? l10n.aheadCushionBelow : l10n.aheadCushionAbove,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: below ? colors.warning : colors.accent.acc,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
