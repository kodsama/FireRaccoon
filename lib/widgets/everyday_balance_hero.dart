import 'package:material_ui/material_ui.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../theme/app_theme.dart';

/// The account a household spends from day to day: the first active asset
/// account Firefly marks as a default (checking) account. Null when none is.
Account? everydayAccountOf(List<Account> assetAccounts) {
  for (final account in assetAccounts) {
    if (account.role == 'defaultAsset') return account;
  }
  return null;
}

/// Balance of the everyday account, with what sits in savings under it on
/// desktop, or with the safe-to-spend line on phone where that line is the
/// point of the card.
class EverydayBalanceHero extends StatelessWidget {
  const EverydayBalanceHero({
    super.key,
    required this.title,
    required this.balance,
    required this.compact,
    required this.onTap,
    required this.tooltip,
    this.savingsLine,
    this.safeLine,
  });

  final String title;
  final String balance;
  final bool compact;
  final String? savingsLine;
  final String? safeLine;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final figure = compact
        ? context.textTheme.displaySmall
        : context.textTheme.headlineSmall;
    return Tooltip(
      message: tooltip,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(compact ? 22 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontSize: 13,
                    color: colors.text3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  balance,
                  style: figure?.copyWith(
                    fontFamily: AppTypography.figureFont,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                ),
                if (!compact && savingsLine != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    savingsLine!,
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 12,
                      color: colors.text2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (compact && safeLine != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    safeLine!,
                    style: TextStyle(
                      fontFamily: AppTypography.headingFont,
                      fontSize: 15,
                      color: colors.text2,
                      fontWeight: FontWeight.w600,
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
