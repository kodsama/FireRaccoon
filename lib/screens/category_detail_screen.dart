import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/primary_rates_provider.dart';
import '../providers/data_providers.dart';
import '../router/categories_tags_route.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../widgets/category_detail_panel.dart';
import '../widgets/category_stats.dart';
import '../widgets/emergency_settings_section.dart';

/// Phone page for one category, the same detail the wide layout shows as a
/// side panel on the categories list.
class CategoryDetailScreen extends ConsumerWidget {
  final String name;
  const CategoryDetailScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final transactions = ref.watch(transactionsProvider);
    final currencySymbol =
        ref.watch(primaryCurrencyProvider).value?.symbol ?? '';

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: SafeArea(
        child: transactions.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) =>
              Center(child: Text(l10n.errorGeneric(readableError(e)))),
          data: (all) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: Icon(LucideIcons.chevronLeft, color: colors.text),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(CategoriesTagsRoute.location());
                    }
                  },
                ),
                const SizedBox(height: 8),
                EssentialCategorySwitch(name: name),
                const SizedBox(height: 8),
                CategoryDetailPanel(
                  stats: CategoryStats.of(
                    name,
                    transactions: all,
                    now: clock.now(),
                    rates: ref.watch(primaryRatesProvider),
                  ),
                  currencySymbol: currencySymbol,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
