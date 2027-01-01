import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../models/phone_destinations.dart';
import '../models/side_menu_config.dart';
import '../providers/primary_rates_provider.dart';
import '../providers/data_providers.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/phone_tab_pin_provider.dart';
import '../providers/side_menu_config_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import '../widgets/fun_decorated_surface.dart';
import '../widgets/sidebar_footer.dart';
import '../widgets/theme_style_picker.dart';

/// The phone's More page: every destination the tab bar does not hold, each
/// with a line of its current state, what the sidebar's footer shows, and the
/// accent quick switch.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  static const path = '/more';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final currency = ref.watch(primaryCurrencyProvider).value?.symbol ?? '';
    String money(double amount) =>
        format.formatMoney(amount, currency, decimalDigits: 0);

    final destinations = phoneDestinationsFor(
      ref.watch(sideMenuConfigProvider),
    );
    final pinned = pinnedPhoneDestination(
      destinations,
      ref.watch(phoneTabPinProvider),
    );
    final netWorth = ref.watch(netWorthBreakdownProvider);
    final outlook = ref.watch(ninetyDayOutlookProvider);
    final health = ref.watch(budgetHealthProvider);
    final accounts = ref.watch(accountsProvider);
    final budgets = ref.watch(budgetsProvider);
    final piggyBanks = ref.watch(piggyBanksProvider);
    final rates = ref.watch(primaryRatesProvider);
    final bills = ref.watch(billsProvider);
    final payees = ref.watch(payeesProvider);
    final categories = ref.watch(categoriesProvider);
    final tags = ref.watch(tagsProvider);

    // A list that has not loaded is not an empty one.
    String known(AsyncValue<Object?> from, String Function() status) =>
        from.hasValue ? status() : (from.hasError ? l10n.notAvailable : '…');

    String statusOf(PhoneDestination destination) => switch (destination.id) {
      'projection' => known(
        accounts,
        () => l10n.moreStatusLowPoint(money(outlook.low)),
      ),
      'budgets' => known(
        budgets,
        () =>
            l10n.moreStatusBudgets(money(health.spent), money(health.budgeted)),
      ),
      'accounts' || 'stats' || 'wealth' => known(
        accounts,
        () => l10n.moreStatusNet(money(netWorth.netWorth)),
      ),
      'liabilities' => known(
        accounts,
        () => l10n.moreStatusOwe(money(netWorth.liabilities.abs())),
      ),
      'piggy_banks' => known(
        piggyBanks,
        () => l10n.moreStatusPutAside(
          money(
            piggyBanks.value!.fold(
              0.0,
              (sum, bank) =>
                  sum +
                  (rates == null
                      ? bank.currentAmount
                      : rates.inPrimary(
                              bank.currentAmount,
                              bank.currencyCode,
                            ) ??
                            0),
            ),
          ),
        ),
      ),
      'subscriptions' => known(
        bills,
        () => l10n.moreStatusSubscriptions(bills.value!.length),
      ),
      'payees' => known(
        payees,
        () => l10n.moreStatusPayees(payees.value!.length),
      ),
      'categories_tags' => known(
        categories.hasValue ? tags : categories,
        () => l10n.moreStatusCategories(
          categories.value!.length,
          tags.value!.length,
        ),
      ),
      'history' => l10n.moreStatusHistory,
      'review' => l10n.moreStatusReview,
      _ => l10n.moreStatusSettings,
    };

    final tiles = [
      for (final destination in destinations)
        if (destination.id != pinned.id) destination,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const FunLogo(width: 52, height: 52),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(22),
                    topRight: Radius.circular(22),
                    bottomRight: Radius.circular(22),
                    bottomLeft: Radius.circular(6),
                  ),
                  border: Border.all(color: colors.border, width: 1.5),
                ),
                child: Text(
                  l10n.moreNote,
                  style: TextStyle(
                    fontFamily: AppTypography.bodyFont,
                    fontSize: 15,
                    color: colors.text,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < tiles.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _MoreTile(
                      destination: tiles[i],
                      title: tiles[i].title(fun),
                      status: statusOf(tiles[i]),
                      onPin: () => _pin(ref, tiles[i]),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: i + 1 < tiles.length
                        ? _MoreTile(
                            destination: tiles[i + 1],
                            title: tiles[i + 1].title(fun),
                            status: statusOf(tiles[i + 1]),
                            onPin: () => _pin(ref, tiles[i + 1]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 6),
        const SidebarNetWorthCard(),
        const SidebarProfileRow(isExpanded: true),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface2,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.makeItYours,
                style: TextStyle(
                  fontFamily: AppTypography.headingFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 12),
              const AccentQuickSwitch(),
            ],
          ),
        ),
      ],
    );
  }

  void _pin(WidgetRef ref, PhoneDestination destination) {
    HapticFeedback.mediumImpact();
    ref.read(phoneTabPinProvider.notifier).pin(destination.id);
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.destination,
    required this.title,
    required this.status,
    required this.onPin,
  });

  final PhoneDestination destination;
  final String title;
  final String status;
  final VoidCallback onPin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => context.go(destination.route),
        onLongPress: onPin,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colors.border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  getLucideIcon(destination.iconName),
                  size: 20,
                  color: colors.accent.deep,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontFamily: AppTypography.bodyFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                status,
                style: TextStyle(
                  fontFamily: AppTypography.bodyFont,
                  fontSize: 13,
                  color: colors.text2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
