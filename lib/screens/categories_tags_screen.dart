import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/primary_rates_provider.dart';
import '../providers/data_providers.dart';
import '../providers/theme_provider.dart';
import '../providers/view_mode_provider.dart';
import '../router/categories_tags_route.dart';
import '../router/category_detail_route.dart';
import '../router/route_query.dart';
import '../router/transactions_route.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../utils/layout_breakpoints.dart';
import '../utils/locale_formatting.dart';
import '../widgets/category_detail_panel.dart';
import '../widgets/emergency_settings_section.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/category_stats.dart';
import '../widgets/category_table.dart';
import '../widgets/tag_form_dialog.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/entity_header_actions.dart';
import '../widgets/entity_linking_dialog.dart';
import '../widgets/entity_list_layout.dart';
import '../widgets/entity_screen_header.dart';

/// Both read the whole ledger, and the screen builds on every letter typed in
/// its search.
final _uncategorisedCountProvider = Provider.autoDispose<int>(
  (ref) => uncategorisedTransactions(
    ref.watch(transactionsProvider).value ?? const [],
  ).length,
);
final _categoryMonthlyBudgetsProvider =
    Provider.autoDispose<Map<String, double>>(
      (ref) => categoryMonthlyBudgetsFor(
        ref.watch(transactionsProvider).value ?? const [],
        ref.watch(budgetsProvider).value ?? const [],
      ),
    );

class CategoriesTagsScreen extends ConsumerWidget {
  const CategoriesTagsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final state = GoRouterState.of(context);
    final activeTab = CategoriesTagsRoute.tabFrom(state);
    final searchQuery = RouteQuery.searchFrom(state.uri) ?? '';

