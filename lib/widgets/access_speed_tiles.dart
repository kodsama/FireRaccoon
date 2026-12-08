import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/access_speed_provider.dart';
import '../providers/data_providers.dart';
import '../theme/app_theme.dart';
import '../utils/access_speed.dart';

/// Three tiles splitting asset money by how fast it can be put to use.
class AccessSpeedTiles extends ConsumerWidget {
  const AccessSpeedTiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final totals = ref.watch(accessSpeedTotalsProvider);
    final symbol = ref.watch(primaryCurrencyProvider).value?.symbol ?? '';

    final tiles = [
      (AccessSpeed.now, LucideIcons.zap, l10n.accessNow, l10n.accessNowHint),
      (
        AccessSpeed.withinDays,
        LucideIcons.clock,
        l10n.accessWithinDays,
        l10n.accessWithinDaysHint,
      ),
      (
        AccessSpeed.locked,
        LucideIcons.lock,
        l10n.accessLocked,
        l10n.accessLockedHint,
      ),
    ];

    return Semantics(
      container: true,
      label: l10n.accessSpeedTitle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(tiles[i].$2, size: 16, color: colors.text3),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              tiles[i].$3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: colors.text2,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          context.format.formatMoney(
                            totals[tiles[i].$1]!,
                            symbol,
                            decimalDigits: 0,
                          ),
                          style: TextStyle(
                            fontFamily: AppTypography.figureFont,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tiles[i].$4,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: colors.text3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
