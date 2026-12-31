import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/access_speed_provider.dart';
import '../providers/account_classification_provider.dart';
import '../providers/data_providers.dart';
import '../providers/fixed_rate_provider.dart';
import '../providers/people_providers.dart';
import '../providers/undo_history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/access_speed.dart';
import '../utils/account_deletion.dart';
import '../utils/app_feedback.dart';
import '../utils/autocomplete_suggestions.dart';
import '../utils/fixed_rate.dart';
import '../utils/locale_formatting.dart';
import 'autocomplete_text_field.dart';
import 'tooltip_helpers.dart';

Future<bool?> showAccountEditDialog({
  required BuildContext context,
  required WidgetRef ref,
  required Account account,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AccountEditDialog(account: account),
  ).then((saved) {
    if (saved == true) {
      ref.invalidate(accountsProvider);
    }
    return saved;
  });
}

class AccountEditDialog extends ConsumerStatefulWidget {
  final Account account;

  const AccountEditDialog({super.key, required this.account});

  @override
  ConsumerState<AccountEditDialog> createState() => _AccountEditDialogState();
}

class _AccountEditDialogState extends ConsumerState<AccountEditDialog>
    with TickerProviderStateMixin {
  late TextEditingController _nameController;
  late TextEditingController _ibanController;
  late TextEditingController _bicController;
  late TextEditingController _accountNumberController;
  late TextEditingController _openingBalanceController;
  late TextEditingController _virtualBalanceController;
  late TextEditingController _interestController;
  late TextEditingController _fixedRateAfterController;
  DateTime? _fixedRateEnds;
  late TextEditingController _notesController;

  late String _type;
  late String _currencyCode;
  late AccountCategory _selectedCategory;
  AccessSpeed? _accessSpeed;
  late String _selectedRole;
  late String _liabilityType;
  late String _liabilityDirection;
  late bool _active;
  late bool _includeNetWorth;
  DateTime? _openingBalanceDate;
  String? _interestPeriod;

  bool _saving = false;
  bool _deleting = false;

  late TabController _tabController;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    final acc = widget.account;
    _nameController = TextEditingController(text: acc.name);
    _ibanController = TextEditingController(text: acc.iban ?? '');
    _bicController = TextEditingController(text: acc.bic ?? '');
    _accountNumberController = TextEditingController(
      text: acc.accountNumber ?? '',
    );
    _openingBalanceController = TextEditingController(
      text: acc.openingBalance != null ? amountText(acc.openingBalance!) : '',
    );
    _virtualBalanceController = TextEditingController(
      text: acc.virtualBalance != null ? amountText(acc.virtualBalance!) : '',
    );
    _interestController = TextEditingController(
      text: acc.interest != null ? acc.interest!.toString() : '',
    );
    _notesController = TextEditingController(text: acc.notes ?? '');

    _type = acc.type;
    _currencyCode = acc.currencyCode;
    _selectedRole = acc.role;
    _liabilityType = acc.liabilityType ?? 'debt';
    _liabilityDirection = acc.liabilityDirection ?? 'credit';
    _active = acc.active;
    _includeNetWorth = acc.includeNetWorth;
    _openingBalanceDate = acc.openingBalanceDate;
    _interestPeriod = acc.interestPeriod ?? 'monthly';
    final fixed = ref.read(fixedRateProvider)[acc.id];
    _fixedRateEnds = fixed?.endsOn;
    _fixedRateAfterController = TextEditingController(
      text: fixed?.assumedRate.toString() ?? '',
    );

    final customMap = ref.read(accountClassificationProvider);
    _selectedCategory = getCategoryForAccount(acc, customMap);
    _accessSpeed = ref.read(accessSpeedOverridesProvider)[acc.id];

    _tabController = TabController(length: 3, vsync: this);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ibanController.dispose();
    _bicController.dispose();
    _accountNumberController.dispose();
    _openingBalanceController.dispose();
    _virtualBalanceController.dispose();
    _interestController.dispose();
    _fixedRateAfterController.dispose();
    _notesController.dispose();
    _tabController.dispose();
    _animController.dispose();
    super.dispose();
  }

  bool get _isMismatch {
    final isLiability = _type == 'liability';
    if (isLiability) {
      return _selectedCategory == AccountCategory.asset ||
          _selectedCategory == AccountCategory.savings ||
          _selectedCategory == AccountCategory.investment;
    } else {
      return _selectedCategory == AccountCategory.liability;
    }
  }

  String get _mismatchMessage {
    if (_type == 'liability') {
      return context.l10n.accountMismatchLiability;
    } else {
      return context.l10n.accountMismatchAsset;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _isMismatch) return;
    if (refuseUnreadableAmounts(context, [
      _openingBalanceController,
      _virtualBalanceController,
      if (_type == 'liability') ...[
        _interestController,
        _fixedRateAfterController,
      ],
    ])) {
      return;
    }

    setState(() => _saving = true);
    try {
      final service = ref.read(apiServiceProvider);
      final iban = _ibanController.text.trim();
      final bic = _bicController.text.trim();
      final accountNumber = _accountNumberController.text.trim();
      final notes = _notesController.text.trim();
      final openingBalance = parseBalanceAmount(_openingBalanceController.text);
      final virtualBalance = parseBalanceAmount(_virtualBalanceController.text);
      final interest = parseBalanceAmount(_interestController.text);

      final acc = widget.account;

      await service?.updateAccount(
        acc.id,
        name: name != acc.name ? name : null,
        type: _type != acc.type ? _type : null,
        currencyCode: _currencyCode != acc.currencyCode ? _currencyCode : null,
        iban: iban != (acc.iban ?? '') ? iban : null,
        bic: bic != (acc.bic ?? '') ? bic : null,
        accountNumber: accountNumber != (acc.accountNumber ?? '')
            ? accountNumber
            : null,
        notes: notes != (acc.notes ?? '') ? notes : null,
        active: _active != acc.active ? _active : null,
        role: _type == 'asset' && _selectedRole != acc.role
            ? _selectedRole
            : null,
        liabilityType:
            _type == 'liability' && _liabilityType != acc.liabilityType
            ? _liabilityType
            : null,
        liabilityDirection:
            _type == 'liability' &&
                _liabilityDirection != acc.liabilityDirection
            ? _liabilityDirection
            : null,
        includeNetWorth: _includeNetWorth != acc.includeNetWorth
            ? _includeNetWorth
            : null,
        openingBalance: openingBalance != acc.openingBalance
            ? openingBalance
            : null,
        openingBalanceDate: _openingBalanceDate != acc.openingBalanceDate
            ? _openingBalanceDate
            : null,
        virtualBalance: virtualBalance != acc.virtualBalance
            ? virtualBalance
            : null,
        interest: _type == 'liability' && interest != acc.interest
            ? interest
            : null,
        interestPeriod:
            _type == 'liability' && _interestPeriod != acc.interestPeriod
            ? _interestPeriod
            : null,
      );

      if (name != acc.name) {
        ref
            .read(undoHistoryProvider.notifier)
            .record(
              title: ref.container.l10n.undoActionTypeAccountUpdate,
              details: ref.container.l10n.historyDetailAccountRenamed(
                acc.name,
                name,
              ),
              type: UndoActionType.accountUpdate,
              undoPayload: {'accountId': acc.id, 'name': acc.name},
              redoPayload: {'accountId': acc.id, 'name': name},
            );
      }

      await ref
          .read(accountClassificationProvider.notifier)
          .setClassification(acc.id, _selectedCategory);
      await ref
          .read(accessSpeedOverridesProvider.notifier)
          .set(acc.id, _accessSpeed);

      final fixedAfter = parseBalanceAmount(_fixedRateAfterController.text);
      ref
          .read(fixedRateProvider.notifier)
          .setTerms(
            acc.id,
            _type == 'liability' && _fixedRateEnds != null && fixedAfter != null
                ? FixedRateTerms(
                    endsOn: _fixedRateEnds!,
                    assumedRate: fixedAfter,
                  )
                : null,
          );

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        reportError(
          context,
          context.l10n.failedToUpdate(readableError(e)),
          error: e,
        );
      }
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.delete),
        content: Text(l10n.deleteAccountConfirmBody(widget.account.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (!mounted) return;
    setState(() => _deleting = true);
    try {
      final deleted = await deleteAccountWithUndo(
        ref.container,
        widget.account,
        title: ref.container.l10n.undoActionTypeAccountDelete,
        details: ref.container.l10n.historyDetailAccountDeleted(
          widget.account.name,
        ),
        accept: askToLose(context),
      );
      if (!deleted) {
        if (mounted) setState(() => _deleting = false);
        return;
      }
      if (mounted) {
        showInfoToast(context, l10n.accountDeleted(widget.account.name));
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _deleting = false);
        reportError(
          context,
          l10n.failedToDeleteAccount(readableError(e)),
          error: e,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final account = widget.account;
    final accounts = ref.watch(accountsProvider).value ?? [];
    final currenciesAsync = ref.watch(currenciesProvider);
    final formatter = ref.watch(localeFormattingProvider);

    return ScaleTransition(
      scale: _scaleAnim,
      child: Dialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560, maxHeight: 680),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.accent.acc.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LucideIcons.wrench,
                        color: colors.accent.acc,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.editAccount,
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${account.name} (${account.currencyCode})',
                            style: TextStyle(color: colors.text3, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Navigation Tabs
                TabBar(
                  controller: _tabController,
                  labelColor: colors.accent.acc,
                  unselectedLabelColor: colors.text3,
                  indicatorColor: colors.accent.acc,
                  indicatorWeight: 2,
                  tabs: [
                    Tab(
                      icon: const Icon(LucideIcons.info, size: 16),
                      text: l10n.accountTabBasic,
                    ),
                    Tab(
                      icon: const Icon(LucideIcons.landmark, size: 16),
                      text: l10n.accountTabBanking,
                    ),
                    Tab(
                      icon: const Icon(LucideIcons.settings, size: 16),
                      text: l10n.accountTabSettings,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Content Views
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // TAB 1: BASIC DETAILS
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            withTooltip(
                              l10n.tooltipAccountName,
                              AutocompleteTextField(
                                controller: _nameController,
                                suggestions:
                                    AutocompleteSuggestions.accountNames(
                                      accounts,
                                    ),
                                decoration: InputDecoration(
                                  labelText: l10n.accountName,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    initialValue:
                                        [
                                          'asset',
                                          'expense',
                                          'revenue',
                                          'liability',
                                        ].contains(_type)
                                        ? _type
                                        : 'asset',
                                    decoration: InputDecoration(
                                      labelText: l10n.accountTypeLabel,
                                      border: OutlineInputBorder(),
                                    ),
                                    items: [
                                      DropdownMenuItem(
                                        value: 'asset',
                                        child: Text(l10n.accountTypeAsset),
                                      ),
                                      DropdownMenuItem(
                                        value: 'expense',
                                        child: Text(l10n.accountTypeExpense),
                                      ),
                                      DropdownMenuItem(
                                        value: 'revenue',
                                        child: Text(l10n.accountTypeRevenue),
                                      ),
                                      DropdownMenuItem(
                                        value: 'liability',
                                        child: Text(l10n.accountTypeLiability),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _type = val);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: currenciesAsync.when(
                                    data: (currencies) {
                                      final validCode = currencies.any(
                                        (c) => c.code == _currencyCode,
                                      );
                                      return DropdownButtonFormField<String>(
                                        isExpanded: true,
                                        initialValue: validCode
                                            ? _currencyCode
                                            : null,
                                        decoration: InputDecoration(
                                          labelText: l10n.currencyLabel,
                                          border: OutlineInputBorder(),
                                        ),
                                        items: currencies
                                            .map(
                                              (c) => DropdownMenuItem(
                                                value: c.code,
                                                child: Text(
                                                  '${c.code} (${c.symbol})',
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(() => _currencyCode = val);
                                          }
                                        },
                                      );
                                    },
                                    loading: () =>
                                        const LinearProgressIndicator(),
                                    error: (err, st) => TextField(
                                      readOnly: true,
                                      controller: TextEditingController(
                                        text: _currencyCode,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.currencyLabel,
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (_type == 'asset') ...[
                              DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue:
                                    [
                                      'defaultAsset',
                                      'savingAsset',
                                      'ccAsset',
                                      'sharedAsset',
                                    ].contains(_selectedRole)
                                    ? _selectedRole
                                    : 'defaultAsset',
                                decoration: InputDecoration(
                                  labelText: l10n.fireflyAssetRoleLabel,
                                  border: OutlineInputBorder(),
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'defaultAsset',
                                    child: Text(
                                      localizedAccountRole(
                                        l10n,
                                        'defaultAsset',
                                      ),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'savingAsset',
                                    child: Text(
                                      localizedAccountRole(l10n, 'savingAsset'),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'ccAsset',
                                    child: Text(
                                      localizedAccountRole(l10n, 'ccAsset'),
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'sharedAsset',
                                    child: Text(
                                      localizedAccountRole(l10n, 'sharedAsset'),
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedRole = val);
                                  }
                                },
                              ),
                              SizedBox(height: 14),
                            ],
                            if (_type == 'liability') ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      initialValue:
                                          [
                                            'loan',
                                            'debt',
                                            'mortgage',
                                            'creditCard',
                                          ].contains(_liabilityType)
                                          ? _liabilityType
                                          : 'debt',
                                      decoration: InputDecoration(
                                        labelText: l10n.liabilitySubtypeLabel,
                                        border: OutlineInputBorder(),
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 'debt',
                                          child: Text(l10n.liabilityTypeDebt),
                                        ),
                                        DropdownMenuItem(
                                          value: 'loan',
                                          child: Text(l10n.liabilityTypeLoan),
                                        ),
                                        DropdownMenuItem(
                                          value: 'mortgage',
                                          child: Text(
                                            l10n.liabilityTypeMortgage,
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'creditCard',
                                          child: Text(l10n.creditCardSubtype),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _liabilityType = val);
                                        }
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      initialValue:
                                          [
                                            'credit',
                                            'debit',
                                          ].contains(_liabilityDirection)
                                          ? _liabilityDirection
                                          : 'credit',
                                      decoration: InputDecoration(
                                        labelText: l10n.directionLabel,
                                        border: OutlineInputBorder(),
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 'credit',
                                          child: Text(l10n.directionOwe),
                                        ),
                                        DropdownMenuItem(
                                          value: 'debit',
                                          child: Text(l10n.directionOwed),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(
                                            () => _liabilityDirection = val,
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 14),
                            ],
                            DropdownButtonFormField<AccountCategory>(
                              isExpanded: true,
                              initialValue: _selectedCategory,
                              decoration: InputDecoration(
                                labelText: l10n.customClassificationLabel,
                                helperText: l10n.customClassificationHelp,
                                border: OutlineInputBorder(),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: AccountCategory.asset,
                                  child: Text(l10n.assetAccounts),
                                ),
                                DropdownMenuItem(
                                  value: AccountCategory.savings,
                                  child: Text(l10n.savingsAccountsGroup),
                                ),
                                DropdownMenuItem(
                                  value: AccountCategory.creditCard,
                                  child: Text(l10n.creditCardsGroup),
                                ),
                                DropdownMenuItem(
                                  value: AccountCategory.investment,
                                  child: Text(l10n.investmentAccountsGroup),
                                ),
                                DropdownMenuItem(
                                  value: AccountCategory.liability,
                                  child: Text(l10n.loansLiabilitiesGroup),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedCategory = val);
                                }
                              },
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<AccessSpeed?>(
                              isExpanded: true,
                              initialValue: _accessSpeed,
                              decoration: InputDecoration(
                                labelText: context.l10n.accessSpeedField,
                                border: const OutlineInputBorder(),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: null,
                                  child: Text(context.l10n.accessSpeedAuto),
                                ),
                                DropdownMenuItem(
                                  value: AccessSpeed.now,
                                  child: Text(context.l10n.accessNow),
                                ),
                                DropdownMenuItem(
                                  value: AccessSpeed.withinDays,
                                  child: Text(context.l10n.accessWithinDays),
                                ),
                                DropdownMenuItem(
                                  value: AccessSpeed.locked,
                                  child: Text(context.l10n.accessLocked),
                                ),
                              ],
                              onChanged: (val) =>
                                  setState(() => _accessSpeed = val),
                            ),
                            if (_isMismatch) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.amber.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      LucideIcons.triangleAlert,
                                      size: 18,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _mismatchMessage,
                                        style: const TextStyle(
                                          color: Colors.amber,
                                          fontSize: 12,
                                          height: 1.3,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // TAB 2: BANKING & BALANCES
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _openingBalanceController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          signed: true,
                                          decimal: true,
                                        ),
                                    decoration: InputDecoration(
                                      labelText: l10n.openingBalanceLabel,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 54),
                                    ),
                                    icon: const Icon(
                                      LucideIcons.calendar,
                                      size: 18,
                                    ),
                                    label: Text(
                                      _openingBalanceDate != null
                                          ? formatter.formatMonth(
                                              _openingBalanceDate!,
                                            )
                                          : l10n.openingDateLabel,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    onPressed: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            _openingBalanceDate ??
                                            DateTime.now(),
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime(2100),
                                      );
                                      if (picked != null) {
                                        setState(
                                          () => _openingBalanceDate = picked,
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _virtualBalanceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    signed: true,
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: l10n.virtualBalanceLabel,
                                helperText: l10n.virtualBalanceHelp,
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _ibanController,
                                    decoration: const InputDecoration(
                                      labelText: 'IBAN',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _bicController,
                                    decoration: const InputDecoration(
                                      labelText: 'BIC / SWIFT',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _accountNumberController,
                              decoration: InputDecoration(
                                labelText: l10n.accountNumberField,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // TAB 3: SETTINGS & NOTES
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SwitchListTile(
                              title: Text(l10n.activeAccountTitle),
                              subtitle: Text(l10n.inactiveAccountsHelp),
                              value: _active,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (val) => setState(() => _active = val),
                            ),
                            const Divider(),
                            SwitchListTile(
                              title: Text(l10n.includeInNetWorthTitle),
                              subtitle: Text(l10n.netWorthHelp),
                              value: _includeNetWorth,
                              contentPadding: EdgeInsets.zero,
                              onChanged: (val) =>
                                  setState(() => _includeNetWorth = val),
                            ),
                            const Divider(),
                            const SizedBox(height: 4),
                            Consumer(
                              builder: (context, ref, _) {
                                final peopleConfig = ref.watch(
                                  peopleSettingsProvider,
                                );
                                final people = peopleConfig.people;
                                final ownership = peopleConfig
                                    .accountOwnerships[widget.account.id];
                                final assignedShares =
                                    ownership?.personShares ?? const {};

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.accountOwnerLabel,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: colors.text2,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (people.isEmpty)
                                      Text(
                                        l10n.noPeopleConfiguredYet,
                                        style: TextStyle(
                                          color: colors.text3,
                                          fontSize: 12,
                                        ),
                                      )
                                    else
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: people.map((person) {
                                          final isAssigned = assignedShares
                                              .containsKey(person.id);
                                          return FilterChip(
                                            label: Text(
                                              person.name,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isAssigned
                                                    ? Colors.white
                                                    : colors.text2,
                                              ),
                                            ),
                                            selected: isAssigned,
                                            selectedColor: person.color,
                                            checkmarkColor: Colors.white,
                                            onSelected: (selected) {
                                              final currentOwnerIds =
                                                  List<String>.from(
                                                    ownership?.ownerIds ?? [],
                                                  );
                                              if (selected) {
                                                if (!currentOwnerIds.contains(
                                                  person.id,
                                                )) {
                                                  currentOwnerIds.add(
                                                    person.id,
                                                  );
                                                }
                                              } else {
                                                currentOwnerIds.remove(
                                                  person.id,
                                                );
                                              }
                                              ref
                                                  .read(peopleProvider.notifier)
                                                  .setAccountOwners(
                                                    widget.account.id,
                                                    ownerIds: currentOwnerIds,
                                                  );
                                            },
                                          );
                                        }).toList(),
                                      ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            if (_type == 'liability') ...[
                              const Divider(),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _interestController,
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: InputDecoration(
                                        labelText: l10n.interestRateLabel,
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      initialValue:
                                          [
                                            'daily',
                                            'weekly',
                                            'monthly',
                                            'quarterly',
                                            'half-year',
                                            'yearly',
                                          ].contains(_interestPeriod)
                                          ? _interestPeriod
                                          : 'monthly',
                                      decoration: InputDecoration(
                                        labelText: l10n.interestPeriodLabel,
                                        border: OutlineInputBorder(),
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: 'daily',
                                          child: Text(l10n.repeatDaily),
                                        ),
                                        DropdownMenuItem(
                                          value: 'weekly',
                                          child: Text(l10n.repeatWeekly),
                                        ),
                                        DropdownMenuItem(
                                          value: 'monthly',
                                          child: Text(l10n.repeatMonthly),
                                        ),
                                        DropdownMenuItem(
                                          value: 'quarterly',
                                          child: Text(l10n.repeatQuarterly),
                                        ),
                                        DropdownMenuItem(
                                          value: 'half-year',
                                          child: Text(l10n.repeatHalfYear),
                                        ),
                                        DropdownMenuItem(
                                          value: 'yearly',
                                          child: Text(l10n.repeatYearly),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _interestPeriod = val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 56),
                                      ),
                                      onPressed: () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate:
                                              _fixedRateEnds ?? DateTime.now(),
                                          firstDate: DateTime(2000),
                                          lastDate: DateTime(2100),
                                        );
                                        if (picked != null) {
                                          setState(
                                            () => _fixedRateEnds = picked,
                                          );
                                        }
                                      },
                                      child: Text(
                                        _fixedRateEnds == null
                                            ? '${context.l10n.liabilityFixedRateEndsLabel}: ${context.l10n.liabilityFixedRateNotSet}'
                                            : '${context.l10n.liabilityFixedRateEndsLabel}: ${formatter.formatMediumDate(_fixedRateEnds!)}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  if (_fixedRateEnds != null)
                                    IconButton(
                                      tooltip:
                                          context.l10n.liabilityFixedRateClear,
                                      onPressed: () =>
                                          setState(() => _fixedRateEnds = null),
                                      icon: const Icon(Icons.close),
                                    ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _fixedRateAfterController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: InputDecoration(
                                        labelText: context
                                            .l10n
                                            .liabilityFixedRateAfterLabel,
                                        border: const OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 14),
                            TextField(
                              controller: _notesController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: l10n.notes,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Bottom Action Buttons
                Row(
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      onPressed: (_saving || _deleting) ? null : _delete,
                      icon: _deleting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.red,
                              ),
                            )
                          : const Icon(LucideIcons.trash2, size: 16),
                      label: Text(l10n.delete),
                    ),
                    const Spacer(),
                    withTooltip(
                      l10n.tooltipCancel,
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(l10n.cancel),
                      ),
                    ),
                    const SizedBox(width: 10),
                    withTooltip(
                      l10n.tooltipSave,
                      ElevatedButton(
                        onPressed: (_saving || _deleting || _isMismatch)
                            ? null
                            : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.accent.acc,
                          foregroundColor: Colors.white,
                        ),
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(l10n.save),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