    final categoriesAsync = ref.watch(categoriesProvider);
    final tagsAsync = ref.watch(tagsProvider);

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EntityScreenHeader(
              title: l10n.categoriesTagsTitle,
              subtitle: l10n.categoriesTagsSubtitle,
              createLabel: activeTab == CategoriesTagsTab.categories
                  ? l10n.newCategoryLabel
                  : l10n.newTagLabel,
              onCreate: () {
                if (activeTab == CategoriesTagsTab.categories) {
                  showCategoryFormDialog(context: context, ref: ref);
                } else {
                  showTagFormDialog(context: context, ref: ref);
                }
              },
              trailing: [
                _CategoriesTagsSearchBox(
                  searchQuery: searchQuery,
                  uri: GoRouterState.of(context).uri,
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Tab Selector
            Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SegmentedButton<CategoriesTagsTab>(
                      segments: [
                        ButtonSegment(
                          value: CategoriesTagsTab.categories,
                          label: Text(l10n.categoriesTabLabel),
                          icon: Icon(LucideIcons.folder, size: 16),
                        ),
                        ButtonSegment(
                          value: CategoriesTagsTab.tags,
                          label: Text(l10n.tags),
                          icon: Icon(LucideIcons.tag, size: 16),
                        ),
                      ],
                      selected: {activeTab},
                      onSelectionChanged: (newSelection) {
                        final tab = newSelection.first;
                        context.go(
                          CategoriesTagsRoute.location(
                            tab: tab,
                            search: searchQuery.isNotEmpty ? searchQuery : null,
                          ),
                        );
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? colors.accent.acc
                              : colors.surface,
                        ),
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? Colors.white
                              : colors.text2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (activeTab == CategoriesTagsTab.categories)
              categoriesAsync.when(
                skipLoadingOnReload: true,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) =>
                    Center(child: Text(l10n.errorGeneric(readableError(e)))),
                data: (categories) {
                  final filtered = categories
                      .where(
                        (c) =>
                            searchQuery.isEmpty ||
                            c.name.toLowerCase().contains(
                              searchQuery.toLowerCase(),
                            ),
                      )
                      .toList();
                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          searchQuery.isEmpty
                              ? l10n.noCategoriesCreateFirst
                              : l10n.noCategoriesMatching(searchQuery),
                          style: TextStyle(color: colors.text3, fontSize: 14),
                        ),
                      ),
                    );
                  }
                  final all = ref.watch(transactionsProvider).value ?? const [];
                  final missing = ref.watch(_uncategorisedCountProvider);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (missing > 0 && searchQuery.isEmpty) ...[
                        UncategorisedBanner(
                          count: missing,
                          onSort: () => context.go(
                            TransactionsRoute.location(
                              missingFields: const {TransactionField.category},
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      _CategoryMaster(
                        categories: filtered,
                        monthlyBudgets: ref.watch(
                          _categoryMonthlyBudgetsProvider,
                        ),
                        transactions: all,
                        currencySymbol:
                            ref.watch(primaryCurrencyProvider).value?.symbol ??
                            '',
                        format: ref.watch(localeFormattingProvider),
                        actionsFor: (c) => _CategoryActions(category: c),
                      ),
                    ],
                  );
                },
              )
            else
              tagsAsync.when(
                skipLoadingOnReload: true,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) =>
                    Center(child: Text(l10n.errorGeneric(readableError(e)))),
                data: (tags) {
                  final filtered = tags
                      .where(
                        (t) =>
                            searchQuery.isEmpty ||
                            t.name.toLowerCase().contains(
                              searchQuery.toLowerCase(),
                            ),
                      )
                      .toList();
                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          searchQuery.isEmpty
                              ? l10n.noTagsCreateFirst
                              : l10n.noTagsMatching(searchQuery),
                          style: TextStyle(color: colors.text3, fontSize: 14),
                        ),
                      ),
                    );
                  }
                  return EntityListLayout(
                    gridItems: filtered.map((t) => _TagCard(tag: t)).toList(),
                    compactItems: filtered.map((t) => _TagRow(tag: t)).toList(),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// The categories table, with the chosen category's detail beside it on wide
/// windows and a page per category on phone.
class _CategoryMaster extends ConsumerStatefulWidget {
  final List<Category> categories;
  final List<Transaction> transactions;
  final Map<String, double> monthlyBudgets;
  final String currencySymbol;
  final LocaleFormatting format;
  final Widget Function(Category category) actionsFor;

  const _CategoryMaster({
    required this.categories,
    required this.transactions,
    required this.monthlyBudgets,
    required this.currencySymbol,
    required this.format,
    required this.actionsFor,
  });

  @override
  ConsumerState<_CategoryMaster> createState() => _CategoryMasterState();
}

class _CategoryMasterState extends ConsumerState<_CategoryMaster> {
  String? _selectedName;

  List<Transaction>? _summed;
  PrimaryRates? _summedAt;
  DateTime? _summedOn;
  late Map<String, CategoryFlow> _flows;

  /// Kept between builds: each letter typed in the search rebuilds this, and
  /// adding up a year of transactions takes longer than the typing.
  Map<String, CategoryFlow> _flowsOn(DateTime day, PrimaryRates? rates) {
    if (!identical(_summed, widget.transactions) ||
        !identical(_summedAt, rates) ||
        _summedOn != day) {
      _flows = categoryFlowsFor(
        rates?.transactions(widget.transactions) ?? widget.transactions,
        day,
      );
      _summed = widget.transactions;
      _summedAt = rates;
      _summedOn = day;
    }
    return _flows;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final roomy = ref.watch(viewModeProvider) == ViewMode.standard;
    final wide = roomy && width >= kCategoriesSidePanelBreakpoint;
    final now = clock.now();
    final rates = ref.watch(primaryRatesProvider);
    final flows = _flowsOn(DateTime(now.year, now.month, now.day), rates);
    final table = CategoryTable(
      categories: widget.categories,
      flows: flows,
      monthlyBudgets: widget.monthlyBudgets,
      currencySymbol: widget.currencySymbol,
      format: widget.format,
      onOpen: (c) {
        if (wide) {
          setState(() => _selectedName = c.name);
        } else {
          context.push(CategoryDetailRoute.location(name: c.name));
        }
      },
      actionsFor: widget.actionsFor,
    );
    if (!wide) return table;

    final selected = _selectedCategory(flows);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: table),
        const SizedBox(width: 24),
        SizedBox(
          width: 360,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EssentialCategorySwitch(name: selected.name),
              const SizedBox(height: 8),
              CategoryDetailPanel(
                key: ValueKey(selected.name),
                stats: CategoryStats.of(
                  selected.name,
                  transactions: widget.transactions,
                  now: now,
                  rates: rates,
                ),
                currencySymbol: widget.currencySymbol,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The chosen category while it is still listed, else the one with the most
  /// spent this month, as the first thing a reader looks for.
  Category _selectedCategory(Map<String, CategoryFlow> flows) {
    for (final c in widget.categories) {
      if (c.name == _selectedName) return c;
    }
    var best = widget.categories.first;
    for (final c in widget.categories) {
      final spent = flows[c.name]?.spentMonth ?? 0;
      if (spent > (flows[best.name]?.spentMonth ?? 0)) best = c;
    }
    return best;
  }
}

class _CategoryActions extends ConsumerWidget {
  final Category category;
  const _CategoryActions({required this.category});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: context.l10n.deleteCategoryTitle,
      message: context.l10n.deleteCategoryMessage(category.name),
      confirmLabel: context.l10n.deleteCategoryTitle,
    );
    if (confirmed == true) {
      final service = ref.read(apiServiceProvider);
      if (service != null) {
        try {
          await service.deleteCategory(category.id);
          ref.invalidate(categoriesProvider);
        } catch (e) {
          if (context.mounted) {
            reportError(
              context,
              context.l10n.failedToDeleteCategory(readableError(e)),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EntityHeaderActions(
      onLink: () => showEntityLinkingDialog(
        context: context,
        ref: ref,
        sourceType: EntityLinkingSourceType.category,
        sourceName: category.name,
      ),
      onEdit: () => showCategoryFormDialog(
        context: context,
        ref: ref,
        category: category,
      ),
      onDelete: () => _delete(context, ref),
    );
  }
}

class _TagCard extends ConsumerWidget {
  final Tag tag;
  const _TagCard({required this.tag});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: context.l10n.deleteTagTitle,
      message: context.l10n.deleteTagMessage(tag.name),
      confirmLabel: context.l10n.deleteTagTitle,
    );
    if (confirmed == true) {
      final service = ref.read(apiServiceProvider);
      if (service != null) {
        try {
          await service.deleteTag(tag.id);
          ref.invalidate(tagsProvider);
        } catch (e) {
          if (context.mounted) {
            reportError(
              context,
              context.l10n.failedToDeleteTag(readableError(e)),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    return Card(
      color: colors.surface,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.border, width: 1.5),
      ),
      child: InkWell(
        onTap: () => context.go(TransactionsRoute.location(tags: [tag.name])),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.accent.hi.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      LucideIcons.tag,
                      color: colors.accent.hi,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '#${tag.name}',
                      style: TextStyle(
                        fontFamily: AppTypography.headingFont,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: colors.text,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  EntityHeaderActions(
                    onLink: () => showEntityLinkingDialog(
                      context: context,
                      ref: ref,
                      sourceType: EntityLinkingSourceType.tag,
                      sourceName: tag.name,
                    ),
                    onEdit: () =>
                        showTagFormDialog(context: context, ref: ref, tag: tag),
                    onDelete: () => _delete(context, ref),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagRow extends ConsumerWidget {
  final Tag tag;
  const _TagRow({required this.tag});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: context.l10n.deleteTagTitle,
      message: context.l10n.deleteTagMessage(tag.name),
      confirmLabel: context.l10n.deleteTagTitle,
    );
    if (confirmed == true) {
      final service = ref.read(apiServiceProvider);
      if (service != null) {
        try {
          await service.deleteTag(tag.id);
          ref.invalidate(tagsProvider);
        } catch (e) {
          if (context.mounted) {
            reportError(
              context,
              context.l10n.failedToDeleteTag(readableError(e)),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(TransactionsRoute.location(tags: [tag.name])),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.tag, color: colors.accent.hi, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '#${tag.name}',
                  style: TextStyle(
                    fontFamily: AppTypography.headingFont,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: colors.text,
                  ),
                ),
              ),
              EntityHeaderActions(
                onLink: () => showEntityLinkingDialog(
                  context: context,
                  ref: ref,
                  sourceType: EntityLinkingSourceType.tag,
                  sourceName: tag.name,
                ),
                onEdit: () =>
                    showTagFormDialog(context: context, ref: ref, tag: tag),
                onDelete: () => _delete(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesTagsSearchBox extends ConsumerStatefulWidget {
  final String searchQuery;
  final Uri uri;

  const _CategoriesTagsSearchBox({
    required this.searchQuery,
    required this.uri,
  });

  @override
  ConsumerState<_CategoriesTagsSearchBox> createState() =>
      _CategoriesTagsSearchBoxState();
}

class _CategoriesTagsSearchBoxState
    extends ConsumerState<_CategoriesTagsSearchBox> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant _CategoriesTagsSearchBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _controller.text &&
        widget.searchQuery != oldWidget.searchQuery) {
      _controller.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(offset: widget.searchQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    context.go(RouteQuery.withSearch(widget.uri, val));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);

    return SizedBox(
      width: 220,
      height: 36,
      child: TextField(
        controller: _controller,
        onChanged: _onSearchChanged,
        style: TextStyle(color: colors.text, fontSize: 13),
        decoration: InputDecoration(
          hintText: fun.search,
          hintStyle: TextStyle(color: colors.text3, fontSize: 13),
          prefixIcon: Icon(LucideIcons.search, size: 15, color: colors.text3),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  tooltip: context.l10n.clear,
                  icon: Icon(LucideIcons.x, size: 14, color: colors.text3),
                  onPressed: () {
                    _controller.clear();
                    _onSearchChanged('');
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              : null,
          filled: true,
          fillColor: colors.surface2,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colors.accent.acc, width: 1.5),
          ),
        ),
      ),
    );
  }
}
