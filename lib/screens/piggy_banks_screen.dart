import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/data_providers.dart';
import '../providers/undo_history_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/view_mode_provider.dart';
import '../router/route_query.dart';
import '../router/transactions_route.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../utils/create_flows.dart';
import '../utils/jar_projection.dart';
import '../utils/locale_formatting.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/entity_header_actions.dart';
import '../widgets/entity_list_layout.dart';
import '../widgets/entity_screen_header.dart';
import '../widgets/jar_amount_dialog.dart';
import '../widgets/jar_card.dart';
import '../widgets/jar_detail_panel.dart';
import '../widgets/piggy_bank_form_dialog.dart';

class PiggyBanksScreen extends ConsumerStatefulWidget {
  const PiggyBanksScreen({super.key});

  @override
  ConsumerState<PiggyBanksScreen> createState() => _PiggyBanksScreenState();
}

class _PiggyBanksScreenState extends ConsumerState<PiggyBanksScreen> {
  String? _selectedId;

  /// Phone has no room for a side panel, so the same panel opens as a sheet.
  void _open(PiggyBank jar, int index, {required bool wide}) {
    if (wide) {
      setState(() => _selectedId = jar.id);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _JarSheet(jarId: jar.id, index: index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final piggyBanksAsync = ref.watch(piggyBanksProvider);
    final width = MediaQuery.sizeOf(context).width;
    final wide =
        ref.watch(viewModeProvider) == ViewMode.standard && width >= 900;

    final searchQuery =
        RouteQuery.searchFrom(GoRouterState.of(context).uri) ?? '';

    return Scaffold(
      backgroundColor: colors.pageBg,
      body: piggyBanksAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) =>
            Center(child: Text(l10n.errorGeneric(readableError(e)))),
        data: (piggyBanks) {
          final filtered = piggyBanks
              .where(
                (p) =>
                    searchQuery.isEmpty ||
                    p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                    p.currencyCode.toLowerCase().contains(
                      searchQuery.toLowerCase(),
                    ),
              )
              .toList();
          final selectedIndex = filtered.indexWhere((p) => p.id == _selectedId);
          final selected = selectedIndex < 0 ? null : filtered[selectedIndex];

          final list = EntityListLayout(
            gridItems: [
              JarGrid(
                children: [
                  for (final (i, p) in filtered.indexed)
                    _PiggyBankCard(
                      piggyBank: p,
                      index: i,
                      onOpen: () => _open(p, i, wide: wide),
                    ),
                ],
              ),
            ],
            compactItems: [
              for (final (i, p) in filtered.indexed)
                _PiggyBankCompactRow(
                  piggyBank: p,
                  onOpen: () => _open(p, i, wide: wide),
                ),
            ],
          );

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EntityScreenHeader(
                  title: fun.piggyBanksTitle,
                  createLabel: fun.newPiggyBank,
                  onCreate: () => openCreatePiggyBankDialog(context, ref),
                  trailing: [
                    _PiggyBankSearchBox(
                      searchQuery: searchQuery,
                      uri: GoRouterState.of(context).uri,
                    ),
                  ],
                ),
                if (piggyBanks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _JarsSummary(piggyBanks: piggyBanks),
                  const SizedBox(height: 16),
                  const _RaccoonNote(),
                ],
                const SizedBox(height: 24),
                if (filtered.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        searchQuery.isEmpty
                            ? l10n.noPiggyBanksFound
                            : l10n.noPiggyBanksMatching(searchQuery),
                        style: TextStyle(color: colors.text3, fontSize: 14),
                      ),
                    ),
                  )
                else if (wide && selected != null)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: list),
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 360,
                        child: jarDetailFor(
                          context,
                          ref,
                          selected,
                          selectedIndex,
                          onClose: () => setState(() => _selectedId = null),
                        ),
                      ),
                    ],
                  )
                else
                  list,
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The jar panel with the screen's add, take out, edit, delete and transaction
/// flows wired in, shared by the side panel and the phone sheet.
JarDetailPanel jarDetailFor(
  BuildContext context,
  WidgetRef ref,
  PiggyBank jar,
  int index, {
  VoidCallback? onClose,
}) {
  return JarDetailPanel(
    key: ValueKey(jar.id),
    piggyBank: jar,
    index: index,
    onAddMoney: () => moveJarMoney(context, ref, jar, adding: true),
    onTakeOut: () => moveJarMoney(context, ref, jar, adding: false),
    onEdit: () => editJar(context, ref, jar),
    onDelete: () => deleteJar(context, ref, jar),
    onShowTransactions: () => openJarTransactions(context, jar),
    onClose: onClose,
  );
}

