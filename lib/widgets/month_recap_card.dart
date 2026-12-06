import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';

/// What came in and went out in [month] against each category's usual. Only
/// the biggest lines show until the user asks for the rest.
class MonthRecapCard extends StatefulWidget {
  const MonthRecapCard({
    super.key,
    required this.transactions,
    required this.month,
    required this.currency,
    required this.format,
  });

  final List<Transaction> transactions;
  final DateTime month;
  final String currency;
  final LocaleFormatting format;

  static const int incomeRowsShown = 3;
  static const int spendingRowsShown = 5;

  @override
  State<MonthRecapCard> createState() => _MonthRecapCardState();
}

class _MonthRecapCardState extends State<MonthRecapCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final recap = computeMonthRecap(widget.transactions, widget.month);
    final incomeShown = _showAll
        ? recap.incomeRows
        : recap.incomeRows.take(MonthRecapCard.incomeRowsShown).toList();
    final spendingShown = _showAll
        ? recap.spendingRows
        : recap.spendingRows.take(MonthRecapCard.spendingRowsShown).toList();
    final hasMore =
        incomeShown.length < recap.incomeRows.length ||
        spendingShown.length < recap.spendingRows.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Headline(
              recap: recap,
              currency: widget.currency,
              format: widget.format,
            ),
            if (incomeShown.isNotEmpty) ...[
              const SizedBox(height: 16),
              _RowsSection(
                title: l10n.moneyFlowCameIn,
                rows: incomeShown,
                amountColor: colors.moneyInText,
                currency: widget.currency,
                format: widget.format,
              ),
            ],
            if (spendingShown.isNotEmpty) ...[
              const SizedBox(height: 16),
              _RowsSection(
                title: l10n.moneyFlowWentOut,
                rows: spendingShown,
                amountColor: colors.moneyOutText,
                currency: widget.currency,
                format: widget.format,
              ),
            ],
            if (hasMore || _showAll)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  child: Text(
                    _showAll ? l10n.recapShowFewer : l10n.recapShowAll,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.recap,
    required this.currency,
    required this.format,
  });

  final MonthRecap recap;
  final String currency;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final month = format.formatMonth(recap.month);
    String money(double v) => format.formatMoney(v, currency, decimalDigits: 0);

    final text = recap.kept < 0
        ? l10n.recapSpentMore(month, money(-recap.kept))
        : recap.bestSince != null
        ? l10n.recapKeptBest(
            month,
            money(recap.kept),
            format.formatMonth(recap.bestSince!),
          )
        : l10n.recapKept(month, money(recap.kept));

    return Text(text, style: context.textTheme.titleMedium);
  }
}

class _RowsSection extends StatelessWidget {
  const _RowsSection({
    required this.title,
    required this.rows,
    required this.amountColor,
    required this.currency,
    required this.format,
  });

  final String title;
  final List<MonthRecapRow> rows;
  final Color amountColor;
  final String currency;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: textTheme.labelLarge),
        const SizedBox(height: 4),
        for (final row in rows)
          _RecapRowTile(
            row: row,
            amountColor: amountColor,
            currency: currency,
            format: format,
          ),
      ],
    );
  }
}

class _RecapRowTile extends StatelessWidget {
  const _RecapRowTile({
    required this.row,
    required this.amountColor,
    required this.currency,
    required this.format,
  });

  final MonthRecapRow row;
  final Color amountColor;
  final String currency;
  final LocaleFormatting format;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final textTheme = context.textTheme;

    final name = row.name.isEmpty ? l10n.moneyFlowEverythingElse : row.name;
    final label = switch (row.label) {
      RecapLabel.aboutUsual => l10n.recapAboutUsual,
      RecapLabel.bestThisYear => l10n.recapBestThisYear,
      RecapLabel.newThisMonth => l10n.recapNewThisMonth,
      RecapLabel.moreThanUsual => l10n.recapMoreThanUsual(
        row.percentFromUsual.abs(),
      ),
      RecapLabel.lessThanUsual => l10n.recapLessThanUsual(
        row.percentFromUsual.abs(),
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  label,
                  style: textTheme.bodySmall?.copyWith(color: colors.text2),
                ),
              ],
            ),
          ),
          Text(
            format.formatMoney(row.amount, currency, decimalDigits: 0),
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: amountColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
