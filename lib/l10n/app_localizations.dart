import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('ja'),
    Locale('pt'),
    Locale('sv'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FireRaccoon'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'The brightest bandit for your budget.'**
  String get appTagline;

  /// No description provided for @appNameFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get appNameFire;

  /// No description provided for @appNameRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Raccoon'**
  String get appNameRaccoon;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navDashboardShort.
  ///
  /// In en, this message translates to:
  /// **'Dash'**
  String get navDashboardShort;

  /// No description provided for @navAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navPayees.
  ///
  /// In en, this message translates to:
  /// **'Payees'**
  String get navPayees;

  /// No description provided for @navCategoriesTags.
  ///
  /// In en, this message translates to:
  /// **'Categories and tags'**
  String get navCategoriesTags;

  /// No description provided for @navSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions & Recurring'**
  String get navSubscriptions;

  /// No description provided for @navPiggyBanks.
  ///
  /// In en, this message translates to:
  /// **'Piggy banks'**
  String get navPiggyBanks;

  /// No description provided for @navLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get navLiabilities;

  /// No description provided for @navProjection.
  ///
  /// In en, this message translates to:
  /// **'Projection'**
  String get navProjection;

  /// No description provided for @navPrognosis.
  ///
  /// In en, this message translates to:
  /// **'Prognosis'**
  String get navPrognosis;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @fireflyUser.
  ///
  /// In en, this message translates to:
  /// **'Firefly user'**
  String get fireflyUser;

  /// No description provided for @fireflyConnected.
  ///
  /// In en, this message translates to:
  /// **'Firefly III · connected'**
  String get fireflyConnected;

  /// No description provided for @fireflyDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Firefly III · disconnected'**
  String get fireflyDisconnected;

  /// No description provided for @fireflyConnectionChecking.
  ///
  /// In en, this message translates to:
  /// **'Firefly III · checking…'**
  String get fireflyConnectionChecking;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours, and keep it running'**
  String get settingsSubtitle;

  /// No description provided for @makeItYours.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get makeItYours;

  /// No description provided for @languageAndFormats.
  ///
  /// In en, this message translates to:
  /// **'Language and formats'**
  String get languageAndFormats;

  /// No description provided for @historySection.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historySection;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageSwedish.
  ///
  /// In en, this message translates to:
  /// **'Svenska'**
  String get languageSwedish;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageChinese;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get defaultCurrency;

  /// No description provided for @selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Select currency'**
  String get selectCurrency;

  /// No description provided for @primaryCurrencyChangeWarning.
  ///
  /// In en, this message translates to:
  /// **'Firefly III may recalculate stored amounts when the default currency changes.'**
  String get primaryCurrencyChangeWarning;

  /// No description provided for @primaryCurrencyChanged.
  ///
  /// In en, this message translates to:
  /// **'Default currency set to {code}'**
  String primaryCurrencyChanged(String code);

  /// No description provided for @failedToSetPrimaryCurrency.
  ///
  /// In en, this message translates to:
  /// **'Failed to set default currency: {error}'**
  String failedToSetPrimaryCurrency(String error);

  /// No description provided for @primaryCurrencyCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get primaryCurrencyCurrent;

  /// No description provided for @changePrimaryCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Change default currency'**
  String get changePrimaryCurrencyTitle;

  /// No description provided for @changePrimaryCurrencyMessage.
  ///
  /// In en, this message translates to:
  /// **'Change the default currency to {code}? {warning}'**
  String changePrimaryCurrencyMessage(String code, String warning);

  /// No description provided for @changePrimaryCurrencyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changePrimaryCurrencyConfirm;

  /// No description provided for @connectToFireflyToLoad.
  ///
  /// In en, this message translates to:
  /// **'Connect to Firefly III to load'**
  String get connectToFireflyToLoad;

  /// No description provided for @managedInFirefly.
  ///
  /// In en, this message translates to:
  /// **'Managed in Firefly III'**
  String get managedInFirefly;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @raccoonMode.
  ///
  /// In en, this message translates to:
  /// **'Raccoon Mode'**
  String get raccoonMode;

  /// No description provided for @themeStyle.
  ///
  /// In en, this message translates to:
  /// **'Theme Style'**
  String get themeStyle;

  /// No description provided for @navGroupMoney.
  ///
  /// In en, this message translates to:
  /// **'Your money'**
  String get navGroupMoney;

  /// No description provided for @navGroupPlaces.
  ///
  /// In en, this message translates to:
  /// **'Where it lives'**
  String get navGroupPlaces;

  /// No description provided for @navGroupTidy.
  ///
  /// In en, this message translates to:
  /// **'Keep it tidy'**
  String get navGroupTidy;

  /// No description provided for @navTabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navTabHome;

  /// No description provided for @navTabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navTabActivity;

  /// No description provided for @navTabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navTabMore;

  /// No description provided for @moreNote.
  ///
  /// In en, this message translates to:
  /// **'Everything else lives here. Hold any tile to pin it to the tab bar.'**
  String get moreNote;

  /// No description provided for @moreStatusLowPoint.
  ///
  /// In en, this message translates to:
  /// **'Low point {amount}'**
  String moreStatusLowPoint(String amount);

  /// No description provided for @moreStatusNet.
  ///
  /// In en, this message translates to:
  /// **'Net {amount}'**
  String moreStatusNet(String amount);

  /// No description provided for @moreStatusOwe.
  ///
  /// In en, this message translates to:
  /// **'Owe {amount}'**
  String moreStatusOwe(String amount);

  /// No description provided for @moreStatusPutAside.
  ///
  /// In en, this message translates to:
  /// **'{amount} put aside'**
  String moreStatusPutAside(String amount);

  /// No description provided for @moreStatusBudgets.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {budgeted}'**
  String moreStatusBudgets(String spent, String budgeted);

  /// No description provided for @moreStatusSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription} other{{count} subscriptions}}'**
  String moreStatusSubscriptions(int count);

  /// No description provided for @moreStatusPayees.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payee} other{{count} payees}}'**
  String moreStatusPayees(int count);

  /// No description provided for @moreStatusCategories.
  ///
  /// In en, this message translates to:
  /// **'{categories} categories, {tags} tags'**
  String moreStatusCategories(int categories, int tags);

  /// No description provided for @moreStatusHistory.
  ///
  /// In en, this message translates to:
  /// **'Undo and redo'**
  String get moreStatusHistory;

  /// No description provided for @moreStatusSettings.
  ///
  /// In en, this message translates to:
  /// **'Formats, server, backups'**
  String get moreStatusSettings;

  /// No description provided for @navTabAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction'**
  String get navTabAdd;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textSizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bigger text everywhere. Layouts reflow to fit.'**
  String get textSizeSubtitle;

  /// No description provided for @textSizeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get textSizeStandard;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get textSizeLarger;

  /// No description provided for @themeStyleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a palette, accent colour, and brightness. Changes apply instantly.'**
  String get themeStyleSubtitle;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @themeBrightness.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get themeBrightness;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themePalette.
  ///
  /// In en, this message translates to:
  /// **'Palette'**
  String get themePalette;

  /// No description provided for @paletteClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get paletteClassic;

  /// No description provided for @paletteSpectrum.
  ///
  /// In en, this message translates to:
  /// **'Spectrum'**
  String get paletteSpectrum;

  /// No description provided for @paletteRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Raccoon'**
  String get paletteRaccoon;

  /// No description provided for @themeAccentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get themeAccentColor;

  /// No description provided for @themePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get themePreview;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get accentBlue;

  /// No description provided for @accentOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentOrange;

  /// No description provided for @accentRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get accentRed;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @accentLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get accentLime;

  /// No description provided for @accentSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get accentSky;

  /// No description provided for @accentCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get accentCharcoal;

  /// No description provided for @accentSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get accentSilver;

  /// No description provided for @accentTan.
  ///
  /// In en, this message translates to:
  /// **'Tan'**
  String get accentTan;

  /// No description provided for @accentAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get accentSlate;

  /// No description provided for @accentMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get accentMidnight;

  /// No description provided for @accentSmoke.
  ///
  /// In en, this message translates to:
  /// **'Smoke'**
  String get accentSmoke;

  /// No description provided for @accentPearl.
  ///
  /// In en, this message translates to:
  /// **'Pearl'**
  String get accentPearl;

  /// No description provided for @backendConnection.
  ///
  /// In en, this message translates to:
  /// **'Backend Connection (Firefly III)'**
  String get backendConnection;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @oauth2Connection.
  ///
  /// In en, this message translates to:
  /// **'OAuth2 Connection'**
  String get oauth2Connection;

  /// No description provided for @personalAccessToken.
  ///
  /// In en, this message translates to:
  /// **'Personal Access Token'**
  String get personalAccessToken;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @fireflyConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Firefly III Connection'**
  String get fireflyConnectionTitle;

  /// No description provided for @serverUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Server URL (e.g. https://firefly.my-domain.com)'**
  String get serverUrlLabel;

  /// No description provided for @allowHttpConnections.
  ///
  /// In en, this message translates to:
  /// **'Allow HTTP connections'**
  String get allowHttpConnections;

  /// No description provided for @authenticationMethod.
  ///
  /// In en, this message translates to:
  /// **'Authentication Method'**
  String get authenticationMethod;

  /// No description provided for @oauth2.
  ///
  /// In en, this message translates to:
  /// **'OAuth2'**
  String get oauth2;

  /// No description provided for @oauthClientId.
  ///
  /// In en, this message translates to:
  /// **'OAuth Client ID'**
  String get oauthClientId;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get testConnection;

  /// No description provided for @connectionSuccessful.
  ///
  /// In en, this message translates to:
  /// **'Connection successful!'**
  String get connectionSuccessful;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Please check your URL and Token.'**
  String get connectionFailed;

  /// No description provided for @loginViaBrowser.
  ///
  /// In en, this message translates to:
  /// **'Login via Browser'**
  String get loginViaBrowser;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorGeneric(String error);

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data: {error}'**
  String errorLoadingData(String error);

  /// No description provided for @tabInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get tabInsights;

  /// No description provided for @tabAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get tabAccounts;

  /// No description provided for @tabFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get tabFocus;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @incomeMonth.
  ///
  /// In en, this message translates to:
  /// **'Income · {month}'**
  String incomeMonth(String month);

  /// No description provided for @spendingMonth.
  ///
  /// In en, this message translates to:
  /// **'Spending · {month}'**
  String spendingMonth(String month);

  /// No description provided for @savedMonth.
  ///
  /// In en, this message translates to:
  /// **'Saved · {month}'**
  String savedMonth(String month);

  /// No description provided for @stash.
  ///
  /// In en, this message translates to:
  /// **'Stash'**
  String get stash;

  /// No description provided for @snatched.
  ///
  /// In en, this message translates to:
  /// **'Snatched'**
  String get snatched;

  /// No description provided for @burnt.
  ///
  /// In en, this message translates to:
  /// **'Burnt'**
  String get burnt;

  /// No description provided for @navDashboardRaccoon.
  ///
  /// In en, this message translates to:
  /// **'The Den'**
  String get navDashboardRaccoon;

  /// No description provided for @navDashboardShortRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Den'**
  String get navDashboardShortRaccoon;

  /// No description provided for @navAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stashes'**
  String get navAccountsRaccoon;

  /// No description provided for @navTransactionsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Heist Log'**
  String get navTransactionsRaccoon;

  /// No description provided for @navBudgetsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Hoard Plans'**
  String get navBudgetsRaccoon;

  /// No description provided for @navSubscriptionsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Recurring Raids'**
  String get navSubscriptionsRaccoon;

  /// No description provided for @navPiggyBanksRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Mini Stashes'**
  String get navPiggyBanksRaccoon;

  /// No description provided for @navProjectionRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Crystal Stash'**
  String get navProjectionRaccoon;

  /// No description provided for @navPrognosisRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Month-end loot'**
  String get navPrognosisRaccoon;

  /// No description provided for @navSettingsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Den Rules'**
  String get navSettingsRaccoon;

  /// No description provided for @netWorthRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Total Hoard'**
  String get netWorthRaccoon;

  /// No description provided for @searchRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Sniff around…'**
  String get searchRaccoon;

  /// No description provided for @accountsTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stashes'**
  String get accountsTitleRaccoon;

  /// No description provided for @transactionsTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Heist Log'**
  String get transactionsTitleRaccoon;

  /// No description provided for @budgetsTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Hoard Plans'**
  String get budgetsTitleRaccoon;

  /// No description provided for @projectionTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Crystal Stash'**
  String get projectionTitleRaccoon;

  /// No description provided for @settingsTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Den Rules'**
  String get settingsTitleRaccoon;

  /// No description provided for @tabInsightsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Loot Intel'**
  String get tabInsightsRaccoon;

  /// No description provided for @tabAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stashes'**
  String get tabAccountsRaccoon;

  /// No description provided for @tabFocusRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Heist HQ'**
  String get tabFocusRaccoon;

  /// No description provided for @totalBalanceRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Full Stash'**
  String get totalBalanceRaccoon;

  /// No description provided for @incomeMonthRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Snatched · {month}'**
  String incomeMonthRaccoon(String month);

  /// No description provided for @spendingMonthRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Burnt · {month}'**
  String spendingMonthRaccoon(String month);

  /// No description provided for @savedMonthRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stashed · {month}'**
  String savedMonthRaccoon(String month);

  /// No description provided for @cashFlowRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Loot Flow'**
  String get cashFlowRaccoon;

  /// No description provided for @whereMoneyGoesRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Where loot goes'**
  String get whereMoneyGoesRaccoon;

  /// No description provided for @recentActivityRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Recent Raids'**
  String get recentActivityRaccoon;

  /// No description provided for @yourAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Your Stashes'**
  String get yourAccountsRaccoon;

  /// No description provided for @budgetsAtGlanceRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Hoard at a glance'**
  String get budgetsAtGlanceRaccoon;

  /// No description provided for @viewAllAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'All stashes'**
  String get viewAllAccountsRaccoon;

  /// No description provided for @assetAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Treasure Stashes'**
  String get assetAccountsRaccoon;

  /// No description provided for @liabilityAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Debts & IOUs'**
  String get liabilityAccountsRaccoon;

  /// No description provided for @stocksAndFundsAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Market Stashes'**
  String get stocksAndFundsAccountsRaccoon;

  /// No description provided for @allAccountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'All Stashes'**
  String get allAccountsRaccoon;

  /// No description provided for @accountsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stashes'**
  String get accountsRaccoon;

  /// No description provided for @newTransactionRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Plan a Heist'**
  String get newTransactionRaccoon;

  /// No description provided for @editTransactionRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Edit Heist'**
  String get editTransactionRaccoon;

  /// No description provided for @transactionsCountRaccoon.
  ///
  /// In en, this message translates to:
  /// **'{count} heists'**
  String transactionsCountRaccoon(int count);

  /// No description provided for @oneTransactionRaccoon.
  ///
  /// In en, this message translates to:
  /// **'1 heist'**
  String get oneTransactionRaccoon;

  /// No description provided for @transactionTypeDepositRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Snatch'**
  String get transactionTypeDepositRaccoon;

  /// No description provided for @transactionTypeWithdrawalRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Burn'**
  String get transactionTypeWithdrawalRaccoon;

  /// No description provided for @transactionTypeTransferRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stash Shuffle'**
  String get transactionTypeTransferRaccoon;

  /// No description provided for @expenseLabelRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Burn'**
  String get expenseLabelRaccoon;

  /// No description provided for @spentRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Burnt'**
  String get spentRaccoon;

  /// No description provided for @newBudgetRaccoon.
  ///
  /// In en, this message translates to:
  /// **'New Hoard Plan'**
  String get newBudgetRaccoon;

  /// No description provided for @projectedBalanceRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Future Hoard'**
  String get projectedBalanceRaccoon;

  /// No description provided for @piggyBankRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Mini Stash'**
  String get piggyBankRaccoon;

  /// No description provided for @transfersRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stash Shuffles'**
  String get transfersRaccoon;

  /// No description provided for @expensesFilterRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Burns'**
  String get expensesFilterRaccoon;

  /// No description provided for @noTransactionsYetRaccoon.
  ///
  /// In en, this message translates to:
  /// **'No heists yet'**
  String get noTransactionsYetRaccoon;

  /// No description provided for @lookingAheadRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Peeking Ahead'**
  String get lookingAheadRaccoon;

  /// No description provided for @openProjectionRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Peek the Future'**
  String get openProjectionRaccoon;

  /// No description provided for @editAccountRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Edit Stash'**
  String get editAccountRaccoon;

  /// No description provided for @accountNameRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Stash name'**
  String get accountNameRaccoon;

  /// No description provided for @filterAccountRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Filter Stash'**
  String get filterAccountRaccoon;

  /// No description provided for @sourceAccountRaccoon.
  ///
  /// In en, this message translates to:
  /// **'From Stash'**
  String get sourceAccountRaccoon;

  /// No description provided for @destinationAccountRaccoon.
  ///
  /// In en, this message translates to:
  /// **'To Stash'**
  String get destinationAccountRaccoon;

  /// No description provided for @totalSpentPeriodRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Total burnt this period'**
  String get totalSpentPeriodRaccoon;

  /// No description provided for @totalIncomePeriodRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Total snatched this period'**
  String get totalIncomePeriodRaccoon;

  /// No description provided for @totalTransferredPeriodRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Total shuffled this period'**
  String get totalTransferredPeriodRaccoon;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New Account'**
  String get newAccount;

  /// No description provided for @newLiability.
  ///
  /// In en, this message translates to:
  /// **'New Liability'**
  String get newLiability;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New Expense'**
  String get newExpense;

  /// No description provided for @newAccountRaccoon.
  ///
  /// In en, this message translates to:
  /// **'New Stash'**
  String get newAccountRaccoon;

  /// No description provided for @newLiabilityRaccoon.
  ///
  /// In en, this message translates to:
  /// **'New IOU'**
  String get newLiabilityRaccoon;

  /// No description provided for @newExpenseRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Plan a Burn'**
  String get newExpenseRaccoon;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @cashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get cashFlow;

  /// No description provided for @whereMoneyGoes.
  ///
  /// In en, this message translates to:
  /// **'Where money goes'**
  String get whereMoneyGoes;

  /// No description provided for @moneyFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Where it came from, where it went'**
  String get moneyFlowTitle;

  /// No description provided for @pulseSafeToSpend.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend'**
  String get pulseSafeToSpend;

  /// No description provided for @pulseIncomeSupports.
  ///
  /// In en, this message translates to:
  /// **'What your income supports'**
  String get pulseIncomeSupports;

  /// No description provided for @pulseShortfall.
  ///
  /// In en, this message translates to:
  /// **'Spending runs {amount} a month ahead of income.'**
  String pulseShortfall(String amount);

  /// No description provided for @pulsePerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day'**
  String pulsePerDay(String amount);

  /// No description provided for @pulseUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}, {days, plural, =1{1 day away} other{{days} days away}}'**
  String pulseUntil(String date, int days);

  /// No description provided for @pulseEverydayAccount.
  ///
  /// In en, this message translates to:
  /// **'Everyday account'**
  String get pulseEverydayAccount;

  /// No description provided for @pulseSavedInJar.
  ///
  /// In en, this message translates to:
  /// **'{amount} saved in the jar'**
  String pulseSavedInJar(String amount);

  /// No description provided for @pulseSafeHero.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day is safe to spend until {date}'**
  String pulseSafeHero(String amount, String date);

  /// No description provided for @pulseNextDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{for the next day} other{for the next {days} days}}'**
  String pulseNextDays(int days);

  /// No description provided for @pulseBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets this month'**
  String get pulseBudgets;

  /// No description provided for @pulseBudgetsOnTrack.
  ///
  /// In en, this message translates to:
  /// **'{within} of {total} on track'**
  String pulseBudgetsOnTrack(int within, int total);

  /// No description provided for @pulseBudgetsOver.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 past its limit} other{{count} past their limit}}'**
  String pulseBudgetsOver(int count);

  /// No description provided for @pulseBudgetsAllWithin.
  ///
  /// In en, this message translates to:
  /// **'all within their limits'**
  String get pulseBudgetsAllWithin;

  /// No description provided for @pulseLowestPoint.
  ///
  /// In en, this message translates to:
  /// **'Lowest point ahead'**
  String get pulseLowestPoint;

  /// No description provided for @pulseLowestOn.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String pulseLowestOn(String date);

  /// No description provided for @pulseBelowZeroOn.
  ///
  /// In en, this message translates to:
  /// **'below zero from {date}'**
  String pulseBelowZeroOn(String date);

  /// No description provided for @moneyFlowCameIn.
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get moneyFlowCameIn;

  /// No description provided for @moneyFlowWentOut.
  ///
  /// In en, this message translates to:
  /// **'Went out'**
  String get moneyFlowWentOut;

  /// No description provided for @moneyFlowKept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get moneyFlowKept;

  /// No description provided for @moneyFlowFromReserves.
  ///
  /// In en, this message translates to:
  /// **'From savings'**
  String get moneyFlowFromReserves;

  /// No description provided for @moneyFlowEverythingElse.
  ///
  /// In en, this message translates to:
  /// **'Everything else'**
  String get moneyFlowEverythingElse;

  /// No description provided for @moneyFlowCameInFrom.
  ///
  /// In en, this message translates to:
  /// **'Came in from'**
  String get moneyFlowCameInFrom;

  /// No description provided for @moneyFlowWentOutTo.
  ///
  /// In en, this message translates to:
  /// **'Went out to'**
  String get moneyFlowWentOutTo;

  /// No description provided for @moneyFlowEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing came in or went out in this period.'**
  String get moneyFlowEmpty;

  /// No description provided for @moneyFlowSummary.
  ///
  /// In en, this message translates to:
  /// **'{cameIn} came in and {wentOut} went out.'**
  String moneyFlowSummary(String cameIn, String wentOut);

  /// No description provided for @moneyFlowEverything.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get moneyFlowEverything;

  /// No description provided for @moneyFlowShareIn.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of everything that came in'**
  String moneyFlowShareIn(int percent);

  /// No description provided for @moneyFlowShareOut.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of everything that went out'**
  String moneyFlowShareOut(int percent);

  /// No description provided for @moneyFlowShareKept.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of what came in stayed with you'**
  String moneyFlowShareKept(int percent);

  /// No description provided for @moneyFlowLastSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last six months'**
  String get moneyFlowLastSixMonths;

  /// No description provided for @moneyFlowWhatIsInside.
  ///
  /// In en, this message translates to:
  /// **'What is inside'**
  String get moneyFlowWhatIsInside;

  /// No description provided for @moneyFlowSeeTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See 1 transaction} other{See {count} transactions}}'**
  String moneyFlowSeeTransactions(int count);

  /// No description provided for @moneyFlowSortTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sort 1 transaction} other{Sort {count} transactions}}'**
  String moneyFlowSortTransactions(int count);

  /// No description provided for @moneyFlowAverageNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction, {average} on average} other{{count} transactions, {average} on average}}'**
  String moneyFlowAverageNote(int count, String average);

  /// No description provided for @moneyFlowVsUsualSame.
  ///
  /// In en, this message translates to:
  /// **'About usual'**
  String get moneyFlowVsUsualSame;

  /// No description provided for @moneyFlowVsUsualUp.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than usual'**
  String moneyFlowVsUsualUp(int percent);

  /// No description provided for @moneyFlowVsUsualDown.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than usual'**
  String moneyFlowVsUsualDown(int percent);

  /// No description provided for @moneyFlowVsPreviousSame.
  ///
  /// In en, this message translates to:
  /// **'About the same as before'**
  String get moneyFlowVsPreviousSame;

  /// No description provided for @moneyFlowVsPreviousUp.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than before'**
  String moneyFlowVsPreviousUp(int percent);

  /// No description provided for @moneyFlowVsPreviousDown.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than before'**
  String moneyFlowVsPreviousDown(int percent);

  /// No description provided for @noSpendingThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No spending this month yet'**
  String get noSpendingThisMonth;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @lookingAhead.
  ///
  /// In en, this message translates to:
  /// **'Looking ahead'**
  String get lookingAhead;

  /// No description provided for @spendingPaceWarning.
  ///
  /// In en, this message translates to:
  /// **'Spending pace may exceed income this month'**
  String get spendingPaceWarning;

  /// No description provided for @openProjection.
  ///
  /// In en, this message translates to:
  /// **'Open projection'**
  String get openProjection;

  /// No description provided for @yourAccounts.
  ///
  /// In en, this message translates to:
  /// **'Your Accounts'**
  String get yourAccounts;

  /// No description provided for @budgetsAtGlance.
  ///
  /// In en, this message translates to:
  /// **'Budgets at a glance'**
  String get budgetsAtGlance;

  /// No description provided for @viewAllAccounts.
  ///
  /// In en, this message translates to:
  /// **'View all accounts'**
  String get viewAllAccounts;

  /// No description provided for @ninetyDayOutlook.
  ///
  /// In en, this message translates to:
  /// **'90-day outlook'**
  String get ninetyDayOutlook;

  /// No description provided for @whatIsComing.
  ///
  /// In en, this message translates to:
  /// **'What\'s coming'**
  String get whatIsComing;

  /// No description provided for @nothingScheduledAhead.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled in the next month'**
  String get nothingScheduledAhead;

  /// No description provided for @budgetsInANutshell.
  ///
  /// In en, this message translates to:
  /// **'Budgets in a nutshell'**
  String get budgetsInANutshell;

  /// No description provided for @budgetsNoneSet.
  ///
  /// In en, this message translates to:
  /// **'No budget amounts set'**
  String get budgetsNoneSet;

  /// No description provided for @outlookDeltaFromToday.
  ///
  /// In en, this message translates to:
  /// **'{amount} from today'**
  String outlookDeltaFromToday(String amount);

  /// No description provided for @outlookLowOn.
  ///
  /// In en, this message translates to:
  /// **'Low {amount} on {date}'**
  String outlookLowOn(String amount, String date);

  /// No description provided for @outlookNegativeFrom.
  ///
  /// In en, this message translates to:
  /// **'Below zero from {date}'**
  String outlookNegativeFrom(String date);

  /// No description provided for @budgetsWithinCount.
  ///
  /// In en, this message translates to:
  /// **'{within} of {total} within budget'**
  String budgetsWithinCount(int within, int total);

  /// No description provided for @budgetsAheadOfPace.
  ///
  /// In en, this message translates to:
  /// **'{amount} ahead of the month'**
  String budgetsAheadOfPace(String amount);

  /// No description provided for @budgetsWithinPace.
  ///
  /// In en, this message translates to:
  /// **'{amount} in hand for the month'**
  String budgetsWithinPace(String amount);

  /// No description provided for @monthEndPrognosis.
  ///
  /// In en, this message translates to:
  /// **'Month-end prognosis'**
  String get monthEndPrognosis;

  /// No description provided for @projectedEndOfMonth.
  ///
  /// In en, this message translates to:
  /// **'End of month'**
  String get projectedEndOfMonth;

  /// No description provided for @includeCreditCardPayments.
  ///
  /// In en, this message translates to:
  /// **'Include credit card payments'**
  String get includeCreditCardPayments;

  /// No description provided for @prognosisDeltaPositive.
  ///
  /// In en, this message translates to:
  /// **'+{amount} expected'**
  String prognosisDeltaPositive(String amount);

  /// No description provided for @prognosisDeltaNegative.
  ///
  /// In en, this message translates to:
  /// **'{amount} expected'**
  String prognosisDeltaNegative(String amount);

  /// No description provided for @prognosisLowBalanceWarning.
  ///
  /// In en, this message translates to:
  /// **'Projected balance may go negative'**
  String get prognosisLowBalanceWarning;

  /// No description provided for @prognosisDebtWarning.
  ///
  /// In en, this message translates to:
  /// **'Projected debt may increase'**
  String get prognosisDebtWarning;

  /// No description provided for @openPrognosis.
  ///
  /// In en, this message translates to:
  /// **'Open prognosis'**
  String get openPrognosis;

  /// No description provided for @prognosisMarginLabel.
  ///
  /// In en, this message translates to:
  /// **'Margin of error'**
  String get prognosisMarginLabel;

  /// No description provided for @prognosisMarginDetail.
  ///
  /// In en, this message translates to:
  /// **'±{percent}% uncertainty on amounts'**
  String prognosisMarginDetail(String percent);

  /// No description provided for @prognosisIncludeScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled transactions'**
  String get prognosisIncludeScheduled;

  /// No description provided for @prognosisIncludeRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get prognosisIncludeRecurring;

  /// No description provided for @prognosisIncludeBills.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get prognosisIncludeBills;

  /// No description provided for @prognosisIncludeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get prognosisIncludeIncome;

  /// No description provided for @prognosisIncludeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get prognosisIncludeExpenses;

  /// No description provided for @prognosisIncludeTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get prognosisIncludeTransfers;

  /// No description provided for @prognosisIncludeCreditCards.
  ///
  /// In en, this message translates to:
  /// **'Credit cards'**
  String get prognosisIncludeCreditCards;

  /// No description provided for @prognosisEndOfNextMonth.
  ///
  /// In en, this message translates to:
  /// **'End of next month'**
  String get prognosisEndOfNextMonth;

  /// No description provided for @prognosisMinBalance.
  ///
  /// In en, this message translates to:
  /// **'Min prognosis'**
  String get prognosisMinBalance;

  /// No description provided for @prognosisMaxBalance.
  ///
  /// In en, this message translates to:
  /// **'Max prognosis'**
  String get prognosisMaxBalance;

  /// No description provided for @prognosisExpectedBalance.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get prognosisExpectedBalance;

  /// No description provided for @prognosisSelectAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get prognosisSelectAccount;

  /// No description provided for @prognosisBandLegend.
  ///
  /// In en, this message translates to:
  /// **'Shaded band shows min–max range; line is expected'**
  String get prognosisBandLegend;

  /// No description provided for @prognosisSummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Month-end balances from current balances, scheduled transactions, recurring items, and bills'**
  String get prognosisSummaryHint;

  /// No description provided for @prognosisHorizonLabel.
  ///
  /// In en, this message translates to:
  /// **'Horizon'**
  String get prognosisHorizonLabel;

  /// No description provided for @prognosisHorizonTwoWeeks.
  ///
  /// In en, this message translates to:
  /// **'2 weeks'**
  String get prognosisHorizonTwoWeeks;

  /// No description provided for @prognosisHorizonEndOfMonth.
  ///
  /// In en, this message translates to:
  /// **'End of month'**
  String get prognosisHorizonEndOfMonth;

  /// No description provided for @prognosisHorizonMidNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Mid next month'**
  String get prognosisHorizonMidNextMonth;

  /// No description provided for @prognosisHorizonEndOfNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get prognosisHorizonEndOfNextMonth;

  /// No description provided for @prognosisHorizonTwoMonths.
  ///
  /// In en, this message translates to:
  /// **'2 months'**
  String get prognosisHorizonTwoMonths;

  /// No description provided for @prognosisHorizonThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get prognosisHorizonThreeMonths;

  /// No description provided for @prognosisHorizonSixMonths.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get prognosisHorizonSixMonths;

  /// No description provided for @prognosisHorizonOneYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get prognosisHorizonOneYear;

  /// No description provided for @prognosisHorizonThreeYears.
  ///
  /// In en, this message translates to:
  /// **'3 years'**
  String get prognosisHorizonThreeYears;

  /// No description provided for @prognosisHorizonFiveYears.
  ///
  /// In en, this message translates to:
  /// **'5 years'**
  String get prognosisHorizonFiveYears;

  /// No description provided for @prognosisHorizonTenYears.
  ///
  /// In en, this message translates to:
  /// **'10 years'**
  String get prognosisHorizonTenYears;

  /// No description provided for @prognosisHorizonCustomDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get prognosisHorizonCustomDate;

  /// No description provided for @prognosisHorizonUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String prognosisHorizonUntil(String date);

  /// No description provided for @prognosisMilestoneThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'End of 3 months'**
  String get prognosisMilestoneThreeMonths;

  /// No description provided for @prognosisMilestoneSixMonths.
  ///
  /// In en, this message translates to:
  /// **'End of 6 months'**
  String get prognosisMilestoneSixMonths;

  /// No description provided for @prognosisMilestoneOneYear.
  ///
  /// In en, this message translates to:
  /// **'End of 1 year'**
  String get prognosisMilestoneOneYear;

  /// No description provided for @prognosisIncludeSources.
  ///
  /// In en, this message translates to:
  /// **'Include in forecast'**
  String get prognosisIncludeSources;

  /// No description provided for @prognosisIncludeLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Loans and debts'**
  String get prognosisIncludeLiabilities;

  /// No description provided for @prognosisCountsLine.
  ///
  /// In en, this message translates to:
  /// **'Counts: {items}.'**
  String prognosisCountsLine(String items);

  /// No description provided for @prognosisLeavesOutLine.
  ///
  /// In en, this message translates to:
  /// **'Leaves out: {items}.'**
  String prognosisLeavesOutLine(String items);

  /// No description provided for @prognosisChangeSources.
  ///
  /// In en, this message translates to:
  /// **'Change what counts'**
  String get prognosisChangeSources;

  /// No description provided for @prognosisNegativeOn.
  ///
  /// In en, this message translates to:
  /// **'Negative on {date}'**
  String prognosisNegativeOn(String date);

  /// No description provided for @prognosisCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get prognosisCurrentBalance;

  /// No description provided for @aheadTitle.
  ///
  /// In en, this message translates to:
  /// **'Ahead'**
  String get aheadTitle;

  /// No description provided for @aheadCushionTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cushion'**
  String get aheadCushionTitle;

  /// No description provided for @aheadCushionHint.
  ///
  /// In en, this message translates to:
  /// **'The balance you never want to dip under.'**
  String get aheadCushionHint;

  /// No description provided for @aheadCushionBelow.
  ///
  /// In en, this message translates to:
  /// **'Dips below your cushion'**
  String get aheadCushionBelow;

  /// No description provided for @aheadCushionAbove.
  ///
  /// In en, this message translates to:
  /// **'Stays above your cushion'**
  String get aheadCushionAbove;

  /// No description provided for @aheadCushionLine.
  ///
  /// In en, this message translates to:
  /// **'Your cushion, {amount}'**
  String aheadCushionLine(String amount);

  /// No description provided for @aheadWhatIfTitle.
  ///
  /// In en, this message translates to:
  /// **'What if?'**
  String get aheadWhatIfTitle;

  /// No description provided for @aheadWhatIfHint.
  ///
  /// In en, this message translates to:
  /// **'Add an amount to see how the line changes. Nothing is saved.'**
  String get aheadWhatIfHint;

  /// No description provided for @aheadWhatIfAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get aheadWhatIfAmount;

  /// No description provided for @aheadWhatIfSignHint.
  ///
  /// In en, this message translates to:
  /// **'Use a minus for money going out.'**
  String get aheadWhatIfSignHint;

  /// No description provided for @aheadWhatIfOnce.
  ///
  /// In en, this message translates to:
  /// **'One-off'**
  String get aheadWhatIfOnce;

  /// No description provided for @aheadWhatIfMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get aheadWhatIfMonthly;

  /// No description provided for @aheadWhatIfResult.
  ///
  /// In en, this message translates to:
  /// **'Lowest point would be {low}, not {base}. You would end at {end}.'**
  String aheadWhatIfResult(String low, String base, String end);

  /// No description provided for @aheadWhatIfClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get aheadWhatIfClear;

  /// No description provided for @aheadJarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Jars you are filling'**
  String get aheadJarsTitle;

  /// No description provided for @aheadJarProgress.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target}'**
  String aheadJarProgress(String saved, String target);

  /// No description provided for @aheadJarReadyBy.
  ///
  /// In en, this message translates to:
  /// **'Ready by {date}'**
  String aheadJarReadyBy(String date);

  /// No description provided for @aheadCushionField.
  ///
  /// In en, this message translates to:
  /// **'Cushion'**
  String get aheadCushionField;

  /// No description provided for @prognosisLowestPoint.
  ///
  /// In en, this message translates to:
  /// **'Lowest point'**
  String get prognosisLowestPoint;

  /// No description provided for @prognosisWhereItEnds.
  ///
  /// In en, this message translates to:
  /// **'Where it ends'**
  String get prognosisWhereItEnds;

  /// No description provided for @prognosisPredictedBalances.
  ///
  /// In en, this message translates to:
  /// **'Predicted balances'**
  String get prognosisPredictedBalances;

  /// No description provided for @noChangeVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'No change vs last month'**
  String get noChangeVsLastMonth;

  /// No description provided for @newActivityThisMonth.
  ///
  /// In en, this message translates to:
  /// **'New activity this month'**
  String get newActivityThisMonth;

  /// No description provided for @percentVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{arrow}{percent}% vs last month'**
  String percentVsLastMonth(String arrow, String percent);

  /// No description provided for @projectedSavingsHeadline.
  ///
  /// In en, this message translates to:
  /// **'{amount} projected savings this month'**
  String projectedSavingsHeadline(String amount);

  /// No description provided for @onPaceDetail.
  ///
  /// In en, this message translates to:
  /// **'On pace for {amount} saved by month end'**
  String onPaceDetail(String amount);

  /// No description provided for @spendingOutpacingDetail.
  ///
  /// In en, this message translates to:
  /// **'Spending is outpacing income by {amount}'**
  String spendingOutpacingDetail(String amount);

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// No description provided for @assetAccounts.
  ///
  /// In en, this message translates to:
  /// **'Asset Accounts'**
  String get assetAccounts;

  /// No description provided for @stocksAndFundsAccounts.
  ///
  /// In en, this message translates to:
  /// **'Stocks & Funds Accounts'**
  String get stocksAndFundsAccounts;

  /// No description provided for @liabilityAccounts.
  ///
  /// In en, this message translates to:
  /// **'Liability Accounts'**
  String get liabilityAccounts;

  /// No description provided for @noAccountsFound.
  ///
  /// In en, this message translates to:
  /// **'No accounts found.'**
  String get noAccountsFound;

  /// No description provided for @allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get allAccounts;

  /// No description provided for @assetsOnly.
  ///
  /// In en, this message translates to:
  /// **'Assets only'**
  String get assetsOnly;

  /// No description provided for @liabilitiesOnly.
  ///
  /// In en, this message translates to:
  /// **'Liabilities only'**
  String get liabilitiesOnly;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountRoleDefault.
  ///
  /// In en, this message translates to:
  /// **'Checking account'**
  String get accountRoleDefault;

  /// No description provided for @accountRoleShared.
  ///
  /// In en, this message translates to:
  /// **'Shared account'**
  String get accountRoleShared;

  /// No description provided for @accountRoleSaving.
  ///
  /// In en, this message translates to:
  /// **'Savings account'**
  String get accountRoleSaving;

  /// No description provided for @accountRoleCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get accountRoleCreditCard;

  /// No description provided for @holdingAccountFundLabel.
  ///
  /// In en, this message translates to:
  /// **'(Fund)'**
  String get holdingAccountFundLabel;

  /// No description provided for @holdingAccountStockLabel.
  ///
  /// In en, this message translates to:
  /// **'(Stock)'**
  String get holdingAccountStockLabel;

  /// No description provided for @fireflyCannotEmpty.
  ///
  /// In en, this message translates to:
  /// **'Firefly III cannot empty this through its API: {fields}. Put it back to save, or remove it in Firefly III.'**
  String fireflyCannotEmpty(String fields);

  /// No description provided for @failedToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Failed to update: {error}'**
  String failedToUpdate(String error);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @comingUpCount.
  ///
  /// In en, this message translates to:
  /// **'Coming up: {count}'**
  String comingUpCount(int count);

  /// No description provided for @needsCategoryChip.
  ///
  /// In en, this message translates to:
  /// **'Needs a category'**
  String get needsCategoryChip;

  /// No description provided for @serverSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Hello! Let\'s set things up'**
  String get serverSetupTitle;

  /// No description provided for @serverSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Three things and FireRaccoon is ready.'**
  String get serverSetupSubtitle;

  /// No description provided for @serverSetupStepFirefly.
  ///
  /// In en, this message translates to:
  /// **'1. Firefly III'**
  String get serverSetupStepFirefly;

  /// No description provided for @serverSetupStepYou.
  ///
  /// In en, this message translates to:
  /// **'2. You'**
  String get serverSetupStepYou;

  /// No description provided for @serverSetupStepLock.
  ///
  /// In en, this message translates to:
  /// **'3. Lock it'**
  String get serverSetupStepLock;

  /// No description provided for @serverSetupFireflyUrl.
  ///
  /// In en, this message translates to:
  /// **'Firefly III URL'**
  String get serverSetupFireflyUrl;

  /// No description provided for @serverSetupTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Firefly personal access token'**
  String get serverSetupTokenLabel;

  /// No description provided for @serverSetupTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Paste it from Firefly, Options, Profile'**
  String get serverSetupTokenHint;

  /// No description provided for @serverSetupAdminName.
  ///
  /// In en, this message translates to:
  /// **'Admin name'**
  String get serverSetupAdminName;

  /// No description provided for @serverSetupAdminPassword.
  ///
  /// In en, this message translates to:
  /// **'Admin password'**
  String get serverSetupAdminPassword;

  /// No description provided for @serverSetupAdminPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Min 10 characters'**
  String get serverSetupAdminPasswordHint;

  /// No description provided for @serverSetupDataPassword.
  ///
  /// In en, this message translates to:
  /// **'Data password'**
  String get serverSetupDataPassword;

  /// No description provided for @serverSetupDataPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Seals your data on this device. Write it down, it cannot be recovered.'**
  String get serverSetupDataPasswordHint;

  /// No description provided for @serverSetupSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create admin and connect'**
  String get serverSetupSubmit;

  /// No description provided for @serverSetupInsecureTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow insecure HTTP'**
  String get serverSetupInsecureTitle;

  /// No description provided for @serverSetupInsecureHint.
  ///
  /// In en, this message translates to:
  /// **'Only for a server on your own network'**
  String get serverSetupInsecureHint;

  /// No description provided for @serverShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get serverShowPassword;

  /// No description provided for @serverHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get serverHidePassword;

  /// No description provided for @serverUnlockUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach server: {error}'**
  String serverUnlockUnreachable(String error);

  /// No description provided for @serverUnlockLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage locked'**
  String get serverUnlockLockedTitle;

  /// No description provided for @serverUnlockLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Encrypted data was found on this server. Set DATA_PASSWORD in your Docker Compose (or secrets) to the storage password and restart the container. After that, users only sign in with their own account password.'**
  String get serverUnlockLockedBody;

  /// No description provided for @serverUnlockShowEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency unlock (operator)'**
  String get serverUnlockShowEmergency;

  /// No description provided for @serverUnlockHideEmergency.
  ///
  /// In en, this message translates to:
  /// **'Hide emergency unlock'**
  String get serverUnlockHideEmergency;

  /// No description provided for @serverUnlockEmergencyHint.
  ///
  /// In en, this message translates to:
  /// **'Unlocks this process only. Prefer DATA_PASSWORD so the next restart does not need this again.'**
  String get serverUnlockEmergencyHint;

  /// No description provided for @serverUnlockStoragePassword.
  ///
  /// In en, this message translates to:
  /// **'Storage password'**
  String get serverUnlockStoragePassword;

  /// No description provided for @serverUnlockOnce.
  ///
  /// In en, this message translates to:
  /// **'Unlock once'**
  String get serverUnlockOnce;

  /// No description provided for @serverUnlockCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create encrypted storage'**
  String get serverUnlockCreateTitle;

  /// No description provided for @serverUnlockCreateBody.
  ///
  /// In en, this message translates to:
  /// **'No encrypted data was found. Choose a storage password, then set the same value as DATA_PASSWORD in Compose so restarts unlock automatically. Users will only enter their account password after that.'**
  String get serverUnlockCreateBody;

  /// No description provided for @serverUnlockNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New storage password'**
  String get serverUnlockNewPassword;

  /// No description provided for @serverUnlockNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get serverUnlockNewPasswordHint;

  /// No description provided for @serverUnlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get serverUnlockConfirm;

  /// No description provided for @serverUnlockCreate.
  ///
  /// In en, this message translates to:
  /// **'Create storage'**
  String get serverUnlockCreate;

  /// No description provided for @serverUnlockFirstTime.
  ///
  /// In en, this message translates to:
  /// **'First time here? Create storage'**
  String get serverUnlockFirstTime;

  /// No description provided for @serverUnlockHaveStorage.
  ///
  /// In en, this message translates to:
  /// **'I already have storage'**
  String get serverUnlockHaveStorage;

  /// No description provided for @serverUnlockCreateLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a storage password. Then set the same value as DATA_PASSWORD in Compose so restarts unlock automatically. Users will only enter their account password after that.'**
  String get serverUnlockCreateLinkBody;

  /// No description provided for @categoriesNeedCategory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction needs a category.} other{{count} transactions need a category.}}'**
  String categoriesNeedCategory(int count);

  /// No description provided for @categoriesNeedCategoryInPeriod.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction needs a category} other{{count} transactions need a category}}, {inPeriod} in {period}.'**
  String categoriesNeedCategoryInPeriod(int count, int inPeriod, String period);

  /// No description provided for @categoriesSortIt.
  ///
  /// In en, this message translates to:
  /// **'Sort it'**
  String get categoriesSortIt;

  /// No description provided for @raccoonNoteTagTidy.
  ///
  /// In en, this message translates to:
  /// **'Tidy up'**
  String get raccoonNoteTagTidy;

  /// No description provided for @raccoonNoteTagPace.
  ///
  /// In en, this message translates to:
  /// **'Watch the pace'**
  String get raccoonNoteTagPace;

  /// No description provided for @raccoonNoteTagJar.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get raccoonNoteTagJar;

  /// No description provided for @raccoonNoteTidyBody.
  ///
  /// In en, this message translates to:
  /// **'Sorting them makes every figure here sharper.'**
  String get raccoonNoteTidyBody;

  /// No description provided for @raccoonNoteSortNow.
  ///
  /// In en, this message translates to:
  /// **'Sort them now'**
  String get raccoonNoteSortNow;

  /// No description provided for @raccoonNoteJarTitle.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {name} saved'**
  String raccoonNoteJarTitle(int percent, String name);

  /// No description provided for @raccoonNoteJarBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} left to reach the target.'**
  String raccoonNoteJarBody(String amount);

  /// No description provided for @raccoonNoteJarCta.
  ///
  /// In en, this message translates to:
  /// **'Look inside the jar'**
  String get raccoonNoteJarCta;

  /// No description provided for @raccoonNotePaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending runs ahead of the month'**
  String get raccoonNotePaceTitle;

  /// No description provided for @raccoonNotePaceBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} more is spent than the month has earned so far.'**
  String raccoonNotePaceBody(String amount);

  /// No description provided for @raccoonNotePaceCta.
  ///
  /// In en, this message translates to:
  /// **'Open budgets'**
  String get raccoonNotePaceCta;

  /// No description provided for @raccoonNoteTagTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get raccoonNoteTagTopUp;

  /// No description provided for @raccoonNoteTopUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Top up {account} with {amount} before {date}'**
  String raccoonNoteTopUpTitle(String account, String amount, String date);

  /// No description provided for @raccoonNoteTopUpBody.
  ///
  /// In en, this message translates to:
  /// **'It reaches {low} on {date}, after {payments}.'**
  String raccoonNoteTopUpBody(String low, String date, String payments);

  /// No description provided for @raccoonNoteTopUpIncome.
  ///
  /// In en, this message translates to:
  /// **'{income} comes in on {date}.'**
  String raccoonNoteTopUpIncome(String income, String date);

  /// No description provided for @raccoonNoteTopUpCta.
  ///
  /// In en, this message translates to:
  /// **'See the forecast'**
  String get raccoonNoteTopUpCta;

  /// No description provided for @raccoonNoteCounter.
  ///
  /// In en, this message translates to:
  /// **'Next note, {index} of {total}'**
  String raccoonNoteCounter(int index, int total);

  /// No description provided for @categoriesMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get categoriesMoneyOut;

  /// No description provided for @categoriesMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get categoriesMoneyIn;

  /// No description provided for @categoriesUsual.
  ///
  /// In en, this message translates to:
  /// **'usual {amount}'**
  String categoriesUsual(String amount);

  /// No description provided for @categoryDetailThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get categoryDetailThisMonth;

  /// No description provided for @categoryDetailUsualMonth.
  ///
  /// In en, this message translates to:
  /// **'Usual month'**
  String get categoryDetailUsualMonth;

  /// No description provided for @categoryDetailSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last six months'**
  String get categoryDetailSixMonths;

  /// No description provided for @categoryDetailWhere.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get categoryDetailWhere;

  /// No description provided for @categoryDetailLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get categoryDetailLatest;

  /// No description provided for @categoryDetailTrips.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip} other{{count} trips}}'**
  String categoryDetailTrips(int count);

  /// No description provided for @categoryDetailSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {count}'**
  String categoryDetailSeeAll(int count);

  /// No description provided for @categoryDetailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing filed here yet.'**
  String get categoryDetailEmpty;

  /// No description provided for @categoriesBudgetMonthly.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount} a month'**
  String categoriesBudgetMonthly(String amount);

  /// No description provided for @filtersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTooltip;

  /// No description provided for @filteredBy.
  ///
  /// In en, this message translates to:
  /// **'Filtered by: {account}'**
  String filteredBy(String account);

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance:'**
  String get balance;

  /// No description provided for @balanceCheckMode.
  ///
  /// In en, this message translates to:
  /// **'Check balance'**
  String get balanceCheckMode;

  /// No description provided for @balanceCheckExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected balance'**
  String get balanceCheckExpected;

  /// No description provided for @balanceCheckStatement.
  ///
  /// In en, this message translates to:
  /// **'Your balance'**
  String get balanceCheckStatement;

  /// No description provided for @balanceCheckStatementHint.
  ///
  /// In en, this message translates to:
  /// **'Enter balance from your statement'**
  String get balanceCheckStatementHint;

  /// No description provided for @accountsBankCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check against your bank'**
  String get accountsBankCheckTitle;

  /// No description provided for @accountsBankCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Type what your bank app says. FireRaccoon compares it with what it has.'**
  String get accountsBankCheckHint;

  /// No description provided for @balanceCheckMatch.
  ///
  /// In en, this message translates to:
  /// **'Balances match'**
  String get balanceCheckMatch;

  /// No description provided for @balanceCheckDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference: {amount}'**
  String balanceCheckDifference(String amount);

  /// No description provided for @balanceCheckEnterBalance.
  ///
  /// In en, this message translates to:
  /// **'Enter a balance to compare'**
  String get balanceCheckEnterBalance;

  /// No description provided for @balanceCheckInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get balanceCheckInvalidAmount;

  /// No description provided for @balanceCheckSelectedBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance from selected'**
  String get balanceCheckSelectedBalance;

  /// No description provided for @balanceCheckReconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile selected'**
  String get balanceCheckReconcile;

  /// No description provided for @balanceCheckReconciled.
  ///
  /// In en, this message translates to:
  /// **'Selected transactions reconciled'**
  String get balanceCheckReconciled;

  /// No description provided for @balanceCheckNothingToReconcile.
  ///
  /// In en, this message translates to:
  /// **'Nothing to reconcile. Select unreconciled transactions to include them.'**
  String get balanceCheckNothingToReconcile;

  /// No description provided for @balanceCheckPaymentAccount.
  ///
  /// In en, this message translates to:
  /// **'Payment account'**
  String get balanceCheckPaymentAccount;

  /// No description provided for @balanceCheckPaybackDate.
  ///
  /// In en, this message translates to:
  /// **'Payback date'**
  String get balanceCheckPaybackDate;

  /// No description provided for @balanceCheckSelectPaymentAccount.
  ///
  /// In en, this message translates to:
  /// **'Select payment account'**
  String get balanceCheckSelectPaymentAccount;

  /// No description provided for @balanceCheckNoPaymentAccounts.
  ///
  /// In en, this message translates to:
  /// **'No eligible payment accounts'**
  String get balanceCheckNoPaymentAccounts;

  /// No description provided for @balanceCheckPaybackSummary.
  ///
  /// In en, this message translates to:
  /// **'Payback: {amount} from {account} on {date}'**
  String balanceCheckPaybackSummary(String amount, String account, String date);

  /// No description provided for @balanceCheckPaybackReconciled.
  ///
  /// In en, this message translates to:
  /// **'Purchases reconciled and payback transfer created'**
  String get balanceCheckPaybackReconciled;

  /// No description provided for @balanceCheckUnlinkedPaybacks.
  ///
  /// In en, this message translates to:
  /// **'Paybacks on this card with no link to what they settled: {count}'**
  String balanceCheckUnlinkedPaybacks(int count);

  /// No description provided for @balanceCheckNoEligiblePurchases.
  ///
  /// In en, this message translates to:
  /// **'Select at least one credit card purchase'**
  String get balanceCheckNoEligiblePurchases;

  /// No description provided for @tooltipBalanceCheckMode.
  ///
  /// In en, this message translates to:
  /// **'Compare your statement balance with Firefly'**
  String get tooltipBalanceCheckMode;

  /// No description provided for @tooltipBalanceCheckIncludePending.
  ///
  /// In en, this message translates to:
  /// **'Include in balance check'**
  String get tooltipBalanceCheckIncludePending;

  /// No description provided for @tooltipBalanceCheckExcludeReconciled.
  ///
  /// In en, this message translates to:
  /// **'Exclude from balance check'**
  String get tooltipBalanceCheckExcludeReconciled;

  /// No description provided for @transactionReconciled.
  ///
  /// In en, this message translates to:
  /// **'Reconciled'**
  String get transactionReconciled;

  /// No description provided for @partiallyReconciled.
  ///
  /// In en, this message translates to:
  /// **'Partially reconciled'**
  String get partiallyReconciled;

  /// No description provided for @tooltipTransactionReconciled.
  ///
  /// In en, this message translates to:
  /// **'Verified against your bank statement'**
  String get tooltipTransactionReconciled;

  /// No description provided for @transactionReconciledUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation updated'**
  String get transactionReconciledUpdated;

  /// No description provided for @failedToUpdateReconciliation.
  ///
  /// In en, this message translates to:
  /// **'Failed to update reconciliation: {error}'**
  String failedToUpdateReconciliation(String error);

  /// No description provided for @reconciledFilter.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation'**
  String get reconciledFilter;

  /// No description provided for @reconciledFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get reconciledFilterAll;

  /// No description provided for @reconciledFilterReconciled.
  ///
  /// In en, this message translates to:
  /// **'Reconciled only'**
  String get reconciledFilterReconciled;

  /// No description provided for @reconciledFilterUnreconciled.
  ///
  /// In en, this message translates to:
  /// **'Unreconciled only'**
  String get reconciledFilterUnreconciled;

  /// No description provided for @reconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get reconcile;

  /// No description provided for @reconcileExpectedBalance.
  ///
  /// In en, this message translates to:
  /// **'Expected balance: {amount}'**
  String reconcileExpectedBalance(String amount);

  /// No description provided for @reconcileClickHint.
  ///
  /// In en, this message translates to:
  /// **'Click to reconcile'**
  String get reconcileClickHint;

  /// No description provided for @reconciliationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconcile account'**
  String get reconciliationTitle;

  /// No description provided for @reconciliationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Match your statement with Firefly III'**
  String get reconciliationSubtitle;

  /// No description provided for @reconciliationAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get reconciliationAccount;

  /// No description provided for @reconciliationStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get reconciliationStartDate;

  /// No description provided for @reconciliationEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get reconciliationEndDate;

  /// No description provided for @reconciliationStartBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get reconciliationStartBalance;

  /// No description provided for @reconciliationEndBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get reconciliationEndBalance;

  /// No description provided for @reconciliationStart.
  ///
  /// In en, this message translates to:
  /// **'Start reconciling'**
  String get reconciliationStart;

  /// No description provided for @reconciliationRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get reconciliationRestart;

  /// No description provided for @reconciliationOptions.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation options'**
  String get reconciliationOptions;

  /// No description provided for @reconciliationGapZero.
  ///
  /// In en, this message translates to:
  /// **'Your checked transactions match the statement. You can store this reconciliation.'**
  String get reconciliationGapZero;

  /// No description provided for @reconciliationGapPositive.
  ///
  /// In en, this message translates to:
  /// **'Firefly has {amount} less than your statement. A correction transaction can be created when you store.'**
  String reconciliationGapPositive(String amount);

  /// No description provided for @reconciliationGapNegative.
  ///
  /// In en, this message translates to:
  /// **'Firefly has {amount} more than your statement. A correction transaction can be created when you store.'**
  String reconciliationGapNegative(String amount);

  /// No description provided for @reconciliationStore.
  ///
  /// In en, this message translates to:
  /// **'Store reconciliation'**
  String get reconciliationStore;

  /// No description provided for @reconciliationStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Store reconciliation?'**
  String get reconciliationStoreTitle;

  /// No description provided for @reconciliationStoreBody.
  ///
  /// In en, this message translates to:
  /// **'Mark {count} transactions as reconciled.'**
  String reconciliationStoreBody(int count);

  /// No description provided for @reconciliationCreateCorrectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Create correction transaction?'**
  String get reconciliationCreateCorrectionTitle;

  /// No description provided for @reconciliationCreateCorrectionBody.
  ///
  /// In en, this message translates to:
  /// **'There is a remaining difference of {amount}. FireRaccoon will create a reconciliation transaction to correct it.'**
  String reconciliationCreateCorrectionBody(String amount);

  /// No description provided for @reconciliationStored.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation stored'**
  String get reconciliationStored;

  /// No description provided for @reconciliationStoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to store reconciliation: {error}'**
  String reconciliationStoreFailed(String error);

  /// No description provided for @reconciliationSelectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select an asset account to reconcile'**
  String get reconciliationSelectAccount;

  /// No description provided for @reconciliationInvalidBalances.
  ///
  /// In en, this message translates to:
  /// **'Enter valid opening and closing balances'**
  String get reconciliationInvalidBalances;

  /// No description provided for @reconciliationInvalidDateRange.
  ///
  /// In en, this message translates to:
  /// **'End date must be on or after the start date'**
  String get reconciliationInvalidDateRange;

  /// No description provided for @reconciliationSelectTransactions.
  ///
  /// In en, this message translates to:
  /// **'Check at least one transaction from your statement'**
  String get reconciliationSelectTransactions;

  /// No description provided for @reconciliationNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions found for this period'**
  String get reconciliationNoTransactions;

  /// No description provided for @reconciliationUnreconciled.
  ///
  /// In en, this message translates to:
  /// **'Unreconciled'**
  String get reconciliationUnreconciled;

  /// No description provided for @reconciliationFutureTransaction.
  ///
  /// In en, this message translates to:
  /// **'After period end'**
  String get reconciliationFutureTransaction;

  /// No description provided for @futureTransactions.
  ///
  /// In en, this message translates to:
  /// **'Future transactions'**
  String get futureTransactions;

  /// No description provided for @reconciliationOpenWizard.
  ///
  /// In en, this message translates to:
  /// **'Reconcile account'**
  String get reconciliationOpenWizard;

  /// No description provided for @tooltipReconciliationWizard.
  ///
  /// In en, this message translates to:
  /// **'Match transactions against your bank statement'**
  String get tooltipReconciliationWizard;

  /// No description provided for @reconciliationUseFireflyBalances.
  ///
  /// In en, this message translates to:
  /// **'Use Firefly balances'**
  String get reconciliationUseFireflyBalances;

  /// No description provided for @reconciliationLoadingBalances.
  ///
  /// In en, this message translates to:
  /// **'Loading balances from Firefly…'**
  String get reconciliationLoadingBalances;

  /// No description provided for @reconciliationBalancesFilled.
  ///
  /// In en, this message translates to:
  /// **'Balances filled from Firefly'**
  String get reconciliationBalancesFilled;

  /// No description provided for @reconciliationBalancesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load balances: {error}'**
  String reconciliationBalancesFailed(String error);

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @groupBy.
  ///
  /// In en, this message translates to:
  /// **'Group By'**
  String get groupBy;

  /// No description provided for @groupByDate.
  ///
  /// In en, this message translates to:
  /// **'Group by Date'**
  String get groupByDate;

  /// No description provided for @groupByAccount.
  ///
  /// In en, this message translates to:
  /// **'Group by Account'**
  String get groupByAccount;

  /// No description provided for @groupByPayee.
  ///
  /// In en, this message translates to:
  /// **'Group by Payee'**
  String get groupByPayee;

  /// No description provided for @groupByType.
  ///
  /// In en, this message translates to:
  /// **'Group by Type'**
  String get groupByType;

  /// No description provided for @groupByCategory.
  ///
  /// In en, this message translates to:
  /// **'Group by Category'**
  String get groupByCategory;

  /// No description provided for @filterAccount.
  ///
  /// In en, this message translates to:
  /// **'Filter Account'**
  String get filterAccount;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @sourceAccount.
  ///
  /// In en, this message translates to:
  /// **'Source Account'**
  String get sourceAccount;

  /// No description provided for @fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromAccount;

  /// No description provided for @destinationAccount.
  ///
  /// In en, this message translates to:
  /// **'Destination Account'**
  String get destinationAccount;

  /// No description provided for @toAccount.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toAccount;

  /// No description provided for @payee.
  ///
  /// In en, this message translates to:
  /// **'Payee'**
  String get payee;

  /// No description provided for @savingNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Saving is not supported in read-only mode.'**
  String get savingNotSupported;

  /// No description provided for @transactionDateCategory.
  ///
  /// In en, this message translates to:
  /// **'{category} · {date}'**
  String transactionDateCategory(String category, String date);

  /// No description provided for @foreignAmount.
  ///
  /// In en, this message translates to:
  /// **'({amount})'**
  String foreignAmount(String amount);

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// No description provided for @subscriptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions & Recurring'**
  String get subscriptionsTitle;

  /// No description provided for @newSubscription.
  ///
  /// In en, this message translates to:
  /// **'New Subscription'**
  String get newSubscription;

  /// No description provided for @createSubscription.
  ///
  /// In en, this message translates to:
  /// **'Create Subscription'**
  String get createSubscription;

  /// No description provided for @editSubscription.
  ///
  /// In en, this message translates to:
  /// **'Edit Subscription'**
  String get editSubscription;

  /// No description provided for @subscriptionCreated.
  ///
  /// In en, this message translates to:
  /// **'Subscription created.'**
  String get subscriptionCreated;

  /// No description provided for @subscriptionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Subscription \"{name}\" deleted.'**
  String subscriptionDeleted(String name);

  /// No description provided for @failedToCreateSubscription.
  ///
  /// In en, this message translates to:
  /// **'Failed to create subscription: {error}'**
  String failedToCreateSubscription(String error);

  /// No description provided for @failedToUpdateSubscription.
  ///
  /// In en, this message translates to:
  /// **'Failed to update subscription: {error}'**
  String failedToUpdateSubscription(String error);

  /// No description provided for @failedToDeleteSubscription.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete subscription: {error}'**
  String failedToDeleteSubscription(String error);

  /// No description provided for @deleteSubscription.
  ///
  /// In en, this message translates to:
  /// **'Delete Subscription'**
  String get deleteSubscription;

  /// No description provided for @deleteSubscriptionConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the subscription \"{name}\"? You can bring it back from the history.'**
  String deleteSubscriptionConfirmBody(String name);

  /// No description provided for @noSubscriptionsFound.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions found.'**
  String get noSubscriptionsFound;

  /// No description provided for @subscriptionInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get subscriptionInactive;

  /// No description provided for @subscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionActive;

  /// No description provided for @mandatoryFields.
  ///
  /// In en, this message translates to:
  /// **'Mandatory fields'**
  String get mandatoryFields;

  /// No description provided for @optionalFields.
  ///
  /// In en, this message translates to:
  /// **'Optional fields'**
  String get optionalFields;

  /// No description provided for @minimumAmount.
  ///
  /// In en, this message translates to:
  /// **'Minimum amount'**
  String get minimumAmount;

  /// No description provided for @maximumAmount.
  ///
  /// In en, this message translates to:
  /// **'Maximum amount'**
  String get maximumAmount;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @nextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get nextPayment;

  /// No description provided for @payeeSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get payeeSortLabel;

  /// No description provided for @payeeSortSpent.
  ///
  /// In en, this message translates to:
  /// **'Most spent'**
  String get payeeSortSpent;

  /// No description provided for @payeeSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get payeeSortRecent;

  /// No description provided for @payeeSortName.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get payeeSortName;

  /// No description provided for @payeePayments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}}'**
  String payeePayments(int count);

  /// No description provided for @payeeLastPaid.
  ///
  /// In en, this message translates to:
  /// **'Last paid {date}'**
  String payeeLastPaid(String date);

  /// No description provided for @payeeEachTime.
  ///
  /// In en, this message translates to:
  /// **'Each time'**
  String get payeeEachTime;

  /// No description provided for @payeeUsualCategory.
  ///
  /// In en, this message translates to:
  /// **'Usually filed under'**
  String get payeeUsualCategory;

  /// No description provided for @payeeNeedsCategory.
  ///
  /// In en, this message translates to:
  /// **'Needs a category'**
  String get payeeNeedsCategory;

  /// No description provided for @payeeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent payments'**
  String get payeeRecent;

  /// No description provided for @payeeNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get payeeNoPayments;

  /// No description provided for @payeeSeeTransactions.
  ///
  /// In en, this message translates to:
  /// **'See transactions'**
  String get payeeSeeTransactions;

  /// No description provided for @payeeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get payeeMonthly;

  /// No description provided for @subscriptionsEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get subscriptionsEveryMonth;

  /// No description provided for @subscriptionsEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get subscriptionsEveryYear;

  /// No description provided for @subscriptionsActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 subscription} other{{count} subscriptions}}'**
  String subscriptionsActiveCount(int count);

  /// No description provided for @subscriptionsCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'{month}, day by day'**
  String subscriptionsCalendarTitle(String month);

  /// No description provided for @subscriptionsCalendarLegend.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get subscriptionsCalendarLegend;

  /// No description provided for @repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get repeats;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skipHelp.
  ///
  /// In en, this message translates to:
  /// **'Use skip to create bi-monthly (skip = 1) or other custom intervals.'**
  String get skipHelp;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @endDateHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. The subscription is expected to end on this date.'**
  String get endDateHelp;

  /// No description provided for @extensionDate.
  ///
  /// In en, this message translates to:
  /// **'Extension date'**
  String get extensionDate;

  /// No description provided for @extensionDateHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. The subscription must be extended (or cancelled) on or before this date.'**
  String get extensionDateHelp;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @notesMarkdownHint.
  ///
  /// In en, this message translates to:
  /// **'This field supports Markdown.'**
  String get notesMarkdownHint;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get repeatQuarterly;

  /// No description provided for @repeatHalfYear.
  ///
  /// In en, this message translates to:
  /// **'Half-year'**
  String get repeatHalfYear;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @subscriptionAmountRange.
  ///
  /// In en, this message translates to:
  /// **'{min} – {max}'**
  String subscriptionAmountRange(String min, String max);

  /// No description provided for @tabSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get tabSubscriptions;

  /// No description provided for @tabRecurringTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recurring transactions'**
  String get tabRecurringTransactions;

  /// No description provided for @badgeSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get badgeSubscription;

  /// No description provided for @badgeRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction'**
  String get badgeRecurringTransaction;

  /// No description provided for @subscriptionsShowLabel.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get subscriptionsShowLabel;

  /// No description provided for @subscriptionsFilterSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptionsFilterSubscriptions;

  /// No description provided for @subscriptionsFilterRepeating.
  ///
  /// In en, this message translates to:
  /// **'Repeating transactions'**
  String get subscriptionsFilterRepeating;

  /// No description provided for @subscriptionsWriteAheadFootnote.
  ///
  /// In en, this message translates to:
  /// **'Repeating transactions are written into the ledger {count} days ahead. Change that in Settings.'**
  String subscriptionsWriteAheadFootnote(int count);

  /// No description provided for @subscriptionsWriteAheadOffFootnote.
  ///
  /// In en, this message translates to:
  /// **'Repeating transactions are not written ahead. Change that in Settings.'**
  String get subscriptionsWriteAheadOffFootnote;

  /// No description provided for @recurringTransactionPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recurringTransactionPause;

  /// No description provided for @recurringTransactionResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recurringTransactionResume;

  /// No description provided for @recurringTransactionPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recurringTransactionPaused;

  /// No description provided for @recurringTransactionPausedMessage.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction \"{name}\" paused.'**
  String recurringTransactionPausedMessage(String name);

  /// No description provided for @recurringTransactionResumedMessage.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction \"{name}\" resumed.'**
  String recurringTransactionResumedMessage(String name);

  /// No description provided for @addSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get addSubscription;

  /// No description provided for @addRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get addRecurringTransaction;

  /// No description provided for @noSubscriptionsOrRecurrencesFound.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions or recurring transactions found.'**
  String get noSubscriptionsOrRecurrencesFound;

  /// No description provided for @newRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'New Recurring Transaction'**
  String get newRecurringTransaction;

  /// No description provided for @createRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Create Recurring Transaction'**
  String get createRecurringTransaction;

  /// No description provided for @editRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Recurring Transaction'**
  String get editRecurringTransaction;

  /// No description provided for @recurringTransactionCreated.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction created.'**
  String get recurringTransactionCreated;

  /// No description provided for @recurringTransactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction \"{name}\" deleted.'**
  String recurringTransactionDeleted(String name);

  /// No description provided for @failedToCreateRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to create recurring transaction: {error}'**
  String failedToCreateRecurringTransaction(String error);

  /// No description provided for @failedToUpdateRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to update recurring transaction: {error}'**
  String failedToUpdateRecurringTransaction(String error);

  /// No description provided for @failedToDeleteRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete recurring transaction: {error}'**
  String failedToDeleteRecurringTransaction(String error);

  /// No description provided for @deleteRecurringTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete Recurring Transaction'**
  String get deleteRecurringTransaction;

  /// No description provided for @deleteRecurringTransactionConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the recurring transaction \"{name}\"? You can bring it back from the history.'**
  String deleteRecurringTransactionConfirmBody(String name);

  /// No description provided for @noRecurringTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No recurring transactions found.'**
  String get noRecurringTransactionsFound;

  /// No description provided for @recurringTransactionInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get recurringTransactionInactive;

  /// No description provided for @mandatoryRecurrenceFields.
  ///
  /// In en, this message translates to:
  /// **'Mandatory recurrence information'**
  String get mandatoryRecurrenceFields;

  /// No description provided for @optionalRecurrenceFields.
  ///
  /// In en, this message translates to:
  /// **'Optional recurrence information'**
  String get optionalRecurrenceFields;

  /// No description provided for @mandatoryTransactionFields.
  ///
  /// In en, this message translates to:
  /// **'Mandatory transaction information'**
  String get mandatoryTransactionFields;

  /// No description provided for @optionalTransactionFields.
  ///
  /// In en, this message translates to:
  /// **'Optional transaction information'**
  String get optionalTransactionFields;

  /// No description provided for @recurrenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get recurrenceTitle;

  /// No description provided for @firstDate.
  ///
  /// In en, this message translates to:
  /// **'First date'**
  String get firstDate;

  /// No description provided for @firstDateHelp.
  ///
  /// In en, this message translates to:
  /// **'Indicate the first expected recurrence. This must be in the future.'**
  String get firstDateHelp;

  /// No description provided for @typeOfRepetition.
  ///
  /// In en, this message translates to:
  /// **'Type of repetition'**
  String get typeOfRepetition;

  /// No description provided for @typeOfRepetitionHelp.
  ///
  /// In en, this message translates to:
  /// **'Change the first date to see more options.'**
  String get typeOfRepetitionHelp;

  /// No description provided for @weekendHandling.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get weekendHandling;

  /// No description provided for @weekendCreateAnyway.
  ///
  /// In en, this message translates to:
  /// **'Just create the transaction'**
  String get weekendCreateAnyway;

  /// No description provided for @weekendSkip.
  ///
  /// In en, this message translates to:
  /// **'Do not create a transaction'**
  String get weekendSkip;

  /// No description provided for @weekendPreviousFriday.
  ///
  /// In en, this message translates to:
  /// **'Skip to the previous Friday'**
  String get weekendPreviousFriday;

  /// No description provided for @weekendNextMonday.
  ///
  /// In en, this message translates to:
  /// **'Skip to the next Monday'**
  String get weekendNextMonday;

  /// No description provided for @weekendHelp.
  ///
  /// In en, this message translates to:
  /// **'What should Firefly III do when the recurring transaction falls on a Saturday or Sunday?'**
  String get weekendHelp;

  /// No description provided for @repetitionEnds.
  ///
  /// In en, this message translates to:
  /// **'Repetition ends'**
  String get repetitionEnds;

  /// No description provided for @repeatForever.
  ///
  /// In en, this message translates to:
  /// **'Repeat forever'**
  String get repeatForever;

  /// No description provided for @repeatUntilDate.
  ///
  /// In en, this message translates to:
  /// **'Repeat until date'**
  String get repeatUntilDate;

  /// No description provided for @repeatCount.
  ///
  /// In en, this message translates to:
  /// **'Repeat a fixed number of times'**
  String get repeatCount;

  /// No description provided for @numberOfRepetitions.
  ///
  /// In en, this message translates to:
  /// **'Number of repetitions'**
  String get numberOfRepetitions;

  /// No description provided for @applyRules.
  ///
  /// In en, this message translates to:
  /// **'Apply rules'**
  String get applyRules;

  /// No description provided for @applyRulesHelp.
  ///
  /// In en, this message translates to:
  /// **'Whether to fire rules after creating each transaction.'**
  String get applyRulesHelp;

  /// No description provided for @recurrenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction description'**
  String get recurrenceDescription;

  /// No description provided for @repeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get repeatDaily;

  /// No description provided for @repeatNdom.
  ///
  /// In en, this message translates to:
  /// **'Monthly on nth weekday'**
  String get repeatNdom;

  /// No description provided for @recurrenceAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount}'**
  String recurrenceAmount(String amount);

  /// No description provided for @tooltipOpenSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Open subscriptions and recurring transactions.'**
  String get tooltipOpenSubscriptions;

  /// No description provided for @subscriptionsTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Recurring Raids & Schedules'**
  String get subscriptionsTitleRaccoon;

  /// No description provided for @newSubscriptionRaccoon.
  ///
  /// In en, this message translates to:
  /// **'New Recurring Raid'**
  String get newSubscriptionRaccoon;

  /// No description provided for @piggyBanksTitle.
  ///
  /// In en, this message translates to:
  /// **'Piggy banks'**
  String get piggyBanksTitle;

  /// No description provided for @newPiggyBank.
  ///
  /// In en, this message translates to:
  /// **'New piggy bank'**
  String get newPiggyBank;

  /// No description provided for @createPiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Create piggy bank'**
  String get createPiggyBank;

  /// No description provided for @editPiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Edit piggy bank'**
  String get editPiggyBank;

  /// No description provided for @piggyBankCreated.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank created.'**
  String get piggyBankCreated;

  /// No description provided for @piggyBankDeleted.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank \"{name}\" deleted.'**
  String piggyBankDeleted(String name);

  /// No description provided for @failedToCreatePiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Failed to create piggy bank: {error}'**
  String failedToCreatePiggyBank(String error);

  /// No description provided for @failedToUpdatePiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Failed to update piggy bank: {error}'**
  String failedToUpdatePiggyBank(String error);

  /// No description provided for @failedToDeletePiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete piggy bank: {error}'**
  String failedToDeletePiggyBank(String error);

  /// No description provided for @deletePiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Delete piggy bank'**
  String get deletePiggyBank;

  /// No description provided for @deletePiggyBankConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the piggy bank \"{name}\"? You can bring it back from the history.'**
  String deletePiggyBankConfirmBody(String name);

  /// No description provided for @noPiggyBanksFound.
  ///
  /// In en, this message translates to:
  /// **'No piggy banks found.'**
  String get noPiggyBanksFound;

  /// No description provided for @targetAmount.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get targetAmount;

  /// No description provided for @piggyBankCurrencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Piggy banks can only save money in a single currency.'**
  String get piggyBankCurrencyHelp;

  /// No description provided for @saveOnAccounts.
  ///
  /// In en, this message translates to:
  /// **'Save on account(s)'**
  String get saveOnAccounts;

  /// No description provided for @piggyBankAccountsHelp.
  ///
  /// In en, this message translates to:
  /// **'Only accounts that use the previously selected currency will be accepted.'**
  String get piggyBankAccountsHelp;

  /// No description provided for @targetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get targetDate;

  /// No description provided for @targetDateHelp.
  ///
  /// In en, this message translates to:
  /// **'The date you intend to finish saving money.'**
  String get targetDateHelp;

  /// No description provided for @accountGroupDefaultAssets.
  ///
  /// In en, this message translates to:
  /// **'Default asset accounts'**
  String get accountGroupDefaultAssets;

  /// No description provided for @accountGroupSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings accounts'**
  String get accountGroupSavings;

  /// No description provided for @accountGroupCash.
  ///
  /// In en, this message translates to:
  /// **'Cash wallets'**
  String get accountGroupCash;

  /// No description provided for @accountGroupLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get accountGroupLiabilities;

  /// No description provided for @selectAtLeastOneAccount.
  ///
  /// In en, this message translates to:
  /// **'Select at least one account.'**
  String get selectAtLeastOneAccount;

  /// No description provided for @piggyBankProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {target}'**
  String piggyBankProgress(String current, String target);

  /// No description provided for @jarsSummary.
  ///
  /// In en, this message translates to:
  /// **'{saved} put aside of {target}, in {count, plural, =1{1 jar} other{{count} jars}}'**
  String jarsSummary(String saved, String target, int count);

  /// No description provided for @jarFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get jarFull;

  /// No description provided for @jarAddMoney.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get jarAddMoney;

  /// No description provided for @jarTakeOut.
  ///
  /// In en, this message translates to:
  /// **'Take some out'**
  String get jarTakeOut;

  /// No description provided for @jarUpdated.
  ///
  /// In en, this message translates to:
  /// **'Jar updated.'**
  String get jarUpdated;

  /// No description provided for @jarUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the jar: {error}'**
  String jarUpdateFailed(String error);

  /// No description provided for @jarFilledIn.
  ///
  /// In en, this message translates to:
  /// **'Filled in {month}'**
  String jarFilledIn(String month);

  /// No description provided for @jarNoPace.
  ///
  /// In en, this message translates to:
  /// **'No saving pace yet'**
  String get jarNoPace;

  /// No description provided for @jarPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get jarPace;

  /// No description provided for @jarGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get jarGoal;

  /// No description provided for @jarSavedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get jarSavedSoFar;

  /// No description provided for @jarLeftToSave.
  ///
  /// In en, this message translates to:
  /// **'Left to save'**
  String get jarLeftToSave;

  /// No description provided for @jarMonthlyAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String jarMonthlyAmount(String amount);

  /// No description provided for @jarMovesTitle.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get jarMovesTitle;

  /// No description provided for @jarNoMoves.
  ///
  /// In en, this message translates to:
  /// **'No moves yet.'**
  String get jarNoMoves;

  /// No description provided for @jarMoveIn.
  ///
  /// In en, this message translates to:
  /// **'Into the jar'**
  String get jarMoveIn;

  /// No description provided for @jarMoveOut.
  ///
  /// In en, this message translates to:
  /// **'Taken out'**
  String get jarMoveOut;

  /// No description provided for @jarShowTransactions.
  ///
  /// In en, this message translates to:
  /// **'Show transactions'**
  String get jarShowTransactions;

  /// No description provided for @jarHistoryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load the moves: {error}'**
  String jarHistoryUnavailable(String error);

  /// No description provided for @jarChartLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}: {saved} saved of {target}'**
  String jarChartLabel(String name, String saved, String target);

  /// No description provided for @jarClosePanel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get jarClosePanel;

  /// No description provided for @jarRaccoonNote.
  ///
  /// In en, this message translates to:
  /// **'{name} is {percent}% full. {months, plural, =1{One more month} other{{months} more months}} of {amount} and it is done.'**
  String jarRaccoonNote(String name, int percent, int months, String amount);

  /// No description provided for @piggyBanksTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Mini Stashes'**
  String get piggyBanksTitleRaccoon;

  /// No description provided for @newPiggyBankRaccoon.
  ///
  /// In en, this message translates to:
  /// **'New Mini Stash'**
  String get newPiggyBankRaccoon;

  /// No description provided for @newBudget.
  ///
  /// In en, this message translates to:
  /// **'New Budget'**
  String get newBudget;

  /// No description provided for @deleteBudget.
  ///
  /// In en, this message translates to:
  /// **'Delete Budget'**
  String get deleteBudget;

  /// No description provided for @deleteBudgetMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String deleteBudgetMessage(String name);

  /// No description provided for @budgetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Budget \"{name}\" deleted.'**
  String budgetDeleted(String name);

  /// No description provided for @budgetSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Worth a decision'**
  String get budgetSuggestionsTitle;

  /// No description provided for @budgetSuggestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The raccoon spotted these patterns. One tap to act, or leave them be.'**
  String get budgetSuggestionsSubtitle;

  /// No description provided for @budgetSuggestionRaiseTitle.
  ///
  /// In en, this message translates to:
  /// **'Over the limit in {months} of the last {window} months'**
  String budgetSuggestionRaiseTitle(String months, String window);

  /// No description provided for @budgetSuggestionRaiseBody.
  ///
  /// In en, this message translates to:
  /// **'You average {average} against a {limit} limit. A limit you can keep is more useful than one you always break.'**
  String budgetSuggestionRaiseBody(String average, String limit);

  /// No description provided for @budgetSuggestionLowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Never above {percent} of the limit in the last {window} months'**
  String budgetSuggestionLowerTitle(String percent, String window);

  /// No description provided for @budgetSuggestionLowerBody.
  ///
  /// In en, this message translates to:
  /// **'The highest month was {peak} against a {limit} limit. A smaller limit frees {freed} a month without much risk.'**
  String budgetSuggestionLowerBody(String peak, String limit, String freed);

  /// No description provided for @budgetSuggestionAccept.
  ///
  /// In en, this message translates to:
  /// **'Set it to {amount}'**
  String budgetSuggestionAccept(String amount);

  /// No description provided for @budgetSuggestionLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave it'**
  String get budgetSuggestionLeave;

  /// No description provided for @failedToDeleteBudget.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete budget: {error}'**
  String failedToDeleteBudget(String error);

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get spent;

  /// No description provided for @ofAmount.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String ofAmount(String amount);

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} over budget'**
  String overBudget(String amount);

  /// No description provided for @leftInBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String leftInBudget(String amount);

  /// No description provided for @budgetPaceAhead.
  ///
  /// In en, this message translates to:
  /// **'Ahead of pace'**
  String get budgetPaceAhead;

  /// No description provided for @budgetLandsNear.
  ///
  /// In en, this message translates to:
  /// **'Lands near {amount}'**
  String budgetLandsNear(String amount);

  /// No description provided for @budgetPerDayLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day left'**
  String budgetPerDayLeft(String amount);

  /// No description provided for @budgetTodayMark.
  ///
  /// In en, this message translates to:
  /// **'Where today falls in the period'**
  String get budgetTodayMark;

  /// No description provided for @budgetYearTitle.
  ///
  /// In en, this message translates to:
  /// **'The year so far'**
  String get budgetYearTitle;

  /// No description provided for @budgetYearSummary.
  ///
  /// In en, this message translates to:
  /// **'Inside the limit {within} times out of {total} this year'**
  String budgetYearSummary(int within, int total);

  /// No description provided for @budgetYearLegendUnder.
  ///
  /// In en, this message translates to:
  /// **'Under 90%'**
  String get budgetYearLegendUnder;

  /// No description provided for @budgetYearLegendNear.
  ///
  /// In en, this message translates to:
  /// **'90 to 100%'**
  String get budgetYearLegendNear;

  /// No description provided for @budgetYearLegendOver.
  ///
  /// In en, this message translates to:
  /// **'Over the limit'**
  String get budgetYearLegendOver;

  /// No description provided for @budgetYearBudgetColumn.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetYearBudgetColumn;

  /// No description provided for @budgetYearTotalColumn.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get budgetYearTotalColumn;

  /// No description provided for @budgetYearCurrentMonthNote.
  ///
  /// In en, this message translates to:
  /// **'The outlined month has not finished, so it is not counted.'**
  String get budgetYearCurrentMonthNote;

  /// No description provided for @budgetOverInMonths.
  ///
  /// In en, this message translates to:
  /// **'Over in {over} of {total} months'**
  String budgetOverInMonths(int over, int total);

  /// No description provided for @budgetNeverOverThisYear.
  ///
  /// In en, this message translates to:
  /// **'Never over this year'**
  String get budgetNeverOverThisYear;

  /// No description provided for @budgetOverThisYear.
  ///
  /// In en, this message translates to:
  /// **'Over this year'**
  String get budgetOverThisYear;

  /// No description provided for @budgetMonthAverage.
  ///
  /// In en, this message translates to:
  /// **'Average {amount} a month'**
  String budgetMonthAverage(String amount);

  /// No description provided for @budgetMonthPickHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a month to see its transactions.'**
  String get budgetMonthPickHint;

  /// No description provided for @budgetMonthBackToPeriod.
  ///
  /// In en, this message translates to:
  /// **'Back to the period'**
  String get budgetMonthBackToPeriod;

  /// No description provided for @budgetMonthBarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Every month this year, against its limit'**
  String get budgetMonthBarsTitle;

  /// No description provided for @budgetMonthBarsLimitNote.
  ///
  /// In en, this message translates to:
  /// **'The tick on each bar is that month’s limit.'**
  String get budgetMonthBarsLimitNote;

  /// No description provided for @budgetMonthBarTooltip.
  ///
  /// In en, this message translates to:
  /// **'{month}: {spent} of {limit}'**
  String budgetMonthBarTooltip(String month, String spent, String limit);

  /// No description provided for @budgetYearCellLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}, {month}: {percent}% used'**
  String budgetYearCellLabel(String name, String month, int percent);

  /// No description provided for @budgetSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Used so far, {period}'**
  String budgetSummaryTitle(String period);

  /// No description provided for @budgetSummaryUsed.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetSummaryUsed(String spent, String limit);

  /// No description provided for @budgetSummaryPerDay.
  ///
  /// In en, this message translates to:
  /// **'You can still spend {amount} a day across every budget'**
  String budgetSummaryPerDay(String amount);

  /// No description provided for @budgetPerPeriod.
  ///
  /// In en, this message translates to:
  /// **'{amount} per {period}'**
  String budgetPerPeriod(String amount, String period);

  /// No description provided for @budgetLimitForPeriod.
  ///
  /// In en, this message translates to:
  /// **'{amount} for {period}'**
  String budgetLimitForPeriod(String amount, String period);

  /// No description provided for @budgetCadenceDaily.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get budgetCadenceDaily;

  /// No description provided for @budgetCadenceWeekly.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get budgetCadenceWeekly;

  /// No description provided for @budgetCadenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get budgetCadenceMonthly;

  /// No description provided for @budgetCadenceQuarterly.
  ///
  /// In en, this message translates to:
  /// **'quarter'**
  String get budgetCadenceQuarterly;

  /// No description provided for @budgetCadenceHalfYear.
  ///
  /// In en, this message translates to:
  /// **'half-year'**
  String get budgetCadenceHalfYear;

  /// No description provided for @budgetCadenceYearly.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get budgetCadenceYearly;

  /// No description provided for @budgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Budget amount'**
  String get budgetAmount;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit Budget'**
  String get editBudget;

  /// No description provided for @createBudget.
  ///
  /// In en, this message translates to:
  /// **'Create Budget'**
  String get createBudget;

  /// No description provided for @createPayee.
  ///
  /// In en, this message translates to:
  /// **'Create Payee'**
  String get createPayee;

  /// No description provided for @createCategory.
  ///
  /// In en, this message translates to:
  /// **'Create Category'**
  String get createCategory;

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Budget limit'**
  String get budgetLimit;

  /// No description provided for @autoBudget.
  ///
  /// In en, this message translates to:
  /// **'Auto-budget amount'**
  String get autoBudget;

  /// No description provided for @budgetAmountMode.
  ///
  /// In en, this message translates to:
  /// **'Limit type'**
  String get budgetAmountMode;

  /// No description provided for @budgetAmountModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Repeating period'**
  String get budgetAmountModeAuto;

  /// No description provided for @budgetAmountModeDateRange.
  ///
  /// In en, this message translates to:
  /// **'Fixed date range'**
  String get budgetAmountModeDateRange;

  /// No description provided for @budgetAmountModeNone.
  ///
  /// In en, this message translates to:
  /// **'No amount'**
  String get budgetAmountModeNone;

  /// No description provided for @budgetRepeatPeriod.
  ///
  /// In en, this message translates to:
  /// **'Repeats every'**
  String get budgetRepeatPeriod;

  /// No description provided for @budgetAutoType.
  ///
  /// In en, this message translates to:
  /// **'Auto-budget behavior'**
  String get budgetAutoType;

  /// No description provided for @budgetAutoTypeReset.
  ///
  /// In en, this message translates to:
  /// **'Reset each period'**
  String get budgetAutoTypeReset;

  /// No description provided for @budgetAutoTypeRollover.
  ///
  /// In en, this message translates to:
  /// **'Roll over unused'**
  String get budgetAutoTypeRollover;

  /// No description provided for @budgetAutoTypeAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjust to spending'**
  String get budgetAutoTypeAdjusted;

  /// No description provided for @budgetAutoTypeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get budgetAutoTypeNone;

  /// No description provided for @budgetActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get budgetActive;

  /// No description provided for @budgetPeriodDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get budgetPeriodDaily;

  /// No description provided for @budgetPeriodWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get budgetPeriodWeekly;

  /// No description provided for @budgetPeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get budgetPeriodMonthly;

  /// No description provided for @budgetPeriodQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get budgetPeriodQuarterly;

  /// No description provided for @budgetPeriodHalfYear.
  ///
  /// In en, this message translates to:
  /// **'Every half year'**
  String get budgetPeriodHalfYear;

  /// No description provided for @budgetPeriodYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get budgetPeriodYearly;

  /// No description provided for @tooltipBudgetAmountMode.
  ///
  /// In en, this message translates to:
  /// **'Choose a repeating auto-budget, a fixed date range, or no limit'**
  String get tooltipBudgetAmountMode;

  /// No description provided for @tooltipBudgetRepeatPeriod.
  ///
  /// In en, this message translates to:
  /// **'How often the budget amount applies (e.g. monthly)'**
  String get tooltipBudgetRepeatPeriod;

  /// No description provided for @tooltipBudgetAutoType.
  ///
  /// In en, this message translates to:
  /// **'What happens at the start of each budget period'**
  String get tooltipBudgetAutoType;

  /// No description provided for @tooltipBudgetStartDate.
  ///
  /// In en, this message translates to:
  /// **'First day this budget limit applies'**
  String get tooltipBudgetStartDate;

  /// No description provided for @tooltipBudgetEndDate.
  ///
  /// In en, this message translates to:
  /// **'Last day this budget limit applies'**
  String get tooltipBudgetEndDate;

  /// No description provided for @tooltipBudgetActive.
  ///
  /// In en, this message translates to:
  /// **'Inactive budgets are hidden from default views in Firefly'**
  String get tooltipBudgetActive;

  /// No description provided for @tooltipBudgetNotes.
  ///
  /// In en, this message translates to:
  /// **'Optional notes stored with the budget'**
  String get tooltipBudgetNotes;

  /// No description provided for @tooltipBudgetCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency for the budget amount'**
  String get tooltipBudgetCurrency;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get allTypes;

  /// No description provided for @expensesFilter.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesFilter;

  /// No description provided for @transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfers;

  /// No description provided for @expensePeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get expensePeriodAll;

  /// No description provided for @dashboardPeriodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get dashboardPeriodThisWeek;

  /// No description provided for @dashboardPeriodLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get dashboardPeriodLastWeek;

  /// No description provided for @dashboardPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dashboardPeriodThisMonth;

  /// No description provided for @dashboardPeriodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get dashboardPeriodLastMonth;

  /// No description provided for @dashboardPeriodThisQuarter.
  ///
  /// In en, this message translates to:
  /// **'This quarter'**
  String get dashboardPeriodThisQuarter;

  /// No description provided for @dashboardPeriodLastQuarter.
  ///
  /// In en, this message translates to:
  /// **'Last quarter'**
  String get dashboardPeriodLastQuarter;

  /// No description provided for @dashboardPeriodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get dashboardPeriodThisYear;

  /// No description provided for @dashboardPeriodLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get dashboardPeriodLastYear;

  /// No description provided for @dashboardPeriodLast2Years.
  ///
  /// In en, this message translates to:
  /// **'Last 2 years'**
  String get dashboardPeriodLast2Years;

  /// No description provided for @dashboardPeriodLast5Years.
  ///
  /// In en, this message translates to:
  /// **'Last 5 years'**
  String get dashboardPeriodLast5Years;

  /// No description provided for @dashboardPeriodLast10Years.
  ///
  /// In en, this message translates to:
  /// **'Last 10 years'**
  String get dashboardPeriodLast10Years;

  /// No description provided for @dashboardPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dashboardPeriodAll;

  /// No description provided for @periodPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get periodPrevious;

  /// No description provided for @periodNext.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get periodNext;

  /// No description provided for @periodChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose period'**
  String get periodChoose;

  /// No description provided for @periodLengthWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodLengthWeek;

  /// No description provided for @periodLengthMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodLengthMonth;

  /// No description provided for @periodLengthQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get periodLengthQuarter;

  /// No description provided for @periodLengthYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodLengthYear;

  /// No description provided for @periodWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {week}, {year}'**
  String periodWeekLabel(int week, int year);

  /// No description provided for @deltaComparisonPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'previous week'**
  String get deltaComparisonPreviousWeek;

  /// No description provided for @deltaComparisonPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'previous month'**
  String get deltaComparisonPreviousMonth;

  /// No description provided for @deltaComparisonPreviousQuarter.
  ///
  /// In en, this message translates to:
  /// **'previous quarter'**
  String get deltaComparisonPreviousQuarter;

  /// No description provided for @deltaComparisonPreviousYear.
  ///
  /// In en, this message translates to:
  /// **'previous year'**
  String get deltaComparisonPreviousYear;

  /// No description provided for @deltaComparisonPrevious2Years.
  ///
  /// In en, this message translates to:
  /// **'previous 2 years'**
  String get deltaComparisonPrevious2Years;

  /// No description provided for @deltaComparisonPrevious5Years.
  ///
  /// In en, this message translates to:
  /// **'previous 5 years'**
  String get deltaComparisonPrevious5Years;

  /// No description provided for @deltaComparisonPrevious10Years.
  ///
  /// In en, this message translates to:
  /// **'previous 10 years'**
  String get deltaComparisonPrevious10Years;

  /// No description provided for @deltaComparisonCustomPeriod.
  ///
  /// In en, this message translates to:
  /// **'previous period'**
  String get deltaComparisonCustomPeriod;

  /// No description provided for @noChangeVsComparisonPeriod.
  ///
  /// In en, this message translates to:
  /// **'No change vs {period}'**
  String noChangeVsComparisonPeriod(String period);

  /// No description provided for @newActivityVsComparisonPeriod.
  ///
  /// In en, this message translates to:
  /// **'New activity vs {period}'**
  String newActivityVsComparisonPeriod(String period);

  /// No description provided for @percentVsComparisonPeriod.
  ///
  /// In en, this message translates to:
  /// **'{arrow}{percent}% vs {period}'**
  String percentVsComparisonPeriod(String arrow, String percent, String period);

  /// No description provided for @dateRangeSeparator.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get dateRangeSeparator;

  /// No description provided for @dateEllipsis.
  ///
  /// In en, this message translates to:
  /// **'…'**
  String get dateEllipsis;

  /// No description provided for @projectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Projection'**
  String get projectionTitle;

  /// No description provided for @projectedBalance.
  ///
  /// In en, this message translates to:
  /// **'Projected balance'**
  String get projectedBalance;

  /// No description provided for @visualization.
  ///
  /// In en, this message translates to:
  /// **'Visualization'**
  String get visualization;

  /// No description provided for @parameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get parameters;

  /// No description provided for @predictedBalances.
  ///
  /// In en, this message translates to:
  /// **'Predicted balances · {period}'**
  String predictedBalances(String period);

  /// No description provided for @noAccountsLoaded.
  ///
  /// In en, this message translates to:
  /// **'No accounts loaded'**
  String get noAccountsLoaded;

  /// No description provided for @scenarioSummary.
  ///
  /// In en, this message translates to:
  /// **'Scenario summary'**
  String get scenarioSummary;

  /// No description provided for @nowAmount.
  ///
  /// In en, this message translates to:
  /// **'now {amount}'**
  String nowAmount(String amount);

  /// No description provided for @worstCase.
  ///
  /// In en, this message translates to:
  /// **'Worst case'**
  String get worstCase;

  /// No description provided for @expected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expected;

  /// No description provided for @bestCase.
  ///
  /// In en, this message translates to:
  /// **'Best case'**
  String get bestCase;

  /// No description provided for @moveSliderToSeeImpact.
  ///
  /// In en, this message translates to:
  /// **'Move the slider to see impact'**
  String get moveSliderToSeeImpact;

  /// No description provided for @whatIfImpact.
  ///
  /// In en, this message translates to:
  /// **'+{amount} over {period}'**
  String whatIfImpact(String amount, String period);

  /// No description provided for @projectionPeriod3Months.
  ///
  /// In en, this message translates to:
  /// **'3 Months'**
  String get projectionPeriod3Months;

  /// No description provided for @projectionPeriod6Months.
  ///
  /// In en, this message translates to:
  /// **'6 Months'**
  String get projectionPeriod6Months;

  /// No description provided for @projectionPeriod1Year.
  ///
  /// In en, this message translates to:
  /// **'1 Year'**
  String get projectionPeriod1Year;

  /// No description provided for @projectionPeriod3Years.
  ///
  /// In en, this message translates to:
  /// **'3 Years'**
  String get projectionPeriod3Years;

  /// No description provided for @projectionTypeSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings rate'**
  String get projectionTypeSavings;

  /// No description provided for @projectionTypeCompound.
  ///
  /// In en, this message translates to:
  /// **'Compound growth'**
  String get projectionTypeCompound;

  /// No description provided for @projectionTypePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Portfolio (volatile)'**
  String get projectionTypePortfolio;

  /// No description provided for @projectionTypeCashflow.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get projectionTypeCashflow;

  /// No description provided for @projectionTypeSavingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Linear projection from your historical net savings'**
  String get projectionTypeSavingsDesc;

  /// No description provided for @projectionTypeCompoundDesc.
  ///
  /// In en, this message translates to:
  /// **'Balance grows with compound interest plus contributions'**
  String get projectionTypeCompoundDesc;

  /// No description provided for @projectionTypePortfolioDesc.
  ///
  /// In en, this message translates to:
  /// **'Expected return with worst/best bands from volatility'**
  String get projectionTypePortfolioDesc;

  /// No description provided for @projectionTypeCashflowDesc.
  ///
  /// In en, this message translates to:
  /// **'Income minus expenses with discretionary adjustments'**
  String get projectionTypeCashflowDesc;

  /// No description provided for @chartStyleFan.
  ///
  /// In en, this message translates to:
  /// **'Fan chart'**
  String get chartStyleFan;

  /// No description provided for @chartStyleLines.
  ///
  /// In en, this message translates to:
  /// **'Three lines'**
  String get chartStyleLines;

  /// No description provided for @chartStyleScenarios.
  ///
  /// In en, this message translates to:
  /// **'Scenario cards'**
  String get chartStyleScenarios;

  /// No description provided for @whatIfSpending.
  ///
  /// In en, this message translates to:
  /// **'What-if spending'**
  String get whatIfSpending;

  /// No description provided for @annualReturn.
  ///
  /// In en, this message translates to:
  /// **'Annual return'**
  String get annualReturn;

  /// No description provided for @volatility.
  ///
  /// In en, this message translates to:
  /// **'Volatility'**
  String get volatility;

  /// No description provided for @projectionAlertLiability.
  ///
  /// In en, this message translates to:
  /// **'At worst case, {name} may reach {balance} sooner than expected.'**
  String projectionAlertLiability(String name, String balance);

  /// No description provided for @projectionAlertBelowZero.
  ///
  /// In en, this message translates to:
  /// **'Worst-case projection dips below zero within the selected period.'**
  String get projectionAlertBelowZero;

  /// No description provided for @projectionAlertActionLiability.
  ///
  /// In en, this message translates to:
  /// **'Consider moving funds from a savings account.'**
  String get projectionAlertActionLiability;

  /// No description provided for @projectionAlertActionSpending.
  ///
  /// In en, this message translates to:
  /// **'Review discretionary spending or increase savings.'**
  String get projectionAlertActionSpending;

  /// No description provided for @confirmTypeWord.
  ///
  /// In en, this message translates to:
  /// **'Type '**
  String get confirmTypeWord;

  /// No description provided for @confirmToConfirm.
  ///
  /// In en, this message translates to:
  /// **' to confirm:'**
  String get confirmToConfirm;

  /// No description provided for @confirmHint.
  ///
  /// In en, this message translates to:
  /// **'Type the word above…'**
  String get confirmHint;

  /// No description provided for @currencyPair.
  ///
  /// In en, this message translates to:
  /// **'{name} ({symbol})'**
  String currencyPair(String name, String symbol);

  /// No description provided for @budgetSpentFraction.
  ///
  /// In en, this message translates to:
  /// **'{spent} / {total}'**
  String budgetSpentFraction(String spent, String total);

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit Account'**
  String get editAccount;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @filterAllShort.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAllShort;

  /// No description provided for @filterAssetsShort.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get filterAssetsShort;

  /// No description provided for @filterLiabilitiesShort.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get filterLiabilitiesShort;

  /// No description provided for @showInactiveAccounts.
  ///
  /// In en, this message translates to:
  /// **'Show inactive accounts'**
  String get showInactiveAccounts;

  /// No description provided for @showInactiveAccountsShort.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get showInactiveAccountsShort;

  /// No description provided for @accountInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get accountInactive;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @showingTransactionsOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Showing {loaded} of {total} transactions'**
  String showingTransactionsOfTotal(int loaded, int total);

  /// No description provided for @transactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String transactionsCount(int count);

  /// No description provided for @oneTransaction.
  ///
  /// In en, this message translates to:
  /// **'1 transaction'**
  String get oneTransaction;

  /// No description provided for @deleteBudgetConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the budget \"{name}\"? You can bring it back from the history.'**
  String deleteBudgetConfirmBody(String name);

  /// No description provided for @scrollForMore.
  ///
  /// In en, this message translates to:
  /// **'Scroll for more…'**
  String get scrollForMore;

  /// No description provided for @noTransactionsMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No transactions match the current filters.'**
  String get noTransactionsMatchFilters;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @totalSpentPeriod.
  ///
  /// In en, this message translates to:
  /// **'Total spent this period'**
  String get totalSpentPeriod;

  /// No description provided for @totalIncomePeriod.
  ///
  /// In en, this message translates to:
  /// **'Total income this period'**
  String get totalIncomePeriod;

  /// No description provided for @totalTransferredPeriod.
  ///
  /// In en, this message translates to:
  /// **'Total transferred this period'**
  String get totalTransferredPeriod;

  /// No description provided for @totalPeriod.
  ///
  /// In en, this message translates to:
  /// **'Total this period'**
  String get totalPeriod;

  /// No description provided for @volatilityUncertainty.
  ///
  /// In en, this message translates to:
  /// **'Volatility / uncertainty'**
  String get volatilityUncertainty;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit Transaction'**
  String get editTransaction;

  /// No description provided for @newDeposit.
  ///
  /// In en, this message translates to:
  /// **'Create new deposit'**
  String get newDeposit;

  /// No description provided for @editDeposit.
  ///
  /// In en, this message translates to:
  /// **'Edit deposit'**
  String get editDeposit;

  /// No description provided for @newWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Create new withdrawal'**
  String get newWithdrawal;

  /// No description provided for @editWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Edit withdrawal'**
  String get editWithdrawal;

  /// No description provided for @newTransfer.
  ///
  /// In en, this message translates to:
  /// **'Create new transfer'**
  String get newTransfer;

  /// No description provided for @editTransfer.
  ///
  /// In en, this message translates to:
  /// **'Edit transfer'**
  String get editTransfer;

  /// No description provided for @revenueAccount.
  ///
  /// In en, this message translates to:
  /// **'Revenue account'**
  String get revenueAccount;

  /// No description provided for @assetAccount.
  ///
  /// In en, this message translates to:
  /// **'Asset account'**
  String get assetAccount;

  /// No description provided for @expenseAccount.
  ///
  /// In en, this message translates to:
  /// **'Expense account'**
  String get expenseAccount;

  /// No description provided for @expenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseLabel;

  /// No description provided for @tallyIntoJars.
  ///
  /// In en, this message translates to:
  /// **'Into the jars'**
  String get tallyIntoJars;

  /// No description provided for @tallyPaymentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}}'**
  String tallyPaymentCount(int count);

  /// No description provided for @tallyJarMoveCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move} other{{count} moves}}'**
  String tallyJarMoveCount(int count);

  /// No description provided for @transactionTypeDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get transactionTypeDeposit;

  /// No description provided for @transactionTypeWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal'**
  String get transactionTypeWithdrawal;

  /// No description provided for @transactionTypeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transactionTypeTransfer;

  /// No description provided for @dataAndLoading.
  ///
  /// In en, this message translates to:
  /// **'Data & loading'**
  String get dataAndLoading;

  /// No description provided for @transactionPageSize.
  ///
  /// In en, this message translates to:
  /// **'Transactions per page'**
  String get transactionPageSize;

  /// No description provided for @transactionPageSizeDescription.
  ///
  /// In en, this message translates to:
  /// **'How many transactions to load each time you scroll. Applies to the transactions list.'**
  String get transactionPageSizeDescription;

  /// No description provided for @transactionPageSizeValue.
  ///
  /// In en, this message translates to:
  /// **'{count} per page'**
  String transactionPageSizeValue(int count);

  /// No description provided for @customDateRange.
  ///
  /// In en, this message translates to:
  /// **'Custom Range'**
  String get customDateRange;

  /// No description provided for @pickDates.
  ///
  /// In en, this message translates to:
  /// **'Pick Dates'**
  String get pickDates;

  /// No description provided for @budgetStatusOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get budgetStatusOnTrack;

  /// No description provided for @budgetStatusOver.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get budgetStatusOver;

  /// No description provided for @whatIfCutSpending.
  ///
  /// In en, this message translates to:
  /// **'What if I cut discretionary spending by {percent}%?'**
  String whatIfCutSpending(int percent);

  /// No description provided for @usesAveragePatterns.
  ///
  /// In en, this message translates to:
  /// **'Uses your average income and expense patterns from transactions.'**
  String get usesAveragePatterns;

  /// No description provided for @historicalNetSavingsNote.
  ///
  /// In en, this message translates to:
  /// **'Based on historical net savings. Adjust uncertainty to widen or narrow the band.'**
  String get historicalNetSavingsNote;

  /// No description provided for @accountFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountFilterLabel;

  /// No description provided for @noTransactionsForBudget.
  ///
  /// In en, this message translates to:
  /// **'No transactions for this budget.'**
  String get noTransactionsForBudget;

  /// No description provided for @noTransactionsForAccount.
  ///
  /// In en, this message translates to:
  /// **'No transactions for this account.'**
  String get noTransactionsForAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deletePayeeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Delete the payee \"{name}\"? Firefly III also deletes every transaction with this payee, and the recurring transactions that use it. You can bring it back from the history.'**
  String deletePayeeConfirmBody(String name);

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Delete the account \"{name}\"? Firefly III also deletes every transaction to or from it, and the recurring transactions that use it. You can bring it back from the history.'**
  String deleteAccountConfirmBody(String name);

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account \"{name}\" deleted.'**
  String accountDeleted(String name);

  /// No description provided for @failedToDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account: {error}'**
  String failedToDeleteAccount(String error);

  /// No description provided for @budgetNameHint.
  ///
  /// In en, this message translates to:
  /// **'Budget name'**
  String get budgetNameHint;

  /// No description provided for @budgetAmountWithSymbol.
  ///
  /// In en, this message translates to:
  /// **'Budget Amount ({symbol})'**
  String budgetAmountWithSymbol(String symbol);

  /// No description provided for @chartLegendActual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get chartLegendActual;

  /// No description provided for @chartLegendWorst.
  ///
  /// In en, this message translates to:
  /// **'Worst'**
  String get chartLegendWorst;

  /// No description provided for @chartLegendBest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get chartLegendBest;

  /// No description provided for @chartLegendWorstBest.
  ///
  /// In en, this message translates to:
  /// **'Worst ↔ Best'**
  String get chartLegendWorstBest;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get today;

  /// No description provided for @mcpServer.
  ///
  /// In en, this message translates to:
  /// **'MCP server'**
  String get mcpServer;

  /// No description provided for @mcpStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String mcpStatusFailed(String error);

  /// No description provided for @mcpStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running on port {port}'**
  String mcpStatusRunning(int port);

  /// No description provided for @mcpStatusStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get mcpStatusStarting;

  /// No description provided for @mcpStatusNoKeys.
  ///
  /// In en, this message translates to:
  /// **'No agent keys yet, so the server is idle'**
  String get mcpStatusNoKeys;

  /// No description provided for @mcpAgentKeys.
  ///
  /// In en, this message translates to:
  /// **'Agent keys'**
  String get mcpAgentKeys;

  /// No description provided for @mcpAgentKeysHint.
  ///
  /// In en, this message translates to:
  /// **'Agents authenticate with a FireRaccoon key, not your Firefly III token. Each key acts as the person who created it.'**
  String get mcpAgentKeysHint;

  /// No description provided for @mcpNoAgentKeys.
  ///
  /// In en, this message translates to:
  /// **'No agent keys yet'**
  String get mcpNoAgentKeys;

  /// No description provided for @mcpCreateKey.
  ///
  /// In en, this message translates to:
  /// **'Create key'**
  String get mcpCreateKey;

  /// No description provided for @mcpKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get mcpKeyLabel;

  /// No description provided for @mcpKeyLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Claude Desktop'**
  String get mcpKeyLabelHint;

  /// No description provided for @mcpKeyIssuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy your agent key'**
  String get mcpKeyIssuedTitle;

  /// No description provided for @mcpForgetKey.
  ///
  /// In en, this message translates to:
  /// **'Forget this key'**
  String get mcpForgetKey;

  /// No description provided for @mcpPickKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Which key should it use?'**
  String get mcpPickKeyTitle;

  /// No description provided for @mcpWithoutKey.
  ///
  /// In en, this message translates to:
  /// **'Without a key'**
  String get mcpWithoutKey;

  /// No description provided for @mcpShowKey.
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get mcpShowKey;

  /// No description provided for @mcpKeyNotRecoverable.
  ///
  /// In en, this message translates to:
  /// **'This key was created before keys could be read back. Revoke it and create a new one.'**
  String get mcpKeyNotRecoverable;

  /// No description provided for @mcpKeyIssuedBody.
  ///
  /// In en, this message translates to:
  /// **'Paste this into your MCP client as initialize.params.apiKey, or set FIRERACCOON_API_KEY. You can reopen it later from this list.'**
  String get mcpKeyIssuedBody;

  /// No description provided for @mcpCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get mcpCopyKey;

  /// No description provided for @mcpKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Agent key copied'**
  String get mcpKeyCopied;

  /// No description provided for @mcpRevokeKey.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get mcpRevokeKey;

  /// No description provided for @mcpRevokeKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke agent key?'**
  String get mcpRevokeKeyTitle;

  /// No description provided for @mcpRevokeKeyBody.
  ///
  /// In en, this message translates to:
  /// **'{label} stops working immediately and its open connections drop.'**
  String mcpRevokeKeyBody(String label);

  /// No description provided for @mcpKeyCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String mcpKeyCreatedAt(String date);

  /// No description provided for @mcpKeyRevokedAt.
  ///
  /// In en, this message translates to:
  /// **'Revoked {date}'**
  String mcpKeyRevokedAt(String date);

  /// No description provided for @mcpServerCredentials.
  ///
  /// In en, this message translates to:
  /// **'MCP server credentials'**
  String get mcpServerCredentials;

  /// No description provided for @mcpAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get mcpAddress;

  /// No description provided for @mcpNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Not running'**
  String get mcpNotRunning;

  /// No description provided for @mcpAuthParameter.
  ///
  /// In en, this message translates to:
  /// **'Auth parameter'**
  String get mcpAuthParameter;

  /// No description provided for @mcpTransportLabel.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get mcpTransportLabel;

  /// No description provided for @mcpTransportTcp.
  ///
  /// In en, this message translates to:
  /// **'TCP (localhost only)'**
  String get mcpTransportTcp;

  /// No description provided for @mcpCopyConnection.
  ///
  /// In en, this message translates to:
  /// **'Copy connection details'**
  String get mcpCopyConnection;

  /// No description provided for @mcpConnectionCopied.
  ///
  /// In en, this message translates to:
  /// **'Connection details copied'**
  String get mcpConnectionCopied;

  /// No description provided for @mcpKeyLastUsedAt.
  ///
  /// In en, this message translates to:
  /// **'Last used {date}'**
  String mcpKeyLastUsedAt(String date);

  /// No description provided for @mcpKeyNeverUsed.
  ///
  /// In en, this message translates to:
  /// **'Never used'**
  String get mcpKeyNeverUsed;

  /// No description provided for @mcpKeyOwner.
  ///
  /// In en, this message translates to:
  /// **'Acts as {name} ({role})'**
  String mcpKeyOwner(String name, String role);

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionDate;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreOptions;

  /// No description provided for @foreignAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Foreign amount'**
  String get foreignAmountLabel;

  /// No description provided for @budgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetLabel;

  /// No description provided for @addedAt.
  ///
  /// In en, this message translates to:
  /// **'Added {time}'**
  String addedAt(String time);

  /// No description provided for @budgetLeftHelper.
  ///
  /// In en, this message translates to:
  /// **'{budget}, {amount} left'**
  String budgetLeftHelper(String budget, String amount);

  /// No description provided for @budgetOverHelper.
  ///
  /// In en, this message translates to:
  /// **'{budget}, {amount} over'**
  String budgetOverHelper(String budget, String amount);

  /// No description provided for @budgetLeftHint.
  ///
  /// In en, this message translates to:
  /// **'{budget} has {amount} left for {days, plural, =1{1 day} other{{days} days}}. That is about {perDay} a day.'**
  String budgetLeftHint(String budget, String amount, int days, String perDay);

  /// No description provided for @piggyBank.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank'**
  String get piggyBank;

  /// No description provided for @noPiggyBank.
  ///
  /// In en, this message translates to:
  /// **'(no piggy bank)'**
  String get noPiggyBank;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add a tag'**
  String get addTag;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription;

  /// No description provided for @interestDate.
  ///
  /// In en, this message translates to:
  /// **'Interest date'**
  String get interestDate;

  /// No description provided for @attachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get attachments;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'(none)'**
  String get none;

  /// No description provided for @attachmentsNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Attachments are not supported in this app yet.'**
  String get attachmentsNotSupported;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete Transaction'**
  String get deleteTransaction;

  /// No description provided for @deleteTransactionConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{description}\"? You can bring it back from the history.'**
  String deleteTransactionConfirmBody(String description);

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted.'**
  String get transactionDeleted;

  /// No description provided for @failedToDeleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete transaction: {error}'**
  String failedToDeleteTransaction(String error);

  /// No description provided for @transactionSaved.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved.'**
  String get transactionSaved;

  /// No description provided for @savedButLeftUnreconciled.
  ///
  /// In en, this message translates to:
  /// **'Saved, but marking it reconciled again failed: {error}. Tick reconciled and save to finish.'**
  String savedButLeftUnreconciled(String error);

  /// No description provided for @failedToSaveTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to save transaction: {error}'**
  String failedToSaveTransaction(String error);

  /// No description provided for @transactionDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Transaction duplicated.'**
  String get transactionDuplicated;

  /// No description provided for @failedToDuplicateTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to duplicate transaction: {error}'**
  String failedToDuplicateTransaction(String error);

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @newTransaction.
  ///
  /// In en, this message translates to:
  /// **'New Transaction'**
  String get newTransaction;

  /// No description provided for @transactionCreated.
  ///
  /// In en, this message translates to:
  /// **'Transaction created.'**
  String get transactionCreated;

  /// No description provided for @failedToCreateTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to create transaction: {error}'**
  String failedToCreateTransaction(String error);

  /// No description provided for @transactionFormIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Please fill in description, amount, and both accounts.'**
  String get transactionFormIncomplete;

  /// No description provided for @transactionInformation.
  ///
  /// In en, this message translates to:
  /// **'Transaction information'**
  String get transactionInformation;

  /// No description provided for @addAnotherSplit.
  ///
  /// In en, this message translates to:
  /// **'Add another split'**
  String get addAnotherSplit;

  /// No description provided for @splitLabel.
  ///
  /// In en, this message translates to:
  /// **'Split {number}'**
  String splitLabel(int number);

  /// No description provided for @removeSplit.
  ///
  /// In en, this message translates to:
  /// **'Remove split'**
  String get removeSplit;

  /// No description provided for @splitCount.
  ///
  /// In en, this message translates to:
  /// **'{count} splits'**
  String splitCount(int count);

  /// No description provided for @splitCategoriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} categories'**
  String splitCategoriesCount(int count);

  /// No description provided for @splitMainAmount.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get splitMainAmount;

  /// No description provided for @tooltipSplitMainAmount.
  ///
  /// In en, this message translates to:
  /// **'Main transaction total. Split amounts must add up to this before saving.'**
  String get tooltipSplitMainAmount;

  /// No description provided for @splitTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Split total: {amount}'**
  String splitTotalLabel(String amount);

  /// No description provided for @splitRemainder.
  ///
  /// In en, this message translates to:
  /// **'Remainder: {amount}'**
  String splitRemainder(String amount);

  /// No description provided for @splitsTotalMismatch.
  ///
  /// In en, this message translates to:
  /// **'Split amounts must total {expected}.'**
  String splitsTotalMismatch(String expected);

  /// No description provided for @splitOptionalFields.
  ///
  /// In en, this message translates to:
  /// **'Optional fields'**
  String get splitOptionalFields;

  /// No description provided for @foreignCurrency.
  ///
  /// In en, this message translates to:
  /// **'Foreign currency'**
  String get foreignCurrency;

  /// No description provided for @noSubscriptionsHint.
  ///
  /// In en, this message translates to:
  /// **'You have no subscriptions yet. Create some on the Subscriptions page to link recurring expenses.'**
  String get noSubscriptionsHint;

  /// No description provided for @newTransferAction.
  ///
  /// In en, this message translates to:
  /// **'New Transfer'**
  String get newTransferAction;

  /// No description provided for @liabilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Liabilities'**
  String get liabilitiesTitle;

  /// No description provided for @newIncome.
  ///
  /// In en, this message translates to:
  /// **'New Income'**
  String get newIncome;

  /// No description provided for @newIncomeRaccoon.
  ///
  /// In en, this message translates to:
  /// **'New Snatch'**
  String get newIncomeRaccoon;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created.'**
  String get accountCreated;

  /// No description provided for @liabilityCreated.
  ///
  /// In en, this message translates to:
  /// **'Liability created.'**
  String get liabilityCreated;

  /// No description provided for @budgetCreated.
  ///
  /// In en, this message translates to:
  /// **'Budget created.'**
  String get budgetCreated;

  /// No description provided for @failedToCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Failed to create account: {error}'**
  String failedToCreateAccount(String error);

  /// No description provided for @failedToCreateBudget.
  ///
  /// In en, this message translates to:
  /// **'Failed to create budget: {error}'**
  String failedToCreateBudget(String error);

  /// No description provided for @noLiabilitiesFound.
  ///
  /// In en, this message translates to:
  /// **'No liabilities found.'**
  String get noLiabilitiesFound;

  /// No description provided for @liabilityOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get liabilityOwe;

  /// No description provided for @liabilityPaidBack.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get liabilityPaidBack;

  /// No description provided for @liabilityLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get liabilityLimit;

  /// No description provided for @liabilityPaidInFullStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Paid in full 1 month in a row} other{Paid in full {count} months in a row}}'**
  String liabilityPaidInFullStreak(int count);

  /// No description provided for @liabilityPaidBackOf.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {total} paid back'**
  String liabilityPaidBackOf(String percent, String total);

  /// No description provided for @liabilityInterestAbout.
  ///
  /// In en, this message translates to:
  /// **'About {rate} interest'**
  String liabilityInterestAbout(String rate);

  /// No description provided for @liabilityExtraTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay a little extra each month'**
  String get liabilityExtraTitle;

  /// No description provided for @liabilityBaselineNote.
  ///
  /// In en, this message translates to:
  /// **'Worked out as {amount} a month over ten years'**
  String liabilityBaselineNote(String amount);

  /// No description provided for @liabilityPaidOff.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get liabilityPaidOff;

  /// No description provided for @liabilityInterestLeft.
  ///
  /// In en, this message translates to:
  /// **'Interest still to pay'**
  String get liabilityInterestLeft;

  /// No description provided for @liabilitySoonerBy.
  ///
  /// In en, this message translates to:
  /// **'Sooner by'**
  String get liabilitySoonerBy;

  /// No description provided for @liabilityNeverPaidOff.
  ///
  /// In en, this message translates to:
  /// **'Not at this payment'**
  String get liabilityNeverPaidOff;

  /// No description provided for @liabilityYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String liabilityYears(int count);

  /// No description provided for @liabilityMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String liabilityMonths(int count);

  /// No description provided for @liabilityYearByYear.
  ///
  /// In en, this message translates to:
  /// **'What is left, year by year'**
  String get liabilityYearByYear;

  /// No description provided for @liabilityNoRate.
  ///
  /// In en, this message translates to:
  /// **'Add an interest rate to see a payoff plan.'**
  String get liabilityNoRate;

  /// No description provided for @liabilityType.
  ///
  /// In en, this message translates to:
  /// **'Liability type'**
  String get liabilityType;

  /// No description provided for @liabilityTypeDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get liabilityTypeDebt;

  /// No description provided for @liabilityTypeLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get liabilityTypeLoan;

  /// No description provided for @liabilityTypeMortgage.
  ///
  /// In en, this message translates to:
  /// **'Mortgage'**
  String get liabilityTypeMortgage;

  /// No description provided for @liabilityDirection.
  ///
  /// In en, this message translates to:
  /// **'Liability in/out'**
  String get liabilityDirection;

  /// No description provided for @liabilityDirectionOwe.
  ///
  /// In en, this message translates to:
  /// **'I owe this debt to somebody else'**
  String get liabilityDirectionOwe;

  /// No description provided for @liabilityDirectionOwed.
  ///
  /// In en, this message translates to:
  /// **'Somebody owes this debt to me'**
  String get liabilityDirectionOwed;

  /// No description provided for @amountOwed.
  ///
  /// In en, this message translates to:
  /// **'I owe amount'**
  String get amountOwed;

  /// No description provided for @debtStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start date of debt'**
  String get debtStartDate;

  /// No description provided for @interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interestRate;

  /// No description provided for @interestPeriod.
  ///
  /// In en, this message translates to:
  /// **'Interest period'**
  String get interestPeriod;

  /// No description provided for @interestPeriodDaily.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get interestPeriodDaily;

  /// No description provided for @includeInNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Include in net worth'**
  String get includeInNetWorth;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumber;

  /// No description provided for @iban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get iban;

  /// No description provided for @bic.
  ///
  /// In en, this message translates to:
  /// **'BIC'**
  String get bic;

  /// No description provided for @liabilityCurrencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Default currency for this liability account.'**
  String get liabilityCurrencyHelp;

  /// No description provided for @interestPeriodHelp.
  ///
  /// In en, this message translates to:
  /// **'Cosmetic only — Firefly III does not calculate interest automatically.'**
  String get interestPeriodHelp;

  /// No description provided for @failedToCreateLiability.
  ///
  /// In en, this message translates to:
  /// **'Failed to create liability: {error}'**
  String failedToCreateLiability(String error);

  /// No description provided for @navLiabilitiesRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get navLiabilitiesRaccoon;

  /// No description provided for @newTransferActionRaccoon.
  ///
  /// In en, this message translates to:
  /// **'New Stash Shuffle'**
  String get newTransferActionRaccoon;

  /// No description provided for @liabilitiesTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Debts Owed'**
  String get liabilitiesTitleRaccoon;

  /// No description provided for @tooltipOpenSection.
  ///
  /// In en, this message translates to:
  /// **'Open {section}.'**
  String tooltipOpenSection(String section);

  /// No description provided for @tooltipOpenDashboard.
  ///
  /// In en, this message translates to:
  /// **'Open the dashboard with your key KPIs.'**
  String get tooltipOpenDashboard;

  /// No description provided for @tooltipOpenAccounts.
  ///
  /// In en, this message translates to:
  /// **'Open your accounts and balances.'**
  String get tooltipOpenAccounts;

  /// No description provided for @tooltipOpenTransactions.
  ///
  /// In en, this message translates to:
  /// **'Open all transactions and filters.'**
  String get tooltipOpenTransactions;

  /// No description provided for @tooltipOpenBudgets.
  ///
  /// In en, this message translates to:
  /// **'Open your budgets and spending progress.'**
  String get tooltipOpenBudgets;

  /// No description provided for @tooltipOpenPiggyBanks.
  ///
  /// In en, this message translates to:
  /// **'Open your savings goals and piggy banks.'**
  String get tooltipOpenPiggyBanks;

  /// No description provided for @tooltipOpenExpenses.
  ///
  /// In en, this message translates to:
  /// **'Open expense analytics and breakdowns.'**
  String get tooltipOpenExpenses;

  /// No description provided for @tooltipOpenIncome.
  ///
  /// In en, this message translates to:
  /// **'Open income analytics and trends.'**
  String get tooltipOpenIncome;

  /// No description provided for @tooltipOpenTransfers.
  ///
  /// In en, this message translates to:
  /// **'Open transfer analytics and history.'**
  String get tooltipOpenTransfers;

  /// No description provided for @tooltipOpenLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Open liabilities and debt overview.'**
  String get tooltipOpenLiabilities;

  /// No description provided for @tooltipOpenProjection.
  ///
  /// In en, this message translates to:
  /// **'Open projection scenarios and forecasts.'**
  String get tooltipOpenProjection;

  /// No description provided for @tooltipOpenPrognosis.
  ///
  /// In en, this message translates to:
  /// **'Open month-end account balance prognosis.'**
  String get tooltipOpenPrognosis;

  /// No description provided for @projectionTabLongTerm.
  ///
  /// In en, this message translates to:
  /// **'Long-term forecast'**
  String get projectionTabLongTerm;

  /// No description provided for @tooltipOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings and Firefly connection.'**
  String get tooltipOpenSettings;

  /// No description provided for @tooltipToggleSidebar.
  ///
  /// In en, this message translates to:
  /// **'Expand or collapse the sidebar.'**
  String get tooltipToggleSidebar;

  /// No description provided for @tooltipSearchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search by text in the current page.'**
  String get tooltipSearchTransactions;

  /// No description provided for @tooltipToggleViewMode.
  ///
  /// In en, this message translates to:
  /// **'Switch between list and grid view.'**
  String get tooltipToggleViewMode;

  /// No description provided for @refreshFromFirefly.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshFromFirefly;

  /// No description provided for @tooltipRefreshFromFirefly.
  ///
  /// In en, this message translates to:
  /// **'Re-fetch data from Firefly III'**
  String get tooltipRefreshFromFirefly;

  /// No description provided for @viewModeCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get viewModeCards;

  /// No description provided for @viewModeRows.
  ///
  /// In en, this message translates to:
  /// **'Rows'**
  String get viewModeRows;

  /// No description provided for @viewModeTightRows.
  ///
  /// In en, this message translates to:
  /// **'Tight rows'**
  String get viewModeTightRows;

  /// No description provided for @columnSelection.
  ///
  /// In en, this message translates to:
  /// **'Select columns'**
  String get columnSelection;

  /// No description provided for @columnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get columnDate;

  /// No description provided for @columnAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get columnAccount;

  /// No description provided for @columnType.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get columnType;

  /// No description provided for @columnPayee.
  ///
  /// In en, this message translates to:
  /// **'Payee'**
  String get columnPayee;

  /// No description provided for @columnDescription.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get columnDescription;

  /// No description provided for @columnCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get columnCategory;

  /// No description provided for @columnBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get columnBudget;

  /// No description provided for @columnAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get columnAmount;

  /// No description provided for @columnReconciled.
  ///
  /// In en, this message translates to:
  /// **'Reconciled'**
  String get columnReconciled;

  /// No description provided for @columnBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get columnBalance;

  /// No description provided for @tooltipTransactionType.
  ///
  /// In en, this message translates to:
  /// **'Choose the transaction type.'**
  String get tooltipTransactionType;

  /// No description provided for @tooltipFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'What happened in this transaction.'**
  String get tooltipFieldDescription;

  /// No description provided for @tooltipFieldSourceAccount.
  ///
  /// In en, this message translates to:
  /// **'Account money comes from.'**
  String get tooltipFieldSourceAccount;

  /// No description provided for @tooltipFieldDestinationAccount.
  ///
  /// In en, this message translates to:
  /// **'Account money goes to.'**
  String get tooltipFieldDestinationAccount;

  /// No description provided for @tooltipSwapTransferAccounts.
  ///
  /// In en, this message translates to:
  /// **'Swap the two accounts.'**
  String get tooltipSwapTransferAccounts;

  /// No description provided for @tooltipTurnDirectionRound.
  ///
  /// In en, this message translates to:
  /// **'Turn it round: the money goes the other way.'**
  String get tooltipTurnDirectionRound;

  /// No description provided for @disconnectConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Firefly III'**
  String get disconnectConfirmTitle;

  /// No description provided for @connectionFailedNotFirefly.
  ///
  /// In en, this message translates to:
  /// **'That address answered, but not with the Firefly III API. Check the server URL: a user interface address, or one behind a sign-in page, answers every path with a web page.'**
  String get connectionFailedNotFirefly;

  /// No description provided for @connectionFailedUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The server answered and refused the token. Check the personal access token.'**
  String get connectionFailedUnauthorized;

  /// No description provided for @connectionFailedUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach that server. Check the address and that it is running.'**
  String get connectionFailedUnreachable;

  /// No description provided for @connectionFailedServer.
  ///
  /// In en, this message translates to:
  /// **'The server answered with an error (HTTP {status}). Look at its logs, then try again.'**
  String connectionFailedServer(String status);

  /// No description provided for @connectionFailedInsecure.
  ///
  /// In en, this message translates to:
  /// **'That is a plain http:// address. Turn on Allow HTTP connections if you mean it.'**
  String get connectionFailedInsecure;

  /// No description provided for @disconnectConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This deletes the server URL and the personal access token from this device\'s keychain. You will have to enter them again to reconnect.'**
  String get disconnectConfirmMessage;

  /// No description provided for @tooltipFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date and time of the transaction.'**
  String get tooltipFieldDate;

  /// No description provided for @tooltipFieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Main amount in the selected currency.'**
  String get tooltipFieldAmount;

  /// No description provided for @tooltipFieldForeignAmount.
  ///
  /// In en, this message translates to:
  /// **'Optional amount in another currency.'**
  String get tooltipFieldForeignAmount;

  /// No description provided for @tooltipFieldForeignCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency used for foreign amount.'**
  String get tooltipFieldForeignCurrency;

  /// No description provided for @tooltipFieldBudget.
  ///
  /// In en, this message translates to:
  /// **'Assign this split to a budget.'**
  String get tooltipFieldBudget;

  /// No description provided for @tooltipFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category for reporting and filters.'**
  String get tooltipFieldCategory;

  /// No description provided for @tooltipFieldPiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Link this split to a piggy bank.'**
  String get tooltipFieldPiggyBank;

  /// No description provided for @tooltipFieldTags.
  ///
  /// In en, this message translates to:
  /// **'Tags for quick filtering. Enter adds one, the cross takes it off.'**
  String get tooltipFieldTags;

  /// No description provided for @tooltipFieldSubscription.
  ///
  /// In en, this message translates to:
  /// **'Link this split to a subscription.'**
  String get tooltipFieldSubscription;

  /// No description provided for @tooltipFieldInterestDate.
  ///
  /// In en, this message translates to:
  /// **'Optional interest or booking date.'**
  String get tooltipFieldInterestDate;

  /// No description provided for @tooltipFieldAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments are shown but not uploaded yet.'**
  String get tooltipFieldAttachments;

  /// No description provided for @tooltipFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Extra details for future reference.'**
  String get tooltipFieldNotes;

  /// No description provided for @tooltipAddSplit.
  ///
  /// In en, this message translates to:
  /// **'Add another split to this transaction.'**
  String get tooltipAddSplit;

  /// No description provided for @tooltipRemoveSplit.
  ///
  /// In en, this message translates to:
  /// **'Remove this split line.'**
  String get tooltipRemoveSplit;

  /// No description provided for @tooltipCancelTransaction.
  ///
  /// In en, this message translates to:
  /// **'Discard changes and close.'**
  String get tooltipCancelTransaction;

  /// No description provided for @tooltipSaveTransaction.
  ///
  /// In en, this message translates to:
  /// **'Save this transaction.'**
  String get tooltipSaveTransaction;

  /// No description provided for @tooltipCancel.
  ///
  /// In en, this message translates to:
  /// **'Discard changes and close without saving.'**
  String get tooltipCancel;

  /// No description provided for @tooltipSave.
  ///
  /// In en, this message translates to:
  /// **'Save your changes.'**
  String get tooltipSave;

  /// No description provided for @tooltipCreate.
  ///
  /// In en, this message translates to:
  /// **'Create the new item.'**
  String get tooltipCreate;

  /// No description provided for @tooltipConfirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete this item.'**
  String get tooltipConfirmDelete;

  /// No description provided for @tooltipConfirmChallenge.
  ///
  /// In en, this message translates to:
  /// **'Type the challenge word to confirm deletion.'**
  String get tooltipConfirmChallenge;

  /// No description provided for @tooltipExpandDetails.
  ///
  /// In en, this message translates to:
  /// **'Show more details.'**
  String get tooltipExpandDetails;

  /// No description provided for @tooltipCollapseDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide extra details.'**
  String get tooltipCollapseDetails;

  /// No description provided for @tooltipClearDate.
  ///
  /// In en, this message translates to:
  /// **'Remove the selected date.'**
  String get tooltipClearDate;

  /// No description provided for @tooltipAccountName.
  ///
  /// In en, this message translates to:
  /// **'Display name shown in lists and reports.'**
  String get tooltipAccountName;

  /// No description provided for @tooltipAccountCurrentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance from Firefly as of today.'**
  String get tooltipAccountCurrentBalance;

  /// No description provided for @tooltipAccountEndOfMonthBalance.
  ///
  /// In en, this message translates to:
  /// **'Projected balance at the selected date, including scheduled transactions, recurrences, and bills.'**
  String get tooltipAccountEndOfMonthBalance;

  /// No description provided for @tooltipBalanceDatePick.
  ///
  /// In en, this message translates to:
  /// **'Show balances at another date'**
  String get tooltipBalanceDatePick;

  /// No description provided for @tooltipBalanceDateReset.
  ///
  /// In en, this message translates to:
  /// **'Back to the end of this month'**
  String get tooltipBalanceDateReset;

  /// No description provided for @tooltipBalanceBeyondForecast.
  ///
  /// In en, this message translates to:
  /// **'The forecast does not reach this far ahead, so this is the last projected figure.'**
  String get tooltipBalanceBeyondForecast;

  /// No description provided for @tooltipRecordedBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance the ledger holds through this date, including transactions already dated ahead.'**
  String get tooltipRecordedBalance;

  /// No description provided for @tooltipBudgetName.
  ///
  /// In en, this message translates to:
  /// **'Name for this spending budget.'**
  String get tooltipBudgetName;

  /// No description provided for @tooltipBudgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Limit amount for this budget period.'**
  String get tooltipBudgetAmount;

  /// No description provided for @tooltipSubscriptionName.
  ///
  /// In en, this message translates to:
  /// **'Name of the recurring bill or subscription.'**
  String get tooltipSubscriptionName;

  /// No description provided for @tooltipSubscriptionCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency used for expected amounts.'**
  String get tooltipSubscriptionCurrency;

  /// No description provided for @tooltipSubscriptionAmountMin.
  ///
  /// In en, this message translates to:
  /// **'Lowest expected charge per period.'**
  String get tooltipSubscriptionAmountMin;

  /// No description provided for @tooltipSubscriptionAmountMax.
  ///
  /// In en, this message translates to:
  /// **'Highest expected charge per period.'**
  String get tooltipSubscriptionAmountMax;

  /// No description provided for @tooltipSubscriptionStartDate.
  ///
  /// In en, this message translates to:
  /// **'Date the subscription begins or was first recorded.'**
  String get tooltipSubscriptionStartDate;

  /// No description provided for @tooltipSubscriptionRepeats.
  ///
  /// In en, this message translates to:
  /// **'How often this subscription repeats.'**
  String get tooltipSubscriptionRepeats;

  /// No description provided for @tooltipSubscriptionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip the next N occurrences before charging again.'**
  String get tooltipSubscriptionSkip;

  /// No description provided for @tooltipSubscriptionEndDate.
  ///
  /// In en, this message translates to:
  /// **'Optional date when this subscription stops.'**
  String get tooltipSubscriptionEndDate;

  /// No description provided for @tooltipSubscriptionExtensionDate.
  ///
  /// In en, this message translates to:
  /// **'Optional date to extend or pause billing.'**
  String get tooltipSubscriptionExtensionDate;

  /// No description provided for @tooltipSubscriptionGroup.
  ///
  /// In en, this message translates to:
  /// **'Optional group label for organizing subscriptions.'**
  String get tooltipSubscriptionGroup;

  /// No description provided for @tooltipSubscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Whether this subscription is currently active.'**
  String get tooltipSubscriptionActive;

  /// No description provided for @tooltipPiggyBankName.
  ///
  /// In en, this message translates to:
  /// **'Name of this savings goal.'**
  String get tooltipPiggyBankName;

  /// No description provided for @tooltipPiggyBankTargetAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount you want to save in total.'**
  String get tooltipPiggyBankTargetAmount;

  /// No description provided for @tooltipPiggyBankCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency for the target and tracked savings.'**
  String get tooltipPiggyBankCurrency;

  /// No description provided for @tooltipPiggyBankAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts whose balances count toward this goal.'**
  String get tooltipPiggyBankAccounts;

  /// No description provided for @tooltipPiggyBankAccount.
  ///
  /// In en, this message translates to:
  /// **'Include {name} in this piggy bank.'**
  String tooltipPiggyBankAccount(String name);

  /// No description provided for @tooltipPiggyBankStartDate.
  ///
  /// In en, this message translates to:
  /// **'When you started tracking this goal.'**
  String get tooltipPiggyBankStartDate;

  /// No description provided for @tooltipPiggyBankTargetDate.
  ///
  /// In en, this message translates to:
  /// **'Optional deadline to reach the target.'**
  String get tooltipPiggyBankTargetDate;

  /// No description provided for @tooltipPiggyBankGroup.
  ///
  /// In en, this message translates to:
  /// **'Optional group label for organizing piggy banks.'**
  String get tooltipPiggyBankGroup;

  /// No description provided for @tooltipThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Use the light color scheme.'**
  String get tooltipThemeLight;

  /// No description provided for @tooltipThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Use the dark color scheme.'**
  String get tooltipThemeDark;

  /// No description provided for @tooltipThemePaletteClassic.
  ///
  /// In en, this message translates to:
  /// **'Firefly-inspired classic palette.'**
  String get tooltipThemePaletteClassic;

  /// No description provided for @tooltipThemePaletteSpectrum.
  ///
  /// In en, this message translates to:
  /// **'Vivid multi-color category palette.'**
  String get tooltipThemePaletteSpectrum;

  /// No description provided for @tooltipThemePaletteRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Playful raccoon-themed palette.'**
  String get tooltipThemePaletteRaccoon;

  /// No description provided for @tooltipThemeAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent color for buttons, links, and highlights.'**
  String get tooltipThemeAccent;

  /// No description provided for @tooltipThemeAccentOption.
  ///
  /// In en, this message translates to:
  /// **'Use {name} as the accent color.'**
  String tooltipThemeAccentOption(String name);

  /// No description provided for @tooltipThemeDone.
  ///
  /// In en, this message translates to:
  /// **'Close and keep the selected theme.'**
  String get tooltipThemeDone;

  /// No description provided for @repeatIntervalLabel.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get repeatIntervalLabel;

  /// No description provided for @repeatIntervalHelp.
  ///
  /// In en, this message translates to:
  /// **'How often this repeats, e.g. every 3 months.'**
  String get repeatIntervalHelp;

  /// No description provided for @repeatEveryNDays.
  ///
  /// In en, this message translates to:
  /// **'Every {count} days'**
  String repeatEveryNDays(int count);

  /// No description provided for @repeatEveryNWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {count} weeks'**
  String repeatEveryNWeeks(int count);

  /// No description provided for @repeatEveryNMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count} months'**
  String repeatEveryNMonths(int count);

  /// No description provided for @repeatEveryNYears.
  ///
  /// In en, this message translates to:
  /// **'Every {count} years'**
  String repeatEveryNYears(int count);

  /// No description provided for @writeAheadDays.
  ///
  /// In en, this message translates to:
  /// **'Write recurring transactions in advance'**
  String get writeAheadDays;

  /// No description provided for @writeAheadDaysDescription.
  ///
  /// In en, this message translates to:
  /// **'Create upcoming recurring transactions this many days ahead.'**
  String get writeAheadDaysDescription;

  /// No description provided for @writeAheadOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get writeAheadOff;

  /// No description provided for @writeAheadNDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String writeAheadNDays(int count);

  /// No description provided for @plannedLabel.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get plannedLabel;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navHistoryRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Heist Replay'**
  String get navHistoryRaccoon;

  /// No description provided for @tooltipOpenHistory.
  ///
  /// In en, this message translates to:
  /// **'Open undo/redo history.'**
  String get tooltipOpenHistory;

  /// No description provided for @tooltipUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the last action.'**
  String get tooltipUndo;

  /// No description provided for @tooltipRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo the last undone action.'**
  String get tooltipRedo;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @undoHistorySize.
  ///
  /// In en, this message translates to:
  /// **'Undo/Redo history size'**
  String get undoHistorySize;

  /// No description provided for @undoHistoryStoredEntries.
  ///
  /// In en, this message translates to:
  /// **'Stored entries: {count} / {limit}'**
  String undoHistoryStoredEntries(int count, int limit);

  /// No description provided for @openHistoryScreen.
  ///
  /// In en, this message translates to:
  /// **'Open history screen'**
  String get openHistoryScreen;

  /// No description provided for @undoHistoryLimitRange.
  ///
  /// In en, this message translates to:
  /// **'Min {min}  •  Default {defaultValue}  •  Max {max}'**
  String undoHistoryLimitRange(int min, int defaultValue, int max);

  /// No description provided for @searchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search history'**
  String get searchHistory;

  /// No description provided for @allActions.
  ///
  /// In en, this message translates to:
  /// **'All actions'**
  String get allActions;

  /// No description provided for @noHistoryEntriesMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No history entries match your filters.'**
  String get noHistoryEntriesMatchFilters;

  /// No description provided for @historyEntryWhatChanged.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get historyEntryWhatChanged;

  /// No description provided for @historyEntryNothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing was recorded for this change.'**
  String get historyEntryNothingRecorded;

  /// No description provided for @historyEntryRevert.
  ///
  /// In en, this message translates to:
  /// **'Revert this change'**
  String get historyEntryRevert;

  /// No description provided for @historyEntryReverted.
  ///
  /// In en, this message translates to:
  /// **'Change reverted'**
  String get historyEntryReverted;

  /// No description provided for @historyEntryRevertFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not revert this change: {error}'**
  String historyEntryRevertFailed(String error);

  /// No description provided for @historyEntryCleared.
  ///
  /// In en, this message translates to:
  /// **'{before} (cleared)'**
  String historyEntryCleared(String before);

  /// No description provided for @historyExportedTo.
  ///
  /// In en, this message translates to:
  /// **'History exported to {path}'**
  String historyExportedTo(String path);

  /// No description provided for @historyExportedAndShared.
  ///
  /// In en, this message translates to:
  /// **'History exported and share sheet opened'**
  String get historyExportedAndShared;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get exportJson;

  /// No description provided for @jumpToCurrent.
  ///
  /// In en, this message translates to:
  /// **'Jump to current'**
  String get jumpToCurrent;

  /// No description provided for @historyExportSubject.
  ///
  /// In en, this message translates to:
  /// **'History export'**
  String get historyExportSubject;

  /// No description provided for @historyExportText.
  ///
  /// In en, this message translates to:
  /// **'FireRaccoon history export'**
  String get historyExportText;

  /// No description provided for @historySectionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historySectionToday;

  /// No description provided for @historySectionYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historySectionYesterday;

  /// No description provided for @historySectionOlder.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get historySectionOlder;

  /// No description provided for @historyStateUndone.
  ///
  /// In en, this message translates to:
  /// **'Undone'**
  String get historyStateUndone;

  /// No description provided for @historyStateLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get historyStateLatest;

  /// No description provided for @historyYouAreHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get historyYouAreHere;

  /// No description provided for @historyEntriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} / {limit}'**
  String historyEntriesCount(int count, int limit);

  /// No description provided for @historyUndoExplainer.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind? Undo walks back one step at a time, even after a restart. Redo walks forward again.'**
  String get historyUndoExplainer;

  /// No description provided for @historyKeepLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Keeping the last {count} changes'**
  String historyKeepLimitTitle(int count);

  /// No description provided for @historyKeepLimitStored.
  ///
  /// In en, this message translates to:
  /// **'{count} stored right now. Change the limit in Settings.'**
  String historyKeepLimitStored(int count);

  /// No description provided for @historyOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get historyOpenSettings;

  /// No description provided for @undoActionTypeThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme mode'**
  String get undoActionTypeThemeMode;

  /// No description provided for @undoActionTypeThemePalette.
  ///
  /// In en, this message translates to:
  /// **'Theme palette'**
  String get undoActionTypeThemePalette;

  /// No description provided for @undoActionTypeThemeAccent.
  ///
  /// In en, this message translates to:
  /// **'Theme accent'**
  String get undoActionTypeThemeAccent;

  /// No description provided for @undoActionTypeThemeFunMode.
  ///
  /// In en, this message translates to:
  /// **'Fun mode'**
  String get undoActionTypeThemeFunMode;

  /// No description provided for @undoActionTypeLocale.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get undoActionTypeLocale;

  /// No description provided for @undoActionTypeViewMode.
  ///
  /// In en, this message translates to:
  /// **'View mode'**
  String get undoActionTypeViewMode;

  /// No description provided for @undoActionTypeTransactionPageSize.
  ///
  /// In en, this message translates to:
  /// **'Transaction page size'**
  String get undoActionTypeTransactionPageSize;

  /// No description provided for @undoActionTypePrognosisHorizon.
  ///
  /// In en, this message translates to:
  /// **'Projection horizon'**
  String get undoActionTypePrognosisHorizon;

  /// No description provided for @undoActionTypePrognosisInclusion.
  ///
  /// In en, this message translates to:
  /// **'Projection inclusion'**
  String get undoActionTypePrognosisInclusion;

  /// No description provided for @undoActionTypePrognosisMarginPercent.
  ///
  /// In en, this message translates to:
  /// **'Projection margin'**
  String get undoActionTypePrognosisMarginPercent;

  /// No description provided for @undoActionTypeAccountCreate.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get undoActionTypeAccountCreate;

  /// No description provided for @undoActionTypeAccountUpdate.
  ///
  /// In en, this message translates to:
  /// **'Account updated'**
  String get undoActionTypeAccountUpdate;

  /// No description provided for @undoActionTypeAccountDelete.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get undoActionTypeAccountDelete;

  /// No description provided for @undoActionTypeBudgetCreate.
  ///
  /// In en, this message translates to:
  /// **'Budget created'**
  String get undoActionTypeBudgetCreate;

  /// No description provided for @undoActionTypeBudgetUpdate.
  ///
  /// In en, this message translates to:
  /// **'Budget updated'**
  String get undoActionTypeBudgetUpdate;

  /// No description provided for @undoActionTypeBudgetDelete.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted'**
  String get undoActionTypeBudgetDelete;

  /// No description provided for @undoActionTypeTransactionCreate.
  ///
  /// In en, this message translates to:
  /// **'Transaction created'**
  String get undoActionTypeTransactionCreate;

  /// No description provided for @undoActionTypeTransactionUpdate.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated'**
  String get undoActionTypeTransactionUpdate;

  /// No description provided for @undoActionTypeTransactionDelete.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get undoActionTypeTransactionDelete;

  /// No description provided for @undoActionTypeBillCreate.
  ///
  /// In en, this message translates to:
  /// **'Subscription created'**
  String get undoActionTypeBillCreate;

  /// No description provided for @undoActionTypeBillUpdate.
  ///
  /// In en, this message translates to:
  /// **'Subscription updated'**
  String get undoActionTypeBillUpdate;

  /// No description provided for @undoActionTypeBillDelete.
  ///
  /// In en, this message translates to:
  /// **'Subscription deleted'**
  String get undoActionTypeBillDelete;

  /// No description provided for @undoActionTypeRecurrenceCreate.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction created'**
  String get undoActionTypeRecurrenceCreate;

  /// No description provided for @undoActionTypeRecurrenceUpdate.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction updated'**
  String get undoActionTypeRecurrenceUpdate;

  /// No description provided for @undoActionTypeRecurrenceDelete.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction deleted'**
  String get undoActionTypeRecurrenceDelete;

  /// No description provided for @undoActionTypePiggyBankCreate.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank created'**
  String get undoActionTypePiggyBankCreate;

  /// No description provided for @undoActionTypePiggyBankUpdate.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank updated'**
  String get undoActionTypePiggyBankUpdate;

  /// No description provided for @undoActionTypePiggyBankDelete.
  ///
  /// In en, this message translates to:
  /// **'Piggy bank deleted'**
  String get undoActionTypePiggyBankDelete;

  /// No description provided for @undoActionTypeLiabilityCreate.
  ///
  /// In en, this message translates to:
  /// **'Liability created'**
  String get undoActionTypeLiabilityCreate;

  /// No description provided for @searchHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Start typing to search'**
  String get searchHintTitle;

  /// No description provided for @searchHintSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search by description, account, category, tag, note, or amount.'**
  String get searchHintSubtitle;

  /// No description provided for @noSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No matching suggestions'**
  String get noSuggestions;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount must be a valid number greater than 0.'**
  String get invalidAmount;

  /// No description provided for @invalidForeignAmount.
  ///
  /// In en, this message translates to:
  /// **'Foreign amount must be a valid number greater than 0.'**
  String get invalidForeignAmount;

  /// No description provided for @exportFireflyData.
  ///
  /// In en, this message translates to:
  /// **'Back up Firefly data'**
  String get exportFireflyData;

  /// No description provided for @exportFireflyDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Saves a snapshot of your Firefly data to a JSON file: accounts, transactions with every split, budgets, categories, tags, bills, piggy banks, recurring rules and currencies.\n\nThis is not a full backup. Firefly III has no backup feature, and an app talking to its API cannot reach the database or the instance key. Attached files are listed, not included. Restoring a working Firefly needs a volume archive taken on the server; see the deployment guide.'**
  String get exportFireflyDataDescription;

  /// No description provided for @fireflyDataExportedTo.
  ///
  /// In en, this message translates to:
  /// **'Firefly data exported to {path}'**
  String fireflyDataExportedTo(String path);

  /// No description provided for @missingInformation.
  ///
  /// In en, this message translates to:
  /// **'Missing information'**
  String get missingInformation;

  /// No description provided for @missingDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter a description.'**
  String get missingDescription;

  /// No description provided for @missingAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter an amount.'**
  String get missingAmount;

  /// No description provided for @numberFormat.
  ///
  /// In en, this message translates to:
  /// **'Number format'**
  String get numberFormat;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get dateFormat;

  /// No description provided for @followsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Follows the language'**
  String get followsLanguage;

  /// No description provided for @followsSystem.
  ///
  /// In en, this message translates to:
  /// **'Follows the system'**
  String get followsSystem;

  /// No description provided for @formattingDescription.
  ///
  /// In en, this message translates to:
  /// **'How amounts and dates are written, which is a separate choice from the language the app is in.'**
  String get formattingDescription;

  /// No description provided for @selectNumberFormat.
  ///
  /// In en, this message translates to:
  /// **'Number format'**
  String get selectNumberFormat;

  /// No description provided for @selectDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get selectDateFormat;

  /// No description provided for @recentProblems.
  ///
  /// In en, this message translates to:
  /// **'Recent problems'**
  String get recentProblems;

  /// No description provided for @recentProblemsDescription.
  ///
  /// In en, this message translates to:
  /// **'What has failed since this app started, newest last. Nothing here leaves the device until you copy it.'**
  String get recentProblemsDescription;

  /// No description provided for @noRecentProblems.
  ///
  /// In en, this message translates to:
  /// **'Nothing has failed since this app started.'**
  String get noRecentProblems;

  /// No description provided for @copyProblems.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyProblems;

  /// No description provided for @clearProblems.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearProblems;

  /// No description provided for @problemsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {count} lines.'**
  String problemsCopied(int count);

  /// No description provided for @missingForeignAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter the foreign amount.'**
  String get missingForeignAmount;

  /// No description provided for @missingAccounts.
  ///
  /// In en, this message translates to:
  /// **'Please select both source and destination accounts.'**
  String get missingAccounts;

  /// No description provided for @appUsers.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get appUsers;

  /// No description provided for @enableAppUsers.
  ///
  /// In en, this message translates to:
  /// **'Add people'**
  String get enableAppUsers;

  /// No description provided for @enableAppUsersDescription.
  ///
  /// In en, this message translates to:
  /// **'Add household members who can use this app and own shares of accounts. Everyone still shares the same Firefly III data.'**
  String get enableAppUsersDescription;

  /// No description provided for @createAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add first person'**
  String get createAdmin;

  /// No description provided for @createAdminDescription.
  ///
  /// In en, this message translates to:
  /// **'The first person becomes an admin. You can add more people afterwards.'**
  String get createAdminDescription;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get addUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get editUser;

  /// No description provided for @deleteUser.
  ///
  /// In en, this message translates to:
  /// **'Delete person'**
  String get deleteUser;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get roleUser;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get roleViewer;

  /// No description provided for @roleAdminDescription.
  ///
  /// In en, this message translates to:
  /// **'Full access, including Firefly settings and people management.'**
  String get roleAdminDescription;

  /// No description provided for @roleUserDescription.
  ///
  /// In en, this message translates to:
  /// **'Can add and edit financial data.'**
  String get roleUserDescription;

  /// No description provided for @roleViewerDescription.
  ///
  /// In en, this message translates to:
  /// **'Read-only access.'**
  String get roleViewerDescription;

  /// No description provided for @requireLogin.
  ///
  /// In en, this message translates to:
  /// **'Login with password'**
  String get requireLogin;

  /// No description provided for @requireLoginDescription.
  ///
  /// In en, this message translates to:
  /// **'When on, every launch requires a password (or biometrics), and so do 15 minutes without use. Every person must have a password before this can be enabled.'**
  String get requireLoginDescription;

  /// No description provided for @switchUser.
  ///
  /// In en, this message translates to:
  /// **'Switch person'**
  String get switchUser;

  /// No description provided for @selectUserSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose whose profile to use. People with a password enter it to continue.'**
  String get selectUserSubtitle;

  /// No description provided for @enterPersonPassword.
  ///
  /// In en, this message translates to:
  /// **'Password for {name}'**
  String enterPersonPassword(String name);

  /// No description provided for @assignPerson.
  ///
  /// In en, this message translates to:
  /// **'Linked person'**
  String get assignPerson;

  /// No description provided for @noPersonAssigned.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noPersonAssigned;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myAccount;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @setPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get setPassword;

  /// No description provided for @clearPassword.
  ///
  /// In en, this message translates to:
  /// **'Remove password'**
  String get clearPassword;

  /// No description provided for @passwordOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave blank to skip. Required only if login with password is enabled.'**
  String get passwordOptionalHint;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue to FireRaccoon.'**
  String get loginSubtitle;

  /// No description provided for @loginMissingFields.
  ///
  /// In en, this message translates to:
  /// **'Enter your name and password.'**
  String get loginMissingFields;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect name or password.'**
  String get loginInvalidCredentials;

  /// No description provided for @signInWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a password instead'**
  String get signInWithPassword;

  /// No description provided for @backToProfiles.
  ///
  /// In en, this message translates to:
  /// **'Back to profiles'**
  String get backToProfiles;

  /// No description provided for @passwordTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 10 characters and include an uppercase letter, a lowercase letter, a digit, and a special character.'**
  String get passwordTooWeak;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters, with uppercase, lowercase, a digit, and a special character.'**
  String get passwordRequirements;

  /// No description provided for @passwordMissingRequirements.
  ///
  /// In en, this message translates to:
  /// **'Password is missing {requirements}.'**
  String passwordMissingRequirements(String requirements);

  /// No description provided for @passwordReqMinLength.
  ///
  /// In en, this message translates to:
  /// **'at least 10 characters'**
  String get passwordReqMinLength;

  /// No description provided for @passwordReqUpper.
  ///
  /// In en, this message translates to:
  /// **'an uppercase letter'**
  String get passwordReqUpper;

  /// No description provided for @passwordReqLower.
  ///
  /// In en, this message translates to:
  /// **'a lowercase letter'**
  String get passwordReqLower;

  /// No description provided for @passwordReqDigit.
  ///
  /// In en, this message translates to:
  /// **'a digit'**
  String get passwordReqDigit;

  /// No description provided for @passwordReqSpecial.
  ///
  /// In en, this message translates to:
  /// **'a special character'**
  String get passwordReqSpecial;

  /// No description provided for @passwordPwned.
  ///
  /// In en, this message translates to:
  /// **'This password has appeared in a known data breach. Please choose another one.'**
  String get passwordPwned;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That name is already taken.'**
  String get usernameTaken;

  /// No description provided for @currentPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get currentPasswordIncorrect;

  /// No description provided for @userCreated.
  ///
  /// In en, this message translates to:
  /// **'Person created.'**
  String get userCreated;

  /// No description provided for @userUpdated.
  ///
  /// In en, this message translates to:
  /// **'Person updated.'**
  String get userUpdated;

  /// No description provided for @userDeleted.
  ///
  /// In en, this message translates to:
  /// **'Person deleted.'**
  String get userDeleted;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password updated.'**
  String get passwordChanged;

  /// No description provided for @passwordCleared.
  ///
  /// In en, this message translates to:
  /// **'Password removed.'**
  String get passwordCleared;

  /// No description provided for @deleteUserConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete person'**
  String get deleteUserConfirmTitle;

  /// No description provided for @deleteUserConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes {username} and their ownership shares. Firefly III data is not affected.'**
  String deleteUserConfirmMessage(String username);

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {username}'**
  String signedInAs(String username);

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get usernameRequired;

  /// No description provided for @unlockWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get unlockWithBiometrics;

  /// No description provided for @unlockWithBiometricsDescription.
  ///
  /// In en, this message translates to:
  /// **'Use Face ID, Touch ID, fingerprint, or your device PIN on the login screen.'**
  String get unlockWithBiometricsDescription;

  /// No description provided for @biometricUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock FireRaccoon'**
  String get biometricUnlockReason;

  /// No description provided for @biometricEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to enable biometric unlock'**
  String get biometricEnableReason;

  /// No description provided for @biometricUnlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock was cancelled or failed.'**
  String get biometricUnlockFailed;

  /// No description provided for @biometricTouchReader.
  ///
  /// In en, this message translates to:
  /// **'Touch the fingerprint reader'**
  String get biometricTouchReader;

  /// No description provided for @peopleMissingPasswordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Passwords required'**
  String get peopleMissingPasswordsTitle;

  /// No description provided for @peopleMissingPasswordsMessage.
  ///
  /// In en, this message translates to:
  /// **'Set a password for these people before enabling login with password: {names}.'**
  String peopleMissingPasswordsMessage(String names);

  /// No description provided for @hasPassword.
  ///
  /// In en, this message translates to:
  /// **'Password set'**
  String get hasPassword;

  /// No description provided for @noPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'No password'**
  String get noPasswordSet;

  /// No description provided for @cropAvatarTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust photo'**
  String get cropAvatarTitle;

  /// No description provided for @saveAvatar.
  ///
  /// In en, this message translates to:
  /// **'Save photo'**
  String get saveAvatar;

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get chooseAvatar;

  /// No description provided for @uploadAvatar.
  ///
  /// In en, this message translates to:
  /// **'Upload photo'**
  String get uploadAvatar;

  /// No description provided for @avatarPresets.
  ///
  /// In en, this message translates to:
  /// **'Raccoon presets'**
  String get avatarPresets;

  /// No description provided for @avatarTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Image is too small (minimum 10 KB).'**
  String get avatarTooSmall;

  /// No description provided for @avatarTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image is too large (maximum 5 MB).'**
  String get avatarTooLarge;

  /// No description provided for @avatarInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Could not read image. Use a JPG or PNG file.'**
  String get avatarInvalidFormat;

  /// No description provided for @personAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get personAppearance;

  /// No description provided for @personLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get personLanguage;

  /// No description provided for @allPeople.
  ///
  /// In en, this message translates to:
  /// **'All People'**
  String get allPeople;

  /// No description provided for @filterByPersonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter by Person'**
  String get filterByPersonTooltip;

  /// No description provided for @peopleAndOwnership.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get peopleAndOwnership;

  /// No description provided for @peopleAndOwnershipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles, roles, passwords, and account ownership'**
  String get peopleAndOwnershipSubtitle;

  /// No description provided for @addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add Person'**
  String get addPerson;

  /// No description provided for @editPerson.
  ///
  /// In en, this message translates to:
  /// **'Edit Person'**
  String get editPerson;

  /// No description provided for @deletePerson.
  ///
  /// In en, this message translates to:
  /// **'Delete Person'**
  String get deletePerson;

  /// No description provided for @cannotDeleteOnlyAdmin.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the only admin. Promote someone else first.'**
  String get cannotDeleteOnlyAdmin;

  /// No description provided for @cannotDemoteOnlyAdmin.
  ///
  /// In en, this message translates to:
  /// **'Cannot demote the only admin. Promote someone else first.'**
  String get cannotDemoteOnlyAdmin;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Person Name'**
  String get personName;

  /// No description provided for @selectOwners.
  ///
  /// In en, this message translates to:
  /// **'Assign Owners'**
  String get selectOwners;

  /// No description provided for @customSplit.
  ///
  /// In en, this message translates to:
  /// **'Custom Percentage Split'**
  String get customSplit;

  /// No description provided for @accountAssignments.
  ///
  /// In en, this message translates to:
  /// **'Account Assignments & Split Ratios'**
  String get accountAssignments;

  /// No description provided for @colorBadge.
  ///
  /// In en, this message translates to:
  /// **'Color Badge'**
  String get colorBadge;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get settingsBackup;

  /// No description provided for @exportSettingsDisclosureTitle.
  ///
  /// In en, this message translates to:
  /// **'What goes into the file?'**
  String get exportSettingsDisclosureTitle;

  /// No description provided for @exportSettingsDisclosure.
  ///
  /// In en, this message translates to:
  /// **'INCLUDED:\n• People, their roles, and account assignments\n• Account classifications, layout, and preferences\n• Prognosis settings and the Firefly URL\n\nNOT INCLUDED:\n• MCP agent keys. They never leave this device, so an agent needs a key issued where it will run.\n• Your Firefly data itself: accounts, transactions, budgets. That stays in Firefly III.\n• Custom profile photos and biometric unlock\n• The Firefly API token and password hashes, unless you set a backup passphrase on the next screen, which seals them into the file'**
  String get exportSettingsDisclosure;

  /// No description provided for @exportSettingsContinue.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportSettingsContinue;

  /// No description provided for @exportSettings.
  ///
  /// In en, this message translates to:
  /// **'Export settings'**
  String get exportSettings;

  /// No description provided for @exportSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Saves people and their roles, account assignments and classifications, layout, preferences, prognosis settings, and the Firefly URL to a JSON file.\n\nLeft out: MCP agent keys, which never leave this device; your Firefly data itself (accounts, transactions, budgets), which stays in Firefly III; custom profile photos; and biometric unlock. The Firefly API token and password hashes are only included if you set a backup passphrase, which encrypts them.'**
  String get exportSettingsDescription;

  /// No description provided for @importSettings.
  ///
  /// In en, this message translates to:
  /// **'Import settings'**
  String get importSettings;

  /// No description provided for @importSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Replaces what is on this device with a previously exported file: people and their roles, account assignments and classifications, layout, preferences, prognosis settings, and the Firefly connection if the file has one.\n\nDeletes MCP agent keys whose owner no longer exists afterwards. A key created before People were set up belongs to \"this device\", so importing people removes it and any agent using it stops working.\n\nDoes not restore custom profile photos or biometric unlock. Password login stays off unless the file carries portable password hashes and you enter its passphrase.'**
  String get importSettingsDescription;

  /// No description provided for @importConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this your server?'**
  String get importConnectionTitle;

  /// No description provided for @importConnectionMessage.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by an older version, which did not protect the address it connects to. Your Firefly III token will be sent to:\n\n{url}\n\nContinue only if that is your server.'**
  String importConnectionMessage(String url);

  /// No description provided for @importSettingsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite settings?'**
  String get importSettingsConfirmTitle;

  /// No description provided for @importSettingsConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'REPLACED on this device:\n• People, their roles, and account assignments\n• Account classifications\n• Layout: side menu, columns, view mode, row density\n• Theme, language, dashboard period, page size, write-ahead days, undo limit\n• Prognosis settings\n• The Firefly connection, if the file carries one\n\nDELETED:\n• MCP agent keys whose owner no longer exists afterwards. A key created before People were set up belongs to \"this device\" and will be removed, so any agent using it stops working and needs a new key.\n\nNOT RESTORED:\n• Custom profile photos and biometric unlock\n• Password login, unless the file carries portable password hashes and you enter its passphrase'**
  String get importSettingsConfirmMessage;

  /// No description provided for @backupPassphraseExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect backup'**
  String get backupPassphraseExportTitle;

  /// No description provided for @backupPassphraseExportMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a passphrase to encrypt the Firefly API token and password hashes in this file. You will need the same passphrase to import.'**
  String get backupPassphraseExportMessage;

  /// No description provided for @backupPassphraseImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock backup'**
  String get backupPassphraseImportTitle;

  /// No description provided for @backupPassphraseImportMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter the passphrase used when this settings file was exported.'**
  String get backupPassphraseImportMessage;

  /// No description provided for @backupPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Backup passphrase'**
  String get backupPassphrase;

  /// No description provided for @backupPassphraseRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the backup passphrase.'**
  String get backupPassphraseRequired;

  /// No description provided for @backupPassphraseShow.
  ///
  /// In en, this message translates to:
  /// **'Show passphrase'**
  String get backupPassphraseShow;

  /// No description provided for @backupPassphraseHide.
  ///
  /// In en, this message translates to:
  /// **'Hide passphrase'**
  String get backupPassphraseHide;

  /// No description provided for @settingsExportedTo.
  ///
  /// In en, this message translates to:
  /// **'Settings exported to {path}'**
  String settingsExportedTo(String path);

  /// No description provided for @settingsImported.
  ///
  /// In en, this message translates to:
  /// **'Settings imported.'**
  String get settingsImported;

  /// No description provided for @settingsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import settings: {error}'**
  String settingsImportFailed(String error);

  /// No description provided for @settingsExportSubject.
  ///
  /// In en, this message translates to:
  /// **'FireRaccoon settings'**
  String get settingsExportSubject;

  /// No description provided for @settingsExportText.
  ///
  /// In en, this message translates to:
  /// **'FireRaccoon settings backup'**
  String get settingsExportText;

  /// No description provided for @recordedBalance.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get recordedBalance;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @fireflyBackups.
  ///
  /// In en, this message translates to:
  /// **'Firefly backups'**
  String get fireflyBackups;

  /// No description provided for @fireflyBackupsHint.
  ///
  /// In en, this message translates to:
  /// **'A backup copies what the Firefly API will hand over: accounts, transactions, budgets, bills, piggy banks, recurrences and attached files, plus Firefly\'s own export, which is the only copy of rules and budget limits. It cannot reach the database or the instance key, so a destroyed instance still needs its volume archive.'**
  String get fireflyBackupsHint;

  /// No description provided for @backupTakeNow.
  ///
  /// In en, this message translates to:
  /// **'Take a backup'**
  String get backupTakeNow;

  /// No description provided for @backupReading.
  ///
  /// In en, this message translates to:
  /// **'Reading {stage}…'**
  String backupReading(String stage);

  /// No description provided for @backupNone.
  ///
  /// In en, this message translates to:
  /// **'No backups yet'**
  String get backupNone;

  /// No description provided for @backupUnavailableHere.
  ///
  /// In en, this message translates to:
  /// **'This build has nowhere to keep a backup, so none can be taken here.'**
  String get backupUnavailableHere;

  /// No description provided for @backupKeptInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Backups are kept in this browser. Clearing its site data deletes them, so download the ones that matter.'**
  String get backupKeptInBrowser;

  /// No description provided for @backupIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Parts missing'**
  String get backupIncomplete;

  /// No description provided for @backupSize.
  ///
  /// In en, this message translates to:
  /// **'{files} files, {kilobytes} kB'**
  String backupSize(int files, String kilobytes);

  /// No description provided for @backupCountsSummary.
  ///
  /// In en, this message translates to:
  /// **'{transactions} transactions, {accounts} accounts'**
  String backupCountsSummary(int transactions, int accounts);

  /// No description provided for @backupDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this backup?'**
  String get backupDeleteTitle;

  /// No description provided for @backupDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{id} and everything in it goes, and nothing else keeps a copy.'**
  String backupDeleteBody(String id);

  /// No description provided for @backupPrune.
  ///
  /// In en, this message translates to:
  /// **'Delete older backups'**
  String get backupPrune;

  /// No description provided for @backupPruneTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete backups older than'**
  String get backupPruneTitle;

  /// No description provided for @backupPruneDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String backupPruneDays(int count);

  /// No description provided for @backupPruneYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get backupPruneYear;

  /// No description provided for @backupPruneCustom.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get backupPruneCustom;

  /// No description provided for @backupPrunePreview.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 backup} other{{count} backups}}, {kilobytes} kB. The newest complete backup is always kept.'**
  String backupPrunePreview(int count, String kilobytes);

  /// No description provided for @backupPruneNothing.
  ///
  /// In en, this message translates to:
  /// **'No backup is that old, besides the newest complete one.'**
  String get backupPruneNothing;

  /// No description provided for @backupSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String backupSelected(int count);

  /// No description provided for @backupSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get backupSelectAll;

  /// No description provided for @backupDownloadSelected.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get backupDownloadSelected;

  /// No description provided for @backupDeleteManyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 backup?} other{Delete {count} backups?}}'**
  String backupDeleteManyTitle(int count);

  /// No description provided for @backupDeleteManyBody.
  ///
  /// In en, this message translates to:
  /// **'{kilobytes} kB goes, and nothing else keeps a copy.'**
  String backupDeleteManyBody(String kilobytes);

  /// No description provided for @backupsDeleted.
  ///
  /// In en, this message translates to:
  /// **'{deleted} deleted, {failed} failed'**
  String backupsDeleted(int deleted, int failed);

  /// No description provided for @backupTaken.
  ///
  /// In en, this message translates to:
  /// **'Backup {id} taken'**
  String backupTaken(String id);

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not take a backup: {error}'**
  String backupFailed(String error);

  /// No description provided for @backupSaveSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Save snapshot'**
  String get backupSaveSnapshot;

  /// No description provided for @backupSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Snapshot saved to {path}'**
  String backupSavedTo(String path);

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestore;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from this backup?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestorePlanning.
  ///
  /// In en, this message translates to:
  /// **'Working out what would change…'**
  String get backupRestorePlanning;

  /// No description provided for @backupRestoreNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to put back: the ledger already matches this backup.'**
  String get backupRestoreNothing;

  /// No description provided for @backupRestoreSummary.
  ///
  /// In en, this message translates to:
  /// **'{creates} to put back, {updates} to write over, {deletes} to remove.'**
  String backupRestoreSummary(int creates, int updates, int deletes);

  /// No description provided for @backupRestoreDeletes.
  ///
  /// In en, this message translates to:
  /// **'Also remove rows added since this backup'**
  String get backupRestoreDeletes;

  /// No description provided for @backupRestoreNote.
  ///
  /// In en, this message translates to:
  /// **'Rows put back come back under new identifiers, and a fresh backup is taken before anything is written. Rules, budget limits and currencies cannot be written back through the API.'**
  String get backupRestoreNote;

  /// No description provided for @backupRestoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restored {applied} rows, {failed} failed'**
  String backupRestoreDone(int applied, int failed);

  /// No description provided for @backupRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore: {error}'**
  String backupRestoreFailed(String error);

  /// No description provided for @backupRestoreWrongLedger.
  ///
  /// In en, this message translates to:
  /// **'This backup was taken from a different Firefly user, so it cannot be restored here.'**
  String get backupRestoreWrongLedger;

  /// No description provided for @backupRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring {done} of {total}'**
  String backupRestoring(int done, int total);

  /// No description provided for @backupTakeProtected.
  ///
  /// In en, this message translates to:
  /// **'Take a protected backup'**
  String get backupTakeProtected;

  /// No description provided for @backupEncryptedBadge.
  ///
  /// In en, this message translates to:
  /// **'Password protected'**
  String get backupEncryptedBadge;

  /// No description provided for @backupPasswordNeeded.
  ///
  /// In en, this message translates to:
  /// **'This backup is password protected.'**
  String get backupPasswordNeeded;

  /// No description provided for @backupPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'That password does not open this backup.'**
  String get backupPasswordWrong;

  /// No description provided for @backupVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get backupVerify;

  /// No description provided for @backupVerifyIntact.
  ///
  /// In en, this message translates to:
  /// **'Intact, and it matches the ledger'**
  String get backupVerifyIntact;

  /// No description provided for @backupVerifyDrifted.
  ///
  /// In en, this message translates to:
  /// **'Intact. The ledger has moved on: {creates} missing, {updates} changed, {deletes} added since.'**
  String backupVerifyDrifted(int creates, int updates, int deletes);

  /// No description provided for @backupVerifyBroken.
  ///
  /// In en, this message translates to:
  /// **'{count} problems with this backup: {first}'**
  String backupVerifyBroken(int count, String first);

  /// No description provided for @backupOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get backupOpen;

  /// Heading on the screen shown when no Firefly III server is connected
  ///
  /// In en, this message translates to:
  /// **'Uh oh, no server yet'**
  String get notConnectedTitle;

  /// Explanation shown when no Firefly III server is connected
  ///
  /// In en, this message translates to:
  /// **'FireRaccoon is not connected to Firefly III, so there is nothing to show yet. Connect your server and your accounts turn up here.'**
  String get notConnectedBody;

  /// Button that opens Settings from the not-connected screen
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get notConnectedAction;

  /// Raccoon Mode heading when no Firefly III server is connected
  ///
  /// In en, this message translates to:
  /// **'Uh oh, the bins are empty'**
  String get notConnectedTitleRaccoon;

  /// Raccoon Mode explanation when no Firefly III server is connected
  ///
  /// In en, this message translates to:
  /// **'Nothing to rummage through yet. Point FireRaccoon at your Firefly III server and the good stuff turns up here.'**
  String get notConnectedBodyRaccoon;

  /// Heading shown when the platform credential store is locked
  ///
  /// In en, this message translates to:
  /// **'Waiting on your keychain'**
  String get credentialsLockedTitle;

  /// Explanation shown when the platform credential store is locked
  ///
  /// In en, this message translates to:
  /// **'Your connection is saved, but the system keychain will not hand it back until it is unlocked. Unlock it, then ask again.'**
  String get credentialsLockedBody;

  /// Button that asks the credential store again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get credentialsLockedAction;

  /// Label on the retry button while the read is in flight
  ///
  /// In en, this message translates to:
  /// **'Asking again...'**
  String get credentialsLockedRetrying;

  /// Raccoon Mode heading when the credential store is locked
  ///
  /// In en, this message translates to:
  /// **'The stash is locked'**
  String get credentialsLockedTitleRaccoon;

  /// Raccoon Mode explanation when the credential store is locked
  ///
  /// In en, this message translates to:
  /// **'This raccoon knows where everything is, but the lid will not budge. Unlock your keychain and it will have another go.'**
  String get credentialsLockedBodyRaccoon;

  /// Badge shown next to a server reached over plain http
  ///
  /// In en, this message translates to:
  /// **'Not encrypted'**
  String get insecureConnectionBadge;

  /// Warning shown when the allow-http switch is turned on
  ///
  /// In en, this message translates to:
  /// **'Your token and every answer travel in the clear over http://. Anyone on the network between here and your server can read them. Use https:// unless you understand the risk.'**
  String get insecureConnectionWarning;

  /// Tooltip on the lock shown for an https connection
  ///
  /// In en, this message translates to:
  /// **'Encrypted connection (https)'**
  String get secureConnectionTooltip;

  /// Heading of the Cosmos SSO section in Settings
  ///
  /// In en, this message translates to:
  /// **'Cosmos SSO'**
  String get cosmosSsoTitle;

  /// Shown when there is no Cosmos session
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get cosmosSsoNotSignedIn;

  /// Shown with the host a Cosmos session belongs to
  ///
  /// In en, this message translates to:
  /// **'Signed in to {host}'**
  String cosmosSsoSignedIn(String host);

  /// Button that starts the Cosmos sign-in
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get cosmosSsoSignIn;

  /// Button that drops the Cosmos session
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get cosmosSsoSignOut;

  /// Shown where no web view can run the Cosmos flow
  ///
  /// In en, this message translates to:
  /// **'Signing in to Cosmos is not available on this platform'**
  String get cosmosSsoUnsupported;

  /// Shown on web, where the browser holds the cookie
  ///
  /// In en, this message translates to:
  /// **'Your browser already carries the Cosmos session'**
  String get cosmosSsoWebNote;

  /// Explains when Cosmos SSO is needed
  ///
  /// In en, this message translates to:
  /// **'Sign in when your Firefly III server sits behind a Cosmos Cloud route that requires a login. The Firefly token is still used for Firefly itself.'**
  String get cosmosSsoExplainer;

  /// Shown when the sign-in window was closed early
  ///
  /// In en, this message translates to:
  /// **'Sign-in was closed before it finished'**
  String get cosmosSsoCancelled;

  /// Shown when the connection test met a Cosmos sign-in page
  ///
  /// In en, this message translates to:
  /// **'That server sits behind a Cosmos Cloud sign-in. Sign in to Cosmos, then test again.'**
  String get connectionFailedCosmos;

  /// Button in the connection dialog that starts the Cosmos sign-in
  ///
  /// In en, this message translates to:
  /// **'Sign in to Cosmos'**
  String get cosmosSsoSignInAction;

  /// Label for the MCP server starting port field
  ///
  /// In en, this message translates to:
  /// **'Starting port'**
  String get mcpBasePortLabel;

  /// Explains how the starting port is used
  ///
  /// In en, this message translates to:
  /// **'The server binds the first free port from here, trying {count}. Change it when something else already holds this range.'**
  String mcpBasePortHelp(int count);

  /// Shown when the entered port is out of range
  ///
  /// In en, this message translates to:
  /// **'Enter a port between {min} and {max}'**
  String mcpBasePortInvalid(int min, int max);

  /// Button that restores the default MCP port
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get mcpBasePortReset;

  /// No description provided for @scheduleRuleSection.
  ///
  /// In en, this message translates to:
  /// **'Banking-day rule'**
  String get scheduleRuleSection;

  /// No description provided for @scheduleRuleEnable.
  ///
  /// In en, this message translates to:
  /// **'Use a banking-day rule'**
  String get scheduleRuleEnable;

  /// No description provided for @scheduleRuleHelp.
  ///
  /// In en, this message translates to:
  /// **'FireRaccoon\'s forecast and the rows it writes ahead follow this rule instead of the day number above. Firefly III keeps that day number for what it generates itself, so leave it as close to the rule as it can get.'**
  String get scheduleRuleHelp;

  /// No description provided for @scheduleAnchorKind.
  ///
  /// In en, this message translates to:
  /// **'Falls on'**
  String get scheduleAnchorKind;

  /// No description provided for @scheduleAnchorDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'A day of the month'**
  String get scheduleAnchorDayOfMonth;

  /// No description provided for @scheduleAnchorWeekday.
  ///
  /// In en, this message translates to:
  /// **'A weekday of the month'**
  String get scheduleAnchorWeekday;

  /// No description provided for @scheduleAnchorDay.
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get scheduleAnchorDay;

  /// No description provided for @scheduleAnchorDayHelp.
  ///
  /// In en, this message translates to:
  /// **'31 means the last day, falling back in a shorter month.'**
  String get scheduleAnchorDayHelp;

  /// No description provided for @scheduleAnchorWhich.
  ///
  /// In en, this message translates to:
  /// **'Which one'**
  String get scheduleAnchorWhich;

  /// No description provided for @scheduleNthFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get scheduleNthFirst;

  /// No description provided for @scheduleNthSecond.
  ///
  /// In en, this message translates to:
  /// **'Second'**
  String get scheduleNthSecond;

  /// No description provided for @scheduleNthThird.
  ///
  /// In en, this message translates to:
  /// **'Third'**
  String get scheduleNthThird;

  /// No description provided for @scheduleNthFourth.
  ///
  /// In en, this message translates to:
  /// **'Fourth'**
  String get scheduleNthFourth;

  /// No description provided for @scheduleNthFifth.
  ///
  /// In en, this message translates to:
  /// **'Fifth'**
  String get scheduleNthFifth;

  /// No description provided for @scheduleNthLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get scheduleNthLast;

  /// No description provided for @scheduleNthFromLast.
  ///
  /// In en, this message translates to:
  /// **'{count} back from the last'**
  String scheduleNthFromLast(int count);

  /// No description provided for @scheduleAnchorWeekdayName.
  ///
  /// In en, this message translates to:
  /// **'Weekday'**
  String get scheduleAnchorWeekdayName;

  /// No description provided for @scheduleAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Then move it to'**
  String get scheduleAdjustment;

  /// No description provided for @scheduleAdjustNone.
  ///
  /// In en, this message translates to:
  /// **'Leave it where it falls'**
  String get scheduleAdjustNone;

  /// No description provided for @scheduleAdjustPreviousBanking.
  ///
  /// In en, this message translates to:
  /// **'The banking day before'**
  String get scheduleAdjustPreviousBanking;

  /// No description provided for @scheduleAdjustNextBanking.
  ///
  /// In en, this message translates to:
  /// **'The banking day after'**
  String get scheduleAdjustNextBanking;

  /// No description provided for @scheduleCalendar.
  ///
  /// In en, this message translates to:
  /// **'Banking calendar'**
  String get scheduleCalendar;

  /// No description provided for @scheduleCalendarWeekend.
  ///
  /// In en, this message translates to:
  /// **'Weekends only'**
  String get scheduleCalendarWeekend;

  /// No description provided for @scheduleCalendarSweden.
  ///
  /// In en, this message translates to:
  /// **'Sweden'**
  String get scheduleCalendarSweden;

  /// No description provided for @scheduleCalendarHelp.
  ///
  /// In en, this message translates to:
  /// **'Which days count as closed. Sweden counts Midsummer Eve, Christmas Eve and New Year\'s Eve alongside the public holidays.'**
  String get scheduleCalendarHelp;

  /// No description provided for @scheduleRuleNextDates.
  ///
  /// In en, this message translates to:
  /// **'Next: {dates}'**
  String scheduleRuleNextDates(String dates);

  /// No description provided for @scheduleRuleNoDates.
  ///
  /// In en, this message translates to:
  /// **'This rule produces no dates.'**
  String get scheduleRuleNoDates;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navStatsRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Heist Report'**
  String get navStatsRaccoon;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get statsTitle;

  /// No description provided for @statsTitleRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Heist Report'**
  String get statsTitleRaccoon;

  /// No description provided for @filterTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get filterTag;

  /// No description provided for @noTagsFound.
  ///
  /// In en, this message translates to:
  /// **'No tags found.'**
  String get noTagsFound;

  /// No description provided for @filterBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get filterBudget;

  /// No description provided for @noBudgetsFound.
  ///
  /// In en, this message translates to:
  /// **'No budgets found.'**
  String get noBudgetsFound;

  /// No description provided for @noCategoriesFound.
  ///
  /// In en, this message translates to:
  /// **'No categories found.'**
  String get noCategoriesFound;

  /// No description provided for @filterWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get filterWords;

  /// No description provided for @filterWordsHint.
  ///
  /// In en, this message translates to:
  /// **'Every word has to appear'**
  String get filterWordsHint;

  /// No description provided for @applyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilter;

  /// No description provided for @netFlow.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get netFlow;

  /// No description provided for @prognosisLeaveOut.
  ///
  /// In en, this message translates to:
  /// **'Leave out'**
  String get prognosisLeaveOut;

  /// No description provided for @prognosisLeaveOutHelp.
  ///
  /// In en, this message translates to:
  /// **'Flows in these categories or tags, or carrying every one of these words, stay out of the forecast.'**
  String get prognosisLeaveOutHelp;

  /// No description provided for @filterSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String filterSelectedCount(int count);

  /// No description provided for @statsByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get statsByCategory;

  /// No description provided for @statsOverTime.
  ///
  /// In en, this message translates to:
  /// **'Over time'**
  String get statsOverTime;

  /// No description provided for @statsIntervalAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get statsIntervalAuto;

  /// No description provided for @statsIntervalDay.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get statsIntervalDay;

  /// No description provided for @statsIntervalWeek.
  ///
  /// In en, this message translates to:
  /// **'Week by week'**
  String get statsIntervalWeek;

  /// No description provided for @statsIntervalMonth.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get statsIntervalMonth;

  /// No description provided for @statsIntervalQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter by quarter'**
  String get statsIntervalQuarter;

  /// No description provided for @statsIntervalYear.
  ///
  /// In en, this message translates to:
  /// **'Year by year'**
  String get statsIntervalYear;

  /// No description provided for @statsChartBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get statsChartBars;

  /// No description provided for @statsChartLine.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get statsChartLine;

  /// No description provided for @statsTableTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get statsTableTotal;

  /// No description provided for @statsTablePeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get statsTablePeriod;

  /// No description provided for @statsQuarterLabel.
  ///
  /// In en, this message translates to:
  /// **'Q{quarter} {year}'**
  String statsQuarterLabel(int quarter, int year);

  /// No description provided for @statsWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {date}'**
  String statsWeekOf(String date);

  /// No description provided for @statsByTag.
  ///
  /// In en, this message translates to:
  /// **'By tag'**
  String get statsByTag;

  /// No description provided for @statsByBudget.
  ///
  /// In en, this message translates to:
  /// **'By budget'**
  String get statsByBudget;

  /// No description provided for @statsByAccount.
  ///
  /// In en, this message translates to:
  /// **'By account'**
  String get statsByAccount;

  /// No description provided for @statsByPayee.
  ///
  /// In en, this message translates to:
  /// **'By payee'**
  String get statsByPayee;

  /// No description provided for @statsStackedByCategory.
  ///
  /// In en, this message translates to:
  /// **'Stacked by category'**
  String get statsStackedByCategory;

  /// No description provided for @statsStackedByTag.
  ///
  /// In en, this message translates to:
  /// **'Stacked by tag'**
  String get statsStackedByTag;

  /// No description provided for @statsStackedByBudget.
  ///
  /// In en, this message translates to:
  /// **'Stacked by budget'**
  String get statsStackedByBudget;

  /// No description provided for @statsChartDonut.
  ///
  /// In en, this message translates to:
  /// **'Donut'**
  String get statsChartDonut;

  /// No description provided for @statsOtherSplit.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get statsOtherSplit;

  /// No description provided for @statsStackOrder.
  ///
  /// In en, this message translates to:
  /// **'Bars, left to right: {types}'**
  String statsStackOrder(String types);

  /// No description provided for @statsLevelTypes.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get statsLevelTypes;

  /// No description provided for @statsLevelTypesHint.
  ///
  /// In en, this message translates to:
  /// **'Expenses, income and transfers as a whole'**
  String get statsLevelTypesHint;

  /// No description provided for @statsLevelGroups.
  ///
  /// In en, this message translates to:
  /// **'In detail'**
  String get statsLevelGroups;

  /// No description provided for @statsLevelGroupsHint.
  ///
  /// In en, this message translates to:
  /// **'What each type is made of: categories, tags and so on'**
  String get statsLevelGroupsHint;

  /// No description provided for @statsSeparated.
  ///
  /// In en, this message translates to:
  /// **'Separated'**
  String get statsSeparated;

  /// No description provided for @statsMerged.
  ///
  /// In en, this message translates to:
  /// **'Merged'**
  String get statsMerged;

  /// No description provided for @sidebarMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get sidebarMoveUp;

  /// No description provided for @sidebarMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get sidebarMoveDown;

  /// No description provided for @sidebarHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get sidebarHide;

  /// No description provided for @sidebarCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize sidebar'**
  String get sidebarCustomize;

  /// No description provided for @sidebarHidden.
  ///
  /// In en, this message translates to:
  /// **'{name} hidden'**
  String sidebarHidden(String name);

  /// No description provided for @sidebarFoldSection.
  ///
  /// In en, this message translates to:
  /// **'Fold {name}'**
  String sidebarFoldSection(String name);

  /// No description provided for @sidebarUnfoldSection.
  ///
  /// In en, this message translates to:
  /// **'Unfold {name}'**
  String sidebarUnfoldSection(String name);

  /// No description provided for @mainAccounts.
  ///
  /// In en, this message translates to:
  /// **'Main accounts'**
  String get mainAccounts;

  /// No description provided for @mainAccountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The accounts the overview, Ahead and Stats start from'**
  String get mainAccountsSubtitle;

  /// No description provided for @mainAccountsDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing picked yet, so your default account is used'**
  String get mainAccountsDefaultHint;

  /// No description provided for @mainAccountsCombined.
  ///
  /// In en, this message translates to:
  /// **'Main accounts ({count})'**
  String mainAccountsCombined(int count);

  /// No description provided for @mainAccountsNoneToPick.
  ///
  /// In en, this message translates to:
  /// **'No asset accounts you can see yet'**
  String get mainAccountsNoneToPick;

  /// No description provided for @mainAccountsOtherPersonHint.
  ///
  /// In en, this message translates to:
  /// **'Only the signed-in person or an admin can change these'**
  String get mainAccountsOtherPersonHint;

  /// No description provided for @debtFreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Debt-free date across all debts'**
  String get debtFreeTitle;

  /// No description provided for @debtFreeBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly debt budget'**
  String get debtFreeBudgetLabel;

  /// No description provided for @debtFreeBudgetHint.
  ///
  /// In en, this message translates to:
  /// **'Suggested {amount} a month: the usual payments of the last 3 months'**
  String debtFreeBudgetHint(String amount);

  /// No description provided for @debtFreeBudgetReset.
  ///
  /// In en, this message translates to:
  /// **'Use suggested'**
  String get debtFreeBudgetReset;

  /// No description provided for @debtFreeAvalanche.
  ///
  /// In en, this message translates to:
  /// **'Highest interest first'**
  String get debtFreeAvalanche;

  /// No description provided for @debtFreeSnowball.
  ///
  /// In en, this message translates to:
  /// **'Smallest balance first'**
  String get debtFreeSnowball;

  /// No description provided for @debtFreeAvalancheShort.
  ///
  /// In en, this message translates to:
  /// **'Interest first'**
  String get debtFreeAvalancheShort;

  /// No description provided for @debtFreeSnowballShort.
  ///
  /// In en, this message translates to:
  /// **'Balance first'**
  String get debtFreeSnowballShort;

  /// No description provided for @debtFreeRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get debtFreeRecommended;

  /// No description provided for @debtFreeBy.
  ///
  /// In en, this message translates to:
  /// **'Debt-free by'**
  String get debtFreeBy;

  /// No description provided for @debtFreeInterest.
  ///
  /// In en, this message translates to:
  /// **'Total interest'**
  String get debtFreeInterest;

  /// No description provided for @debtFreeDebtsTitle.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get debtFreeDebtsTitle;

  /// No description provided for @debtFreeAddRate.
  ///
  /// In en, this message translates to:
  /// **'Add an interest rate'**
  String get debtFreeAddRate;

  /// No description provided for @debtFreeInterestUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get debtFreeInterestUnknown;

  /// No description provided for @debtFreeNeedsRate.
  ///
  /// In en, this message translates to:
  /// **'Add an interest rate to {debts} for a real date and total interest.'**
  String debtFreeNeedsRate(String debts);

  /// No description provided for @debtFreeBelowMinimums.
  ///
  /// In en, this message translates to:
  /// **'This budget does not cover every minimum payment, so the debts are never cleared.'**
  String get debtFreeBelowMinimums;

  /// No description provided for @liabilityFixedRateEnds.
  ///
  /// In en, this message translates to:
  /// **'Fixed rate ends {date}'**
  String liabilityFixedRateEnds(String date);

  /// No description provided for @liabilityFixedRatePayment.
  ///
  /// In en, this message translates to:
  /// **'Now {now} a month. At {rate} after that: {after} ({change} a month).'**
  String liabilityFixedRatePayment(
    String now,
    String rate,
    String after,
    String change,
  );

  /// No description provided for @liabilityFixedRateEndsLabel.
  ///
  /// In en, this message translates to:
  /// **'Fixed rate ends'**
  String get liabilityFixedRateEndsLabel;

  /// No description provided for @liabilityFixedRateAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate after it (%)'**
  String get liabilityFixedRateAfterLabel;

  /// No description provided for @liabilityFixedRateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get liabilityFixedRateNotSet;

  /// No description provided for @liabilityFixedRateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get liabilityFixedRateClear;

  /// No description provided for @cardPaymentExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected payment {amount} on {date} from {account}'**
  String cardPaymentExpected(String amount, String date, String account);

  /// No description provided for @cardPaymentNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay yet from {account}'**
  String cardPaymentNothingYet(String account);

  /// No description provided for @cardPaymentChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the account that pays this card'**
  String get cardPaymentChoose;

  /// No description provided for @cardPaymentChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get cardPaymentChange;

  /// No description provided for @cardPaymentCount.
  ///
  /// In en, this message translates to:
  /// **'Count in forecast'**
  String get cardPaymentCount;

  /// No description provided for @cardPaymentPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pays this card from'**
  String get cardPaymentPickTitle;

  /// No description provided for @cardPaymentMonthEnd.
  ///
  /// In en, this message translates to:
  /// **'No payment day is set, so it falls on month end'**
  String get cardPaymentMonthEnd;

  /// No description provided for @cardPaymentUpcomingRow.
  ///
  /// In en, this message translates to:
  /// **'Expected payment to {card}'**
  String cardPaymentUpcomingRow(String card);

  /// No description provided for @cardPaymentExpectedTag.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get cardPaymentExpectedTag;

  /// No description provided for @cardPaymentExpectedNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Expected, not counted'**
  String get cardPaymentExpectedNotCounted;

  /// No description provided for @recurrenceEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends on'**
  String get recurrenceEndsOn;

  /// No description provided for @aheadIncomeEndsMarker.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get aheadIncomeEndsMarker;

  /// No description provided for @aheadIncomeEndsLine.
  ///
  /// In en, this message translates to:
  /// **'{name} ends {date}.'**
  String aheadIncomeEndsLine(String name, String date);

  /// No description provided for @aheadIncomeEndsRunwayLine.
  ///
  /// In en, this message translates to:
  /// **'{name} ends {date}. After that, savings cover {months} months at your usual spending.'**
  String aheadIncomeEndsRunwayLine(String name, String date, String months);

  /// No description provided for @periodLengthPayCycle.
  ///
  /// In en, this message translates to:
  /// **'Pay cycle'**
  String get periodLengthPayCycle;

  /// No description provided for @paydayDay.
  ///
  /// In en, this message translates to:
  /// **'Payday'**
  String get paydayDay;

  /// No description provided for @paydayDayDescription.
  ///
  /// In en, this message translates to:
  /// **'The day your salary arrives. A pay cycle runs from payday to the day before the next one. A payday on a weekend starts the cycle on the Friday before.'**
  String get paydayDayDescription;

  /// No description provided for @jarGoalOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get jarGoalOnTrack;

  /// No description provided for @jarGoalBehind.
  ///
  /// In en, this message translates to:
  /// **'Behind'**
  String get jarGoalBehind;

  /// No description provided for @jarGoalAhead.
  ///
  /// In en, this message translates to:
  /// **'Ahead'**
  String get jarGoalAhead;

  /// No description provided for @jarGoalPassed.
  ///
  /// In en, this message translates to:
  /// **'Target date passed'**
  String get jarGoalPassed;

  /// No description provided for @jarNeededPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Needed: {amount} a month'**
  String jarNeededPerMonth(String amount);

  /// No description provided for @jarPutInPerMonth.
  ///
  /// In en, this message translates to:
  /// **'You put in: {amount} a month'**
  String jarPutInPerMonth(String amount);

  /// No description provided for @jarReachingAtPace.
  ///
  /// In en, this message translates to:
  /// **'Reaching it at this pace: {month}'**
  String jarReachingAtPace(String month);

  /// No description provided for @fireTitle.
  ///
  /// In en, this message translates to:
  /// **'FIRE number'**
  String get fireTitle;

  /// No description provided for @fireHint.
  ///
  /// In en, this message translates to:
  /// **'What you would need invested to live off the returns, from your spending over the last 12 complete months.'**
  String get fireHint;

  /// No description provided for @fireNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Your FIRE number'**
  String get fireNumberLabel;

  /// No description provided for @fireProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the way'**
  String fireProgress(String percent);

  /// No description provided for @fireAssetsLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} invested and saved'**
  String fireAssetsLine(String amount);

  /// No description provided for @fireAssetsNote.
  ///
  /// In en, this message translates to:
  /// **'Counts every asset account. Home and pension are included, because accounts are not classified that way.'**
  String get fireAssetsNote;

  /// No description provided for @fireNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded in the last 12 months, so there is no number to reach.'**
  String get fireNoSpending;

  /// No description provided for @fireYearsLine.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{About 1 year to go} other{About {years} years to go}}'**
  String fireYearsLine(int years);

  /// No description provided for @fireYearsReached.
  ///
  /// In en, this message translates to:
  /// **'You are there'**
  String get fireYearsReached;

  /// No description provided for @fireYearsOver.
  ///
  /// In en, this message translates to:
  /// **'More than 60 years at your current savings'**
  String get fireYearsOver;

  /// No description provided for @fireYearsNever.
  ///
  /// In en, this message translates to:
  /// **'Out of reach at your current savings'**
  String get fireYearsNever;

  /// No description provided for @fireYearsBasis.
  ///
  /// In en, this message translates to:
  /// **'At your savings over the last 12 months and a real return of {rate}%'**
  String fireYearsBasis(String rate);

  /// No description provided for @fireSavingsRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings rate'**
  String get fireSavingsRateTitle;

  /// No description provided for @fireSavingsRateNow.
  ///
  /// In en, this message translates to:
  /// **'{percent}% last month'**
  String fireSavingsRateNow(String percent);

  /// No description provided for @fireSavingsRateNone.
  ///
  /// In en, this message translates to:
  /// **'No income last month'**
  String get fireSavingsRateNone;

  /// No description provided for @fireSavingsRateHint.
  ///
  /// In en, this message translates to:
  /// **'Share of income kept each month, transfers left out.'**
  String get fireSavingsRateHint;

  /// No description provided for @fireWithdrawalRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal rate'**
  String get fireWithdrawalRateLabel;

  /// No description provided for @fireRealReturnLabel.
  ///
  /// In en, this message translates to:
  /// **'Real return'**
  String get fireRealReturnLabel;

  /// No description provided for @scenarioTabScenarios.
  ///
  /// In en, this message translates to:
  /// **'Scenarios'**
  String get scenarioTabScenarios;

  /// No description provided for @scenarioTitle.
  ///
  /// In en, this message translates to:
  /// **'Long-term scenarios'**
  String get scenarioTitle;

  /// No description provided for @scenarioHint.
  ///
  /// In en, this message translates to:
  /// **'Lay changes over today\'s baseline and compare up to four paths, one to ten years out.'**
  String get scenarioHint;

  /// No description provided for @scenarioYears.
  ///
  /// In en, this message translates to:
  /// **'Years ahead'**
  String get scenarioYears;

  /// No description provided for @scenarioYearsValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String scenarioYearsValue(int count);

  /// No description provided for @scenarioAdd.
  ///
  /// In en, this message translates to:
  /// **'Add scenario'**
  String get scenarioAdd;

  /// No description provided for @scenarioEmpty.
  ///
  /// In en, this message translates to:
  /// **'Save two to four scenarios to compare them here. Each one is a set of changes over today\'s baseline.'**
  String get scenarioEmpty;

  /// No description provided for @scenarioBaseline.
  ///
  /// In en, this message translates to:
  /// **'Today\'s baseline'**
  String get scenarioBaseline;

  /// No description provided for @scenarioFull.
  ///
  /// In en, this message translates to:
  /// **'Four scenarios at most. Delete one to add another.'**
  String get scenarioFull;

  /// No description provided for @scenarioNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New scenario'**
  String get scenarioNewTitle;

  /// No description provided for @scenarioEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit scenario'**
  String get scenarioEditTitle;

  /// No description provided for @scenarioChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get scenarioChangesTitle;

  /// No description provided for @scenarioNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes yet. For now this is today\'s baseline.'**
  String get scenarioNoChanges;

  /// No description provided for @scenarioAddChange.
  ///
  /// In en, this message translates to:
  /// **'Add change'**
  String get scenarioAddChange;

  /// No description provided for @scenarioChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'New change'**
  String get scenarioChangeTitle;

  /// No description provided for @scenarioChangeKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get scenarioChangeKind;

  /// No description provided for @changeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income change'**
  String get changeIncome;

  /// No description provided for @changeSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending change'**
  String get changeSpending;

  /// No description provided for @changeOneOff.
  ///
  /// In en, this message translates to:
  /// **'One-off amount'**
  String get changeOneOff;

  /// No description provided for @changeNewLoan.
  ///
  /// In en, this message translates to:
  /// **'New loan'**
  String get changeNewLoan;

  /// No description provided for @changeLoanRate.
  ///
  /// In en, this message translates to:
  /// **'Loan rate change'**
  String get changeLoanRate;

  /// No description provided for @changeMonthlyAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount per month'**
  String get changeMonthlyAmount;

  /// No description provided for @changeFromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get changeFromDate;

  /// No description provided for @changeStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get changeStartDate;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get changeDate;

  /// No description provided for @changeMonths.
  ///
  /// In en, this message translates to:
  /// **'Months (blank runs to the end)'**
  String get changeMonths;

  /// No description provided for @changeIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'Negative for a cut, such as a lower salary during leave.'**
  String get changeIncomeHint;

  /// No description provided for @changeSpendingHint.
  ///
  /// In en, this message translates to:
  /// **'Extra spending per month. Enter a positive amount.'**
  String get changeSpendingHint;

  /// No description provided for @changeOneOffHint.
  ///
  /// In en, this message translates to:
  /// **'Negative for money out, such as a down payment.'**
  String get changeOneOffHint;

  /// No description provided for @changePrincipal.
  ///
  /// In en, this message translates to:
  /// **'Amount borrowed'**
  String get changePrincipal;

  /// No description provided for @changeRate.
  ///
  /// In en, this message translates to:
  /// **'Annual rate (%)'**
  String get changeRate;

  /// No description provided for @changeTerm.
  ///
  /// In en, this message translates to:
  /// **'Term (months)'**
  String get changeTerm;

  /// No description provided for @changeLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get changeLoan;

  /// No description provided for @changeNewRate.
  ///
  /// In en, this message translates to:
  /// **'New annual rate (%)'**
  String get changeNewRate;

  /// No description provided for @changeNoLoans.
  ///
  /// In en, this message translates to:
  /// **'No loan with money owed to re-price.'**
  String get changeNoLoans;

  /// No description provided for @changeRecurringDetail.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month from {from}'**
  String changeRecurringDetail(String amount, String from);

  /// No description provided for @changeRecurringDetailFor.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month from {from} for {months} months'**
  String changeRecurringDetailFor(String amount, String from, String months);

  /// No description provided for @changeOneOffDetail.
  ///
  /// In en, this message translates to:
  /// **'{amount} on {date}'**
  String changeOneOffDetail(String amount, String date);

  /// No description provided for @changeNewLoanDetail.
  ///
  /// In en, this message translates to:
  /// **'{amount} at {rate}% over {months} months from {start}'**
  String changeNewLoanDetail(
    String amount,
    String rate,
    String months,
    String start,
  );

  /// No description provided for @changeLoanRateDetail.
  ///
  /// In en, this message translates to:
  /// **'{account} to {rate}% from {from}'**
  String changeLoanRateDetail(String account, String rate, String from);

  /// No description provided for @scenarioChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Net worth by scenario'**
  String get scenarioChartTitle;

  /// No description provided for @scenarioColScenario.
  ///
  /// In en, this message translates to:
  /// **'Scenario'**
  String get scenarioColScenario;

  /// No description provided for @scenarioColEnd.
  ///
  /// In en, this message translates to:
  /// **'Net worth at end'**
  String get scenarioColEnd;

  /// No description provided for @scenarioColLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest main balance'**
  String get scenarioColLowest;

  /// No description provided for @scenarioColBelow.
  ///
  /// In en, this message translates to:
  /// **'Months below cushion'**
  String get scenarioColBelow;

  /// No description provided for @scenarioCushionMissing.
  ///
  /// In en, this message translates to:
  /// **'Set a cushion on Ahead to count the months below it.'**
  String get scenarioCushionMissing;

  /// No description provided for @scenarioRowChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No changes} =1{1 change} other{{count} changes}}'**
  String scenarioRowChanges(int count);

  /// No description provided for @scenarioNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Add a second scenario to compare.'**
  String get scenarioNeedTwo;

  /// No description provided for @accessNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get accessNow;

  /// No description provided for @accessWithinDays.
  ///
  /// In en, this message translates to:
  /// **'Within days'**
  String get accessWithinDays;

  /// No description provided for @accessLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get accessLocked;

  /// No description provided for @accessNowHint.
  ///
  /// In en, this message translates to:
  /// **'Checking, savings and cash'**
  String get accessNowHint;

  /// No description provided for @accessWithinDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Funds and investments'**
  String get accessWithinDaysHint;

  /// No description provided for @accessLockedHint.
  ///
  /// In en, this message translates to:
  /// **'Pension and property'**
  String get accessLockedHint;

  /// No description provided for @accessSpeedTitle.
  ///
  /// In en, this message translates to:
  /// **'How quickly money can be reached'**
  String get accessSpeedTitle;

  /// No description provided for @accessSpeedField.
  ///
  /// In en, this message translates to:
  /// **'How quickly it can be reached'**
  String get accessSpeedField;

  /// No description provided for @accessSpeedAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get accessSpeedAuto;

  /// No description provided for @emergencyFundTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get emergencyFundTitle;

  /// No description provided for @emergencyFundProgress.
  ///
  /// In en, this message translates to:
  /// **'{months} of {target} months'**
  String emergencyFundProgress(String months, int target);

  /// No description provided for @emergencyFundSaveAside.
  ///
  /// In en, this message translates to:
  /// **'Put {amount} a month aside to reach {target} months by {month}'**
  String emergencyFundSaveAside(String amount, int target, String month);

  /// No description provided for @emergencyFundReached.
  ///
  /// In en, this message translates to:
  /// **'You can cover {target} months of essential spending.'**
  String emergencyFundReached(int target);

  /// No description provided for @emergencyFundSetUp.
  ///
  /// In en, this message translates to:
  /// **'Mark essential categories in Settings to see how many months your money covers.'**
  String get emergencyFundSetUp;

  /// No description provided for @emergencySettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Essential categories and the months to aim for'**
  String get emergencySettingsSubtitle;

  /// No description provided for @emergencyTargetMonths.
  ///
  /// In en, this message translates to:
  /// **'Target: {count} months'**
  String emergencyTargetMonths(int count);

  /// No description provided for @emergencyNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get emergencyNoCategories;

  /// No description provided for @emergencyEssentialCategory.
  ///
  /// In en, this message translates to:
  /// **'Essential for the emergency fund'**
  String get emergencyEssentialCategory;

  /// No description provided for @emergencyEssentialCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Counts towards essential monthly spending'**
  String get emergencyEssentialCategoryHint;

  /// No description provided for @navWealth.
  ///
  /// In en, this message translates to:
  /// **'Wealth'**
  String get navWealth;

  /// No description provided for @navWealthRaccoon.
  ///
  /// In en, this message translates to:
  /// **'Hoard Tally'**
  String get navWealthRaccoon;

  /// No description provided for @wealthChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Net worth over time'**
  String get wealthChartTitle;

  /// No description provided for @wealthMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'What moved your net worth'**
  String get wealthMoveTitle;

  /// No description provided for @wealthMoveIntro.
  ///
  /// In en, this message translates to:
  /// **'Each month\'s change, split into money kept from income after spending, and price moves on investments. Pick a month for its figures.'**
  String get wealthMoveIntro;

  /// No description provided for @wealthChangeOverPeriod.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the period'**
  String wealthChangeOverPeriod(String amount);

  /// No description provided for @wealthMoveSentence.
  ///
  /// In en, this message translates to:
  /// **'{month}: net worth {change}, from {start} to {end}. Kept from income: {saved}. Market: {market}.'**
  String wealthMoveSentence(
    String change,
    String start,
    String end,
    String month,
    String saved,
    String market,
  );

  /// No description provided for @wealthLegendCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get wealthLegendCash;

  /// No description provided for @wealthLegendInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get wealthLegendInvestments;

  /// No description provided for @wealthLegendHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get wealthLegendHome;

  /// No description provided for @wealthLegendPension.
  ///
  /// In en, this message translates to:
  /// **'Pension'**
  String get wealthLegendPension;

  /// No description provided for @wealthLegendDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get wealthLegendDebts;

  /// No description provided for @wealthMoveKept.
  ///
  /// In en, this message translates to:
  /// **'Kept from income'**
  String get wealthMoveKept;

  /// No description provided for @wealthMoveMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get wealthMoveMarket;

  /// No description provided for @wealthNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Not enough balance history for this period yet.'**
  String get wealthNoHistory;

  /// No description provided for @wealthNoMonthMove.
  ///
  /// In en, this message translates to:
  /// **'Needs the month before to split the change.'**
  String get wealthNoMonthMove;

  /// No description provided for @investmentValues.
  ///
  /// In en, this message translates to:
  /// **'Investment values'**
  String get investmentValues;

  /// No description provided for @investmentPaidIn.
  ///
  /// In en, this message translates to:
  /// **'Paid in {amount}'**
  String investmentPaidIn(String amount);

  /// No description provided for @investmentHoldingColumn.
  ///
  /// In en, this message translates to:
  /// **'Holding'**
  String get investmentHoldingColumn;

  /// No description provided for @investmentValueColumn.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get investmentValueColumn;

  /// No description provided for @investmentReturnColumn.
  ///
  /// In en, this message translates to:
  /// **'Versus paid in'**
  String get investmentReturnColumn;

  /// No description provided for @investmentImportAvanza.
  ///
  /// In en, this message translates to:
  /// **'Import Avanza export'**
  String get investmentImportAvanza;

  /// No description provided for @investmentUpdateValue.
  ///
  /// In en, this message translates to:
  /// **'Update value'**
  String get investmentUpdateValue;

  /// No description provided for @investmentImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import holdings'**
  String get investmentImportTitle;

  /// No description provided for @investmentImportMessage.
  ///
  /// In en, this message translates to:
  /// **'{count} holdings worth {value}. This posts a change of {delta} so the account balance matches.'**
  String investmentImportMessage(String count, String value, String delta);

  /// No description provided for @investmentPostChange.
  ///
  /// In en, this message translates to:
  /// **'Post change'**
  String get investmentPostChange;

  /// No description provided for @investmentImportFailed.
  ///
  /// In en, this message translates to:
  /// **'This file is not an Avanza holdings export: {reason}'**
  String investmentImportFailed(String reason);

  /// No description provided for @investmentNoHoldings.
  ///
  /// In en, this message translates to:
  /// **'No holdings imported yet. Import an Avanza export or update the value.'**
  String get investmentNoHoldings;

  /// No description provided for @investmentValueUpdated.
  ///
  /// In en, this message translates to:
  /// **'Value updated'**
  String get investmentValueUpdated;

  /// No description provided for @investmentAlreadyAtValue.
  ///
  /// In en, this message translates to:
  /// **'The account already holds that value'**
  String get investmentAlreadyAtValue;

  /// No description provided for @investmentNewValue.
  ///
  /// In en, this message translates to:
  /// **'New value'**
  String get investmentNewValue;

  /// No description provided for @homeEquity.
  ///
  /// In en, this message translates to:
  /// **'Home equity'**
  String get homeEquity;

  /// No description provided for @homeTrack.
  ///
  /// In en, this message translates to:
  /// **'Track as home'**
  String get homeTrack;

  /// No description provided for @homeStopTracking.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking'**
  String get homeStopTracking;

  /// No description provided for @homeSettings.
  ///
  /// In en, this message translates to:
  /// **'Home settings'**
  String get homeSettings;

  /// No description provided for @homeMortgage.
  ///
  /// In en, this message translates to:
  /// **'Mortgage'**
  String get homeMortgage;

  /// No description provided for @homeNoMortgage.
  ///
  /// In en, this message translates to:
  /// **'No mortgage linked'**
  String get homeNoMortgage;

  /// No description provided for @homeAssociationDebt.
  ///
  /// In en, this message translates to:
  /// **'Association\'s share of debt'**
  String get homeAssociationDebt;

  /// No description provided for @homeEquityAmount.
  ///
  /// In en, this message translates to:
  /// **'Equity {amount}'**
  String homeEquityAmount(String amount);

  /// No description provided for @homeLoanPart.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get homeLoanPart;

  /// No description provided for @homeAssociationPart.
  ///
  /// In en, this message translates to:
  /// **'Association'**
  String get homeAssociationPart;

  /// No description provided for @homeYourPart.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get homeYourPart;

  /// No description provided for @currencyEffectTitle.
  ///
  /// In en, this message translates to:
  /// **'Currency effect'**
  String get currencyEffectTitle;

  /// No description provided for @currencyEffectSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}'**
  String currencyEffectSpent(String amount);

  /// No description provided for @currencyEffectReceived.
  ///
  /// In en, this message translates to:
  /// **'Received {amount}'**
  String currencyEffectReceived(String amount);

  /// No description provided for @currencyEffectRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate {amount}'**
  String currencyEffectRate(String amount);

  /// No description provided for @currencyEffectFell.
  ///
  /// In en, this message translates to:
  /// **'The {currency} fell {percent}% against the {primary} this period.'**
  String currencyEffectFell(String currency, String percent, String primary);

  /// No description provided for @currencyEffectRose.
  ///
  /// In en, this message translates to:
  /// **'The {currency} rose {percent}% against the {primary} this period.'**
  String currencyEffectRose(String currency, String percent, String primary);

  /// No description provided for @currencyEffectSteady.
  ///
  /// In en, this message translates to:
  /// **'The {currency} held steady against the {primary} this period.'**
  String currencyEffectSteady(String currency, String primary);

  /// No description provided for @currencyEffectUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No exchange rates for this period, so the currency effect is hidden.'**
  String get currencyEffectUnavailable;

  /// No description provided for @navReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get navReview;

  /// No description provided for @reviewBankTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts match the bank'**
  String get reviewBankTitle;

  /// No description provided for @reviewBankClear.
  ///
  /// In en, this message translates to:
  /// **'All accounts match'**
  String get reviewBankClear;

  /// No description provided for @reviewBankPending.
  ///
  /// In en, this message translates to:
  /// **'{count} still to check'**
  String reviewBankPending(int count);

  /// No description provided for @reviewBankAttention.
  ///
  /// In en, this message translates to:
  /// **'{count} differ from the bank'**
  String reviewBankAttention(int count);

  /// No description provided for @reviewUncategorisedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions without a category'**
  String get reviewUncategorisedTitle;

  /// No description provided for @reviewUncategorisedClear.
  ///
  /// In en, this message translates to:
  /// **'Everything has a category'**
  String get reviewUncategorisedClear;

  /// No description provided for @reviewUncategorisedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} to categorise'**
  String reviewUncategorisedCount(int count);

  /// No description provided for @reviewShowTransactions.
  ///
  /// In en, this message translates to:
  /// **'Show transactions'**
  String get reviewShowTransactions;

  /// No description provided for @reviewUnusualTitle.
  ///
  /// In en, this message translates to:
  /// **'Unusual spending'**
  String get reviewUnusualTitle;

  /// No description provided for @reviewUnusualClear.
  ///
  /// In en, this message translates to:
  /// **'Nothing unusual'**
  String get reviewUnusualClear;

  /// No description provided for @reviewUnusualCount.
  ///
  /// In en, this message translates to:
  /// **'{count} well above the usual'**
  String reviewUnusualCount(int count);

  /// No description provided for @reviewUnusualLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} at {payee}, usually {usual}'**
  String reviewUnusualLine(String amount, String payee, String usual);

  /// No description provided for @reviewBudgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'How budgets ended'**
  String get reviewBudgetsTitle;

  /// No description provided for @reviewBudgetsSummary.
  ///
  /// In en, this message translates to:
  /// **'{onTrack} of {counted} on track'**
  String reviewBudgetsSummary(int onTrack, int counted);

  /// No description provided for @reviewBudgetsNone.
  ///
  /// In en, this message translates to:
  /// **'No budgets had a limit'**
  String get reviewBudgetsNone;

  /// No description provided for @reviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get reviewLoading;

  /// No description provided for @reviewNetWorthTitle.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get reviewNetWorthTitle;

  /// No description provided for @reviewNetWorthChange.
  ///
  /// In en, this message translates to:
  /// **'{change} over the month'**
  String reviewNetWorthChange(String change);

  /// No description provided for @reviewCloseMonth.
  ///
  /// In en, this message translates to:
  /// **'Close the month'**
  String get reviewCloseMonth;

  /// No description provided for @reviewClosedOn.
  ///
  /// In en, this message translates to:
  /// **'{month} closed on {date}'**
  String reviewClosedOn(String month, String date);

  /// No description provided for @reviewReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reviewReopen;

  /// No description provided for @reviewRecapTitle.
  ///
  /// In en, this message translates to:
  /// **'Compared to usual'**
  String get reviewRecapTitle;

  /// No description provided for @recapShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get recapShowAll;

  /// No description provided for @recapShowFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get recapShowFewer;

  /// No description provided for @moreStatusReview.
  ///
  /// In en, this message translates to:
  /// **'Check the month'**
  String get moreStatusReview;

  /// No description provided for @recapKept.
  ///
  /// In en, this message translates to:
  /// **'{month} is wrapped up. You kept {amount}.'**
  String recapKept(String month, String amount);

  /// No description provided for @recapKeptBest.
  ///
  /// In en, this message translates to:
  /// **'{month} is wrapped up. You kept {amount}, your best month since {since}!'**
  String recapKeptBest(String month, String amount, String since);

  /// No description provided for @recapSpentMore.
  ///
  /// In en, this message translates to:
  /// **'{month} is wrapped up. You spent {amount} more than came in.'**
  String recapSpentMore(String month, String amount);

  /// No description provided for @recapAboutUsual.
  ///
  /// In en, this message translates to:
  /// **'About usual'**
  String get recapAboutUsual;

  /// No description provided for @recapBestThisYear.
  ///
  /// In en, this message translates to:
  /// **'Best this year'**
  String get recapBestThisYear;

  /// No description provided for @recapNewThisMonth.
  ///
  /// In en, this message translates to:
  /// **'New this month'**
  String get recapNewThisMonth;

  /// No description provided for @recapMoreThanUsual.
  ///
  /// In en, this message translates to:
  /// **'{percent}% more than usual'**
  String recapMoreThanUsual(int percent);

  /// No description provided for @recapLessThanUsual.
  ///
  /// In en, this message translates to:
  /// **'{percent}% less than usual'**
  String recapLessThanUsual(int percent);

  /// No description provided for @recapEarlierMonth.
  ///
  /// In en, this message translates to:
  /// **'Earlier month'**
  String get recapEarlierMonth;

  /// No description provided for @recapLaterMonth.
  ///
  /// In en, this message translates to:
  /// **'Later month'**
  String get recapLaterMonth;

  /// No description provided for @recapSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe for earlier months'**
  String get recapSwipeHint;

  /// No description provided for @ruleSuggestionPrompt.
  ///
  /// In en, this message translates to:
  /// **'You put {payee} under {category} twice. Do that every time?'**
  String ruleSuggestionPrompt(String payee, String category);

  /// No description provided for @ruleSuggestionMake.
  ///
  /// In en, this message translates to:
  /// **'Make it a rule'**
  String get ruleSuggestionMake;

  /// No description provided for @ruleSuggestionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get ruleSuggestionNotNow;

  /// No description provided for @ruleSuggestionStemLabel.
  ///
  /// In en, this message translates to:
  /// **'Name contains'**
  String get ruleSuggestionStemLabel;

  /// No description provided for @ruleSuggestionCreated.
  ///
  /// In en, this message translates to:
  /// **'Rule created: {payee} now goes under {category}.'**
  String ruleSuggestionCreated(String payee, String category);

  /// No description provided for @ruleSuggestionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the rule: {error}'**
  String ruleSuggestionFailed(String error);

  /// No description provided for @householdSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Household split'**
  String get householdSplitTitle;

  /// No description provided for @householdSplitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shared expenses, who paid, and what is still owed'**
  String get householdSplitSubtitle;

  /// No description provided for @householdSplitSettings.
  ///
  /// In en, this message translates to:
  /// **'Split settings'**
  String get householdSplitSettings;

  /// No description provided for @householdSplitTagLabel.
  ///
  /// In en, this message translates to:
  /// **'Shared tag'**
  String get householdSplitTagLabel;

  /// No description provided for @householdSplitRatioLabel.
  ///
  /// In en, this message translates to:
  /// **'Share of {name}'**
  String householdSplitRatioLabel(String name);

  /// No description provided for @householdSplitRatioHint.
  ///
  /// In en, this message translates to:
  /// **'Relative weights: 60 and 40 split 60/40.'**
  String get householdSplitRatioHint;

  /// No description provided for @householdSplitMonthPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get householdSplitMonthPrevious;

  /// No description provided for @householdSplitMonthNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get householdSplitMonthNext;

  /// No description provided for @householdSplitTotals.
  ///
  /// In en, this message translates to:
  /// **'Paid {paid} · fair share {share}'**
  String householdSplitTotals(String paid, String share);

  /// No description provided for @householdSplitEmptyMonth.
  ///
  /// In en, this message translates to:
  /// **'No shared expenses this month.'**
  String get householdSplitEmptyMonth;

  /// No description provided for @householdSplitPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String householdSplitPaidBy(String name);

  /// No description provided for @householdSplitNoPayer.
  ///
  /// In en, this message translates to:
  /// **'No payer: the account has no owner'**
  String get householdSplitNoPayer;

  /// No description provided for @householdSplitOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you {amount}'**
  String householdSplitOwesYou(String name, String amount);

  /// No description provided for @householdSplitYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {name} {amount}'**
  String householdSplitYouOwe(String name, String amount);

  /// No description provided for @householdSplitSettled.
  ///
  /// In en, this message translates to:
  /// **'All square. Nothing owed.'**
  String get householdSplitSettled;

  /// No description provided for @householdSplitSettleUp.
  ///
  /// In en, this message translates to:
  /// **'Settle up'**
  String get householdSplitSettleUp;

  /// No description provided for @householdSplitSettleConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Settle up with {name}?'**
  String householdSplitSettleConfirmTitle(String name);

  /// No description provided for @householdSplitSettleConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Moves {amount} from {from} to {to}, tagged settlement.'**
  String householdSplitSettleConfirmBody(String amount, String from, String to);

  /// No description provided for @householdSplitSettledSnack.
  ///
  /// In en, this message translates to:
  /// **'Settled {amount}.'**
  String householdSplitSettledSnack(String amount);

  /// No description provided for @householdSplitNoSettleAccount.
  ///
  /// In en, this message translates to:
  /// **'Neither side has an asset account to settle from.'**
  String get householdSplitNoSettleAccount;

  /// No description provided for @householdSplitSettleFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not record the settlement.'**
  String get householdSplitSettleFailed;

  /// No description provided for @householdSplitNeedsTwo.
  ///
  /// In en, this message translates to:
  /// **'Add a second person to split costs.'**
  String get householdSplitNeedsTwo;

  /// No description provided for @importStatement.
  ///
  /// In en, this message translates to:
  /// **'Import statement'**
  String get importStatement;

  /// No description provided for @importStatementChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose bank export'**
  String get importStatementChooseFile;

  /// No description provided for @importStatementAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get importStatementAccount;

  /// No description provided for @importStatementNotRecognised.
  ///
  /// In en, this message translates to:
  /// **'FireRaccoon does not recognise this file. It reads Handelsbanken, Revolut, Bank Norwegian and Avanza exports.'**
  String get importStatementNotRecognised;

  /// No description provided for @importStatementAlreadyInFirefly.
  ///
  /// In en, this message translates to:
  /// **'Already in Firefly'**
  String get importStatementAlreadyInFirefly;

  /// No description provided for @importStatementNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get importStatementNew;

  /// No description provided for @importStatementLikePayee.
  ///
  /// In en, this message translates to:
  /// **'Like {payee}'**
  String importStatementLikePayee(String payee);

  /// No description provided for @importStatementNoSuggestion.
  ///
  /// In en, this message translates to:
  /// **'No similar payment. The bank text is used.'**
  String get importStatementNoSuggestion;

  /// No description provided for @importStatementCounts.
  ///
  /// In en, this message translates to:
  /// **'{existing} already in Firefly, {fresh} new'**
  String importStatementCounts(int existing, int fresh);

  /// No description provided for @importStatementSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} lines left out: pending, another currency or unreadable'**
  String importStatementSkipped(int count);

  /// No description provided for @importStatementAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add {count} new'**
  String importStatementAddNew(int count);

  /// No description provided for @importStatementAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {count} transactions.'**
  String importStatementAdded(int count);

  /// No description provided for @importStatementStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped after {added} transactions: {error}'**
  String importStatementStopped(int added, String error);

  /// No description provided for @importStatementNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Every line of this statement is already in Firefly.'**
  String get importStatementNothingNew;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get accountDetails;

  /// No description provided for @categoriesTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories & Tags'**
  String get categoriesTagsTitle;

  /// No description provided for @categoriesTagsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize your spending by category and custom tags.'**
  String get categoriesTagsSubtitle;

  /// No description provided for @categoriesTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTabLabel;

  /// No description provided for @sideMenuAddContainer.
  ///
  /// In en, this message translates to:
  /// **'Add New Container'**
  String get sideMenuAddContainer;

  /// No description provided for @sideMenuEditContainer.
  ///
  /// In en, this message translates to:
  /// **'Edit Container'**
  String get sideMenuEditContainer;

  /// No description provided for @sideMenuContainerName.
  ///
  /// In en, this message translates to:
  /// **'Container Name'**
  String get sideMenuContainerName;

  /// No description provided for @sideMenuContainerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Reports, Personal, Tools'**
  String get sideMenuContainerNameHint;

  /// No description provided for @sideMenuContainerIcon.
  ///
  /// In en, this message translates to:
  /// **'Container Icon'**
  String get sideMenuContainerIcon;

  /// No description provided for @sideMenuCollapsibleContainer.
  ///
  /// In en, this message translates to:
  /// **'Collapsible Container'**
  String get sideMenuCollapsibleContainer;

  /// No description provided for @sideMenuCollapsibleHelp.
  ///
  /// In en, this message translates to:
  /// **'Allows collapsing and expanding items with a chevron arrow'**
  String get sideMenuCollapsibleHelp;

  /// No description provided for @sideMenuReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get sideMenuReset;

  /// No description provided for @sideMenuResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Side Menu Layout'**
  String get sideMenuResetTitle;

  /// No description provided for @sideMenuResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset the side menu layout to default?'**
  String get sideMenuResetMessage;

  /// No description provided for @sideMenuLayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Side Menu Layout'**
  String get sideMenuLayoutTitle;

  /// No description provided for @sideMenuLayoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reorganize menu items by long-pressing or dragging rows directly into or out of containers'**
  String get sideMenuLayoutSubtitle;

  /// No description provided for @sideMenuAddContainerAction.
  ///
  /// In en, this message translates to:
  /// **'Add Container'**
  String get sideMenuAddContainerAction;

  /// No description provided for @sideMenuDeleteContainer.
  ///
  /// In en, this message translates to:
  /// **'Delete Container'**
  String get sideMenuDeleteContainer;

  /// No description provided for @sideMenuMoveOutOfContainer.
  ///
  /// In en, this message translates to:
  /// **'Move out of container'**
  String get sideMenuMoveOutOfContainer;

  /// No description provided for @sideMenuMoveIntoContainer.
  ///
  /// In en, this message translates to:
  /// **'Move into Container'**
  String get sideMenuMoveIntoContainer;

  /// No description provided for @sideMenuBadgeCollapsible.
  ///
  /// In en, this message translates to:
  /// **'Collapsible'**
  String get sideMenuBadgeCollapsible;

  /// No description provided for @sideMenuBadgeStatic.
  ///
  /// In en, this message translates to:
  /// **'Static Section'**
  String get sideMenuBadgeStatic;

  /// No description provided for @sideMenuIconFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get sideMenuIconFolder;

  /// No description provided for @sideMenuIconDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get sideMenuIconDashboard;

  /// No description provided for @sideMenuIconWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get sideMenuIconWallet;

  /// No description provided for @sideMenuIconScale.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get sideMenuIconScale;

  /// No description provided for @sideMenuIconArrows.
  ///
  /// In en, this message translates to:
  /// **'Arrows'**
  String get sideMenuIconArrows;

  /// No description provided for @sideMenuIconTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get sideMenuIconTarget;

  /// No description provided for @sideMenuIconPiggyBank.
  ///
  /// In en, this message translates to:
  /// **'Piggy Bank'**
  String get sideMenuIconPiggyBank;

  /// No description provided for @sideMenuIconRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get sideMenuIconRepeat;

  /// No description provided for @sideMenuIconPieChart.
  ///
  /// In en, this message translates to:
  /// **'Pie Chart'**
  String get sideMenuIconPieChart;

  /// No description provided for @sideMenuIconIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get sideMenuIconIncome;

  /// No description provided for @sideMenuIconStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get sideMenuIconStore;

  /// No description provided for @sideMenuIconSparkles.
  ///
  /// In en, this message translates to:
  /// **'Sparkles'**
  String get sideMenuIconSparkles;

  /// No description provided for @sideMenuIconHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sideMenuIconHistory;

  /// No description provided for @sideMenuIconLayers.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get sideMenuIconLayers;

  /// No description provided for @sideMenuIconList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get sideMenuIconList;

  /// No description provided for @sideMenuIconBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get sideMenuIconBookmark;

  /// No description provided for @sideMenuIconStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get sideMenuIconStar;

  /// No description provided for @sideMenuIconBox.
  ///
  /// In en, this message translates to:
  /// **'Box'**
  String get sideMenuIconBox;

  /// No description provided for @sideMenuIconBriefcase.
  ///
  /// In en, this message translates to:
  /// **'Briefcase'**
  String get sideMenuIconBriefcase;

  /// No description provided for @sideMenuIconBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get sideMenuIconBank;

  /// No description provided for @sideMenuIconCoins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get sideMenuIconCoins;

  /// No description provided for @sideMenuIconGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get sideMenuIconGrid;

  /// No description provided for @undoTitleLiabilityDeleted.
  ///
  /// In en, this message translates to:
  /// **'Liability deleted'**
  String get undoTitleLiabilityDeleted;

  /// No description provided for @navPayeesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shops, people and companies your money goes to'**
  String get navPayeesSubtitle;

  /// No description provided for @newPayeeLabel.
  ///
  /// In en, this message translates to:
  /// **'New Payee'**
  String get newPayeeLabel;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the category \"{name}\"? It will be removed from all transactions.'**
  String deleteCategoryMessage(String name);

  /// No description provided for @deleteTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Tag'**
  String get deleteTagTitle;

  /// No description provided for @deleteTagMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the tag \"{name}\"? It will be removed from all transactions.'**
  String deleteTagMessage(String name);

  /// No description provided for @failedToDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete category: {error}'**
  String failedToDeleteCategory(String error);

  /// No description provided for @failedToDeleteTag.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete tag: {error}'**
  String failedToDeleteTag(String error);

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// No description provided for @tagNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get tagNameLabel;

  /// No description provided for @payeeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Payee / Destination Name'**
  String get payeeNameLabel;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @accountTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Type'**
  String get accountTypeLabel;

  /// No description provided for @accountTypeAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset Account'**
  String get accountTypeAsset;

  /// No description provided for @accountTypeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense Account'**
  String get accountTypeExpense;

  /// No description provided for @accountTypeRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue Account'**
  String get accountTypeRevenue;

  /// No description provided for @accountTypeLiability.
  ///
  /// In en, this message translates to:
  /// **'Liability Account'**
  String get accountTypeLiability;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @fireflyAssetRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Firefly Asset Role'**
  String get fireflyAssetRoleLabel;

  /// No description provided for @liabilitySubtypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Liability Subtype'**
  String get liabilitySubtypeLabel;

  /// No description provided for @creditCardSubtype.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get creditCardSubtype;

  /// No description provided for @directionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get directionLabel;

  /// No description provided for @directionOwe.
  ///
  /// In en, this message translates to:
  /// **'I owe (Credit)'**
  String get directionOwe;

  /// No description provided for @directionOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed to me (Debit)'**
  String get directionOwed;

  /// No description provided for @customClassificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom Classification'**
  String get customClassificationLabel;

  /// No description provided for @customClassificationHelp.
  ///
  /// In en, this message translates to:
  /// **'Determines which section this account appears in'**
  String get customClassificationHelp;

  /// No description provided for @savingsAccountsGroup.
  ///
  /// In en, this message translates to:
  /// **'Savings Accounts'**
  String get savingsAccountsGroup;

  /// No description provided for @creditCardsGroup.
  ///
  /// In en, this message translates to:
  /// **'Credit Cards'**
  String get creditCardsGroup;

  /// No description provided for @investmentAccountsGroup.
  ///
  /// In en, this message translates to:
  /// **'Investment Accounts'**
  String get investmentAccountsGroup;

  /// No description provided for @loansLiabilitiesGroup.
  ///
  /// In en, this message translates to:
  /// **'Loans (liabilities)'**
  String get loansLiabilitiesGroup;

  /// No description provided for @openingBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening Balance'**
  String get openingBalanceLabel;

  /// No description provided for @virtualBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Virtual Balance'**
  String get virtualBalanceLabel;

  /// No description provided for @virtualBalanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Custom balance overlay used in calculations'**
  String get virtualBalanceHelp;

  /// No description provided for @accountNumberField.
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get accountNumberField;

  /// No description provided for @activeAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Active Account'**
  String get activeAccountTitle;

  /// No description provided for @includeInNetWorthTitle.
  ///
  /// In en, this message translates to:
  /// **'Include in Net Worth'**
  String get includeInNetWorthTitle;

  /// No description provided for @interestRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest Rate (%)'**
  String get interestRateLabel;

  /// No description provided for @interestPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Interest Period'**
  String get interestPeriodLabel;

  /// No description provided for @accountOwnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Owner'**
  String get accountOwnerLabel;

  /// No description provided for @inactiveAccountsHelp.
  ///
  /// In en, this message translates to:
  /// **'Inactive accounts are hidden from default views'**
  String get inactiveAccountsHelp;

  /// No description provided for @netWorthHelp.
  ///
  /// In en, this message translates to:
  /// **'Calculate this account in total net worth'**
  String get netWorthHelp;

  /// No description provided for @bulkLinkConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Bulk Link & Assign'**
  String get bulkLinkConfirmTitle;

  /// No description provided for @bulkLinkConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You are about to assign {targetType} \"{target}\" to {txCount} transaction(s) matching {sourceType} \"{source}\".'**
  String bulkLinkConfirmBody(
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  );

  /// No description provided for @bulkLinkConfirmBodyRecurring.
  ///
  /// In en, this message translates to:
  /// **'You are about to assign {targetType} \"{target}\" to {txCount} transaction(s) and {recCount} recurring transaction(s) matching {sourceType} \"{source}\".'**
  String bulkLinkConfirmBodyRecurring(
    int recCount,
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  );

  /// No description provided for @bulkLinkApplyAction.
  ///
  /// In en, this message translates to:
  /// **'Apply Bulk Link'**
  String get bulkLinkApplyAction;

  /// No description provided for @bulkLinkSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully linked and updated {txCount} transaction(s)!'**
  String bulkLinkSuccess(int txCount);

  /// No description provided for @bulkLinkSuccessRecurring.
  ///
  /// In en, this message translates to:
  /// **'Successfully linked and updated {txCount} transaction(s) and {recCount} recurring transaction(s)!'**
  String bulkLinkSuccessRecurring(int recCount, int txCount);

  /// No description provided for @targetAttributeToAssign.
  ///
  /// In en, this message translates to:
  /// **'Target Attribute to Assign'**
  String get targetAttributeToAssign;

  /// No description provided for @linkApplyAction.
  ///
  /// In en, this message translates to:
  /// **'Apply Link'**
  String get linkApplyAction;

  /// No description provided for @linkApplyingAction.
  ///
  /// In en, this message translates to:
  /// **'Applying...'**
  String get linkApplyingAction;

  /// No description provided for @linkSelectTarget.
  ///
  /// In en, this message translates to:
  /// **'Select Target {type}'**
  String linkSelectTarget(String type);

  /// No description provided for @linkChooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose category...'**
  String get linkChooseCategory;

  /// No description provided for @linkChooseTag.
  ///
  /// In en, this message translates to:
  /// **'Choose tag...'**
  String get linkChooseTag;

  /// No description provided for @linkChooseBudget.
  ///
  /// In en, this message translates to:
  /// **'Choose budget...'**
  String get linkChooseBudget;

  /// No description provided for @failedToLoadCategories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories: {error}'**
  String failedToLoadCategories(String error);

  /// No description provided for @failedToLoadTags.
  ///
  /// In en, this message translates to:
  /// **'Failed to load tags: {error}'**
  String failedToLoadTags(String error);

  /// No description provided for @failedToLoadBudgets.
  ///
  /// In en, this message translates to:
  /// **'Failed to load budgets: {error}'**
  String failedToLoadBudgets(String error);

  /// No description provided for @linkNotSelected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get linkNotSelected;

  /// No description provided for @linkTargetToAssign.
  ///
  /// In en, this message translates to:
  /// **'Target to Assign:'**
  String get linkTargetToAssign;

  /// No description provided for @linkImpactSummary.
  ///
  /// In en, this message translates to:
  /// **'Impact Summary'**
  String get linkImpactSummary;

  /// No description provided for @linkMatchingTransactions.
  ///
  /// In en, this message translates to:
  /// **'Matching Transactions:'**
  String get linkMatchingTransactions;

  /// No description provided for @linkMatchingRecurring.
  ///
  /// In en, this message translates to:
  /// **'Matching Recurring Transactions:'**
  String get linkMatchingRecurring;

  /// No description provided for @linkRecurringDisabled.
  ///
  /// In en, this message translates to:
  /// **'0 (disabled)'**
  String get linkRecurringDisabled;

  /// No description provided for @linkApplyToRecurring.
  ///
  /// In en, this message translates to:
  /// **'Apply to recurring transactions / subscriptions'**
  String get linkApplyToRecurring;

  /// No description provided for @linkEntityTitle.
  ///
  /// In en, this message translates to:
  /// **'Link {type}: \"{name}\"'**
  String linkEntityTitle(String name, String type);

  /// No description provided for @linkAutoAssignTooltip.
  ///
  /// In en, this message translates to:
  /// **'Link / Auto-Assign...'**
  String get linkAutoAssignTooltip;

  /// No description provided for @personNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex, Sam, Leo'**
  String get personNameHint;

  /// No description provided for @customSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Split: {name}'**
  String customSplitTitle(String name);

  /// No description provided for @resetEqualSplit.
  ///
  /// In en, this message translates to:
  /// **'Reset Equal Split'**
  String get resetEqualSplit;

  /// No description provided for @saveSplit.
  ///
  /// In en, this message translates to:
  /// **'Save Split'**
  String get saveSplit;

  /// No description provided for @filterChipAccountPayee.
  ///
  /// In en, this message translates to:
  /// **'Account/Payee: {value}'**
  String filterChipAccountPayee(String value);

  /// No description provided for @filterChipSearch.
  ///
  /// In en, this message translates to:
  /// **'Search: \"{query}\"'**
  String filterChipSearch(String query);

  /// No description provided for @filterChipType.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String filterChipType(String type);

  /// No description provided for @chartMarkerEndOfMonth.
  ///
  /// In en, this message translates to:
  /// **'EOM'**
  String get chartMarkerEndOfMonth;

  /// No description provided for @chartMarkerEndOfNextMonth.
  ///
  /// In en, this message translates to:
  /// **'EOM+1'**
  String get chartMarkerEndOfNextMonth;

  /// No description provided for @chartMarkerEnd.
  ///
  /// In en, this message translates to:
  /// **'END'**
  String get chartMarkerEnd;

  /// No description provided for @searchHintAccounts.
  ///
  /// In en, this message translates to:
  /// **'Search by account name, type, role, IBAN, or number.'**
  String get searchHintAccounts;

  /// No description provided for @searchHintTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search by description, account, category, tag, or note.'**
  String get searchHintTransactions;

  /// No description provided for @fileTypeBankExport.
  ///
  /// In en, this message translates to:
  /// **'Bank export'**
  String get fileTypeBankExport;

  /// No description provided for @fileTypeImages.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get fileTypeImages;

  /// No description provided for @historyDetailSubscriptionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted subscription \"{name}\"'**
  String historyDetailSubscriptionDeleted(String name);

  /// No description provided for @historyDetailSubscriptionCreated.
  ///
  /// In en, this message translates to:
  /// **'Created subscription \"{name}\"'**
  String historyDetailSubscriptionCreated(String name);

  /// No description provided for @historyDetailSubscriptionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated subscription \"{name}\"'**
  String historyDetailSubscriptionUpdated(String name);

  /// No description provided for @historyDetailRecurrenceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted recurring transaction \"{name}\"'**
  String historyDetailRecurrenceDeleted(String name);

  /// No description provided for @historyDetailRecurrenceCreated.
  ///
  /// In en, this message translates to:
  /// **'Created recurring transaction \"{name}\"'**
  String historyDetailRecurrenceCreated(String name);

  /// No description provided for @historyDetailRecurrenceUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated recurring transaction \"{name}\"'**
  String historyDetailRecurrenceUpdated(String name);

  /// No description provided for @historyDetailAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted account \"{name}\"'**
  String historyDetailAccountDeleted(String name);

  /// No description provided for @historyDetailAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Created account \"{name}\"'**
  String historyDetailAccountCreated(String name);

  /// No description provided for @historyDetailAccountRenamed.
  ///
  /// In en, this message translates to:
  /// **'Account name: {from} -> {to}'**
  String historyDetailAccountRenamed(String from, String to);

  /// No description provided for @historyDetailBudgetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted budget \"{name}\"'**
  String historyDetailBudgetDeleted(String name);

  /// No description provided for @historyDetailBudgetCreated.
  ///
  /// In en, this message translates to:
  /// **'Created budget \"{name}\"'**
  String historyDetailBudgetCreated(String name);

  /// No description provided for @historyDetailBudgetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated budget \"{name}\"'**
  String historyDetailBudgetUpdated(String name);

  /// No description provided for @historyDetailLiabilityDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted liability \"{name}\"'**
  String historyDetailLiabilityDeleted(String name);

  /// No description provided for @historyDetailLiabilityCreated.
  ///
  /// In en, this message translates to:
  /// **'Created liability \"{name}\"'**
  String historyDetailLiabilityCreated(String name);

  /// No description provided for @historyDetailPiggyBankCreated.
  ///
  /// In en, this message translates to:
  /// **'Created piggy bank \"{name}\"'**
  String historyDetailPiggyBankCreated(String name);

  /// No description provided for @historyDetailPiggyBankUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated piggy bank \"{name}\"'**
  String historyDetailPiggyBankUpdated(String name);

  /// No description provided for @historyDetailPiggyBankDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted piggy bank \"{name}\"'**
  String historyDetailPiggyBankDeleted(String name);

  /// No description provided for @historyDetailTransactionCreated.
  ///
  /// In en, this message translates to:
  /// **'Created transaction \"{description}\"'**
  String historyDetailTransactionCreated(String description);

  /// No description provided for @historyDetailTransactionUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated transaction \"{description}\"'**
  String historyDetailTransactionUpdated(String description);

  /// No description provided for @historyDetailTransactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted transaction \"{description}\"'**
  String historyDetailTransactionDeleted(String description);

  /// No description provided for @historyDetailReconciled.
  ///
  /// In en, this message translates to:
  /// **'Reconciled \"{description}\"'**
  String historyDetailReconciled(String description);

  /// No description provided for @historyDetailUnreconciled.
  ///
  /// In en, this message translates to:
  /// **'Unreconciled \"{description}\"'**
  String historyDetailUnreconciled(String description);

  /// No description provided for @historyDetailProjectionMargin.
  ///
  /// In en, this message translates to:
  /// **'Projection margin: {from} -> {to}'**
  String historyDetailProjectionMargin(String from, String to);

  /// No description provided for @historyDetailProjectionHorizon.
  ///
  /// In en, this message translates to:
  /// **'Projection horizon: {from} -> {to}'**
  String historyDetailProjectionHorizon(String from, String to);

  /// No description provided for @historyDetailProjectionInclusion.
  ///
  /// In en, this message translates to:
  /// **'Projection inclusion options updated'**
  String get historyDetailProjectionInclusion;

  /// No description provided for @historyDetailLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language: {from} -> {to}'**
  String historyDetailLanguage(String from, String to);

  /// No description provided for @historyDetailFunMode.
  ///
  /// In en, this message translates to:
  /// **'Fun mode: {from} -> {to}'**
  String historyDetailFunMode(String from, String to);

  /// No description provided for @historyDetailTransactionPageSize.
  ///
  /// In en, this message translates to:
  /// **'Transaction page size: {from} -> {to}'**
  String historyDetailTransactionPageSize(String from, String to);

  /// No description provided for @historyDetailThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme mode: {from} -> {to}'**
  String historyDetailThemeMode(String from, String to);

  /// No description provided for @historyDetailThemePalette.
  ///
  /// In en, this message translates to:
  /// **'Theme palette: {from} -> {to}'**
  String historyDetailThemePalette(String from, String to);

  /// No description provided for @historyDetailThemeAccent.
  ///
  /// In en, this message translates to:
  /// **'Theme accent: {from} -> {to}'**
  String historyDetailThemeAccent(String from, String to);

  /// No description provided for @historyRevertedText.
  ///
  /// In en, this message translates to:
  /// **'Reverted: {text}'**
  String historyRevertedText(String text);

  /// No description provided for @searchHintBudgets.
  ///
  /// In en, this message translates to:
  /// **'Search by budget name or category.'**
  String get searchHintBudgets;

  /// No description provided for @searchHintSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Search by subscription name or category.'**
  String get searchHintSubscriptions;

  /// No description provided for @searchHintPiggyBanks.
  ///
  /// In en, this message translates to:
  /// **'Search by piggy bank name.'**
  String get searchHintPiggyBanks;

  /// No description provided for @deletePayeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Payee'**
  String get deletePayeeTitle;

  /// No description provided for @editPayeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Payee'**
  String get editPayeeTitle;

  /// No description provided for @accountMismatchLiability.
  ///
  /// In en, this message translates to:
  /// **'This account is a Liability in Firefly III. To classify it as an Asset or Investment account, please change the account type.'**
  String get accountMismatchLiability;

  /// No description provided for @accountMismatchAsset.
  ///
  /// In en, this message translates to:
  /// **'This account is an Asset in Firefly III. To classify it as a Loan (liability), please change the account type.'**
  String get accountMismatchAsset;

  /// No description provided for @accountTabBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get accountTabBasic;

  /// No description provided for @accountTabBanking.
  ///
  /// In en, this message translates to:
  /// **'Banking'**
  String get accountTabBanking;

  /// No description provided for @accountTabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get accountTabSettings;

  /// No description provided for @openingDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening Date'**
  String get openingDateLabel;

  /// No description provided for @noPeopleConfiguredYet.
  ///
  /// In en, this message translates to:
  /// **'No people configured yet. Add people in Settings → People & Ownership.'**
  String get noPeopleConfiguredYet;

  /// No description provided for @failedToApplyLink.
  ///
  /// In en, this message translates to:
  /// **'Failed to apply link: {error}'**
  String failedToApplyLink(String error);

  /// No description provided for @activeFiltersLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Filters:'**
  String get activeFiltersLabel;

  /// No description provided for @filterChipReconciled.
  ///
  /// In en, this message translates to:
  /// **'Reconciled: {value}'**
  String filterChipReconciled(String value);

  /// No description provided for @undoRepeatingMoreLines.
  ///
  /// In en, this message translates to:
  /// **'Not undone: this repeating transaction has more lines than the entry kept, and undoing it would delete them.'**
  String get undoRepeatingMoreLines;

  /// No description provided for @undoAccountHoldsTransactions.
  ///
  /// In en, this message translates to:
  /// **'The account holds transactions, and deleting it would delete them too. Delete it from its own page if that is what you want.'**
  String get undoAccountHoldsTransactions;

  /// No description provided for @undoCannotEmptyFields.
  ///
  /// In en, this message translates to:
  /// **'Not undone: Firefly III cannot empty {fields} through its API. Remove it in Firefly III itself.'**
  String undoCannotEmptyFields(String fields);

  /// No description provided for @noPayeesCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'No payees found. Create your first payee!'**
  String get noPayeesCreateFirst;

  /// No description provided for @noPayeesMatching.
  ///
  /// In en, this message translates to:
  /// **'No payees matching \"{query}\".'**
  String noPayeesMatching(String query);

  /// No description provided for @newCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'New Category'**
  String get newCategoryLabel;

  /// No description provided for @newTagLabel.
  ///
  /// In en, this message translates to:
  /// **'New Tag'**
  String get newTagLabel;

  /// No description provided for @noCategoriesCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'No categories found. Create your first category!'**
  String get noCategoriesCreateFirst;

  /// No description provided for @noCategoriesMatching.
  ///
  /// In en, this message translates to:
  /// **'No categories matching \"{query}\".'**
  String noCategoriesMatching(String query);

  /// No description provided for @noTagsCreateFirst.
  ///
  /// In en, this message translates to:
  /// **'No tags found. Create your first tag!'**
  String get noTagsCreateFirst;

  /// No description provided for @noTagsMatching.
  ///
  /// In en, this message translates to:
  /// **'No tags matching \"{query}\".'**
  String noTagsMatching(String query);

  /// No description provided for @noPiggyBanksMatching.
  ///
  /// In en, this message translates to:
  /// **'No piggy banks matching \"{query}\".'**
  String noPiggyBanksMatching(String query);

  /// No description provided for @failedToDeletePayee.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete payee: {error}'**
  String failedToDeletePayee(String error);

  /// No description provided for @confirmUnreconcileBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to mark this transaction as unreconciled?'**
  String get confirmUnreconcileBody;

  /// No description provided for @confirmReconcileBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to mark this transaction as reconciled?'**
  String get confirmReconcileBody;

  /// No description provided for @loadMcpKeysFailed.
  ///
  /// In en, this message translates to:
  /// **'Loading MCP agent keys failed: {error}'**
  String loadMcpKeysFailed(String error);

  /// No description provided for @inactiveShownStatus.
  ///
  /// In en, this message translates to:
  /// **'Inactive: Shown'**
  String get inactiveShownStatus;

  /// No description provided for @inactiveHiddenStatus.
  ///
  /// In en, this message translates to:
  /// **'Inactive: Hidden'**
  String get inactiveHiddenStatus;

  /// No description provided for @ownerSharePercentHint.
  ///
  /// In en, this message translates to:
  /// **'Set percentage share for each owner (Total must equal 100%):'**
  String get ownerSharePercentHint;

  /// No description provided for @writeAheadResultFailed.
  ///
  /// In en, this message translates to:
  /// **'Write-ahead created {created}, failed {failed}'**
  String writeAheadResultFailed(String created, String failed);

  /// No description provided for @passwordChangeEndsKeys.
  ///
  /// In en, this message translates to:
  /// **'Changing it also ends the agent keys made under the old password.'**
  String get passwordChangeEndsKeys;

  /// No description provided for @mcpKeyIssuedBodyServer.
  ///
  /// In en, this message translates to:
  /// **'Send this to the server as a bearer token. The details below have it filled in. You can reopen it later from this list.'**
  String get mcpKeyIssuedBodyServer;

  /// No description provided for @mcpServerHint.
  ///
  /// In en, this message translates to:
  /// **'This server answers agents itself, so it works from a browser too.'**
  String get mcpServerHint;

  /// No description provided for @undoPartlyRestored.
  ///
  /// In en, this message translates to:
  /// **'The account is back, but {count} of the rows that went with it are not. Revert this entry in the history to try those again. Firefly III said: {error}'**
  String undoPartlyRestored(int count, String error);

  /// No description provided for @undoFilesNotRestored.
  ///
  /// In en, this message translates to:
  /// **'The transaction is back, but {count} of its files were refused. Firefly III said: {error}'**
  String undoFilesNotRestored(int count, String error);

  /// No description provided for @nameAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" already exists.'**
  String nameAlreadyExists(String name);

  /// No description provided for @couldNotSave.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String couldNotSave(String error);

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get editCategory;

  /// No description provided for @editTag.
  ///
  /// In en, this message translates to:
  /// **'Edit Tag'**
  String get editTag;

  /// No description provided for @linkDialogHint.
  ///
  /// In en, this message translates to:
  /// **'Auto-assign budget, category, or tag to matching transactions.'**
  String get linkDialogHint;

  /// No description provided for @sideMenuNewContainer.
  ///
  /// In en, this message translates to:
  /// **'New Container'**
  String get sideMenuNewContainer;

  /// No description provided for @passwordNeededForLogin.
  ///
  /// In en, this message translates to:
  /// **'A password cannot be removed while signing in with one is required.'**
  String get passwordNeededForLogin;

  /// No description provided for @passwordNotSavedByServer.
  ///
  /// In en, this message translates to:
  /// **'The server did not save the new password.'**
  String get passwordNotSavedByServer;

  /// No description provided for @serverNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to the FireRaccoon server.'**
  String get serverNotConnected;

  /// No description provided for @agentKeyNotYours.
  ///
  /// In en, this message translates to:
  /// **'Only its owner or an admin can change this key.'**
  String get agentKeyNotYours;

  /// No description provided for @agentKeySignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create an agent key.'**
  String get agentKeySignInFirst;

  /// No description provided for @backupsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Backups need a connection to Firefly III and a place to keep them.'**
  String get backupsUnavailable;

  /// No description provided for @backupNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'This backup holds nothing that can be restored.'**
  String get backupNothingToRestore;

  /// No description provided for @accountNotFound.
  ///
  /// In en, this message translates to:
  /// **'Account \"{name}\" was not found.'**
  String accountNotFound(String name);

  /// No description provided for @settingsPassphraseWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase, or the file is damaged.'**
  String get settingsPassphraseWrong;

  /// No description provided for @settingsFileNotReadable.
  ///
  /// In en, this message translates to:
  /// **'this is not a settings file this version of FireRaccoon can read.'**
  String get settingsFileNotReadable;

  /// No description provided for @undoLinesChanged.
  ///
  /// In en, this message translates to:
  /// **'Not reverted: lines were added or removed here since, and this would undo that too.'**
  String get undoLinesChanged;

  /// No description provided for @serverSetupCode.
  ///
  /// In en, this message translates to:
  /// **'Setup code'**
  String get serverSetupCode;

  /// No description provided for @serverSetupCodeHint.
  ///
  /// In en, this message translates to:
  /// **'The server prints it in its log when it starts (docker logs fireraccoon).'**
  String get serverSetupCodeHint;

  /// No description provided for @undoNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to Firefly III.'**
  String get undoNotConnected;

  /// No description provided for @undoOnlyTheAccount.
  ///
  /// In en, this message translates to:
  /// **'The account is back, but there was too much on it to keep, so its transactions are not.'**
  String get undoOnlyTheAccount;

  /// No description provided for @deletionLosesTitle.
  ///
  /// In en, this message translates to:
  /// **'Not all of it can come back'**
  String get deletionLosesTitle;

  /// No description provided for @credentialsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Connected, but this device refused to store the connection. You will have to enter it again next time.'**
  String get credentialsNotSaved;

  /// No description provided for @loginPasswordsUnread.
  ///
  /// In en, this message translates to:
  /// **'The passwords could not be read from this device. Unlock its keychain, then try again.'**
  String get loginPasswordsUnread;

  /// No description provided for @undoFilesNotKept.
  ///
  /// In en, this message translates to:
  /// **'The files were too large to keep and are not back: {names}'**
  String undoFilesNotKept(String names);

  /// No description provided for @deletionLosesFiles.
  ///
  /// In en, this message translates to:
  /// **'The history cannot keep these files, so they will be gone for good: {names}. Delete anyway?'**
  String deletionLosesFiles(String names);

  /// No description provided for @deletionLosesRows.
  ///
  /// In en, this message translates to:
  /// **'There is too much on this account to keep. The history can bring back the account, but its {count} transactions will be gone for good. Delete anyway?'**
  String deletionLosesRows(int count);

  /// No description provided for @householdSplitOtherCurrency.
  ///
  /// In en, this message translates to:
  /// **'Not counted, because they are in another currency: {count}'**
  String householdSplitOtherCurrency(int count);

  /// No description provided for @moreTransactions.
  ///
  /// In en, this message translates to:
  /// **'…and {count} more'**
  String moreTransactions(int count);

  /// No description provided for @columnHeaderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move. On the keyboard, Left and Right move it, and with Shift they resize it.'**
  String get columnHeaderHint;

  /// No description provided for @columnMoveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get columnMoveLeft;

  /// No description provided for @columnMoveRight.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get columnMoveRight;

  /// No description provided for @columnWiden.
  ///
  /// In en, this message translates to:
  /// **'Make wider'**
  String get columnWiden;

  /// No description provided for @columnNarrow.
  ///
  /// In en, this message translates to:
  /// **'Make narrower'**
  String get columnNarrow;

  /// No description provided for @clipboardClearsSoon.
  ///
  /// In en, this message translates to:
  /// **'Cleared from the clipboard in {minutes} minutes.'**
  String clipboardClearsSoon(int minutes);

  /// No description provided for @totalsLeaveOut.
  ///
  /// In en, this message translates to:
  /// **'Not counted in the totals: {currencies}. Firefly III has no exchange rate for that money.'**
  String totalsLeaveOut(String currencies);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'fr',
    'ja',
    'pt',
    'sv',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'sv':
      return AppLocalizationsSv();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