class _JarSheet extends ConsumerWidget {
  final String jarId;
  final int index;

  const _JarSheet({required this.jarId, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jars = ref.watch(piggyBanksProvider).value ?? const <PiggyBank>[];
    final at = jars.indexWhere((p) => p.id == jarId);
    if (at < 0) {
      // Deleted from inside the sheet: nothing left to show.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).pop();
      });
      return const SizedBox.shrink();
    }
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: jarDetailFor(
          context,
          ref,
          jars[at],
          index,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

Future<void> moveJarMoney(
  BuildContext context,
  WidgetRef ref,
  PiggyBank piggyBank, {
  required bool adding,
}) async {
  final l10n = context.l10n;
  final amount = await showJarAmountDialog(
    context,
    title: adding ? l10n.jarAddMoney : l10n.jarTakeOut,
    max: adding ? null : piggyBank.currentAmount,
  );
  if (amount == null) return;
  try {
    final after = jarAmountsAfter(piggyBank, adding ? amount : -amount);
    final input = PiggyBankInput(
      name: piggyBank.name,
      targetAmount: piggyBank.targetAmount,
      currencyCode: piggyBank.currencyCode,
      accountIds: piggyBank.accounts.map((a) => a.accountId).toList(),
      startDate: piggyBank.startDate,
      targetDate: piggyBank.targetDate,
      notes: piggyBank.notes,
      objectGroupTitle: piggyBank.objectGroupTitle,
      currentAmounts: after,
    );
    // Outlives the screen, so leaving mid-request still records the undo.
    final container = ref.container;
    final service = container.read(apiServiceProvider);
    await service?.updatePiggyBank(piggyBank.id, input);
    final payload = {
      'piggyBankId': piggyBank.id,
      'name': piggyBank.name,
      'targetAmount': piggyBank.targetAmount,
      'currencyCode': piggyBank.currencyCode,
      'accountIds': input.accountIds,
      'startDate': piggyBank.startDate.toIso8601String(),
      'targetDate': piggyBank.targetDate?.toIso8601String(),
      'notes': piggyBank.notes,
      'objectGroupTitle': piggyBank.objectGroupTitle,
    };
    container
        .read(undoHistoryProvider.notifier)
        .record(
          title: container.l10n.undoActionTypePiggyBankUpdate,
          details: container.l10n.historyDetailPiggyBankUpdated(piggyBank.name),
          type: UndoActionType.piggyBankUpdate,
          undoPayload: {
            ...payload,
            'currentAmounts': jarAmountsAfter(piggyBank, 0),
          },
          redoPayload: {...payload, 'currentAmounts': after},
        );
    container.invalidate(piggyBanksProvider);
    container.invalidate(piggyBankEventsProvider);
    if (context.mounted) showInfoToast(context, l10n.jarUpdated);
  } catch (e) {
    if (context.mounted) {
      reportError(context, l10n.jarUpdateFailed(readableError(e)), error: e);
    }
  }
}

Future<void> deleteJar(
  BuildContext context,
  WidgetRef ref,
  PiggyBank piggyBank,
) async {
  final l10n = context.l10n;
  final confirmed = await showConfirmationDialog(
    context: context,
    title: l10n.deletePiggyBank,
    message: l10n.deletePiggyBankConfirmBody(piggyBank.name),
    confirmLabel: l10n.delete,
  );
  if (confirmed != true) return;

  try {
    // Outlives the screen, so leaving mid-request still records the undo.
    final container = ref.container;
    final service = container.read(apiServiceProvider);
    await service?.deletePiggyBank(piggyBank.id);
    container
        .read(undoHistoryProvider.notifier)
        .record(
          title: container.l10n.undoActionTypePiggyBankDelete,
          details: container.l10n.historyDetailPiggyBankDeleted(piggyBank.name),
          type: UndoActionType.piggyBankDelete,
          undoPayload: {
            'name': piggyBank.name,
            'targetAmount': piggyBank.targetAmount,
            'currencyCode': piggyBank.currencyCode,
            'accountIds': piggyBank.accounts.map((a) => a.accountId).toList(),
            'startDate': piggyBank.startDate.toIso8601String(),
            'targetDate': piggyBank.targetDate?.toIso8601String(),
            'notes': piggyBank.notes,
            'objectGroupTitle': piggyBank.objectGroupTitle,
          },
          redoPayload: {'piggyBankId': piggyBank.id},
        );
    container.invalidate(piggyBanksProvider);
    if (context.mounted) {
      showInfoToast(context, l10n.piggyBankDeleted(piggyBank.name));
    }
  } catch (e) {
    if (context.mounted) {
      reportError(
        context,
        l10n.failedToDeletePiggyBank(readableError(e)),
        error: e,
      );
    }
  }
}

void editJar(BuildContext context, WidgetRef ref, PiggyBank piggyBank) {
  showPiggyBankFormDialog(context: context, ref: ref, piggyBank: piggyBank);
}

void openJarTransactions(BuildContext context, PiggyBank piggyBank) {
  final linkedAccountNames = piggyBank.accounts.map((a) => a.name).toList();
  if (linkedAccountNames.isEmpty) {
    context.go(TransactionsRoute.location());
    return;
  }
  context.go(TransactionsRoute.location(accounts: linkedAccountNames));
}

class _RaccoonNote extends ConsumerWidget {
  const _RaccoonNote();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final piggyBanks = ref.watch(piggyBanksProvider).value ?? const [];
    final nearest = jarNearestFull(piggyBanks, DateTime.now());
    if (nearest == null) return const SizedBox.shrink();

    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Image.asset(
          'assets/fireraccoon_logo.png',
          width: 64,
          height: 64,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
              l10n.jarRaccoonNote(
                nearest.jar.name,
                nearest.percent,
                nearest.months,
                format.formatMoney(
                  nearest.monthlyPace,
                  nearest.jar.currencySymbol,
                  decimalDigits: 0,
                ),
              ),
              style: TextStyle(color: colors.text, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }
}

class _JarsSummary extends ConsumerWidget {
  final List<PiggyBank> piggyBanks;

  const _JarsSummary({required this.piggyBanks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.watch(localeFormattingProvider);
    final l10n = context.l10n;
    final lines = [
      for (final t in jarTotals(piggyBanks).values)
        l10n.jarsSummary(
          format.formatMoney(t.saved, t.symbol),
          format.formatMoney(t.target, t.symbol),
          piggyBanks.length,
        ),
    ];
    return Text(
      lines.join('\n'),
      style: TextStyle(color: context.colors.text2, fontSize: 15),
    );
  }
}

class _PiggyBankCard extends ConsumerWidget {
  final PiggyBank piggyBank;
  final int index;
  final VoidCallback onOpen;

  const _PiggyBankCard({
    required this.piggyBank,
    required this.index,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return JarCard(
      piggyBank: piggyBank,
      index: index,
      onAddMoney: () => moveJarMoney(context, ref, piggyBank, adding: true),
      onTakeOut: () => moveJarMoney(context, ref, piggyBank, adding: false),
      onTap: onOpen,
      onEdit: () => editJar(context, ref, piggyBank),
      onDelete: () => deleteJar(context, ref, piggyBank),
    );
  }
}

class _PiggyBankCompactRow extends ConsumerWidget {
  final PiggyBank piggyBank;
  final VoidCallback onOpen;

  const _PiggyBankCompactRow({required this.piggyBank, required this.onOpen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final format = ref.watch(localeFormattingProvider);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(LucideIcons.piggyBank, size: 16, color: colors.accent.acc),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      piggyBank.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.piggyBankProgress(
                        format.formatMoney(
                          piggyBank.currentAmount,
                          piggyBank.currencySymbol,
                        ),
                        format.formatMoney(
                          piggyBank.targetAmount,
                          piggyBank.currencySymbol,
                        ),
                      ),
                      style: TextStyle(color: colors.text2, fontSize: 12),
                    ),
                  ],
                ),
              ),
              EntityHeaderActions(
                onEdit: () => editJar(context, ref, piggyBank),
                onDelete: () => deleteJar(context, ref, piggyBank),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PiggyBankSearchBox extends ConsumerStatefulWidget {
  final String searchQuery;
  final Uri uri;

  const _PiggyBankSearchBox({required this.searchQuery, required this.uri});

  @override
  ConsumerState<_PiggyBankSearchBox> createState() =>
      _PiggyBankSearchBoxState();
}

class _PiggyBankSearchBoxState extends ConsumerState<_PiggyBankSearchBox> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant _PiggyBankSearchBox oldWidget) {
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
