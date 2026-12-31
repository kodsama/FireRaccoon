import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../providers/data_providers.dart';
import '../providers/main_accounts_provider.dart';
import '../providers/prognosis_settings_provider.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/theme_provider.dart';
import '../providers/undo_history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../utils/locale_formatting.dart';
import '../utils/main_accounts.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../widgets/ahead_cushion.dart';
import '../widgets/ahead_what_if.dart';
import '../widgets/entity_list_layout.dart';
import '../widgets/fire_card.dart';
import '../widgets/loading_body.dart';
import '../widgets/name_filter_dialog.dart';
import '../widgets/not_connected_view.dart';
import '../widgets/prognosis_band_chart.dart';
import '../widgets/words_filter_dialog.dart';

/// Deep-link alias — use [ProjectionScreen] / `/projection` in the app shell.
class PrognosisScreen extends StatelessWidget {
  const PrognosisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PrognosisView();
  }
}

/// Account balance projection from scheduled and recurring cash flow.
class PrognosisView extends ConsumerStatefulWidget {
  const PrognosisView({super.key});

  @override
  ConsumerState<PrognosisView> createState() => _PrognosisViewState();
}

class _PrognosisViewState extends ConsumerState<PrognosisView> {
  static const _cushionKey = 'aheadCushion';
  static const _accountKey = 'aheadAccount';

  late String? _selectedAccountId = ref
      .read(sharedPreferencesProvider)
      .getString(_accountKey);
  late double? _cushion = ref
      .read(sharedPreferencesProvider)
      .getDouble(_cushionKey);
  AheadWhatIf? _whatIf;

  /// The margin under the thumb, saved only once the slider is let go so one
  /// drag is one undo entry.
  double? _marginDraft;
  final _inclusionKey = GlobalKey();

  void _selectAccount(String? id) {
    if (id == null) return;
    setState(() => _selectedAccountId = id);
    ref.read(sharedPreferencesProvider).setString(_accountKey, id);
  }

  void _setCushion(double? value) {
    setState(() => _cushion = value);
    final prefs = ref.read(sharedPreferencesProvider);
    if (value == null) {
      prefs.remove(_cushionKey);
    } else {
      prefs.setDouble(_cushionKey, value);
    }
  }

