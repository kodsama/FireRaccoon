import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import 'payee_stats.dart';

/// 40px or 44px rounded tile that marks a payee; amber when it still needs a
/// category so the gap shows without reading a word.
class PayeeIconTile extends StatelessWidget {
  final bool needsCategory;
  final double size;
  const PayeeIconTile({super.key, required this.needsCategory, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: needsCategory ? colors.warningSoft : colors.iconBg,
        borderRadius: BorderRadius.circular(size >= 56 ? 18 : 14),
      ),
      child: Icon(
        LucideIcons.store,
        size: size * 0.45,
        color: needsCategory ? colors.warning : colors.iconFg,
      ),
    );
  }
}

class _CategoryLine extends StatelessWidget {
  final PayeeStats? stats;
  final double fontSize;
  const _CategoryLine({required this.stats, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final category = stats?.usualCategory;
    if (stats == null) return const SizedBox.shrink();
    return Text(
      category ?? context.l10n.payeeNeedsCategory,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize,
        color: category == null ? colors.warning : colors.text2,
        fontWeight: category == null ? FontWeight.w700 : FontWeight.w400,
      ),
    );
  }
}

/// Desktop board card: name, usual category, total, payment count and a bar
/// sized against the biggest payee. Ringed when it is the one shown in the
/// side panel.
class PayeeCard extends StatelessWidget {
  final Account payee;
  final PayeeStats? stats;
  final double share;
  final bool selected;
  final VoidCallback onTap;

  const PayeeCard({
    super.key,
    required this.payee,
    required this.stats,
    required this.share,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final stats = this.stats;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? colors.accent.strong : colors.border,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PayeeIconTile(
                      needsCategory:
                          stats != null && stats.usualCategory == null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            payee.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: colors.text,
                            ),
                          ),
                          if (stats != null)
                            _CategoryLine(stats: stats, fontSize: 14)
                          else if (payee.iban != null && payee.iban!.isNotEmpty)
                            Text(
                              payee.iban!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.text3,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (stats != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          context.format.formatMoney(
                            stats.total,
                            stats.currencySymbol,
                            decimalDigits: 0,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Text(
                        l10n.payeePayments(stats.count),
                        style: TextStyle(color: colors.text2, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: share.clamp(0.02, 1.0),
                      minHeight: 8,
                      backgroundColor: colors.track,
                      color: colors.moneyOut,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Phone row: tile, name over usual category, total over payment count.
class PayeeRow extends StatelessWidget {
  final Account payee;
  final PayeeStats? stats;
  final VoidCallback onTap;

  /// Inline actions for the compact and tight lists, which have no panel.
  final Widget? trailing;
  final bool dense;

  const PayeeRow({
    super.key,
    required this.payee,
    required this.stats,
    required this.onTap,
    this.trailing,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final stats = this.stats;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: dense ? 48 : 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              PayeeIconTile(
                needsCategory: stats != null && stats.usualCategory == null,
                size: dense ? 32 : 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payee.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    if (stats != null)
                      _CategoryLine(stats: stats, fontSize: 13)
                    else if (payee.iban != null && payee.iban!.isNotEmpty)
                      Text(
                        payee.iban!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.text3, fontSize: 13),
                      ),
                  ],
                ),
              ),
              if (stats != null) ...[
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.format.formatMoney(
                        stats.total,
                        stats.currencySymbol,
                        decimalDigits: 0,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      l10n.payeePayments(stats.count),
                      style: TextStyle(color: colors.text2, fontSize: 12),
                    ),
                  ],
                ),
              ],
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}
