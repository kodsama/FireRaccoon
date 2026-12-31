import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import '../deployment/deployment_providers.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../fun_modes/fun_mode.dart';
import '../providers/app_info_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cosmos_session_provider.dart';
import '../providers/data_providers.dart';
import '../providers/locale_provider.dart';
import '../providers/people_providers.dart';
import '../providers/theme_provider.dart';
import '../providers/transaction_page_size_provider.dart';
import '../providers/payday_provider.dart';
import '../providers/write_ahead_provider.dart';
import '../providers/undo_history_provider.dart';
import '../services/mcp_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../widgets/connection_test_banner.dart';
import '../widgets/cosmos_sso_section.dart';
import '../widgets/insecure_connection_notice.dart';
import '../widgets/theme_style_picker.dart';
import '../widgets/autocomplete_text_field.dart';
import '../widgets/small_loading_indicator.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/diagnostics_section.dart';
import '../widgets/firefly_backup_section.dart';
import '../widgets/mcp_settings_section.dart';
import '../widgets/emergency_settings_section.dart';
import '../widgets/main_accounts_settings_section.dart';
import '../widgets/people_settings_section.dart';
import '../widgets/settings_backup_section.dart';
import '../widgets/side_menu_settings_section.dart';
import '../widgets/settings_section_title.dart';
import '../utils/transport_security.dart';
import '../utils/autocomplete_suggestions.dart';
import '../utils/locale_formatting.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int? _pageSizeBeforeDrag;
  void _showLanguagePicker(BuildContext context) {
    final l10n = context.l10n;
    final current = ref.read(localeProvider);

    showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.selectLanguage),
        children: AppLocale.supported.map((locale) {
          final option = AppLocale(locale);
          return SimpleDialogOption(
            onPressed: () {
              final previous = ref.read(localeProvider);
              ref.read(localeProvider.notifier).setLocale(option);
              ref
                  .read(undoHistoryProvider.notifier)
                  .record(
                    title: ref.container.l10n.undoActionTypeLocale,
                    details: ref.container.l10n.historyDetailLanguage(
                      previous.languageCode.toUpperCase(),
                      option.languageCode.toUpperCase(),
                    ),
                    type: UndoActionType.locale,
                    undoPayload: {'locale': previous.languageCode},
                    redoPayload: {'locale': option.languageCode},
                  );
              Navigator.pop(ctx);
            },
            child: Row(
              children: [
                if (option.languageCode == current.languageCode)
                  const Icon(Icons.check, size: 18)
                else
                  const SizedBox(width: 18),
                const SizedBox(width: 12),
                Text(l10n.languageDisplayName(option.languageCode)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// A date with a two-digit day and a month whose name differs from its
  /// number, so a sample tells the reader apart 03/04 from 4 March.
  static final DateTime _sampleDate = DateTime(2026, 3, 4);

  String _formattingLabel(
    Locale? chosen, {
    required String unset,
    required String sample,
  }) {
    final tag = chosen == null ? unset : '$chosen';
    return '$tag  $sample';
  }

  /// Picks the locale numbers or dates are written in.
  ///
  /// Every option carries what it would produce, because "fr_CA" tells nobody
  /// where the thousands separator lands, and the whole point of choosing this
  /// separately from the language is that the reader has a preference about
  /// exactly that.
  void _showFormattingPicker(
    BuildContext context, {
    required String title,
    required String unsetLabel,
    required Locale unsetLocale,
    required NotifierProvider<FormattingLocaleNotifier, Locale?> provider,
    required String Function(LocaleFormatting format) sample,
  }) {
    final current = ref.read(provider);

    showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(title),
        children: [
          for (final option in <Locale?>[null, ...kFormattingLocales])
            SimpleDialogOption(
              onPressed: () {
                ref.read(provider.notifier).set(option);
                Navigator.pop(ctx);
              },
              child: Row(
                children: [
                  if (option?.toString() == current?.toString())
                    const Icon(Icons.check, size: 18)
                  else
                    const SizedBox(width: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(option == null ? unsetLabel : '$option'),
                  ),
                  Text(
                    sample(LocaleFormatting(option ?? unsetLocale)),
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Says which of the ways a connection test can fail happened.
  ///
  /// Saving is refused until a test passes, so "failed" on its own left somebody
  /// staring at a dialog with no idea whether the address, the token or the
  /// network was the problem.
  String _connectionFailureText(
    AppLocalizations l10n,
    ConnectionTestResult result,
  ) {
    return switch (result.failure) {
      ConnectionFailure.insecureRefused => l10n.connectionFailedInsecure,
      ConnectionFailure.unauthorized => l10n.connectionFailedUnauthorized,
      ConnectionFailure.notFirefly => l10n.connectionFailedNotFirefly,
      ConnectionFailure.cosmosLoginRequired => l10n.connectionFailedCosmos,
      ConnectionFailure.unreachable => l10n.connectionFailedUnreachable,
      ConnectionFailure.serverError => l10n.connectionFailedServer(
        '${result.statusCode}',
      ),
      null => l10n.connectionFailed,
    };
  }

  void _showAuthDialog(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.read(authProvider);
    final urlController = TextEditingController(text: auth.serverUrl);
    final tokenController = TextEditingController(
      text: auth.authMode == AuthMode.token ? auth.apiToken : '',
    );
    final clientIdController = TextEditingController();

    AuthMode selectedMode = auth.authMode;
    bool allowInsecure = auth.allowInsecure;
    bool obscureToken = true;
    bool isTesting = false;
    bool testSuccess = false;
    // Held rather than shown in a snack bar: this dialog is modal, and its own
    // scrim paints over anything the Scaffold puts underneath it, which left
    // the message dimmed to the point of being unreadable.
    ConnectionTestResult? testResult;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          Future<void> runTest() async {
            setState(() {
              isTesting = true;
              testSuccess = false;
            });
            final result = await ref
                .read(authProvider.notifier)
                .testConnection(
                  urlController.text,
                  tokenController.text,
                  allowInsecure,
                );
            if (!context.mounted) return;
            setState(() {
              isTesting = false;
              testSuccess = result.ok;
              testResult = result;
            });
          }

          return AlertDialog(
            title: Text(l10n.fireflyConnectionTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Tooltip(
                    message: l10n.serverUrlLabel,
                    child: AutocompleteTextField(
                      controller: urlController,
                      suggestions: AutocompleteSuggestions.serverUrls(
                        urlController.text,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.serverUrlLabel,
                      ),
                      onChanged: (val) => setState(() => testSuccess = false),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Tooltip(
                    message: l10n.allowHttpConnections,
                    child: SwitchListTile(
                      title: Text(l10n.allowHttpConnections),
                      contentPadding: EdgeInsets.zero,
                      value: allowInsecure,
                      onChanged: (val) => setState(() {
                        allowInsecure = val;
                        testSuccess = false;
                      }),
                    ),
                  ),
                  if (allowInsecure) const InsecureConnectionWarning(),
                  const SizedBox(height: 16),
                  Tooltip(
                    message: l10n.authenticationMethod,
                    child: DropdownButtonFormField<AuthMode>(
                      initialValue: selectedMode,
                      items: [
                        DropdownMenuItem(
                          value: AuthMode.token,
                          child: Text(l10n.personalAccessToken),
                        ),
                        DropdownMenuItem(
                          value: AuthMode.oauth2,
                          child: Text(l10n.oauth2),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedMode = val;
                            testSuccess = false;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        labelText: l10n.authenticationMethod,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (selectedMode == AuthMode.token) ...[
                    Tooltip(
                      message: l10n.personalAccessToken,
                      child: AutocompleteTextField(
                        controller: tokenController,
                        obscureText: obscureToken,
                        suggestions: AutocompleteSuggestions.distinctNonEmpty([
                          tokenController.text,
                        ]),
                        decoration: InputDecoration(
                          labelText: l10n.personalAccessToken,
                          suffixIcon: IconButton(
                            tooltip: obscureToken
                                ? l10n.serverShowPassword
                                : l10n.serverHidePassword,
                            icon: Icon(
                              obscureToken
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () =>
                                setState(() => obscureToken = !obscureToken),
                          ),
                        ),
                        onChanged: (val) => setState(() => testSuccess = false),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Tooltip(
                      message: l10n.testConnection,
                      child: ElevatedButton.icon(
                        onPressed: isTesting
                            ? null
                            : () async {
                                await runTest();
                              },
                        icon: isTesting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.cable),
                        label: Text(l10n.testConnection),
                      ),
                    ),
                    if (testResult != null)
                      ConnectionTestBanner(
                        ok: testResult!.ok,
                        message: testResult!.ok
                            ? l10n.connectionSuccessful
                            : _connectionFailureText(l10n, testResult!),
                        // The one failure the person can act on without
                        // leaving the dialog.
                        action:
                            testResult!.failure ==
                                ConnectionFailure.cosmosLoginRequired
                            ? CosmosSignInButton(
                                serverUrl: urlController.text,
                                // Signing in is only ever done so the
                                // connection works, so the answer to whether
                                // it does now is what someone is waiting for.
                                onSignedIn: runTest,
                              )
                            : null,
                      ),
                  ] else
                    Tooltip(
                      message: l10n.oauthClientId,
                      child: AutocompleteTextField(
                        controller: clientIdController,
                        suggestions: AutocompleteSuggestions.distinctNonEmpty([
                          clientIdController.text,
                        ]),
                        decoration: InputDecoration(
                          labelText: l10n.oauthClientId,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: (selectedMode == AuthMode.token && !testSuccess)
                    ? null
                    : () async {
                        try {
                          final bool saved;
                          if (selectedMode == AuthMode.token) {
                            saved = await ref
                                .read(authProvider.notifier)
                                .saveSettings(
                                  urlController.text,
                                  tokenController.text,
                                  allowInsecure,
                                );
                          } else {
                            saved = await ref
                                .read(authProvider.notifier)
                                .authenticateOAuth(
                                  urlController.text,
                                  clientIdController.text,
                                  allowInsecure,
                                );
                          }
                          if (!context.mounted) return;
                          Navigator.pop(ctx);
                          if (!saved) {
                            showErrorToast(context, l10n.credentialsNotSaved);
                          }
                        } catch (e) {
                          if (context.mounted) {
                            reportError(context, readableError(e), error: e);
                          }
                        }
                      },
                child: Text(
                  selectedMode == AuthMode.token
                      ? l10n.save
                      : l10n.loginViaBrowser,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, FireflyCurrency current) {
    final l10n = context.l10n;

    showDialog<void>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final currenciesAsync = ref.watch(currenciesProvider);
          return currenciesAsync.when(
            loading: () => AlertDialog(
              title: Text(l10n.selectCurrency),
              content: const Center(child: SmallLoadingIndicator(size: 20)),
            ),
            error: (error, _) => AlertDialog(
              title: Text(l10n.selectCurrency),
              content: Text(l10n.errorLoadingData(readableError(error))),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(l10n.done),
                ),
              ],
            ),
            data: (currencies) {
              final selectable =
                  currencies.where(isSelectableFiatCurrency).toList()
                    ..sort((a, b) => a.code.compareTo(b.code));
              return SimpleDialog(
                title: Text(l10n.selectCurrency),
                children: selectable
                    .map(
                      (currency) => SimpleDialogOption(
                        onPressed: () => _confirmPrimaryCurrencyChange(
                          pickerContext: ctx,
                          current: current,
                          selected: currency,
                        ),
                        child: Row(
                          children: [
                            if (currency.code == current.code)
                              const Icon(Icons.check, size: 18)
                            else
                              const SizedBox(width: 18),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.currencyPair(
                                  currency.name,
                                  currency.symbol,
                                ),
                                style: currency.code == current.code
                                    ? const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      )
                                    : null,
                              ),
                            ),
                            if (currency.code == current.code) ...[
                              const SizedBox(width: 8),
                              Chip(
                                label: Text(l10n.primaryCurrencyCurrent),
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                                labelPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmPrimaryCurrencyChange({
    required BuildContext pickerContext,
    required FireflyCurrency current,
    required FireflyCurrency selected,
  }) async {
    if (selected.code == current.code) {
      Navigator.pop(pickerContext);
      return;
    }

    final l10n = context.l10n;
    final confirmed = await showConfirmationDialog(
      context: pickerContext,
      title: l10n.changePrimaryCurrencyTitle,
      message: l10n.changePrimaryCurrencyMessage(
        selected.code,
        l10n.primaryCurrencyChangeWarning,
      ),
      confirmLabel: l10n.changePrimaryCurrencyConfirm,
    );
    if (confirmed != true || !pickerContext.mounted) return;

    await _applyPrimaryCurrency(
      context: pickerContext,
      current: current,
      selected: selected,
    );
  }

  Future<void> _applyPrimaryCurrency({
    required BuildContext context,
    required FireflyCurrency current,
    required FireflyCurrency selected,
  }) async {
    if (selected.code == current.code) {
      Navigator.pop(context);
      return;
    }

    final l10n = context.l10n;
    final service = ref.read(apiServiceProvider);
    if (service == null) return;

    try {
      await service.setPrimaryCurrency(selected.code);
      ref.invalidate(primaryCurrencyProvider);
      if (context.mounted) {
        Navigator.pop(context);
        showInfoToast(context, l10n.primaryCurrencyChanged(selected.code));
      }
    } catch (error) {
      if (context.mounted) {
        reportError(
          context,
          l10n.failedToSetPrimaryCurrency(readableError(error)),
          error: error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final themeSettings = ref.watch(themeProvider);
    final themeNotifier = ref.read(themeProvider.notifier);
    final appLocale = ref.watch(localeProvider);
    final currencyAsync = ref.watch(primaryCurrencyProvider);
    final pageSize = ref.watch(transactionPageSizeProvider);
    final pageSizeNotifier = ref.read(transactionPageSizeProvider.notifier);
    final undoState = ref.watch(undoHistoryProvider);
    final undoNotifier = ref.read(undoHistoryProvider.notifier);
    final showDeviceAppearance = !ref.watch(peopleProvider).isEnabled;

    return LayoutBuilder(
      builder: (context, box) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: box.maxWidth - 40 >= _wideContentWidth ? 1320 : 760,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            children: [
              Text(
                l10n.settingsTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(
                l10n.settingsSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              _SettingsSections(
                sections: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsSectionTitle(l10n.makeItYours),
                      const SizedBox(height: 32),
                      if (showDeviceAppearance) ...[
                        Card(
                          child: Column(
                            children: [
                              Tooltip(
                                message: l10n.raccoonMode,
                                child: SwitchListTile(
                                  secondary: const Icon(Icons.pets),
                                  title: Text(l10n.raccoonMode),
                                  subtitle: Text(l10n.appTagline),
                                  value: themeSettings.isRaccoonMode,
                                  onChanged: (val) {
                                    final previous = themeSettings.funMode;
                                    final next = val
                                        ? FunMode.raccoon
                                        : FunMode.none;
                                    themeNotifier.setRaccoonMode(val);
                                    undoNotifier.record(
                                      title: l10n.undoActionTypeThemeFunMode,
                                      details: l10n.historyDetailFunMode(
                                        previous.name,
                                        next.name,
                                      ),
                                      type: UndoActionType.themeFunMode,
                                      undoPayload: {'funMode': previous.name},
                                      redoPayload: {'funMode': next.name},
                                    );
                                  },
                                ),
                              ),
                              const Divider(height: 1),
                              Tooltip(
                                message: l10n.themeStyleSubtitle,
                                child: ListTile(
                                  leading: const Icon(Icons.color_lens),
                                  title: Text(l10n.themeStyle),
                                  trailing: Text(
                                    themeStyleSummary(
                                      context,
                                      mode: themeSettings.themeMode,
                                      palette: themeSettings.paletteType,
                                      accent: themeSettings.accentType,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  onTap: () =>
                                      showThemeStylePicker(context, ref),
                                ),
                              ),
                              const Divider(height: 1),
                              ListTile(
                                leading: const Icon(Icons.format_size),
                                title: Text(l10n.textSize),
                                subtitle: Text(l10n.textSizeSubtitle),
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                child: SegmentedButton<AppTextSize>(
                                  showSelectedIcon: false,
                                  segments: [
                                    ButtonSegment(
                                      value: AppTextSize.standard,
                                      label: Text(l10n.textSizeStandard),
                                    ),
                                    ButtonSegment(
                                      value: AppTextSize.large,
                                      label: Text(l10n.textSizeLarge),
                                    ),
                                    ButtonSegment(
                                      value: AppTextSize.larger,
                                      label: Text(l10n.textSizeLarger),
                                    ),
                                  ],
                                  selected: {themeSettings.textSize},
                                  onSelectionChanged: (sizes) =>
                                      themeNotifier.setTextSize(sizes.first),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [const SideMenuSettingsSection()],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PeopleSettingsSection(),
                      // Kept in the people card's column so the alternating
                      // deal of the cards after it does not move.
                      const SizedBox(height: 24),
                      const MainAccountsSettingsSection(),
                      const SizedBox(height: 24),
                      const EmergencySettingsSection(),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsSectionTitle(l10n.languageAndFormats),
                      const SizedBox(height: 32),
                      Card(
                        child: Column(
                          children: [
                            if (showDeviceAppearance) ...[
                              Tooltip(
                                message: l10n.selectLanguage,
                                child: ListTile(
                                  leading: const Icon(Icons.language),
                                  title: Text(l10n.language),
                                  trailing: Text(
                                    l10n.languageDisplayName(
                                      appLocale.languageCode,
                                    ),
                                  ),
                                  onTap: () => _showLanguagePicker(context),
                                ),
                              ),
                              const Divider(height: 1),
                              Tooltip(
                                message: l10n.formattingDescription,
                                child: ListTile(
                                  leading: const Icon(Icons.numbers),
                                  title: Text(l10n.numberFormat),
                                  trailing: Text(
                                    _formattingLabel(
                                      ref.watch(numberLocaleProvider),
                                      unset: l10n.followsSystem,
                                      sample: context.format.formatNumber(
                                        1234.56,
                                      ),
                                    ),
                                  ),
                                  onTap: () => _showFormattingPicker(
                                    context,
                                    title: l10n.selectNumberFormat,
                                    unsetLabel: l10n.followsSystem,
                                    unsetLocale: ref.read(
                                      automaticNumberLocaleProvider,
                                    ),
                                    provider: numberLocaleProvider,
                                    sample: (format) =>
                                        format.formatNumber(1234.56),
                                  ),
                                ),
                              ),
                              const Divider(height: 1),
                              Tooltip(
                                message: l10n.formattingDescription,
                                child: ListTile(
                                  leading: const Icon(Icons.event),
                                  title: Text(l10n.dateFormat),
                                  trailing: Text(
                                    _formattingLabel(
                                      ref.watch(dateLocaleProvider),
                                      unset: l10n.followsLanguage,
                                      sample: context.format.formatMediumDate(
                                        _sampleDate,
                                      ),
                                    ),
                                  ),
                                  onTap: () => _showFormattingPicker(
                                    context,
                                    title: l10n.selectDateFormat,
                                    unsetLabel: l10n.followsLanguage,
                                    unsetLocale: ref
                                        .read(localeProvider)
                                        .locale,
                                    provider: dateLocaleProvider,
                                    sample: (format) =>
                                        format.formatMediumDate(_sampleDate),
                                  ),
                                ),
                              ),
                              const Divider(height: 1),
                            ],
                            currencyAsync.when(
                              loading: () => ListTile(
                                leading: const Icon(Icons.attach_money),
                                title: Text(l10n.defaultCurrency),
                                trailing: const SmallLoadingIndicator(),
                              ),
                              error: (e, st) => ListTile(
                                leading: const Icon(Icons.attach_money),
                                title: Text(l10n.defaultCurrency),
                                subtitle: Text(
                                  l10n.connectToFireflyToLoad,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                              data: (currency) => Tooltip(
                                message: l10n.selectCurrency,
                                child: ListTile(
                                  leading: const Icon(Icons.attach_money),
                                  title: Text(l10n.defaultCurrency),
                                  trailing: Text(
                                    l10n.currencyPair(
                                      currency.name,
                                      currency.symbol,
                                    ),
                                  ),
                                  onTap: () =>
                                      _showCurrencyPicker(context, currency),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsSectionTitle(l10n.dataAndLoading),
                      Card(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.payments),
                                    title: Text(l10n.paydayDay),
                                    subtitle: Text(l10n.paydayDayDescription),
                                    trailing: DropdownButton<int>(
                                      value: ref.watch(paydayProvider),
                                      items: [
                                        for (var day = 1; day <= 31; day++)
                                          DropdownMenuItem(
                                            value: day,
                                            child: Text('$day'),
                                          ),
                                      ],
                                      onChanged: (value) {
                                        if (value == null) return;
                                        ref
                                            .read(paydayProvider.notifier)
                                            .setDay(value);
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.event_repeat),
                                    title: Text(l10n.writeAheadDays),
                                    subtitle: Text(
                                      l10n.writeAheadDaysDescription,
                                    ),
                                    trailing: DropdownButton<int>(
                                      value: ref.watch(writeAheadDaysProvider),
                                      items: [
                                        for (final days
                                            in kWriteAheadDayChoices)
                                          DropdownMenuItem(
                                            value: days,
                                            child: Text(
                                              days == 0
                                                  ? l10n.writeAheadOff
                                                  : l10n.writeAheadNDays(days),
                                            ),
                                          ),
                                      ],
                                      onChanged: (value) async {
                                        if (value == null) return;
                                        await ref
                                            .read(
                                              writeAheadDaysProvider.notifier,
                                            )
                                            .setDays(value);
                                        if (value > 0) {
                                          final result = await runWriteAheadNow(
                                            ref,
                                          );
                                          if (!context.mounted) return;
                                          if (result.hasFailures) {
                                            reportError(
                                              context,
                                              context.l10n
                                                  .writeAheadResultFailed(
                                                    '${result.created}',
                                                    '${result.failed}',
                                                  ),
                                            );
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.view_list),
                                    title: Text(l10n.transactionPageSize),
                                    subtitle: Text(
                                      l10n.transactionPageSizeDescription,
                                    ),
                                  ),
                                  Tooltip(
                                    message:
                                        l10n.transactionPageSizeDescription,
                                    child: Slider(
                                      value: transactionPageSizeSliderIndex(
                                        pageSize,
                                      ).toDouble(),
                                      min: 0,
                                      max: kTransactionPageSizeSteps.toDouble(),
                                      divisions: kTransactionPageSizeSteps,
                                      label: l10n.transactionPageSizeValue(
                                        pageSize,
                                      ),
                                      onChangeStart: (_) =>
                                          _pageSizeBeforeDrag = pageSize,
                                      onChanged: (value) => pageSizeNotifier
                                          .setPageSizeFromSliderIndex(
                                            value.round(),
                                          ),
                                      onChangeEnd: (value) {
                                        final next =
                                            transactionPageSizeFromSliderIndex(
                                              value.round(),
                                            );
                                        // The drag has already moved pageSize.
                                        final before =
                                            _pageSizeBeforeDrag ?? pageSize;
                                        _pageSizeBeforeDrag = null;
                                        if (next == before) return;
                                        undoNotifier.record(
                                          title: l10n
                                              .undoActionTypeTransactionPageSize,
                                          details: l10n
                                              .historyDetailTransactionPageSize(
                                                '$before',
                                                '$next',
                                              ),
                                          type: UndoActionType
                                              .transactionPageSize,
                                          undoPayload: {'pageSize': before},
                                          redoPayload: {'pageSize': next},
                                        );
                                      },
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      l10n.transactionPageSizeValue(pageSize),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsSectionTitle(l10n.historySection),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.history),
                                title: Text(l10n.undoHistorySize),
                                subtitle: Text(
                                  l10n.undoHistoryStoredEntries(
                                    undoState.entries.length,
                                    undoState.limit,
                                  ),
                                ),
                                trailing: TextButton(
                                  onPressed: undoState.entries.isEmpty
                                      ? null
                                      : () => undoNotifier.clearHistory(),
                                  child: Text(l10n.clear),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () => context.go('/history'),
                                  icon: const Icon(Icons.open_in_new, size: 16),
                                  label: Text(l10n.openHistoryScreen),
                                ),
                              ),
                              Slider(
                                value: undoState.limit.toDouble(),
                                min: kUndoHistoryMinLimit.toDouble(),
                                max: kUndoHistoryMaxLimit.toDouble(),
                                divisions:
                                    (kUndoHistoryMaxLimit -
                                        kUndoHistoryMinLimit) ~/
                                    10,
                                label: undoState.limit.toString(),
                                onChanged: (value) {
                                  undoNotifier.setLimit(value.round());
                                },
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  l10n.undoHistoryLimitRange(
                                    kUndoHistoryMinLimit,
                                    kUndoHistoryDefaultLimit,
                                    kUndoHistoryMaxLimit,
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsSectionTitle(l10n.settingsBackup),
                      const SettingsBackupSection(),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Its own section rather than part of the one above: that one exports
                      // FireRaccoon's settings, this one copies the ledger they point at.
                      SettingsSectionTitle(l10n.fireflyBackups),
                      const FireflyBackupSection(),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ref.watch(canManageFireflyConnectionProvider)) ...[
                        Row(
                          children: [
                            Text(
                              l10n.backendConnection,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            // Only once there is a server to describe. Before that the lock
                            // would be answering a question nobody has asked yet.
                            if (ref
                                .watch(authProvider)
                                .serverUrl
                                .isNotEmpty) ...[
                              const SizedBox(width: 8),
                              TransportLockIcon(
                                url: ref.watch(authProvider).serverUrl,
                                size: 15,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Column(
                            children: [
                              Tooltip(
                                message: l10n.fireflyConnectionTitle,
                                child: ListTile(
                                  leading: const Icon(Icons.link),
                                  title: Text(l10n.serverUrl),
                                  subtitle: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          ref
                                                  .watch(authProvider)
                                                  .serverUrl
                                                  .isEmpty
                                              ? l10n.notConnected
                                              : ref
                                                    .watch(authProvider)
                                                    .serverUrl,
                                        ),
                                      ),
                                      // Shown for as long as the connection is unencrypted,
                                      // not just when it was chosen. A warning that only
                                      // appears at setup is one nobody sees again.
                                      if (isUnencryptedUrl(
                                        ref.watch(authProvider).serverUrl,
                                      ))
                                        const Padding(
                                          padding: EdgeInsets.only(left: 8),
                                          child: InsecureConnectionBadge(),
                                        ),
                                    ],
                                  ),
                                  trailing: const Icon(Icons.edit),
                                  onTap: () => _showAuthDialog(context, ref),
                                ),
                              ),
                              const Divider(height: 1),
                              Tooltip(
                                message: l10n.authenticationMethod,
                                child: ListTile(
                                  leading: const Icon(Icons.key),
                                  title: Text(
                                    ref.watch(authProvider).authMode ==
                                            AuthMode.oauth2
                                        ? l10n.oauth2Connection
                                        : l10n.personalAccessToken,
                                  ),
                                  subtitle: Text(
                                    ref.watch(authProvider).apiToken.isEmpty
                                        ? l10n.notSet
                                        : '•••••••••••••••••••••••••',
                                  ),
                                  trailing: const Icon(Icons.edit),
                                  onTap: () => _showAuthDialog(context, ref),
                                ),
                              ),
                              if (ref.watch(authProvider).isValid) ...[
                                const Divider(height: 1),
                                Tooltip(
                                  message: l10n.disconnect,
                                  child: ListTile(
                                    leading: Icon(
                                      Icons.logout,
                                      color: colors.danger,
                                    ),
                                    title: Text(
                                      l10n.disconnect,
                                      style: TextStyle(color: colors.danger),
                                    ),
                                    // Deleting the token and URL from the keychain cannot be
                                    // undone, and there is no copy anywhere else. Ask, the
                                    // way every other irreversible action here asks.
                                    onTap: () async {
                                      final confirmed =
                                          await showConfirmationDialog(
                                            context: context,
                                            title: l10n.disconnectConfirmTitle,
                                            message:
                                                l10n.disconnectConfirmMessage,
                                            confirmLabel: l10n.disconnect,
                                          );
                                      if (confirmed != true) return;
                                      await ref
                                          .read(authProvider.notifier)
                                          .clearSettings();
                                      // Left behind, the single sign-on cookie would
                                      // still open the server this just forgot.
                                      await ref
                                          .read(cosmosSessionProvider.notifier)
                                          .signedOut();
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [const CosmosSsoSection()],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Its own section, not part of the Firefly connection: these credentials
                      // are for agents talking to FireRaccoon, and any signed-in person may
                      // issue one for themselves rather than only a connection admin.
                      if (mcpServerSupported ||
                          ref.watch(deploymentConfigProvider).isServer) ...[
                        SettingsSectionTitle(l10n.mcpServerCredentials),
                        const Card(child: McpSettingsSection()),
                      ],
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SettingsSectionTitle(l10n.recentProblems),
                      const Card(child: DiagnosticsSection()),
                    ],
                  ),
                ],
              ),
              ...ref
                  .watch(packageInfoProvider)
                  .when(
                    data: (info) => [
                      const SizedBox(height: 32),
                      Center(
                        child: Text(
                          l10n.appVersion(
                            '${info.version}+${info.buildNumber}',
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                    loading: () => const <Widget>[],
                    error: (_, _) => const <Widget>[],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Content width from which the section cards sit in two columns.
const double _wideContentWidth = 1100;

/// Single column on a phone, two columns on a wide window. Cards are dealt
/// out alternately so reading order stays close to the single-column order.
class _SettingsSections extends StatelessWidget {
  const _SettingsSections({required this.sections});

  final List<Widget> sections;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < _wideContentWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _spaced(sections),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final parity in [0, 1]) ...[
              if (parity == 1) const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _spaced([
                    for (var i = parity; i < sections.length; i += 2)
                      sections[i],
                  ]),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static List<Widget> _spaced(List<Widget> items) => [
    for (var i = 0; i < items.length; i++) ...[
      if (i > 0) const SizedBox(height: 32),
      items[i],
    ],
  ];
}