  /// Accounts worth forecasting: open, and with a forecast to show.
  ///
  /// A closed account has nothing ahead of it, so offering one is offering a
  /// projection of nothing.
  List<Account> _visibleAccounts(
    List<Account> accounts,
    AccountPrognosisResult prognosis,
  ) {
    return accounts
        .where(
          (account) =>
              account.active && prognosis.forAccount(account.id) != null,
        )
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    final settings = ref.watch(prognosisSettingsProvider);
    final accountsAsync = ref.watch(accountsProvider);

    return accountsAsync.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => accountsAsync.isLoading
          ? const LoadingBody()
          : LoadFailureView(
              error: error,
              message: l10n.errorGeneric(readableError(error)),
            ),
      data: (accounts) {
        final prognosis = ref.watch(accountPrognosisProvider);
        final activeJars = (ref.watch(piggyBanksProvider).value ?? const [])
            .where((jar) => jar.active)
            .toList();
        final visibleAccounts = _visibleAccounts(accounts, prognosis);
        final saved = visibleAccounts
            .where((a) => a.id == _selectedAccountId)
            .firstOrNull;
        final selectedId =
            (saved ??
                    aheadOpeningAccount(
                      forecastable: visibleAccounts,
                      mainAccounts: ref.watch(mainAccountsProvider),
                      transactions:
                          ref.watch(transactionsProvider).value ?? const [],
                    ))
                ?.id;
        final selected = selectedId == null
            ? null
            : prognosis.forAccount(selectedId);
        final selectedAccount = selectedId == null
            ? null
            : accounts.where((a) => a.id == selectedId).firstOrNull;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.aheadTitle,
                style: context.textTheme.titleLarge?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.prognosisSummaryHint,
                style: TextStyle(
                  fontSize: 14,
                  color: context.colors.text2,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 8),
              _SourcesLine(
                inclusion: settings.inclusion,
                onChange: () {
                  final target = _inclusionKey.currentContext;
                  if (target != null) {
                    Scrollable.ensureVisible(
                      target,
                      duration: const Duration(milliseconds: 300),
                    );
                  }
                },
              ),
              const SizedBox(height: 20),
              if (selected != null && selectedAccount != null) ...[
                _KeyMoments(
                  prognosis: selected,
                  account: selectedAccount,
                  format: format,
                  cushion: _cushion,
                ),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 14),
              _ChartPanel(
                prognosis: prognosis,
                selected: selected,
                selectedAccount: selectedAccount,
                visibleAccounts: visibleAccounts,
                selectedAccountId: selectedId,
                format: format,
                cushion: _cushion,
                incomeEnd: incomeEndOutlook(
                  recurrences:
                      ref.watch(recurrencesProvider).asData?.value ?? const [],
                  transactions:
                      ref.watch(transactionsProvider).asData?.value ?? const [],
                  liquidBalance: ref.watch(mainAccountsBalanceProvider),
                  reference: DateTime.now(),
                  horizonEnd: prognosis.horizonEnd,
                ),
                whatIf: _whatIf,
                marginPercent: _marginDraft ?? settings.marginPercent,
                horizon: settings.horizon,
                customHorizonDate: settings.customHorizonDate,
                onAccountChanged: (id) => _selectAccount(id),
                onMarginChanged: (value) =>
                    setState(() => _marginDraft = value),
                onMarginChangeEnd: (value) {
                  setState(() => _marginDraft = null);
                  final previous = settings.marginPercent;
                  final next = value.clamp(0, 50).toDouble();
                  ref
                      .read(prognosisSettingsProvider.notifier)
                      .setMarginPercent(next);
                  if (previous == next) return;
                  ref
                      .read(undoHistoryProvider.notifier)
                      .record(
                        title: ref
                            .container
                            .l10n
                            .undoActionTypePrognosisMarginPercent,
                        details: ref.container.l10n
                            .historyDetailProjectionMargin(
                              previous.toStringAsFixed(1),
                              next.toStringAsFixed(1),
                            ),
                        type: UndoActionType.prognosisMarginPercent,
                        undoPayload: {'marginPercent': previous},
                        redoPayload: {'marginPercent': next},
                      );
                },
                onHorizonChanged: (horizon) {
                  final previous = settings.horizon;
                  ref
                      .read(prognosisSettingsProvider.notifier)
                      .setHorizon(horizon);
                  ref
                      .read(undoHistoryProvider.notifier)
                      .record(
                        title:
                            ref.container.l10n.undoActionTypePrognosisHorizon,
                        details: ref.container.l10n
                            .historyDetailProjectionHorizon(
                              previous.name,
                              horizon.name,
                            ),
                        type: UndoActionType.prognosisHorizon,
                        undoPayload: {'horizon': previous.name},
                        redoPayload: {'horizon': horizon.name},
                      );
                },
                onCustomDateChanged: (date) {
                  final previous = settings.horizon;
                  final previousDate = settings.customHorizonDate;
                  final notifier = ref.read(prognosisSettingsProvider.notifier);
                  notifier.setCustomHorizonDate(date);
                  notifier.setHorizon(PrognosisHorizon.customDate);
                  ref
                      .read(undoHistoryProvider.notifier)
                      .record(
                        title:
                            ref.container.l10n.undoActionTypePrognosisHorizon,
                        details: ref.container.l10n
                            .historyDetailProjectionHorizon(
                              previous.name,
                              format.formatIsoDate(date),
                            ),
                        type: UndoActionType.prognosisHorizon,
                        undoPayload: {
                          'horizon': previous.name,
                          if (previousDate != null)
                            'customHorizonDate': previousDate.toIso8601String(),
                        },
                        redoPayload: {
                          'horizon': PrognosisHorizon.customDate.name,
                          'customHorizonDate': date.toIso8601String(),
                        },
                      );
                },
              ),
              if (selected != null && selectedAccount != null) ...[
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cushionCard = AheadCushionCard(
                      key: ValueKey('cushion-$selectedId'),
                      cushion: _cushion,
                      currency: selectedAccount.currencySymbol,
                      timeline: selected.timeline,
                      onChanged: _setCushion,
                    );
                    final whatIfCard = AheadWhatIfCard(
                      key: ValueKey('whatif-$selectedId'),
                      timeline: selected.timeline,
                      currency: selectedAccount.currencySymbol,
                      format: format,
                      onChanged: (value) => setState(() => _whatIf = value),
                    );
                    if (constraints.maxWidth < 720) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          cushionCard,
                          const SizedBox(height: 12),
                          whatIfCard,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cushionCard),
                        const SizedBox(width: 12),
                        Expanded(child: whatIfCard),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                _UpcomingPanel(
                  events: selected.events,
                  horizonEnd: prognosis.horizonEnd,
                  account: selectedAccount,
                  format: format,
                ),
                const SizedBox(height: 20),
              ],
              if (activeJars.isNotEmpty) ...[
                _JarsPanel(jars: activeJars, format: format),
                const SizedBox(height: 20),
              ],
              const FireCard(),
              const SizedBox(height: 20),
              Text(l10n.yourAccounts, style: context.textTheme.titleLarge),
              const SizedBox(height: 16),
              EntityListLayout(
                gridItems: visibleAccounts
                    .map(
                      (account) => _AccountPrognosisCard(
                        account: account,
                        prognosis: prognosis.forAccount(account.id)!,
                        format: format,
                        onTap: () => _selectAccount(account.id),
                        selected: account.id == selectedId,
                      ),
                    )
                    .toList(),
                compactItems: visibleAccounts
                    .map(
                      (account) => _AccountPrognosisCompactRow(
                        account: account,
                        prognosis: prognosis.forAccount(account.id)!,
                        format: format,
                        onTap: () => _selectAccount(account.id),
                        selected: account.id == selectedId,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              _InclusionPanel(
                key: _inclusionKey,
                inclusion: settings.inclusion,
                categories: [
                  for (final category
                      in ref.watch(categoriesProvider).value ??
                          const <Category>[])
                    category.name,
                ],
                tags: [
                  for (final tag
                      in ref.watch(tagsProvider).value ?? const <Tag>[])
                    tag.name,
                ],
                onChanged: (inclusion) {
                  final previous = settings.inclusion;
                  ref
                      .read(prognosisSettingsProvider.notifier)
                      .setInclusion(inclusion);
                  ref
                      .read(undoHistoryProvider.notifier)
                      .record(
                        title:
                            ref.container.l10n.undoActionTypePrognosisInclusion,
                        details:
                            ref.container.l10n.historyDetailProjectionInclusion,
                        type: UndoActionType.prognosisInclusion,
                        undoPayload: previous.toJson(),
                        redoPayload: inclusion.toJson(),
                      );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChartPanel extends StatelessWidget {
  final AccountPrognosisResult prognosis;
  final AccountPrognosis? selected;
  final Account? selectedAccount;
  final List<Account> visibleAccounts;
  final String? selectedAccountId;
  final LocaleFormatting format;
  final double? cushion;
  final IncomeEndOutlook? incomeEnd;
  final AheadWhatIf? whatIf;
  final double marginPercent;
  final PrognosisHorizon horizon;
  final DateTime? customHorizonDate;
  final ValueChanged<String?> onAccountChanged;
  final ValueChanged<double> onMarginChanged;
  final ValueChanged<double> onMarginChangeEnd;
  final ValueChanged<PrognosisHorizon> onHorizonChanged;
  final ValueChanged<DateTime> onCustomDateChanged;

  const _ChartPanel({
    required this.prognosis,
    required this.selected,
    required this.selectedAccount,
    required this.visibleAccounts,
    required this.selectedAccountId,
    required this.format,
    required this.cushion,
    required this.incomeEnd,
    required this.whatIf,
    required this.marginPercent,
    required this.horizon,
    required this.customHorizonDate,
    required this.onAccountChanged,
    required this.onMarginChanged,
    required this.onMarginChangeEnd,
    required this.onHorizonChanged,
    required this.onCustomDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return _Panel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.prognosisPredictedBalances,
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                // On a phone the two pickers each get half a row, too narrow for
                // an account name, so they stack.
                final account = _AccountPicker(
                  accounts: visibleAccounts,
                  selectedAccountId: selectedAccountId,
                  label: l10n.prognosisSelectAccount,
                  onAccountChanged: onAccountChanged,
                );
                final horizonPicker = _HorizonPicker(
                  horizon: horizon,
                  customDate: customHorizonDate,
                  format: format,
                  onHorizonChanged: onHorizonChanged,
                  onCustomDateChanged: onCustomDateChanged,
                );
                if (constraints.maxWidth < 520) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      account,
                      const SizedBox(height: 12),
                      horizonPicker,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: account),
                    const SizedBox(width: 12),
                    Expanded(child: horizonPicker),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.prognosisMarginLabel,
                    style: TextStyle(color: colors.text2, fontSize: 13),
                  ),
                ),
                Text(
                  l10n.prognosisMarginDetail(marginPercent.round().toString()),
                  style: TextStyle(color: colors.text3, fontSize: 11),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                value: marginPercent,
                min: 0,
                max: 50,
                divisions: 10,
                label: '${marginPercent.round()}%',
                onChanged: onMarginChanged,
                onChangeEnd: onMarginChangeEnd,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.prognosisBandLegend,
              style: TextStyle(fontSize: 11, color: colors.text3),
            ),
            const SizedBox(height: 10),
            if (selected != null && selectedAccount != null)
              PrognosisBandChart(
                height: 220,
                timeline: selected!.timeline,
                markerEndOfMonth: prognosis.endOfThisMonth,
                markerEndOfNextMonth: prognosis.endOfNextMonth,
                horizonEnd: prognosis.horizonEnd,
                incomeEnds: [for (final end in incomeEnd?.ends ?? []) end.date],
                incomeEndLabel: incomeEnd == null
                    ? null
                    : l10n.aheadIncomeEndsMarker,
                cushion: cushion,
                cushionLabel: cushion == null
                    ? null
                    : l10n.aheadCushionLine(
                        format.formatMoney(
                          cushion!,
                          selectedAccount!.currencySymbol,
                          decimalDigits: 0,
                        ),
                      ),
                whatIf: whatIf == null
                    ? null
                    : applyWhatIf(selected!.timeline, whatIf!),
                formatValue: (value) => format.formatMoney(
                  value,
                  selectedAccount!.currencySymbol,
                  decimalDigits: 0,
                ),
              )
            else
              const SizedBox(height: 220),
            if (incomeEnd != null) ...[
              const SizedBox(height: 10),
              Text(
                _incomeEndText(l10n, incomeEnd!),
                style: TextStyle(fontSize: 13, color: colors.text2),
              ),
            ],
            if (selected != null && selectedAccount != null) ...[
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),
              _SelectedAccountBalances(
                account: selectedAccount!,
                prognosis: selected!,
                format: format,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _incomeEndText(AppLocalizations l10n, IncomeEndOutlook outlook) {
    final first = outlook.ends.first;
    final date = DateFormat.MMMMd(l10n.localeName).format(first.date);
    final months = outlook.runwayMonths;
    if (months == null) return l10n.aheadIncomeEndsLine(first.name, date);
    return l10n.aheadIncomeEndsRunwayLine(
      first.name,
      date,
      NumberFormat.decimalPatternDigits(
        locale: l10n.localeName,
        decimalDigits: 1,
      ).format(months),
    );
  }
}

class _SelectedAccountBalances extends StatelessWidget {
  final Account account;
  final AccountPrognosis prognosis;
  final LocaleFormatting format;

  const _SelectedAccountBalances({
    required this.account,
    required this.prognosis,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final currency = account.currencySymbol;
    final dateFormat = DateFormat.yMMMd();

    final milestoneRows = prognosisDisplayMilestones
        .map(
          (milestone) => _BalanceRow(
            label: l10n.labelForPrognosisMilestone(milestone),
            value: format.formatMoney(
              prognosis.milestone(milestone).expected,
              currency,
            ),
            warning:
                prognosis.hasNegativeRisk &&
                prognosis.milestone(milestone).expected <= 0,
          ),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BalanceRow(
          label: l10n.prognosisCurrentBalance,
          value: format.formatMoney(prognosis.currentBalance, currency),
          emphasized: true,
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns = constraints.maxWidth >= 480;
            if (!twoColumns) {
              return Column(children: milestoneRows);
            }
            return Wrap(
              spacing: 16,
              runSpacing: 0,
              children: milestoneRows
                  .map(
                    (row) => SizedBox(
                      width: (constraints.maxWidth - 16) / 2,
                      child: row,
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: _BalanceRow(
                label: l10n.prognosisMinBalance,
                value: format.formatMoney(
                  prognosis.endOfMonth.pessimistic,
                  currency,
                ),
                color: colors.danger,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _BalanceRow(
                label: l10n.prognosisMaxBalance,
                value: format.formatMoney(
                  prognosis.endOfMonth.optimistic,
                  currency,
                ),
                color: colors.success,
              ),
            ),
          ],
        ),
        if (prognosis.firstNegativeDate != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.danger.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.danger.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.triangleAlert, size: 16, color: colors.danger),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.prognosisNegativeOn(
                      dateFormat.format(prognosis.firstNegativeDate!),
                    ),
                    style: TextStyle(
                      color: colors.danger,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// What the forecast counts and leaves out, stated above the chart, so whether
/// card payments or loan repayments are in the line is clear without
/// scrolling to the switches at the bottom.
class _SourcesLine extends StatelessWidget {
  final PrognosisInclusionOptions inclusion;
  final VoidCallback onChange;

  const _SourcesLine({required this.inclusion, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final sources = {
      l10n.prognosisIncludeScheduled: inclusion.includeScheduledTransactions,
      l10n.prognosisIncludeRecurring: inclusion.includeRecurringTransactions,
      l10n.prognosisIncludeBills: inclusion.includeBills,
      l10n.prognosisIncludeIncome: inclusion.includeIncome,
      l10n.prognosisIncludeExpenses: inclusion.includeExpenses,
      l10n.prognosisIncludeTransfers: inclusion.includeTransfers,
      l10n.prognosisIncludeCreditCards: inclusion.includeCreditCards,
      l10n.prognosisIncludeLiabilities: inclusion.includeLiabilities,
    };
    String names(bool counted) => [
      for (final entry in sources.entries)
        if (entry.value == counted) entry.key,
    ].join(', ');
    final counted = names(true);
    final leftOut = names(false);
    final style = TextStyle(fontSize: 13, color: colors.text2, height: 1.35);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        if (counted.isNotEmpty)
          Text(l10n.prognosisCountsLine(counted), style: style),
        if (leftOut.isNotEmpty)
          Text(
            l10n.prognosisLeavesOutLine(leftOut),
            style: style.copyWith(color: colors.warning),
          ),
        TextButton(
          onPressed: onChange,
          child: Text(l10n.prognosisChangeSources),
        ),
      ],
    );
  }
}

class _InclusionPanel extends StatelessWidget {
  final PrognosisInclusionOptions inclusion;
  final ValueChanged<PrognosisInclusionOptions> onChanged;

  final List<String> categories;
  final List<String> tags;

  const _InclusionPanel({
    super.key,
    required this.inclusion,
    required this.onChanged,
    required this.categories,
    required this.tags,
  });

  Future<void> _leaveOutCategories(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await showNamesFilterDialog(
      context: context,
      title: l10n.category,
      emptyLabel: l10n.noCategoriesFound,
      names: categories,
      selected: inclusion.excludedCategories,
      icon: LucideIcons.folder,
    );
    if (picked == null) return;
    onChanged(inclusion.copyWith(excludedCategories: picked));
  }

  Future<void> _leaveOutTags(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await showNamesFilterDialog(
      context: context,
      title: l10n.filterTag,
      emptyLabel: l10n.noTagsFound,
      names: tags,
      selected: inclusion.excludedTags,
      icon: LucideIcons.tag,
    );
    if (picked == null) return;
    onChanged(inclusion.copyWith(excludedTags: picked));
  }

  Future<void> _leaveOutWords(BuildContext context) async {
    final words = await showWordsFilterDialog(
      context,
      words: inclusion.excludedWords.isEmpty ? null : inclusion.excludedWords,
    );
    if (words == null) return;
    onChanged(inclusion.copyWith(excludedWords: words.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return _Panel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.prognosisIncludeSources,
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InclusionChip(
                  label: l10n.prognosisIncludeScheduled,
                  selected: inclusion.includeScheduledTransactions,
                  onChanged: (value) => onChanged(
                    inclusion.copyWith(includeScheduledTransactions: value),
                  ),
                ),
                _InclusionChip(
                  label: l10n.prognosisIncludeRecurring,
                  selected: inclusion.includeRecurringTransactions,
                  onChanged: (value) => onChanged(
                    inclusion.copyWith(includeRecurringTransactions: value),
                  ),
                ),
                _InclusionChip(
                  label: l10n.prognosisIncludeBills,
                  selected: inclusion.includeBills,
                  onChanged: (value) =>
                      onChanged(inclusion.copyWith(includeBills: value)),
                ),
                _InclusionChip(
                  label: l10n.prognosisIncludeIncome,
                  selected: inclusion.includeIncome,
                  onChanged: (value) =>
                      onChanged(inclusion.copyWith(includeIncome: value)),
                ),
                _InclusionChip(
                  label: l10n.prognosisIncludeExpenses,
                  selected: inclusion.includeExpenses,
                  onChanged: (value) =>
                      onChanged(inclusion.copyWith(includeExpenses: value)),
                ),
                _InclusionChip(
                  label: l10n.prognosisIncludeTransfers,
                  selected: inclusion.includeTransfers,
                  onChanged: (value) =>
                      onChanged(inclusion.copyWith(includeTransfers: value)),
                ),
                _InclusionChip(
                  label: l10n.prognosisIncludeCreditCards,
                  selected: inclusion.includeCreditCards,
                  onChanged: (value) =>
                      onChanged(inclusion.copyWith(includeCreditCards: value)),
                ),
                _InclusionChip(
                  label: l10n.prognosisIncludeLiabilities,
                  selected: inclusion.includeLiabilities,
                  onChanged: (value) =>
                      onChanged(inclusion.copyWith(includeLiabilities: value)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Tooltip(
              message: l10n.prognosisLeaveOutHelp,
              child: Text(
                l10n.prognosisLeaveOut,
                style: context.textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in inclusion.excludedCategories)
                  _LeftOutChip(
                    icon: LucideIcons.folder,
                    label: category,
                    onDeleted: () => onChanged(
                      inclusion.copyWith(
                        excludedCategories: {...inclusion.excludedCategories}
                          ..remove(category),
                      ),
                    ),
                  ),
                for (final tag in inclusion.excludedTags)
                  _LeftOutChip(
                    icon: LucideIcons.tag,
                    label: tag,
                    onDeleted: () => onChanged(
                      inclusion.copyWith(
                        excludedTags: {...inclusion.excludedTags}..remove(tag),
                      ),
                    ),
                  ),
                if (inclusion.excludedWords.isNotEmpty)
                  _LeftOutChip(
                    icon: LucideIcons.textSearch,
                    label: '"${inclusion.excludedWords}"',
                    onDeleted: () =>
                        onChanged(inclusion.copyWith(excludedWords: '')),
                  ),
                ActionChip(
                  avatar: const Icon(LucideIcons.plus, size: 14),
                  label: Text(l10n.category),
                  onPressed: () => _leaveOutCategories(context),
                ),
                ActionChip(
                  avatar: const Icon(LucideIcons.plus, size: 14),
                  label: Text(l10n.filterTag),
                  onPressed: () => _leaveOutTags(context),
                ),
                ActionChip(
                  avatar: const Icon(LucideIcons.plus, size: 14),
                  label: Text(l10n.filterWords),
                  onPressed: () => _leaveOutWords(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LeftOutChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onDeleted;

  const _LeftOutChip({
    required this.icon,
    required this.label,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InputChip(
      avatar: Icon(icon, size: 14, color: colors.danger),
      label: Text(label, style: TextStyle(fontSize: 12, color: colors.text)),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: colors.danger.withValues(alpha: 0.5)),
      backgroundColor: colors.surface2,
      onDeleted: onDeleted,
    );
  }
}

class _InclusionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  const _InclusionChip({
    required this.label,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? colors.accent.acc : colors.text2,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      side: BorderSide(
        color: selected
            ? colors.accent.acc.withValues(alpha: 0.6)
            : colors.border,
      ),
      backgroundColor: colors.surface2,
      selectedColor: colors.accent.acc.withValues(alpha: 0.14),
      onSelected: onChanged,
    );
  }
}

class _AccountPrognosisCard extends StatelessWidget {
  final Account account;
  final AccountPrognosis prognosis;
  final LocaleFormatting format;
  final VoidCallback onTap;
  final bool selected;

  const _AccountPrognosisCard({
    required this.account,
    required this.prognosis,
    required this.format,
    required this.onTap,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final currency = account.currencySymbol;
    final dateFormat = DateFormat.yMMMd();
    final isLiability = account.type == 'liability';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 340,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? colors.surface2 : colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: prognosis.hasNegativeRisk
                ? colors.danger
                : selected
                ? colors.accent.acc
                : colors.border,
            width: prognosis.hasNegativeRisk || selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isLiability ? LucideIcons.creditCard : LucideIcons.landmark,
                  color: prognosis.hasNegativeRisk
                      ? colors.danger
                      : colors.accent.acc,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    account.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _BalanceRow(
              label: l10n.prognosisCurrentBalance,
              value: format.formatMoney(prognosis.currentBalance, currency),
            ),
            for (final milestone in prognosisDisplayMilestones)
              _BalanceRow(
                label: l10n.labelForPrognosisMilestone(milestone),
                value: format.formatMoney(
                  prognosis.milestone(milestone).expected,
                  currency,
                ),
                emphasized: milestone == PrognosisMilestone.endOfMonth,
                warning:
                    prognosis.hasNegativeRisk &&
                    prognosis.milestone(milestone).expected <= 0,
              ),
            const Divider(height: 16),
            _BalanceRow(
              label: l10n.prognosisMinBalance,
              value: format.formatMoney(
                prognosis.endOfMonth.pessimistic,
                currency,
              ),
              color: colors.danger,
            ),
            _BalanceRow(
              label: l10n.prognosisMaxBalance,
              value: format.formatMoney(
                prognosis.endOfMonth.optimistic,
                currency,
              ),
              color: colors.success,
            ),
            if (prognosis.firstNegativeDate != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.prognosisNegativeOn(
                  dateFormat.format(prognosis.firstNegativeDate!),
                ),
                style: TextStyle(
                  color: colors.danger,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountPrognosisCompactRow extends StatelessWidget {
  final Account account;
  final AccountPrognosis prognosis;
  final LocaleFormatting format;
  final VoidCallback onTap;
  final bool selected;

  const _AccountPrognosisCompactRow({
    required this.account,
    required this.prognosis,
    required this.format,
    required this.onTap,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final currency = account.currencySymbol;
    final isLiability = account.type == 'liability';
    final endOfMonth = prognosis.milestone(PrognosisMilestone.endOfMonth);

    return InkWell(
      onTap: onTap,
      child: Container(
        color: selected ? colors.surface2 : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(
          children: [
            Icon(
              isLiability ? LucideIcons.creditCard : LucideIcons.landmark,
              color: prognosis.hasNegativeRisk ? colors.danger : colors.text2,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.labelForPrognosisMilestone(PrognosisMilestone.endOfMonth)}: '
                    '${format.formatMoney(endOfMonth.expected, currency)}',
                    style: TextStyle(color: colors.text3, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l10n.prognosisMinBalance}: '
                    '${format.formatMoney(prognosis.endOfMonth.pessimistic, currency)} · '
                    '${l10n.prognosisMaxBalance}: '
                    '${format.formatMoney(prognosis.endOfMonth.optimistic, currency)}',
                    style: TextStyle(color: colors.text3, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  format.formatMoney(prognosis.currentBalance, currency),
                  style: TextStyle(
                    fontFamily: AppTypography.figureFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: prognosis.currentBalance < 0
                        ? colors.danger
                        : colors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.prognosisCurrentBalance,
                  style: TextStyle(color: colors.text3, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;
  final bool warning;
  final Color? color;

  const _BalanceRow({
    required this.label,
    required this.value,
    this.emphasized = false,
    this.warning = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: emphasized ? 13 : 12,
                color: colors.text3,
                fontWeight: emphasized ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w700,
              fontSize: emphasized ? 18 : 14,
              color: color ?? (warning ? colors.danger : colors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizon chooser. Every entry but the last stands on its own; the last is a
/// day taken from a calendar, and choosing it asks for that day before the
/// horizon moves, so the forecast never runs to a date nobody named.
class _HorizonPicker extends StatefulWidget {
  const _HorizonPicker({
    required this.horizon,
    required this.customDate,
    required this.format,
    required this.onHorizonChanged,
    required this.onCustomDateChanged,
  });

  final PrognosisHorizon horizon;
  final DateTime? customDate;
  final LocaleFormatting format;
  final ValueChanged<PrognosisHorizon> onHorizonChanged;
  final ValueChanged<DateTime> onCustomDateChanged;

  @override
  State<_HorizonPicker> createState() => _HorizonPickerState();
}

class _HorizonPickerState extends State<_HorizonPicker> {
  /// What the dropdown shows. It parts from the settings for as long as the
  /// calendar is open, since picking the date entry is only a request for one.
  late PrognosisHorizon _shown = widget.horizon;

  @override
  void didUpdateWidget(_HorizonPicker old) {
    super.didUpdateWidget(old);
    if (widget.horizon != old.horizon) _shown = widget.horizon;
  }

  String _label(AppLocalizations l10n, PrognosisHorizon value) {
    final picked = widget.customDate;
    if (value.needsDate && picked != null) {
      return l10n.prognosisHorizonUntil(widget.format.formatMediumDate(picked));
    }
    return l10n.labelForPrognosisHorizon(value);
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final stored = widget.customDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: stored != null && !stored.isBefore(tomorrow)
          ? stored
          : tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime(today.year + 10, today.month, today.day),
    );
    if (!mounted) return;
    if (picked == null) {
      setState(() => _shown = widget.horizon);
      return;
    }
    widget.onCustomDateChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          // A FormField keeps the value it was last given rather than the one
          // it is handed, so the key puts a cancelled pick back.
          child: DropdownButtonFormField<PrognosisHorizon>(
            key: ValueKey(_shown),
            initialValue: _shown,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.prognosisHorizonLabel,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: PrognosisHorizon.values
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: Text(_label(l10n, value)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => _shown = value);
              if (value.needsDate) {
                _pickDate();
                return;
              }
              widget.onHorizonChanged(value);
            },
          ),
        ),
        if (widget.horizon.needsDate)
          IconButton(
            icon: const Icon(LucideIcons.calendar, size: 18),
            tooltip: l10n.prognosisHorizonCustomDate,
            onPressed: _pickDate,
          ),
      ],
    );
  }
}

/// Account chooser: a dropdown that filters as it is typed into.
///
/// Opening it lists every account, which is what a dropdown is for; a ledger
/// with dozens of them is unusable that way, which is why typing narrows the
/// list rather than replacing it.
class _AccountPicker extends StatefulWidget {
  const _AccountPicker({
    required this.accounts,
    required this.selectedAccountId,
    required this.label,
    required this.onAccountChanged,
  });

  final List<Account> accounts;
  final String? selectedAccountId;
  final String label;
  final ValueChanged<String?> onAccountChanged;

  @override
  State<_AccountPicker> createState() => _AccountPickerState();
}

class _AccountPickerState extends State<_AccountPicker> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.text = _selectedName ?? '';
    _focusNode.addListener(_restoreSelectedName);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_restoreSelectedName);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  String? get _selectedName => widget.accounts
      .where((account) => account.id == widget.selectedAccountId)
      .firstOrNull
      ?.name;

  /// Letters typed that matched nothing would otherwise stay in the field,
  /// naming an account other than the one the chart is drawing.
  void _restoreSelectedName() {
    if (_focusNode.hasFocus) return;
    final name = _selectedName ?? '';
    if (_controller.text != name) _controller.text = name;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      controller: _controller,
      focusNode: _focusNode,
      initialSelection: widget.selectedAccountId,
      enableFilter: true,
      requestFocusOnTap: true,
      expandedInsets: EdgeInsets.zero,
      menuHeight: 320,
      label: Text(widget.label),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dropdownMenuEntries: [
        for (final account in widget.accounts)
          DropdownMenuEntry(value: account.id, label: account.name),
      ],
      onSelected: (id) {
        if (id != null) widget.onAccountChanged(id);
      },
    );
  }
}

/// White card with the rounded border the Ahead cards share.
class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      child: child,
    );
  }
}

/// The three numbers read before the chart: where the account stands now,
/// how low it dips, and where it lands at the end of the horizon.
class _KeyMoments extends StatelessWidget {
  final AccountPrognosis prognosis;
  final Account account;
  final LocaleFormatting format;
  final double? cushion;

  const _KeyMoments({
    required this.prognosis,
    required this.account,
    required this.format,
    required this.cushion,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final currency = account.currencySymbol;
    final dateFormat = DateFormat.yMMMd();
    final timeline = prognosis.timeline;
    final lowest = timeline.isEmpty
        ? null
        : timeline.reduce((a, b) => b.expected < a.expected ? b : a);
    final end = timeline.lastOrNull;

    final tiles = [
      _MomentTile(
        label: l10n.historySectionToday,
        value: format.formatMoney(prognosis.currentBalance, currency),
        note: l10n.prognosisCurrentBalance,
        background: colors.accent.deep,
        labelColor: colors.accent.hi,
        valueColor: colors.accent.onAcc,
        noteColor: colors.accent.hi,
      ),
      _MomentTile(
        label: l10n.prognosisLowestPoint,
        icon: LucideIcons.arrowDown,
        value: format.formatMoney(
          lowest?.expected ?? prognosis.currentBalance,
          currency,
        ),
        note: lowest == null
            ? null
            : cushion != null && lowest.expected < cushion!
            ? '${dateFormat.format(lowest.date)}. ${l10n.aheadCushionBelow}'
            : dateFormat.format(lowest.date),
        background: colors.surface,
        border: colors.border,
        labelColor: colors.danger,
        valueColor:
            lowest != null &&
                (lowest.expected < 0 ||
                    (cushion != null && lowest.expected < cushion!))
            ? colors.danger
            : colors.text,
        noteColor: colors.text2,
      ),
      _MomentTile(
        label: l10n.prognosisWhereItEnds,
        icon: LucideIcons.arrowUp,
        value: format.formatMoney(
          end?.expected ?? prognosis.currentBalance,
          currency,
        ),
        note: end == null ? null : dateFormat.format(end.date),
        background: colors.surface,
        border: colors.border,
        labelColor: colors.accent.acc,
        valueColor: colors.text,
        noteColor: colors.text2,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 640;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: wide
                    ? (constraints.maxWidth - 24) / 3
                    : constraints.maxWidth,
                child: tile,
              ),
          ],
        );
      },
    );
  }
}

class _MomentTile extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String value;
  final String? note;
  final Color background;
  final Color? border;
  final Color labelColor;
  final Color valueColor;
  final Color noteColor;

  const _MomentTile({
    required this.label,
    this.icon,
    required this.value,
    this.note,
    required this.background,
    this.border,
    required this.labelColor,
    required this.valueColor,
    required this.noteColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
        border: border == null ? null : Border.all(color: border!, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: labelColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(note!, style: TextStyle(fontSize: 14, color: noteColor)),
          ],
        ],
      ),
    );
  }
}

/// Money due in or out on the selected account, up to the horizon's end.
///
/// Capped at [_upcomingLimit] rows: the list sits beside a chart that already
/// shows the whole span, so a long run of rows would bury the rest of the page.
class _UpcomingPanel extends StatelessWidget {
  static const _upcomingLimit = 8;

  final List<PrognosisEvent> events;
  final DateTime? horizonEnd;
  final Account account;
  final LocaleFormatting format;

  const _UpcomingPanel({
    required this.events,
    required this.horizonEnd,
    required this.account,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = horizonEnd;
    final upcoming =
        events
            .where(
              (event) =>
                  !event.date.isBefore(start) &&
                  (end == null || !event.date.isAfter(end)),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final shown = upcoming.take(_upcomingLimit).toList();
    final dateFormat = DateFormat.MMMd();

    return _Panel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.upcoming, style: context.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  l10n.nothingScheduledAhead,
                  style: TextStyle(color: colors.text3),
                ),
              )
            else
              for (final (index, event) in shown.indexed)
                _UpcomingRow(
                  date: dateFormat.format(event.date),
                  description: event.isProjected
                      ? l10n.cardPaymentUpcomingRow(event.description)
                      : event.description,
                  projected: event.isProjected,
                  counted: event.counted,
                  amount: format.formatMoney(
                    event.expectedDelta,
                    account.currencySymbol,
                  ),
                  incoming: event.expectedDelta > 0,
                  showDivider: index < shown.length - 1,
                ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  final String date;
  final String description;
  final String amount;
  final bool incoming;
  final bool showDivider;
  final bool projected;
  final bool counted;

  const _UpcomingRow({
    required this.date,
    required this.description,
    required this.amount,
    required this.incoming,
    required this.showDivider,
    this.projected = false,
    this.counted = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: colors.divider))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: incoming ? colors.successSoft : colors.iconBg,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              incoming ? LucideIcons.arrowDownLeft : LucideIcons.arrowUpRight,
              size: 20,
              color: incoming ? colors.success : colors.iconFg,
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 64,
            child: Text(
              date,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: colors.text2,
              ),
            ),
          ),
          Expanded(
            child: Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (projected) ...[
            const SizedBox(width: 8),
            _ExpectedTag(
              label: counted
                  ? l10n.cardPaymentExpectedTag
                  : l10n.cardPaymentExpectedNotCounted,
            ),
          ],
          const SizedBox(width: 12),
          Text(
            amount,
            style: TextStyle(
              fontFamily: AppTypography.figureFont,
              fontWeight: FontWeight.w700,
              color: incoming ? colors.success : colors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Marks a row the forecast projected rather than read from Firefly.
class _ExpectedTag extends StatelessWidget {
  final String label;

  const _ExpectedTag({required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, color: colors.text3)),
    );
  }
}

/// Savings jars being filled, each with how far it has got and its target date.
class _JarsPanel extends StatelessWidget {
  final List<PiggyBank> jars;
  final LocaleFormatting format;

  const _JarsPanel({required this.jars, required this.format});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;

    return _Panel(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.aheadJarsTitle, style: context.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final (index, jar) in jars.indexed) ...[
              if (index > 0) const SizedBox(height: 14),
              Text(
                jar.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.aheadJarProgress(
                  format.formatMoney(
                    jar.currentAmount,
                    jar.currencySymbol,
                    decimalDigits: 0,
                  ),
                  format.formatMoney(
                    jar.targetAmount,
                    jar.currencySymbol,
                    decimalDigits: 0,
                  ),
                ),
                style: TextStyle(
                  fontFamily: AppTypography.figureFont,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: jar.targetAmount <= 0
                      ? 0
                      : (jar.currentAmount / jar.targetAmount)
                            .clamp(0, 1)
                            .toDouble(),
                  minHeight: 8,
                  color: colors.accent.acc,
                  backgroundColor: colors.iconBg,
                ),
              ),
              if (jar.targetDate != null) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.aheadJarReadyBy(format.formatIsoDate(jar.targetDate!)),
                  style: TextStyle(fontSize: 14, color: colors.text2),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
