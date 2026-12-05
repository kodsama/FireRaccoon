import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';

/// Twelve bars, oldest to newest, the current month in the outgoing colour.
class PayeeMonthlyBars extends StatelessWidget {
  final List<double> monthly;
  final DateTime now;
  const PayeeMonthlyBars({super.key, required this.monthly, required this.now});

  static const _height = 110.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final format = context.format;
    final peak = monthly.fold<double>(0, (m, v) => v > m ? v : m);
    return Column(
      children: [
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < monthly.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    key: ValueKey('payee-bar-$i'),
                    height: peak == 0
                        ? 3
                        : (monthly[i] / peak * _height).clamp(3, _height),
                    decoration: BoxDecoration(
                      color: i == monthly.length - 1
                          ? colors.moneyOut
                          : colors.trackStrong,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                        bottom: Radius.circular(2),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < monthly.length; i++)
              Expanded(
                child: Text(
                  format
                      .formatShortMonth(
                        DateTime(
                          now.year,
                          now.month - (monthly.length - 1 - i),
                        ),
                      )
                      .characters
                      .first,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: colors.text2),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
