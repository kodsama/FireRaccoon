// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'FireRaccoon';

  @override
  String get appTagline => 'Den smartaste banditen för din budget.';

  @override
  String get appNameFire => 'Fire';

  @override
  String get appNameRaccoon => 'Raccoon';

  @override
  String get navDashboard => 'Översikt';

  @override
  String get navDashboardShort => 'Övers.';

  @override
  String get navAccounts => 'Konton';

  @override
  String get navTransactions => 'Transaktioner';

  @override
  String get navBudgets => 'Budgetar';

  @override
  String get navPayees => 'Betalningsmottagare';

  @override
  String get navCategoriesTags => 'Kategorier och taggar';

  @override
  String get navSubscriptions => 'Subscriptions & Recurring';

  @override
  String get navPiggyBanks => 'Piggy banks';

  @override
  String get navLiabilities => 'Liabilities';

  @override
  String get navProjection => 'Prognos';

  @override
  String get navPrognosis => 'Prognosis';

  @override
  String get navSettings => 'Inställningar';

  @override
  String get netWorth => 'Nettoförmögenhet';

  @override
  String get search => 'Sök...';

  @override
  String get loading => 'Laddar…';

  @override
  String get fireflyUser => 'Firefly-användare';

  @override
  String get fireflyConnected => 'Firefly III · ansluten';

  @override
  String get fireflyDisconnected => 'Firefly III · frånkopplad';

  @override
  String get fireflyConnectionChecking => 'Firefly III · kontrollerar…';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get settingsSubtitle => 'Gör den till din egen och håll igång';

  @override
  String get makeItYours => 'Gör den till din egen';

  @override
  String get languageAndFormats => 'Språk och format';

  @override
  String get historySection => 'Historik';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get language => 'Språk';

  @override
  String get selectLanguage => 'Välj språk';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageSwedish => 'Svenska';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageChinese => '简体中文';

  @override
  String get languageJapanese => '日本語';

  @override
  String get defaultCurrency => 'Standardvaluta';

  @override
  String get selectCurrency => 'Välj valuta';

  @override
  String get primaryCurrencyChangeWarning =>
      'Firefly III kan räkna om sparade belopp när standardvalutan ändras.';

  @override
  String primaryCurrencyChanged(String code) {
    return 'Standardvaluta satt till $code';
  }

  @override
  String failedToSetPrimaryCurrency(String error) {
    return 'Kunde inte ange standardvaluta: $error';
  }

  @override
  String get primaryCurrencyCurrent => 'Aktuell';

  @override
  String get changePrimaryCurrencyTitle => 'Byt standardvaluta';

  @override
  String changePrimaryCurrencyMessage(String code, String warning) {
    return 'Byt standardvaluta till $code? $warning';
  }

  @override
  String get changePrimaryCurrencyConfirm => 'Byt';

  @override
  String get connectToFireflyToLoad => 'Anslut Firefly III för att ladda';

  @override
  String get managedInFirefly => 'Hanteras i Firefly III';

  @override
  String get appearance => 'Utseende';

  @override
  String get raccoonMode => 'Raccoon-läge';

  @override
  String get themeStyle => 'Temastil';

  @override
  String get navGroupMoney => 'Dina pengar';

  @override
  String get navGroupPlaces => 'Var de finns';

  @override
  String get navGroupTidy => 'Håll ordning';

  @override
  String get navTabHome => 'Hem';

  @override
  String get navTabActivity => 'Aktivitet';

  @override
  String get navTabMore => 'Mer';

  @override
  String get moreNote =>
      'Resten finns här. Håll in en ruta för att fästa den i menyraden.';

  @override
  String moreStatusLowPoint(String amount) {
    return 'Lägsta saldo $amount';
  }

  @override
  String moreStatusNet(String amount) {
    return 'Netto $amount';
  }

  @override
  String moreStatusOwe(String amount) {
    return 'Skuld $amount';
  }

  @override
  String moreStatusPutAside(String amount) {
    return '$amount sparat';
  }

  @override
  String moreStatusBudgets(String spent, String budgeted) {
    return '$spent av $budgeted';
  }

  @override
  String moreStatusSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prenumerationer',
      one: '1 prenumeration',
    );
    return '$_temp0';
  }

  @override
  String moreStatusPayees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mottagare',
      one: '1 mottagare',
    );
    return '$_temp0';
  }

  @override
  String moreStatusCategories(int categories, int tags) {
    return '$categories kategorier, $tags taggar';
  }

  @override
  String get moreStatusHistory => 'Ångra och gör om';

  @override
  String get moreStatusSettings => 'Format, server, säkerhetskopior';

  @override
  String get navTabAdd => 'Lägg till en transaktion';

  @override
  String get greetingMorning => 'God morgon';

  @override
  String get greetingAfternoon => 'God eftermiddag';

  @override
  String get greetingEvening => 'God kväll';

  @override
  String get addButton => 'Lägg till';

  @override
  String get textSize => 'Textstorlek';

  @override
  String get textSizeSubtitle => 'Större text överallt. Layouten anpassar sig.';

  @override
  String get textSizeStandard => 'Standard';

  @override
  String get textSizeLarge => 'Stor';

  @override
  String get textSizeLarger => 'Större';

  @override
  String get themeStyleSubtitle =>
      'Välj palett, accentfärg och ljusstyrka. Ändringar tillämpas direkt.';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get themeBrightness => 'Ljusstyrka';

  @override
  String get themeLight => 'Ljust';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get themePalette => 'Palett';

  @override
  String get paletteClassic => 'Klassisk';

  @override
  String get paletteSpectrum => 'Spektrum';

  @override
  String get paletteRaccoon => 'Tvättbjörn';

  @override
  String get themeAccentColor => 'Accentfärg';

  @override
  String get themePreview => 'Förhandsvisning';

  @override
  String get done => 'Klar';

  @override
  String get accentGreen => 'Grön';

  @override
  String get accentTeal => 'Blågrön';

  @override
  String get accentBlue => 'Blå';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentRed => 'Röd';

  @override
  String get accentViolet => 'Violett';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentSky => 'Himmel';

  @override
  String get accentCharcoal => 'Kol';

  @override
  String get accentSilver => 'Silver';

  @override
  String get accentTan => 'Beige';

  @override
  String get accentAmber => 'Bärnsten';

  @override
  String get accentSlate => 'Skiffer';

  @override
  String get accentMidnight => 'Midnatt';

  @override
  String get accentSmoke => 'Rök';

  @override
  String get accentPearl => 'Pärla';

  @override
  String get backendConnection => 'Backend-anslutning (Firefly III)';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get notConnected => 'Ej ansluten';

  @override
  String get oauth2Connection => 'OAuth2-anslutning';

  @override
  String get personalAccessToken => 'Personlig åtkomsttoken';

  @override
  String get notSet => 'Ej angiven';

  @override
  String get disconnect => 'Koppla från';

  @override
  String get fireflyConnectionTitle => 'Firefly III-anslutning';

  @override
  String get serverUrlLabel =>
      'Server-URL (t.ex. https://firefly.min-domän.se)';

  @override
  String get allowHttpConnections => 'Tillåt HTTP-anslutningar';

  @override
  String get authenticationMethod => 'Autentiseringsmetod';

  @override
  String get oauth2 => 'OAuth2';

  @override
  String get oauthClientId => 'OAuth-klient-ID';

  @override
  String get testConnection => 'Testa anslutning';

  @override
  String get connectionSuccessful => 'Anslutning lyckades!';

  @override
  String get connectionFailed =>
      'Anslutning misslyckades. Kontrollera URL och token.';

  @override
  String get loginViaBrowser => 'Logga in via webbläsare';

  @override
  String get cancel => 'Avbryt';

  @override
  String get save => 'Spara';

  @override
  String get delete => 'Radera';

  @override
  String errorGeneric(String error) {
    return 'Fel: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Fel vid inläsning: $error';
  }

  @override
  String get tabInsights => 'Insikter';

  @override
  String get tabAccounts => 'Konton';

  @override
  String get tabFocus => 'Fokus';

  @override
  String get totalBalance => 'Totalsaldo';

  @override
  String incomeMonth(String month) {
    return 'Inkomst · $month';
  }

  @override
  String spendingMonth(String month) {
    return 'Utgifter · $month';
  }

  @override
  String savedMonth(String month) {
    return 'Sparat · $month';
  }

  @override
  String get stash => 'Gömma';

  @override
  String get snatched => 'Snoddat';

  @override
  String get burnt => 'Bränt';

  @override
  String get navDashboardRaccoon => 'Unket';

  @override
  String get navDashboardShortRaccoon => 'Unke';

  @override
  String get navAccountsRaccoon => 'Gömmor';

  @override
  String get navTransactionsRaccoon => 'Kupploggen';

  @override
  String get navBudgetsRaccoon => 'Bytplans';

  @override
  String get navSubscriptionsRaccoon => 'Recurring Raids';

  @override
  String get navPiggyBanksRaccoon => 'Mini Stashes';

  @override
  String get navProjectionRaccoon => 'Kristallbyte';

  @override
  String get navPrognosisRaccoon => 'Month-end loot';

  @override
  String get navSettingsRaccoon => 'Unkregler';

  @override
  String get netWorthRaccoon => 'Totalt byte';

  @override
  String get searchRaccoon => 'Sniffa…';

  @override
  String get accountsTitleRaccoon => 'Gömmor';

  @override
  String get transactionsTitleRaccoon => 'Kupploggen';

  @override
  String get budgetsTitleRaccoon => 'Bytplans';

  @override
  String get projectionTitleRaccoon => 'Kristallbyte';

  @override
  String get settingsTitleRaccoon => 'Unkregler';

  @override
  String get tabInsightsRaccoon => 'Byteinfo';

  @override
  String get tabAccountsRaccoon => 'Gömmor';

  @override
  String get tabFocusRaccoon => 'Kupp-HQ';

  @override
  String get totalBalanceRaccoon => 'Full gömma';

  @override
  String incomeMonthRaccoon(String month) {
    return 'Snoddat · $month';
  }

  @override
  String spendingMonthRaccoon(String month) {
    return 'Bränt · $month';
  }

  @override
  String savedMonthRaccoon(String month) {
    return 'Gömt · $month';
  }

  @override
  String get cashFlowRaccoon => 'Byteflöde';

  @override
  String get whereMoneyGoesRaccoon => 'Vart bytet går';

  @override
  String get recentActivityRaccoon => 'Senaste kupper';

  @override
  String get yourAccountsRaccoon => 'Dina gömmor';

  @override
  String get budgetsAtGlanceRaccoon => 'Byte i korthet';

  @override
  String get viewAllAccountsRaccoon => 'Alla gömmor';

  @override
  String get assetAccountsRaccoon => 'Skattgömmor';

  @override
  String get liabilityAccountsRaccoon => 'Skulder & IOU';

  @override
  String get stocksAndFundsAccountsRaccoon => 'Börs gömmor';

  @override
  String get allAccountsRaccoon => 'Alla gömmor';

  @override
  String get accountsRaccoon => 'Gömmor';

  @override
  String get newTransactionRaccoon => 'Planera ett kupp';

  @override
  String get editTransactionRaccoon => 'Redigera kupp';

  @override
  String transactionsCountRaccoon(int count) {
    return '$count kupper';
  }

  @override
  String get oneTransactionRaccoon => '1 kupp';

  @override
  String get transactionTypeDepositRaccoon => 'Snatt';

  @override
  String get transactionTypeWithdrawalRaccoon => 'Bränn';

  @override
  String get transactionTypeTransferRaccoon => 'Gömmbyte';

  @override
  String get expenseLabelRaccoon => 'Bränn';

  @override
  String get spentRaccoon => 'Bränt';

  @override
  String get newBudgetRaccoon => 'Nytt bytplan';

  @override
  String get projectedBalanceRaccoon => 'Framtida byte';

  @override
  String get piggyBankRaccoon => 'Minigömma';

  @override
  String get transfersRaccoon => 'Gömmbyten';

  @override
  String get expensesFilterRaccoon => 'Bränningar';

  @override
  String get noTransactionsYetRaccoon => 'Inga kupper än';

  @override
  String get lookingAheadRaccoon => 'Kika framåt';

  @override
  String get openProjectionRaccoon => 'Spana in framtiden';

  @override
  String get editAccountRaccoon => 'Redigera gömma';

  @override
  String get accountNameRaccoon => 'Gömmanamn';

  @override
  String get filterAccountRaccoon => 'Filtrera gömma';

  @override
  String get sourceAccountRaccoon => 'Från gömma';

  @override
  String get destinationAccountRaccoon => 'Till gömma';

  @override
  String get totalSpentPeriodRaccoon => 'Totalt bränt under perioden';

  @override
  String get totalIncomePeriodRaccoon => 'Totalt snott under perioden';

  @override
  String get totalTransferredPeriodRaccoon => 'Total shuffled this period';

  @override
  String get newAccount => 'New Account';

  @override
  String get newLiability => 'New Liability';

  @override
  String get newExpense => 'New Expense';

  @override
  String get newAccountRaccoon => 'Ny gömma';

  @override
  String get newLiabilityRaccoon => 'Ny skuld';

  @override
  String get newExpenseRaccoon => 'Planera en bränning';

  @override
  String get income => 'Inkomst';

  @override
  String get spending => 'Utgifter';

  @override
  String get saved => 'Sparat';

  @override
  String get cashFlow => 'Kassaflöde';

  @override
  String get whereMoneyGoes => 'Vart pengarna går';

  @override
  String get moneyFlowTitle => 'Varifrån pengarna kom, vart de tog vägen';

  @override
  String get pulseSafeToSpend => 'Kvar att spendera';

  @override
  String get pulseIncomeSupports => 'Vad dina inkomster räcker till';

  @override
  String pulseShortfall(String amount) {
    return 'Utgifterna ligger $amount i månaden över inkomsterna.';
  }

  @override
  String pulsePerDay(String amount) {
    return '$amount per dag';
  }

  @override
  String pulseUntil(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'om $days dagar',
      one: 'om 1 dag',
    );
    return 'till $date, $_temp0';
  }

  @override
  String get pulseEverydayAccount => 'Vardagskonto';

  @override
  String pulseSavedInJar(String amount) {
    return '$amount sparade i burken';
  }

  @override
  String pulseSafeHero(String amount, String date) {
    return '$amount per dag är kvar att spendera till $date';
  }

  @override
  String pulseNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'de kommande $days dagarna',
      one: 'nästa dag',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgets => 'Budgetar denna månad';

  @override
  String pulseBudgetsOnTrack(int within, int total) {
    return '$within av $total i fas';
  }

  @override
  String pulseBudgetsOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count över sin gräns',
      one: '1 över sin gräns',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgetsAllWithin => 'alla inom sina gränser';

  @override
  String get pulseLowestPoint => 'Lägsta punkt framåt';

  @override
  String pulseLowestOn(String date) {
    return 'den $date';
  }

  @override
  String pulseBelowZeroOn(String date) {
    return 'under noll från $date';
  }

  @override
  String get moneyFlowCameIn => 'In';

  @override
  String get moneyFlowWentOut => 'Ut';

  @override
  String get moneyFlowKept => 'Sparat';

  @override
  String get moneyFlowFromReserves => 'Från sparpengar';

  @override
  String get moneyFlowEverythingElse => 'Allt annat';

  @override
  String get moneyFlowCameInFrom => 'Kom in från';

  @override
  String get moneyFlowWentOutTo => 'Gick till';

  @override
  String get moneyFlowEmpty => 'Inget kom in eller gick ut under perioden.';

  @override
  String moneyFlowSummary(String cameIn, String wentOut) {
    return '$cameIn kom in och $wentOut gick ut.';
  }

  @override
  String get moneyFlowEverything => 'Allt';

  @override
  String moneyFlowShareIn(int percent) {
    return '$percent % av allt som kom in';
  }

  @override
  String moneyFlowShareOut(int percent) {
    return '$percent % av allt som gick ut';
  }

  @override
  String moneyFlowShareKept(int percent) {
    return '$percent % av det som kom in fick du behålla';
  }

  @override
  String get moneyFlowLastSixMonths => 'Senaste sex månaderna';

  @override
  String get moneyFlowWhatIsInside => 'Det här ingår';

  @override
  String moneyFlowSeeTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Visa $count transaktioner',
      one: 'Visa 1 transaktion',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowSortTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sortera $count transaktioner',
      one: 'Sortera 1 transaktion',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowAverageNote(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner, $average i snitt',
      one: '1 transaktion, $average i snitt',
    );
    return '$_temp0';
  }

  @override
  String get moneyFlowVsUsualSame => 'Som vanligt';

  @override
  String moneyFlowVsUsualUp(int percent) {
    return '$percent % mer än vanligt';
  }

  @override
  String moneyFlowVsUsualDown(int percent) {
    return '$percent % mindre än vanligt';
  }

  @override
  String get moneyFlowVsPreviousSame => 'Ungefär som förut';

  @override
  String moneyFlowVsPreviousUp(int percent) {
    return '$percent % mer än förut';
  }

  @override
  String moneyFlowVsPreviousDown(int percent) {
    return '$percent % mindre än förut';
  }

  @override
  String get noSpendingThisMonth => 'Inga utgifter denna månad än';

  @override
  String get recentActivity => 'Senaste aktivitet';

  @override
  String get viewAll => 'Visa alla';

  @override
  String get noTransactionsYet => 'Inga transaktioner än';

  @override
  String get lookingAhead => 'Framåtblick';

  @override
  String get spendingPaceWarning =>
      'Utgiftstakten kan överstiga inkomsten denna månad';

  @override
  String get openProjection => 'Öppna prognos';

  @override
  String get yourAccounts => 'Dina konton';

  @override
  String get budgetsAtGlance => 'Budgetar i korthet';

  @override
  String get viewAllAccounts => 'Visa alla konton';

  @override
  String get ninetyDayOutlook => '90-day outlook';

  @override
  String get whatIsComing => 'What\'s coming';

  @override
  String get nothingScheduledAhead => 'Nothing scheduled in the next month';

  @override
  String get budgetsInANutshell => 'Budgets in a nutshell';

  @override
  String get budgetsNoneSet => 'No budget amounts set';

  @override
  String outlookDeltaFromToday(String amount) {
    return '$amount from today';
  }

  @override
  String outlookLowOn(String amount, String date) {
    return 'Low $amount on $date';
  }

  @override
  String outlookNegativeFrom(String date) {
    return 'Below zero from $date';
  }

  @override
  String budgetsWithinCount(int within, int total) {
    return '$within of $total within budget';
  }

  @override
  String budgetsAheadOfPace(String amount) {
    return '$amount ahead of the month';
  }

  @override
  String budgetsWithinPace(String amount) {
    return '$amount in hand for the month';
  }

  @override
  String get monthEndPrognosis => 'Prognos i månadens slut';

  @override
  String get projectedEndOfMonth => 'Månadens slut';

  @override
  String get includeCreditCardPayments => 'Inkludera kreditkortsbetalningar';

  @override
  String prognosisDeltaPositive(String amount) {
    return '+$amount förväntat';
  }

  @override
  String prognosisDeltaNegative(String amount) {
    return '$amount förväntat';
  }

  @override
  String get prognosisLowBalanceWarning =>
      'Prognostiserat saldo kan bli negativt';

  @override
  String get prognosisDebtWarning => 'Prognostiserad skuld kan öka';

  @override
  String get openPrognosis => 'Open prognosis';

  @override
  String get prognosisMarginLabel => 'Margin of error';

  @override
  String prognosisMarginDetail(String percent) {
    return '±$percent% uncertainty on amounts';
  }

  @override
  String get prognosisIncludeScheduled => 'Scheduled transactions';

  @override
  String get prognosisIncludeRecurring => 'Recurring transactions';

  @override
  String get prognosisIncludeBills => 'Subscriptions';

  @override
  String get prognosisIncludeIncome => 'Income';

  @override
  String get prognosisIncludeExpenses => 'Expenses';

  @override
  String get prognosisIncludeTransfers => 'Transfers';

  @override
  String get prognosisIncludeCreditCards => 'Kreditkort';

  @override
  String get prognosisEndOfNextMonth => 'End of next month';

  @override
  String get prognosisMinBalance => 'Min prognosis';

  @override
  String get prognosisMaxBalance => 'Max prognosis';

  @override
  String get prognosisExpectedBalance => 'Expected';

  @override
  String get prognosisSelectAccount => 'Account';

  @override
  String get prognosisBandLegend =>
      'Shaded band shows min–max range; line is expected';

  @override
  String get prognosisSummaryHint =>
      'Month-end balances from current balances, scheduled transactions, recurring items, and bills';

  @override
  String get prognosisHorizonLabel => 'Horizon';

  @override
  String get prognosisHorizonTwoWeeks => '2 weeks';

  @override
  String get prognosisHorizonEndOfMonth => 'End of month';

  @override
  String get prognosisHorizonMidNextMonth => 'Mid next month';

  @override
  String get prognosisHorizonEndOfNextMonth => 'Next month';

  @override
  String get prognosisHorizonTwoMonths => '2 months';

  @override
  String get prognosisHorizonThreeMonths => '3 months';

  @override
  String get prognosisHorizonSixMonths => '6 months';

  @override
  String get prognosisHorizonOneYear => '1 year';

  @override
  String get prognosisHorizonThreeYears => '3 years';

  @override
  String get prognosisHorizonFiveYears => '5 years';

  @override
  String get prognosisHorizonTenYears => '10 years';

  @override
  String get prognosisHorizonCustomDate => 'Pick a date';

  @override
  String prognosisHorizonUntil(String date) {
    return 'Until $date';
  }

  @override
  String get prognosisMilestoneThreeMonths => 'End of 3 months';

  @override
  String get prognosisMilestoneSixMonths => 'End of 6 months';

  @override
  String get prognosisMilestoneOneYear => 'End of 1 year';

  @override
  String get prognosisIncludeSources => 'Include in forecast';

  @override
  String get prognosisIncludeLiabilities => 'Lån och skulder';

  @override
  String prognosisCountsLine(String items) {
    return 'Räknar med: $items.';
  }

  @override
  String prognosisLeavesOutLine(String items) {
    return 'Lämnar utanför: $items.';
  }

  @override
  String get prognosisChangeSources => 'Ändra vad som räknas';

  @override
  String prognosisNegativeOn(String date) {
    return 'Negative on $date';
  }

  @override
  String get prognosisCurrentBalance => 'Current balance';

  @override
  String get aheadTitle => 'Framöver';

  @override
  String get aheadCushionTitle => 'Din buffert';

  @override
  String get aheadCushionHint => 'Saldot du aldrig vill hamna under.';

  @override
  String get aheadCushionBelow => 'Går under din buffert';

  @override
  String get aheadCushionAbove => 'Håller sig över din buffert';

  @override
  String aheadCushionLine(String amount) {
    return 'Din buffert, $amount';
  }

  @override
  String get aheadWhatIfTitle => 'Tänk om?';

  @override
  String get aheadWhatIfHint =>
      'Lägg till ett belopp för att se hur linjen ändras. Inget sparas.';

  @override
  String get aheadWhatIfAmount => 'Belopp';

  @override
  String get aheadWhatIfSignHint => 'Använd minus för pengar som går ut.';

  @override
  String get aheadWhatIfOnce => 'En gång';

  @override
  String get aheadWhatIfMonthly => 'Varje månad';

  @override
  String aheadWhatIfResult(String low, String base, String end) {
    return 'Lägsta punkten blir $low i stället för $base. Du slutar på $end.';
  }

  @override
  String get aheadWhatIfClear => 'Rensa';

  @override
  String get aheadJarsTitle => 'Burkar du fyller';

  @override
  String aheadJarProgress(String saved, String target) {
    return '$saved av $target';
  }

  @override
  String aheadJarReadyBy(String date) {
    return 'Klar senast $date';
  }

  @override
  String get aheadCushionField => 'Buffert';

  @override
  String get prognosisLowestPoint => 'Lägsta punkt';

  @override
  String get prognosisWhereItEnds => 'Slutsaldo';

  @override
  String get prognosisPredictedBalances => 'Predicted balances';

  @override
  String get noChangeVsLastMonth =>
      'Ingen förändring jämfört med förra månaden';

  @override
  String get newActivityThisMonth => 'Ny aktivitet denna månad';

  @override
  String percentVsLastMonth(String arrow, String percent) {
    return '$arrow$percent % jämfört med förra månaden';
  }

  @override
  String projectedSavingsHeadline(String amount) {
    return '$amount prognostiserat sparande denna månad';
  }

  @override
  String onPaceDetail(String amount) {
    return 'I takt för $amount sparat vid månadens slut';
  }

  @override
  String spendingOutpacingDetail(String amount) {
    return 'Utgifterna överstiger inkomsten med $amount';
  }

  @override
  String get accountsTitle => 'Konton';

  @override
  String get assetAccounts => 'Tillgångskonton';

  @override
  String get stocksAndFundsAccounts => 'Aktie- och fondkonton';

  @override
  String get liabilityAccounts => 'Skuldkonton';

  @override
  String get noAccountsFound => 'Inga konton hittades.';

  @override
  String get allAccounts => 'Alla konton';

  @override
  String get assetsOnly => 'Endast tillgångar';

  @override
  String get liabilitiesOnly => 'Endast skulder';

  @override
  String get accountName => 'Kontonamn';

  @override
  String get accountRoleDefault => 'Betalkonto';

  @override
  String get accountRoleShared => 'Delat konto';

  @override
  String get accountRoleSaving => 'Sparkonto';

  @override
  String get accountRoleCreditCard => 'Kreditkort';

  @override
  String get holdingAccountFundLabel => '(Fond)';

  @override
  String get holdingAccountStockLabel => '(Aktie)';

  @override
  String fireflyCannotEmpty(String fields) {
    return 'Firefly III kan inte tömma detta via sitt API: $fields. Lägg tillbaka det för att spara, eller ta bort det i Firefly III.';
  }

  @override
  String failedToUpdate(String error) {
    return 'Kunde inte uppdatera: $error';
  }

  @override
  String get name => 'Namn';

  @override
  String get transactionsTitle => 'Transaktioner';

  @override
  String get activityTitle => 'Aktivitet';

  @override
  String comingUpCount(int count) {
    return 'Kommande: $count';
  }

  @override
  String get needsCategoryChip => 'Behöver kategori';

  @override
  String get serverSetupTitle => 'Hej! Låt oss sätta upp allt';

  @override
  String get serverSetupSubtitle => 'Tre steg så är FireRaccoon redo.';

  @override
  String get serverSetupStepFirefly => '1. Firefly III';

  @override
  String get serverSetupStepYou => '2. Du';

  @override
  String get serverSetupStepLock => '3. Lås';

  @override
  String get serverSetupFireflyUrl => 'Firefly III-adress';

  @override
  String get serverSetupTokenLabel => 'Firefly personlig åtkomsttoken';

  @override
  String get serverSetupTokenHint =>
      'Klistra in den från Firefly, Alternativ, Profil';

  @override
  String get serverSetupAdminName => 'Administratörens namn';

  @override
  String get serverSetupAdminPassword => 'Administratörens lösenord';

  @override
  String get serverSetupAdminPasswordHint => 'Minst 10 tecken';

  @override
  String get serverSetupDataPassword => 'Datalösenord';

  @override
  String get serverSetupDataPasswordHint =>
      'Skyddar dina data på den här enheten. Skriv ner det, det går inte att återställa.';

  @override
  String get serverSetupSubmit => 'Skapa administratör och anslut';

  @override
  String get serverSetupInsecureTitle => 'Tillåt osäker HTTP';

  @override
  String get serverSetupInsecureHint =>
      'Endast för en server på ditt eget nätverk';

  @override
  String get serverShowPassword => 'Visa lösenord';

  @override
  String get serverHidePassword => 'Dölj lösenord';

  @override
  String serverUnlockUnreachable(String error) {
    return 'Kunde inte nå servern: $error';
  }

  @override
  String get serverUnlockLockedTitle => 'Lagringen är låst';

  @override
  String get serverUnlockLockedBody =>
      'Krypterade data hittades på den här servern. Sätt DATA_PASSWORD i din Docker Compose (eller dina secrets) till lagringslösenordet och starta om containern. Därefter loggar användarna bara in med sitt eget kontolösenord.';

  @override
  String get serverUnlockShowEmergency => 'Nödupplåsning (operatör)';

  @override
  String get serverUnlockHideEmergency => 'Dölj nödupplåsning';

  @override
  String get serverUnlockEmergencyHint =>
      'Låser bara upp den här processen. Använd hellre DATA_PASSWORD så behövs inte detta vid nästa omstart.';

  @override
  String get serverUnlockStoragePassword => 'Lagringslösenord';

  @override
  String get serverUnlockOnce => 'Lås upp en gång';

  @override
  String get serverUnlockCreateTitle => 'Skapa krypterad lagring';

  @override
  String get serverUnlockCreateBody =>
      'Inga krypterade data hittades. Välj ett lagringslösenord och sätt samma värde som DATA_PASSWORD i Compose så att omstarter låser upp automatiskt. Därefter anger användarna bara sitt kontolösenord.';

  @override
  String get serverUnlockNewPassword => 'Nytt lagringslösenord';

  @override
  String get serverUnlockNewPasswordHint => 'Minst 10 tecken';

  @override
  String get serverUnlockConfirm => 'Bekräfta lösenord';

  @override
  String get serverUnlockCreate => 'Skapa lagring';

  @override
  String get serverUnlockFirstTime => 'Första gången här? Skapa lagring';

  @override
  String get serverUnlockHaveStorage => 'Jag har redan lagring';

  @override
  String get serverUnlockCreateLinkBody =>
      'Välj ett lagringslösenord. Ställ sedan in samma värde som DATA_PASSWORD i Compose så att omstarter låser upp automatiskt. Användare anger sedan bara sitt kontolösenord.';

  @override
  String categoriesNeedCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner behöver en kategori.',
      one: '1 transaktion behöver en kategori.',
    );
    return '$_temp0';
  }

  @override
  String categoriesNeedCategoryInPeriod(
    int count,
    int inPeriod,
    String period,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaktioner behöver en kategori',
      one: '1 transaktion behöver en kategori',
    );
    return '$_temp0, $inPeriod i $period.';
  }

  @override
  String get categoriesSortIt => 'Sortera';

  @override
  String get raccoonNoteTagTidy => 'Städa upp';

  @override
  String get raccoonNoteTagPace => 'Håll takten';

  @override
  String get raccoonNoteTagJar => 'Nästan där';

  @override
  String get raccoonNoteTidyBody =>
      'Sorterar du dem blir alla siffror här tydligare.';

  @override
  String get raccoonNoteSortNow => 'Sortera nu';

  @override
  String raccoonNoteJarTitle(int percent, String name) {
    return '$percent % av $name sparat';
  }

  @override
  String raccoonNoteJarBody(String amount) {
    return '$amount kvar till målet.';
  }

  @override
  String get raccoonNoteJarCta => 'Titta i burken';

  @override
  String get raccoonNotePaceTitle => 'Utgifterna går fortare än månaden';

  @override
  String raccoonNotePaceBody(String amount) {
    return 'Du har spenderat $amount mer än månaden hittills motiverar.';
  }

  @override
  String get raccoonNotePaceCta => 'Öppna budgetar';

  @override
  String get raccoonNoteTagTopUp => 'Fyll på';

  @override
  String raccoonNoteTopUpTitle(String account, String amount, String date) {
    return 'Fyll på $account med $amount före $date';
  }

  @override
  String raccoonNoteTopUpBody(String low, String date, String payments) {
    return 'Det når $low den $date, efter $payments.';
  }

  @override
  String raccoonNoteTopUpIncome(String income, String date) {
    return '$income kommer in den $date.';
  }

  @override
  String get raccoonNoteTopUpCta => 'Se prognosen';

  @override
  String raccoonNoteCounter(int index, int total) {
    return 'Nästa lapp, $index av $total';
  }

  @override
  String get categoriesMoneyOut => 'Pengar ut';

  @override
  String get categoriesMoneyIn => 'Pengar in';

  @override
  String categoriesUsual(String amount) {
    return 'vanligt $amount';
  }

  @override
  String get categoryDetailThisMonth => 'Denna månad';

  @override
  String get categoryDetailUsualMonth => 'Vanlig månad';

  @override
  String get categoryDetailSixMonths => 'Senaste sex månaderna';

  @override
  String get categoryDetailWhere => 'Vart pengarna gick';

  @override
  String get categoryDetailLatest => 'Senaste';

  @override
  String categoryDetailTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count besök',
      one: '1 besök',
    );
    return '$_temp0';
  }

  @override
  String categoryDetailSeeAll(int count) {
    return 'Visa alla $count';
  }

  @override
  String get categoryDetailEmpty => 'Inget här än.';

  @override
  String categoriesBudgetMonthly(String amount) {
    return 'Budget $amount per månad';
  }

  @override
  String get filtersTooltip => 'Filter';

  @override
  String filteredBy(String account) {
    return 'Filtrerat på: $account';
  }

  @override
  String get balance => 'Saldo:';

  @override
  String get balanceCheckMode => 'Kontrollera saldo';

  @override
  String get balanceCheckExpected => 'Förväntat saldo';

  @override
  String get balanceCheckStatement => 'Ditt saldo';

  @override
  String get balanceCheckStatementHint => 'Ange saldo från kontoutdrag';

  @override
  String get accountsBankCheckTitle => 'Stäm av mot din bank';

  @override
  String get accountsBankCheckHint =>
      'Skriv in saldot i din bankapp. FireRaccoon jämför det med det som finns registrerat.';

  @override
  String get balanceCheckMatch => 'Saldona stämmer';

  @override
  String balanceCheckDifference(String amount) {
    return 'Skillnad: $amount';
  }

  @override
  String get balanceCheckEnterBalance => 'Ange ett saldo att jämföra';

  @override
  String get balanceCheckInvalidAmount => 'Ange ett giltigt belopp';

  @override
  String get balanceCheckSelectedBalance => 'Saldo från valda transaktioner';

  @override
  String get balanceCheckReconcile => 'Avstäm valda';

  @override
  String get balanceCheckReconciled => 'Valda transaktioner avstämda';

  @override
  String get balanceCheckNothingToReconcile =>
      'Inget att stämma av. Välj oavstämda transaktioner för att inkludera dem.';

  @override
  String get balanceCheckPaymentAccount => 'Betalkonto';

  @override
  String get balanceCheckPaybackDate => 'Återbetalningsdatum';

  @override
  String get balanceCheckSelectPaymentAccount => 'Välj betalkonto';

  @override
  String get balanceCheckNoPaymentAccounts => 'Inga giltiga betalkonton';

  @override
  String balanceCheckPaybackSummary(
    String amount,
    String account,
    String date,
  ) {
    return 'Återbetalning: $amount från $account den $date';
  }

  @override
  String get balanceCheckPaybackReconciled =>
      'Köp avstämda och återbetalningsöverföring skapad';

  @override
  String balanceCheckUnlinkedPaybacks(int count) {
    return 'Återbetalningar på kortet utan koppling till vad de täckte: $count';
  }

  @override
  String get balanceCheckNoEligiblePurchases => 'Välj minst ett kreditkortsköp';

  @override
  String get tooltipBalanceCheckMode => 'Jämför kontoutdragssaldo med Firefly';

  @override
  String get tooltipBalanceCheckIncludePending => 'Inkludera i saldokontroll';

  @override
  String get tooltipBalanceCheckExcludeReconciled =>
      'Exkludera från saldokontroll';

  @override
  String get transactionReconciled => 'Avstämd';

  @override
  String get partiallyReconciled => 'Delvis avstämd';

  @override
  String get tooltipTransactionReconciled => 'Verifierad mot ditt kontoutdrag';

  @override
  String get transactionReconciledUpdated => 'Avstämning uppdaterad';

  @override
  String failedToUpdateReconciliation(String error) {
    return 'Kunde inte uppdatera avstämning: $error';
  }

  @override
  String get reconciledFilter => 'Avstämning';

  @override
  String get reconciledFilterAll => 'Alla transaktioner';

  @override
  String get reconciledFilterReconciled => 'Endast avstämda';

  @override
  String get reconciledFilterUnreconciled => 'Endast ej avstämda';

  @override
  String get reconcile => 'Stäm av';

  @override
  String reconcileExpectedBalance(String amount) {
    return 'Förväntat saldo: $amount';
  }

  @override
  String get reconcileClickHint => 'Klicka för att stämma av';

  @override
  String get reconciliationTitle => 'Avstäm konto';

  @override
  String get reconciliationSubtitle => 'Matcha kontoutdraget med Firefly III';

  @override
  String get reconciliationAccount => 'Konto';

  @override
  String get reconciliationStartDate => 'Startdatum';

  @override
  String get reconciliationEndDate => 'Slutdatum';

  @override
  String get reconciliationStartBalance => 'Ingående saldo';

  @override
  String get reconciliationEndBalance => 'Utgående saldo';

  @override
  String get reconciliationStart => 'Starta avstämning';

  @override
  String get reconciliationRestart => 'Börja om';

  @override
  String get reconciliationOptions => 'Avstämningsalternativ';

  @override
  String get reconciliationGapZero =>
      'Markerade transaktioner matchar kontoutdraget.';

  @override
  String reconciliationGapPositive(String amount) {
    return 'Firefly har $amount mindre än kontoutdraget.';
  }

  @override
  String reconciliationGapNegative(String amount) {
    return 'Firefly har $amount mer än kontoutdraget.';
  }

  @override
  String get reconciliationStore => 'Spara avstämning';

  @override
  String get reconciliationStoreTitle => 'Spara avstämning?';

  @override
  String reconciliationStoreBody(int count) {
    return 'Markera $count transaktioner som avstämda.';
  }

  @override
  String get reconciliationCreateCorrectionTitle =>
      'Skapa korrigeringstransaktion?';

  @override
  String reconciliationCreateCorrectionBody(String amount) {
    return 'Det återstår en skillnad på $amount. FireRaccoon skapar en avstämningspost.';
  }

  @override
  String get reconciliationStored => 'Avstämning sparad';

  @override
  String reconciliationStoreFailed(String error) {
    return 'Kunde inte spara avstämning: $error';
  }

  @override
  String get reconciliationSelectAccount => 'Välj ett tillgångskonto';

  @override
  String get reconciliationInvalidBalances =>
      'Ange giltiga ingående och utgående saldon';

  @override
  String get reconciliationInvalidDateRange =>
      'Slutdatum måste vara samma dag eller senare än startdatum';

  @override
  String get reconciliationSelectTransactions =>
      'Markera minst en transaktion från kontoutdraget';

  @override
  String get reconciliationNoTransactions =>
      'Inga transaktioner hittades för perioden';

  @override
  String get reconciliationUnreconciled => 'Ej avstämd';

  @override
  String get reconciliationFutureTransaction => 'Efter periodens slut';

  @override
  String get futureTransactions => 'Framtida transaktioner';

  @override
  String get reconciliationOpenWizard => 'Avstäm konto';

  @override
  String get tooltipReconciliationWizard =>
      'Matcha transaktioner mot kontoutdraget';

  @override
  String get reconciliationUseFireflyBalances => 'Använd Firefly-saldon';

  @override
  String get reconciliationLoadingBalances => 'Hämtar saldon från Firefly…';

  @override
  String get reconciliationBalancesFilled => 'Saldon ifyllda från Firefly';

  @override
  String reconciliationBalancesFailed(String error) {
    return 'Kunde inte hämta saldon: $error';
  }

  @override
  String get notAvailable => 'Saknas';

  @override
  String get groupBy => 'Gruppera efter';

  @override
  String get groupByDate => 'Gruppera efter datum';

  @override
  String get groupByAccount => 'Gruppera efter konto';

  @override
  String get groupByPayee => 'Gruppera efter mottagare';

  @override
  String get groupByType => 'Gruppera efter typ';

  @override
  String get groupByCategory => 'Gruppera efter kategori';

  @override
  String get filterAccount => 'Filtrera konto';

  @override
  String get amount => 'Belopp';

  @override
  String get accounts => 'Konton';

  @override
  String get description => 'Beskrivning';

  @override
  String get sourceAccount => 'Källkonto';

  @override
  String get fromAccount => 'Från';

  @override
  String get destinationAccount => 'Målkonto';

  @override
  String get toAccount => 'Till';

  @override
  String get payee => 'Mottagare';

  @override
  String get savingNotSupported => 'Sparning stöds inte i skrivskyddat läge.';

  @override
  String transactionDateCategory(String category, String date) {
    return '$category · $date';
  }

  @override
  String foreignAmount(String amount) {
    return '($amount)';
  }

  @override
  String get budgetsTitle => 'Budgetar';

  @override
  String get subscriptionsTitle => 'Subscriptions & Recurring';

  @override
  String get newSubscription => 'New Subscription';

  @override
  String get createSubscription => 'Create Subscription';

  @override
  String get editSubscription => 'Edit Subscription';

  @override
  String get subscriptionCreated => 'Subscription created.';

  @override
  String subscriptionDeleted(String name) {
    return 'Subscription \"$name\" deleted.';
  }

  @override
  String failedToCreateSubscription(String error) {
    return 'Failed to create subscription: $error';
  }

  @override
  String failedToUpdateSubscription(String error) {
    return 'Failed to update subscription: $error';
  }

  @override
  String failedToDeleteSubscription(String error) {
    return 'Failed to delete subscription: $error';
  }

  @override
  String get deleteSubscription => 'Delete Subscription';

  @override
  String deleteSubscriptionConfirmBody(String name) {
    return 'Are you sure you want to delete the subscription \"$name\"? This action cannot be undone.';
  }

  @override
  String get noSubscriptionsFound => 'No subscriptions found.';

  @override
  String get subscriptionInactive => 'Inactive';

  @override
  String get subscriptionActive => 'Active';

  @override
  String get mandatoryFields => 'Mandatory fields';

  @override
  String get optionalFields => 'Optional fields';

  @override
  String get minimumAmount => 'Minimum amount';

  @override
  String get maximumAmount => 'Maximum amount';

  @override
  String get startDate => 'Start date';

  @override
  String get nextPayment => 'Nästa betalning';

  @override
  String get payeeSortLabel => 'Sortera';

  @override
  String get payeeSortSpent => 'Mest spenderat';

  @override
  String get payeeSortRecent => 'Senaste';

  @override
  String get payeeSortName => 'A till Ö';

  @override
  String payeePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count betalningar',
      one: '1 betalning',
    );
    return '$_temp0';
  }

  @override
  String payeeLastPaid(String date) {
    return 'Senast betald $date';
  }

  @override
  String get payeeEachTime => 'Varje gång';

  @override
  String get payeeUsualCategory => 'Brukar hamna under';

  @override
  String get payeeNeedsCategory => 'Behöver en kategori';

  @override
  String get payeeRecent => 'Senaste betalningar';

  @override
  String get payeeNoPayments => 'Inga betalningar ännu';

  @override
  String get payeeSeeTransactions => 'Visa transaktioner';

  @override
  String get payeeMonthly => 'Månad för månad';

  @override
  String get subscriptionsEveryMonth => 'Varje månad';

  @override
  String get subscriptionsEveryYear => 'Varje år';

  @override
  String subscriptionsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prenumerationer',
      one: '1 prenumeration',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsCalendarTitle(String month) {
    return '$month, dag för dag';
  }

  @override
  String get subscriptionsCalendarLegend => 'Pengar ut';

  @override
  String get repeats => 'Repeats';

  @override
  String get skip => 'Skip';

  @override
  String get skipHelp =>
      'Use skip to create bi-monthly (skip = 1) or other custom intervals.';

  @override
  String get endDate => 'End date';

  @override
  String get endDateHelp =>
      'Optional. The subscription is expected to end on this date.';

  @override
  String get extensionDate => 'Extension date';

  @override
  String get extensionDateHelp =>
      'Optional. The subscription must be extended (or cancelled) on or before this date.';

  @override
  String get group => 'Group';

  @override
  String get notesMarkdownHint => 'This field supports Markdown.';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatQuarterly => 'Quarterly';

  @override
  String get repeatHalfYear => 'Half-year';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String subscriptionAmountRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get tabSubscriptions => 'Subscriptions';

  @override
  String get tabRecurringTransactions => 'Recurring transactions';

  @override
  String get badgeSubscription => 'Subscription';

  @override
  String get badgeRecurringTransaction => 'Recurring transaction';

  @override
  String get subscriptionsShowLabel => 'Visa';

  @override
  String get subscriptionsFilterSubscriptions => 'Prenumerationer';

  @override
  String get subscriptionsFilterRepeating => 'Återkommande transaktioner';

  @override
  String subscriptionsWriteAheadFootnote(int count) {
    return 'Återkommande transaktioner skrivs in i liggaren $count dagar i förväg. Ändra det i inställningarna.';
  }

  @override
  String get subscriptionsWriteAheadOffFootnote =>
      'Återkommande transaktioner skrivs inte in i förväg. Ändra det i inställningarna.';

  @override
  String get recurringTransactionPause => 'Pausa';

  @override
  String get recurringTransactionResume => 'Återuppta';

  @override
  String get recurringTransactionPaused => 'Pausad';

  @override
  String recurringTransactionPausedMessage(String name) {
    return 'Återkommande transaktionen \"$name\" pausad.';
  }

  @override
  String recurringTransactionResumedMessage(String name) {
    return 'Återkommande transaktionen \"$name\" återupptagen.';
  }

  @override
  String get addSubscription => 'Subscription';

  @override
  String get addRecurringTransaction => 'Recurring';

  @override
  String get noSubscriptionsOrRecurrencesFound =>
      'No subscriptions or recurring transactions found.';

  @override
  String get newRecurringTransaction => 'New Recurring Transaction';

  @override
  String get createRecurringTransaction => 'Create Recurring Transaction';

  @override
  String get editRecurringTransaction => 'Edit Recurring Transaction';

  @override
  String get recurringTransactionCreated => 'Recurring transaction created.';

  @override
  String recurringTransactionDeleted(String name) {
    return 'Recurring transaction \"$name\" deleted.';
  }

  @override
  String failedToCreateRecurringTransaction(String error) {
    return 'Failed to create recurring transaction: $error';
  }

  @override
  String failedToUpdateRecurringTransaction(String error) {
    return 'Failed to update recurring transaction: $error';
  }

  @override
  String failedToDeleteRecurringTransaction(String error) {
    return 'Failed to delete recurring transaction: $error';
  }

  @override
  String get deleteRecurringTransaction => 'Delete Recurring Transaction';

  @override
  String deleteRecurringTransactionConfirmBody(String name) {
    return 'Are you sure you want to delete the recurring transaction \"$name\"? This action cannot be undone.';
  }

  @override
  String get noRecurringTransactionsFound => 'No recurring transactions found.';

  @override
  String get recurringTransactionInactive => 'Inactive';

  @override
  String get mandatoryRecurrenceFields => 'Mandatory recurrence information';

  @override
  String get optionalRecurrenceFields => 'Optional recurrence information';

  @override
  String get mandatoryTransactionFields => 'Mandatory transaction information';

  @override
  String get optionalTransactionFields => 'Optional transaction information';

  @override
  String get recurrenceTitle => 'Title';

  @override
  String get firstDate => 'First date';

  @override
  String get firstDateHelp =>
      'Indicate the first expected recurrence. This must be in the future.';

  @override
  String get typeOfRepetition => 'Type of repetition';

  @override
  String get typeOfRepetitionHelp =>
      'Change the first date to see more options.';

  @override
  String get weekendHandling => 'Weekend';

  @override
  String get weekendCreateAnyway => 'Just create the transaction';

  @override
  String get weekendSkip => 'Do not create a transaction';

  @override
  String get weekendPreviousFriday => 'Skip to the previous Friday';

  @override
  String get weekendNextMonday => 'Skip to the next Monday';

  @override
  String get weekendHelp =>
      'What should Firefly III do when the recurring transaction falls on a Saturday or Sunday?';

  @override
  String get repetitionEnds => 'Repetition ends';

  @override
  String get repeatForever => 'Repeat forever';

  @override
  String get repeatUntilDate => 'Repeat until date';

  @override
  String get repeatCount => 'Repeat a fixed number of times';

  @override
  String get numberOfRepetitions => 'Number of repetitions';

  @override
  String get applyRules => 'Apply rules';

  @override
  String get applyRulesHelp =>
      'Whether to fire rules after creating each transaction.';

  @override
  String get recurrenceDescription => 'Recurring transaction description';

  @override
  String get repeatDaily => 'Daily';

  @override
  String get repeatNdom => 'Monthly on nth weekday';

  @override
  String recurrenceAmount(String amount) {
    return '$amount';
  }

  @override
  String get tooltipOpenSubscriptions =>
      'Öppna återkommande abonnemang och räkningar.';

  @override
  String get subscriptionsTitleRaccoon => 'Recurring Raids & Schedules';

  @override
  String get newSubscriptionRaccoon => 'New Recurring Raid';

  @override
  String get piggyBanksTitle => 'Piggy banks';

  @override
  String get newPiggyBank => 'New piggy bank';

  @override
  String get createPiggyBank => 'Create piggy bank';

  @override
  String get editPiggyBank => 'Edit piggy bank';

  @override
  String get piggyBankCreated => 'Piggy bank created.';

  @override
  String piggyBankDeleted(String name) {
    return 'Piggy bank \"$name\" deleted.';
  }

  @override
  String failedToCreatePiggyBank(String error) {
    return 'Failed to create piggy bank: $error';
  }

  @override
  String failedToUpdatePiggyBank(String error) {
    return 'Failed to update piggy bank: $error';
  }

  @override
  String failedToDeletePiggyBank(String error) {
    return 'Failed to delete piggy bank: $error';
  }

  @override
  String get deletePiggyBank => 'Delete piggy bank';

  @override
  String deletePiggyBankConfirmBody(String name) {
    return 'Are you sure you want to delete the piggy bank \"$name\"? This action cannot be undone.';
  }

  @override
  String get noPiggyBanksFound => 'No piggy banks found.';

  @override
  String get targetAmount => 'Target amount';

  @override
  String get piggyBankCurrencyHelp =>
      'Piggy banks can only save money in a single currency.';

  @override
  String get saveOnAccounts => 'Save on account(s)';

  @override
  String get piggyBankAccountsHelp =>
      'Only accounts that use the previously selected currency will be accepted.';

  @override
  String get targetDate => 'Target date';

  @override
  String get targetDateHelp => 'The date you intend to finish saving money.';

  @override
  String get accountGroupDefaultAssets => 'Default asset accounts';

  @override
  String get accountGroupSavings => 'Savings accounts';

  @override
  String get accountGroupCash => 'Cash wallets';

  @override
  String get accountGroupLiabilities => 'Liabilities';

  @override
  String get selectAtLeastOneAccount => 'Select at least one account.';

  @override
  String piggyBankProgress(String current, String target) {
    return '$current / $target';
  }

  @override
  String jarsSummary(String saved, String target, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count burkar',
      one: '1 burk',
    );
    return '$saved undan av $target, i $_temp0';
  }

  @override
  String get jarFull => 'Full';

  @override
  String get jarAddMoney => 'Lägg till pengar';

  @override
  String get jarTakeOut => 'Ta ut lite';

  @override
  String get jarUpdated => 'Burken uppdaterad.';

  @override
  String jarUpdateFailed(String error) {
    return 'Kunde inte uppdatera burken: $error';
  }

  @override
  String jarFilledIn(String month) {
    return 'Full i $month';
  }

  @override
  String get jarNoPace => 'Ingen spartakt än';

  @override
  String get jarPace => 'Takt';

  @override
  String get jarGoal => 'Mål';

  @override
  String get jarSavedSoFar => 'Sparat';

  @override
  String get jarLeftToSave => 'Kvar att spara';

  @override
  String jarMonthlyAmount(String amount) {
    return '$amount i månaden';
  }

  @override
  String get jarMovesTitle => 'Rörelser';

  @override
  String get jarNoMoves => 'Inga rörelser än.';

  @override
  String get jarMoveIn => 'Till burken';

  @override
  String get jarMoveOut => 'Uttaget';

  @override
  String get jarShowTransactions => 'Visa transaktioner';

  @override
  String jarHistoryUnavailable(String error) {
    return 'Kunde inte läsa in rörelserna: $error';
  }

  @override
  String jarChartLabel(String name, String saved, String target) {
    return '$name: $saved sparat av $target';
  }

  @override
  String get jarClosePanel => 'Stäng';

  @override
  String jarRaccoonNote(String name, int percent, int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months månader till',
      one: 'En månad till',
    );
    return '$name är $percent % full. $_temp0 på $amount så är den klar.';
  }

  @override
  String get piggyBanksTitleRaccoon => 'Mini Stashes';

  @override
  String get newPiggyBankRaccoon => 'New Mini Stash';

  @override
  String get newBudget => 'Ny budget';

  @override
  String get deleteBudget => 'Radera budget';

  @override
  String deleteBudgetMessage(String name) {
    return 'Är du säker på att du vill radera \"$name\"?';
  }

  @override
  String budgetDeleted(String name) {
    return 'Budget \"$name\" raderad.';
  }

  @override
  String get budgetSuggestionsTitle => 'Värt ett beslut';

  @override
  String get budgetSuggestionsSubtitle =>
      'Tvättbjörnen har sett dessa mönster. Ett tryck för att agera, eller låt dem vara.';

  @override
  String budgetSuggestionRaiseTitle(String months, String window) {
    return 'Över gränsen $months av de senaste $window månaderna';
  }

  @override
  String budgetSuggestionRaiseBody(String average, String limit) {
    return 'Du spenderar i snitt $average mot en gräns på $limit. En gräns du klarar av är mer användbar än en du alltid bryter.';
  }

  @override
  String budgetSuggestionLowerTitle(String percent, String window) {
    return 'Aldrig över $percent av gränsen de senaste $window månaderna';
  }

  @override
  String budgetSuggestionLowerBody(String peak, String limit, String freed) {
    return 'Högsta månaden var $peak mot en gräns på $limit. En lägre gräns frigör $freed per månad utan större risk.';
  }

  @override
  String budgetSuggestionAccept(String amount) {
    return 'Sätt till $amount';
  }

  @override
  String get budgetSuggestionLeave => 'Låt bli';

  @override
  String failedToDeleteBudget(String error) {
    return 'Kunde inte radera budget: $error';
  }

  @override
  String get spent => 'Spenderat';

  @override
  String ofAmount(String amount) {
    return 'av $amount';
  }

  @override
  String overBudget(String amount) {
    return '$amount över budget';
  }

  @override
  String leftInBudget(String amount) {
    return '$amount kvar';
  }

  @override
  String get budgetPaceAhead => 'Före takten';

  @override
  String budgetLandsNear(String amount) {
    return 'Landar runt $amount';
  }

  @override
  String budgetPerDayLeft(String amount) {
    return '$amount per dag kvar';
  }

  @override
  String get budgetTodayMark => 'Var dagens datum hamnar i perioden';

  @override
  String get budgetYearTitle => 'Året hittills';

  @override
  String budgetYearSummary(int within, int total) {
    return 'Inom gränsen $within gånger av $total i år';
  }

  @override
  String get budgetYearLegendUnder => 'Under 90 %';

  @override
  String get budgetYearLegendNear => '90 till 100 %';

  @override
  String get budgetYearLegendOver => 'Över gränsen';

  @override
  String get budgetYearBudgetColumn => 'Budget';

  @override
  String get budgetYearTotalColumn => 'År';

  @override
  String get budgetYearCurrentMonthNote =>
      'Månaden med ram är inte slut än, så den räknas inte.';

  @override
  String budgetOverInMonths(int over, int total) {
    return 'Över i $over av $total månader';
  }

  @override
  String get budgetNeverOverThisYear => 'Aldrig över i år';

  @override
  String get budgetOverThisYear => 'Över i år';

  @override
  String budgetMonthAverage(String amount) {
    return 'Snitt $amount i månaden';
  }

  @override
  String get budgetMonthPickHint =>
      'Välj en månad för att se dess transaktioner.';

  @override
  String get budgetMonthBackToPeriod => 'Tillbaka till perioden';

  @override
  String get budgetMonthBarsTitle => 'Varje månad i år, mot gränsen';

  @override
  String get budgetMonthBarsLimitNote =>
      'Strecket på varje stapel är månadens gräns.';

  @override
  String budgetMonthBarTooltip(String month, String spent, String limit) {
    return '$month: $spent av $limit';
  }

  @override
  String budgetYearCellLabel(String name, String month, int percent) {
    return '$name, $month: $percent % använt';
  }

  @override
  String budgetSummaryTitle(String period) {
    return 'Använt hittills, $period';
  }

  @override
  String budgetSummaryUsed(String spent, String limit) {
    return '$spent av $limit';
  }

  @override
  String budgetSummaryPerDay(String amount) {
    return 'Du kan fortfarande spendera $amount per dag över alla budgetar';
  }

  @override
  String budgetPerPeriod(String amount, String period) {
    return '$amount per $period';
  }

  @override
  String budgetLimitForPeriod(String amount, String period) {
    return '$amount för $period';
  }

  @override
  String get budgetCadenceDaily => 'dag';

  @override
  String get budgetCadenceWeekly => 'vecka';

  @override
  String get budgetCadenceMonthly => 'månad';

  @override
  String get budgetCadenceQuarterly => 'kvartal';

  @override
  String get budgetCadenceHalfYear => 'halvår';

  @override
  String get budgetCadenceYearly => 'år';

  @override
  String get budgetAmount => 'Budgetbelopp';

  @override
  String get editBudget => 'Redigera budget';

  @override
  String get createBudget => 'Skapa budget';

  @override
  String get createPayee => 'Skapa mottagare';

  @override
  String get createCategory => 'Skapa kategori';

  @override
  String get budgetLimit => 'Budgetgräns';

  @override
  String get autoBudget => 'Auto-budgetbelopp';

  @override
  String get budgetAmountMode => 'Gränstyp';

  @override
  String get budgetAmountModeAuto => 'Återkommande period';

  @override
  String get budgetAmountModeDateRange => 'Fast datumintervall';

  @override
  String get budgetAmountModeNone => 'Inget belopp';

  @override
  String get budgetRepeatPeriod => 'Upprepas varje';

  @override
  String get budgetAutoType => 'Auto-budgetbeteende';

  @override
  String get budgetAutoTypeReset => 'Återställ varje period';

  @override
  String get budgetAutoTypeRollover => 'Rulla över oanvänt';

  @override
  String get budgetAutoTypeAdjusted => 'Justera efter utgifter';

  @override
  String get budgetAutoTypeNone => 'Ingen';

  @override
  String get budgetActive => 'Aktiv';

  @override
  String get budgetPeriodDaily => 'Dagligen';

  @override
  String get budgetPeriodWeekly => 'Veckovis';

  @override
  String get budgetPeriodMonthly => 'Månadsvis';

  @override
  String get budgetPeriodQuarterly => 'Kvartalsvis';

  @override
  String get budgetPeriodHalfYear => 'Halvårsvis';

  @override
  String get budgetPeriodYearly => 'Årsvis';

  @override
  String get tooltipBudgetAmountMode =>
      'Återkommande auto-budget, fast intervall eller ingen gräns';

  @override
  String get tooltipBudgetRepeatPeriod =>
      'Hur ofta budgetbeloppet gäller (t.ex. månadsvis)';

  @override
  String get tooltipBudgetAutoType =>
      'Vad som händer i början av varje budgetperiod';

  @override
  String get tooltipBudgetStartDate => 'Första dag gränsen gäller';

  @override
  String get tooltipBudgetEndDate => 'Sista dag gränsen gäller';

  @override
  String get tooltipBudgetActive =>
      'Inaktiva budgetar döljs som standard i Firefly';

  @override
  String get tooltipBudgetNotes => 'Valfria anteckningar för budgeten';

  @override
  String get tooltipBudgetCurrency => 'Valuta för budgetbeloppet';

  @override
  String get clearFilters => 'Rensa filter';

  @override
  String get overview => 'Översikt';

  @override
  String get allTypes => 'Alla typer';

  @override
  String get expensesFilter => 'Utgifter';

  @override
  String get transfers => 'Överföringar';

  @override
  String get expensePeriodAll => 'All tid';

  @override
  String get dashboardPeriodThisWeek => 'Denna vecka';

  @override
  String get dashboardPeriodLastWeek => 'Förra veckan';

  @override
  String get dashboardPeriodThisMonth => 'Denna månad';

  @override
  String get dashboardPeriodLastMonth => 'Förra månaden';

  @override
  String get dashboardPeriodThisQuarter => 'Detta kvartal';

  @override
  String get dashboardPeriodLastQuarter => 'Förra kvartalet';

  @override
  String get dashboardPeriodThisYear => 'I år';

  @override
  String get dashboardPeriodLastYear => 'Förra året';

  @override
  String get dashboardPeriodLast2Years => 'Senaste 2 åren';

  @override
  String get dashboardPeriodLast5Years => 'Senaste 5 åren';

  @override
  String get dashboardPeriodLast10Years => 'Senaste 10 åren';

  @override
  String get dashboardPeriodAll => 'Allt';

  @override
  String get periodPrevious => 'Föregående period';

  @override
  String get periodNext => 'Nästa period';

  @override
  String get periodChoose => 'Välj period';

  @override
  String get periodLengthWeek => 'Vecka';

  @override
  String get periodLengthMonth => 'Månad';

  @override
  String get periodLengthQuarter => 'Kvartal';

  @override
  String get periodLengthYear => 'År';

  @override
  String periodWeekLabel(int week, int year) {
    return 'Vecka $week, $year';
  }

  @override
  String get deltaComparisonPreviousWeek => 'föregående vecka';

  @override
  String get deltaComparisonPreviousMonth => 'föregående månad';

  @override
  String get deltaComparisonPreviousQuarter => 'föregående kvartal';

  @override
  String get deltaComparisonPreviousYear => 'föregående år';

  @override
  String get deltaComparisonPrevious2Years => 'föregående 2 år';

  @override
  String get deltaComparisonPrevious5Years => 'föregående 5 år';

  @override
  String get deltaComparisonPrevious10Years => 'föregående 10 år';

  @override
  String get deltaComparisonCustomPeriod => 'föregående period';

  @override
  String noChangeVsComparisonPeriod(String period) {
    return 'Ingen förändring jämfört med $period';
  }

  @override
  String newActivityVsComparisonPeriod(String period) {
    return 'Ny aktivitet jämfört med $period';
  }

  @override
  String percentVsComparisonPeriod(
    String arrow,
    String percent,
    String period,
  ) {
    return '$arrow$percent% jämfört med $period';
  }

  @override
  String get dateRangeSeparator => '–';

  @override
  String get dateEllipsis => '…';

  @override
  String get projectionTitle => 'Prognos';

  @override
  String get projectedBalance => 'Prognostiserat saldo';

  @override
  String get visualization => 'Visualisering';

  @override
  String get parameters => 'Parametrar';

  @override
  String predictedBalances(String period) {
    return 'Prognostiserade saldon · $period';
  }

  @override
  String get noAccountsLoaded => 'Inga konton inlästa';

  @override
  String get scenarioSummary => 'Scenarioöversikt';

  @override
  String nowAmount(String amount) {
    return 'nu $amount';
  }

  @override
  String get worstCase => 'Värsta fall';

  @override
  String get expected => 'Förväntat';

  @override
  String get bestCase => 'Bästa fall';

  @override
  String get moveSliderToSeeImpact => 'Flytta reglaget för att se effekten';

  @override
  String whatIfImpact(String amount, String period) {
    return '+$amount under $period';
  }

  @override
  String get projectionPeriod3Months => '3 månader';

  @override
  String get projectionPeriod6Months => '6 månader';

  @override
  String get projectionPeriod1Year => '1 år';

  @override
  String get projectionPeriod3Years => '3 år';

  @override
  String get projectionTypeSavings => 'Sparkvot';

  @override
  String get projectionTypeCompound => 'Ränta på ränta';

  @override
  String get projectionTypePortfolio => 'Portfölj (volatil)';

  @override
  String get projectionTypeCashflow => 'Kassaflöde';

  @override
  String get projectionTypeSavingsDesc =>
      'Linjär prognos baserad på ditt historiska nettosparande';

  @override
  String get projectionTypeCompoundDesc =>
      'Saldo växer med ränta på ränta plus insättningar';

  @override
  String get projectionTypePortfolioDesc =>
      'Förväntad avkastning med värsta/bästa band baserat på volatilitet';

  @override
  String get projectionTypeCashflowDesc =>
      'Inkomst minus utgifter med diskretionära justeringar';

  @override
  String get chartStyleFan => 'Solfjädersdiagram';

  @override
  String get chartStyleLines => 'Tre linjer';

  @override
  String get chartStyleScenarios => 'Scenariokort';

  @override
  String get whatIfSpending => 'Tänk om-utgifter';

  @override
  String get annualReturn => 'Årlig avkastning';

  @override
  String get volatility => 'Volatilitet';

  @override
  String projectionAlertLiability(String name, String balance) {
    return 'I värsta fall kan $name nå $balance tidigare än väntat.';
  }

  @override
  String get projectionAlertBelowZero =>
      'Värsta prognosen går under noll inom vald period.';

  @override
  String get projectionAlertActionLiability =>
      'Överväg att flytta medel från ett sparkonto.';

  @override
  String get projectionAlertActionSpending =>
      'Granska diskretionära utgifter eller öka sparandet.';

  @override
  String get confirmTypeWord => 'Skriv ';

  @override
  String get confirmToConfirm => ' för att bekräfta:';

  @override
  String get confirmHint => 'Skriv ordet ovan…';

  @override
  String currencyPair(String name, String symbol) {
    return '$name ($symbol)';
  }

  @override
  String budgetSpentFraction(String spent, String total) {
    return '$spent / $total';
  }

  @override
  String get editAccount => 'Redigera konto';

  @override
  String get editAction => 'Redigera';

  @override
  String get filterAllShort => 'Alla';

  @override
  String get filterAssetsShort => 'Tillgångar';

  @override
  String get filterLiabilitiesShort => 'Skulder';

  @override
  String get showInactiveAccounts => 'Visa inaktiva konton';

  @override
  String get showInactiveAccountsShort => 'Inaktiva';

  @override
  String get accountInactive => 'Inaktiv';

  @override
  String get unknown => 'Okänd';

  @override
  String showingTransactionsOfTotal(int loaded, int total) {
    return 'Visar $loaded av $total transaktioner';
  }

  @override
  String transactionsCount(int count) {
    return '$count transaktioner';
  }

  @override
  String get oneTransaction => '1 transaktion';

  @override
  String deleteBudgetConfirmBody(String name) {
    return 'Är du säker på att du vill radera budgeten \"$name\"? Detta kan inte ångras.';
  }

  @override
  String get scrollForMore => 'Scrolla för mer…';

  @override
  String get noTransactionsMatchFilters =>
      'Inga transaktioner matchar de aktuella filtren.';

  @override
  String get category => 'Kategori';

  @override
  String get totalSpentPeriod => 'Totalt spenderat denna period';

  @override
  String get totalIncomePeriod => 'Total inkomst denna period';

  @override
  String get totalTransferredPeriod => 'Totalt överfört denna period';

  @override
  String get totalPeriod => 'Totalt denna period';

  @override
  String get volatilityUncertainty => 'Volatilitet / osäkerhet';

  @override
  String get editTransaction => 'Redigera transaktion';

  @override
  String get newDeposit => 'Create new deposit';

  @override
  String get editDeposit => 'Edit deposit';

  @override
  String get newWithdrawal => 'Create new withdrawal';

  @override
  String get editWithdrawal => 'Edit withdrawal';

  @override
  String get newTransfer => 'Create new transfer';

  @override
  String get editTransfer => 'Edit transfer';

  @override
  String get revenueAccount => 'Revenue account';

  @override
  String get assetAccount => 'Asset account';

  @override
  String get expenseAccount => 'Expense account';

  @override
  String get expenseLabel => 'Utgift';

  @override
  String get tallyIntoJars => 'Till burkarna';

  @override
  String tallyPaymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count betalningar',
      one: '1 betalning',
    );
    return '$_temp0';
  }

  @override
  String tallyJarMoveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flyttar',
      one: '1 flytt',
    );
    return '$_temp0';
  }

  @override
  String get transactionTypeDeposit => 'Insättning';

  @override
  String get transactionTypeWithdrawal => 'Uttag';

  @override
  String get transactionTypeTransfer => 'Överföring';

  @override
  String get dataAndLoading => 'Data och inläsning';

  @override
  String get transactionPageSize => 'Transaktioner per sida';

  @override
  String get transactionPageSizeDescription =>
      'Hur många transaktioner som laddas vid varje scroll. Gäller transaktionslistan.';

  @override
  String transactionPageSizeValue(int count) {
    return '$count per sida';
  }

  @override
  String get customDateRange => 'Anpassat intervall';

  @override
  String get pickDates => 'Välj datum';

  @override
  String get budgetStatusOnTrack => 'Inom budget';

  @override
  String get budgetStatusOver => 'Över budget';

  @override
  String whatIfCutSpending(int percent) {
    return 'Vad händer om jag minskar diskretionära utgifter med $percent %?';
  }

  @override
  String get usesAveragePatterns =>
      'Använder dina genomsnittliga inkomst- och utgiftsmönster från transaktioner.';

  @override
  String get historicalNetSavingsNote =>
      'Baserat på historiskt nettobesparing. Justera osäkerheten för att bredda eller smalna av bandet.';

  @override
  String get accountFilterLabel => 'Konto';

  @override
  String get noTransactionsForBudget => 'Inga transaktioner för denna budget.';

  @override
  String get noTransactionsForAccount => 'Inga transaktioner för detta konto.';

  @override
  String get deleteAccount => 'Ta bort konto';

  @override
  String deletePayeeConfirmBody(String name) {
    return 'Ta bort betalningsmottagaren \"$name\"? Firefly III tar också bort alla transaktioner med mottagaren, och de återkommande transaktioner som använder den. Detta kan inte ångras.';
  }

  @override
  String deleteAccountConfirmBody(String name) {
    return 'Ta bort kontot \"$name\"? Firefly III tar också bort alla transaktioner till och från kontot, och de återkommande transaktioner som använder det. Detta kan inte ångras.';
  }

  @override
  String accountDeleted(String name) {
    return 'Kontot \"$name\" har tagits bort.';
  }

  @override
  String failedToDeleteAccount(String error) {
    return 'Det gick inte att ta bort kontot: $error';
  }

  @override
  String get budgetNameHint => 'Budgetnamn';

  @override
  String budgetAmountWithSymbol(String symbol) {
    return 'Budgetbelopp ($symbol)';
  }

  @override
  String get chartLegendActual => 'Faktisk';

  @override
  String get chartLegendWorst => 'Sämst';

  @override
  String get chartLegendBest => 'Bäst';

  @override
  String get chartLegendWorstBest => 'Sämst ↔ Bäst';

  @override
  String get today => 'idag';

  @override
  String get mcpServer => 'MCP-server';

  @override
  String mcpStatusFailed(String error) {
    return 'Misslyckades: $error';
  }

  @override
  String mcpStatusRunning(int port) {
    return 'Kör på port $port';
  }

  @override
  String get mcpStatusStarting => 'Startar…';

  @override
  String get mcpStatusNoKeys => 'Inga agentnycklar än, så servern är vilande';

  @override
  String get mcpAgentKeys => 'Agentnycklar';

  @override
  String get mcpAgentKeysHint =>
      'Agenter autentiserar sig med en FireRaccoon-nyckel, inte med din Firefly III-token. Varje nyckel agerar som personen som skapade den.';

  @override
  String get mcpNoAgentKeys => 'Inga agentnycklar än';

  @override
  String get mcpCreateKey => 'Skapa nyckel';

  @override
  String get mcpKeyLabel => 'Etikett';

  @override
  String get mcpKeyLabelHint => 'Claude Desktop';

  @override
  String get mcpKeyIssuedTitle => 'Kopiera din agentnyckel';

  @override
  String get mcpForgetKey => 'Glöm den här nyckeln';

  @override
  String get mcpPickKeyTitle => 'Vilken nyckel ska användas?';

  @override
  String get mcpWithoutKey => 'Utan nyckel';

  @override
  String get mcpShowKey => 'Visa nyckel';

  @override
  String get mcpKeyNotRecoverable =>
      'Den här nyckeln skapades innan nycklar kunde läsas upp igen. Återkalla den och skapa en ny.';

  @override
  String get mcpKeyIssuedBody =>
      'Klistra in detta i din MCP-klient som initialize.params.apiKey, eller ange FIRERACCOON_API_KEY. Du kan öppna den igen senare från den här listan.';

  @override
  String get mcpCopyKey => 'Kopiera';

  @override
  String get mcpKeyCopied => 'Agentnyckeln kopierad';

  @override
  String get mcpRevokeKey => 'Återkalla';

  @override
  String get mcpRevokeKeyTitle => 'Återkalla agentnyckeln?';

  @override
  String mcpRevokeKeyBody(String label) {
    return '$label slutar fungera direkt och dess öppna anslutningar bryts.';
  }

  @override
  String mcpKeyCreatedAt(String date) {
    return 'Skapad $date';
  }

  @override
  String mcpKeyRevokedAt(String date) {
    return 'Återkallad $date';
  }

  @override
  String get mcpServerCredentials => 'Inloggningsuppgifter för MCP-servern';

  @override
  String get mcpAddress => 'Adress';

  @override
  String get mcpNotRunning => 'Körs inte';

  @override
  String get mcpAuthParameter => 'Autentiseringsparameter';

  @override
  String get mcpTransportLabel => 'Transport';

  @override
  String get mcpTransportTcp => 'TCP (endast localhost)';

  @override
  String get mcpCopyConnection => 'Kopiera anslutningsuppgifter';

  @override
  String get mcpConnectionCopied => 'Anslutningsuppgifter kopierade';

  @override
  String mcpKeyLastUsedAt(String date) {
    return 'Senast använd $date';
  }

  @override
  String get mcpKeyNeverUsed => 'Aldrig använd';

  @override
  String mcpKeyOwner(String name, String role) {
    return 'Agerar som $name ($role)';
  }

  @override
  String get transactionDate => 'Date';

  @override
  String get moreOptions => 'More';

  @override
  String get foreignAmountLabel => 'Foreign amount';

  @override
  String get budgetLabel => 'Budget';

  @override
  String addedAt(String time) {
    return 'Tillagd $time';
  }

  @override
  String budgetLeftHelper(String budget, String amount) {
    return '$budget, $amount kvar';
  }

  @override
  String budgetOverHelper(String budget, String amount) {
    return '$budget, $amount över';
  }

  @override
  String budgetLeftHint(String budget, String amount, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar',
      one: '1 dag',
    );
    return '$budget har $amount kvar för $_temp0. Det blir ungefär $perDay per dag.';
  }

  @override
  String get piggyBank => 'Piggy bank';

  @override
  String get noPiggyBank => '(no piggy bank)';

  @override
  String get tags => 'Tags';

  @override
  String get addTag => 'Lägg till en tagg';

  @override
  String get subscription => 'Subscription';

  @override
  String get interestDate => 'Interest date';

  @override
  String get attachments => 'Attachments';

  @override
  String get notes => 'Notes';

  @override
  String get none => '(none)';

  @override
  String get attachmentsNotSupported =>
      'Attachments are not supported in this app yet.';

  @override
  String get deleteTransaction => 'Delete Transaction';

  @override
  String deleteTransactionConfirmBody(String description) {
    return 'Are you sure you want to delete \"$description\"? This action cannot be undone.';
  }

  @override
  String get transactionDeleted => 'Transaction deleted.';

  @override
  String failedToDeleteTransaction(String error) {
    return 'Failed to delete transaction: $error';
  }

  @override
  String get transactionSaved => 'Transaction saved.';

  @override
  String savedButLeftUnreconciled(String error) {
    return 'Sparad, men det gick inte att stämma av den igen: $error. Markera avstämd och spara för att slutföra.';
  }

  @override
  String failedToSaveTransaction(String error) {
    return 'Failed to save transaction: $error';
  }

  @override
  String get transactionDuplicated => 'Transaction duplicated.';

  @override
  String failedToDuplicateTransaction(String error) {
    return 'Failed to duplicate transaction: $error';
  }

  @override
  String get duplicate => 'Duplicate';

  @override
  String get newTransaction => 'New Transaction';

  @override
  String get transactionCreated => 'Transaction created.';

  @override
  String failedToCreateTransaction(String error) {
    return 'Failed to create transaction: $error';
  }

  @override
  String get transactionFormIncomplete =>
      'Please fill in description, amount, and both accounts.';

  @override
  String get transactionInformation => 'Transaction information';

  @override
  String get addAnotherSplit => 'Add another split';

  @override
  String splitLabel(int number) {
    return 'Split $number';
  }

  @override
  String get removeSplit => 'Remove split';

  @override
  String splitCount(int count) {
    return '$count splits';
  }

  @override
  String splitCategoriesCount(int count) {
    return '$count categories';
  }

  @override
  String get splitMainAmount => 'Totalt belopp';

  @override
  String get tooltipSplitMainAmount =>
      'Transaktionens totalsumma. Delbeloppen måste summera till detta innan sparande.';

  @override
  String splitTotalLabel(String amount) {
    return 'Split total: $amount';
  }

  @override
  String splitRemainder(String amount) {
    return 'Remainder: $amount';
  }

  @override
  String splitsTotalMismatch(String expected) {
    return 'Split amounts must total $expected.';
  }

  @override
  String get splitOptionalFields => 'Optional fields';

  @override
  String get foreignCurrency => 'Foreign currency';

  @override
  String get noSubscriptionsHint =>
      'You have no subscriptions yet. Create some on the Subscriptions page to link recurring expenses.';

  @override
  String get newTransferAction => 'New Transfer';

  @override
  String get liabilitiesTitle => 'Liabilities';

  @override
  String get newIncome => 'New Income';

  @override
  String get newIncomeRaccoon => 'New Snatch';

  @override
  String get create => 'Create';

  @override
  String get accountCreated => 'Account created.';

  @override
  String get liabilityCreated => 'Liability created.';

  @override
  String get budgetCreated => 'Budget created.';

  @override
  String failedToCreateAccount(String error) {
    return 'Failed to create account: $error';
  }

  @override
  String failedToCreateBudget(String error) {
    return 'Failed to create budget: $error';
  }

  @override
  String get noLiabilitiesFound => 'No liabilities found.';

  @override
  String get liabilityOwe => 'Du är skyldig';

  @override
  String get liabilityPaidBack => 'Betalt tillbaka';

  @override
  String get liabilityLimit => 'Kreditgräns';

  @override
  String liabilityPaidInFullStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Betald i sin helhet $count månader i rad',
      one: 'Betald i sin helhet 1 månad i rad',
    );
    return '$_temp0';
  }

  @override
  String liabilityPaidBackOf(String percent, String total) {
    return '$percent % av $total betalt';
  }

  @override
  String liabilityInterestAbout(String rate) {
    return 'Cirka $rate ränta';
  }

  @override
  String get liabilityExtraTitle => 'Betala lite extra varje månad';

  @override
  String liabilityBaselineNote(String amount) {
    return 'Räknat som $amount i månaden under tio år';
  }

  @override
  String get liabilityPaidOff => 'Skuldfri';

  @override
  String get liabilityInterestLeft => 'Ränta kvar att betala';

  @override
  String get liabilitySoonerBy => 'Snabbare med';

  @override
  String get liabilityNeverPaidOff => 'Går inte med den här summan';

  @override
  String liabilityYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count år',
      one: '1 år',
    );
    return '$_temp0';
  }

  @override
  String liabilityMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count månader',
      one: '1 månad',
    );
    return '$_temp0';
  }

  @override
  String get liabilityYearByYear => 'Vad som är kvar, år för år';

  @override
  String get liabilityNoRate =>
      'Lägg till en ränta för att se en avbetalningsplan.';

  @override
  String get liabilityType => 'Liability type';

  @override
  String get liabilityTypeDebt => 'Debt';

  @override
  String get liabilityTypeLoan => 'Loan';

  @override
  String get liabilityTypeMortgage => 'Mortgage';

  @override
  String get liabilityDirection => 'Liability in/out';

  @override
  String get liabilityDirectionOwe => 'I owe this debt to somebody else';

  @override
  String get liabilityDirectionOwed => 'Somebody owes this debt to me';

  @override
  String get amountOwed => 'I owe amount';

  @override
  String get debtStartDate => 'Start date of debt';

  @override
  String get interestRate => 'Interest';

  @override
  String get interestPeriod => 'Interest period';

  @override
  String get interestPeriodDaily => 'Per day';

  @override
  String get includeInNetWorth => 'Include in net worth';

  @override
  String get accountNumber => 'Account number';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get liabilityCurrencyHelp =>
      'Default currency for this liability account.';

  @override
  String get interestPeriodHelp =>
      'Cosmetic only — Firefly III does not calculate interest automatically.';

  @override
  String failedToCreateLiability(String error) {
    return 'Failed to create liability: $error';
  }

  @override
  String get navLiabilitiesRaccoon => 'Debts';

  @override
  String get newTransferActionRaccoon => 'New Stash Shuffle';

  @override
  String get liabilitiesTitleRaccoon => 'Debts Owed';

  @override
  String tooltipOpenSection(String section) {
    return 'Öppna $section.';
  }

  @override
  String get tooltipOpenDashboard =>
      'Öppna översikten med dina viktigaste nyckeltal.';

  @override
  String get tooltipOpenAccounts => 'Öppna dina konton och saldon.';

  @override
  String get tooltipOpenTransactions => 'Öppna alla transaktioner och filter.';

  @override
  String get tooltipOpenBudgets => 'Öppna budgetar och utgiftsprogress.';

  @override
  String get tooltipOpenPiggyBanks => 'Öppna sparmål och sparbössor.';

  @override
  String get tooltipOpenExpenses => 'Öppna utgiftsanalyser.';

  @override
  String get tooltipOpenIncome => 'Öppna inkomstanalyser.';

  @override
  String get tooltipOpenTransfers =>
      'Öppna historik och analys av överföringar.';

  @override
  String get tooltipOpenLiabilities =>
      'Öppna översikt över skulder och åtaganden.';

  @override
  String get tooltipOpenProjection => 'Öppna prognoser och scenarier.';

  @override
  String get tooltipOpenPrognosis =>
      'Öppna prognos för kontosaldo vid månadsslut.';

  @override
  String get projectionTabLongTerm => 'Long-term forecast';

  @override
  String get tooltipOpenSettings =>
      'Öppna inställningar och Firefly-anslutning.';

  @override
  String get tooltipToggleSidebar => 'Expandera eller fäll ihop sidofältet.';

  @override
  String get tooltipSearchTransactions => 'Sök text på den aktuella sidan.';

  @override
  String get tooltipToggleViewMode => 'Växla mellan list- och rutnätsvy.';

  @override
  String get refreshFromFirefly => 'Uppdatera';

  @override
  String get tooltipRefreshFromFirefly => 'Hämta om data från Firefly III';

  @override
  String get viewModeCards => 'Kort';

  @override
  String get viewModeRows => 'Rader';

  @override
  String get viewModeTightRows => 'Täta rader';

  @override
  String get columnSelection => 'Välj kolumner';

  @override
  String get columnDate => 'Datum';

  @override
  String get columnAccount => 'Konto';

  @override
  String get columnType => 'Läge';

  @override
  String get columnPayee => 'Mottagare';

  @override
  String get columnDescription => 'Kommentar';

  @override
  String get columnCategory => 'Kategori';

  @override
  String get columnBudget => 'Budget';

  @override
  String get columnAmount => 'Belopp';

  @override
  String get columnReconciled => 'Avstämd';

  @override
  String get columnBalance => 'Saldo';

  @override
  String get tooltipTransactionType => 'Välj transaktionstyp.';

  @override
  String get tooltipFieldDescription => 'Vad den här transaktionen gäller.';

  @override
  String get tooltipFieldSourceAccount => 'Konto pengarna kommer från.';

  @override
  String get tooltipFieldDestinationAccount => 'Konto pengarna går till.';

  @override
  String get tooltipSwapTransferAccounts => 'Byt plats på de två kontona.';

  @override
  String get tooltipTurnDirectionRound =>
      'Vänd riktningen: pengarna går andra vägen.';

  @override
  String get disconnectConfirmTitle => 'Koppla från Firefly III';

  @override
  String get connectionFailedNotFirefly =>
      'Adressen svarade, men inte med Firefly III:s API. Kontrollera serveradressen: en gränssnittsadress, eller en bakom en inloggningssida, svarar på varje sökväg med en webbsida.';

  @override
  String get connectionFailedUnauthorized =>
      'Servern svarade och avvisade token. Kontrollera den personliga åtkomsttoken.';

  @override
  String get connectionFailedUnreachable =>
      'Kunde inte nå servern. Kontrollera adressen och att den körs.';

  @override
  String connectionFailedServer(String status) {
    return 'Servern svarade med ett fel (HTTP $status). Titta i dess loggar och försök igen.';
  }

  @override
  String get connectionFailedInsecure =>
      'Det är en oskyddad http://-adress. Slå på Tillåt HTTP-anslutningar om det är meningen.';

  @override
  String get disconnectConfirmMessage =>
      'Detta tar bort serveradressen och den personliga åtkomsttoken från enhetens nyckelring. Du måste ange dem igen för att ansluta på nytt.';

  @override
  String get tooltipFieldDate => 'Datum och tid för transaktionen.';

  @override
  String get tooltipFieldAmount => 'Huvudbelopp i vald valuta.';

  @override
  String get tooltipFieldForeignAmount => 'Valfritt belopp i annan valuta.';

  @override
  String get tooltipFieldForeignCurrency =>
      'Valuta för det utländska beloppet.';

  @override
  String get tooltipFieldBudget => 'Koppla raden till en budget.';

  @override
  String get tooltipFieldCategory => 'Kategori för rapporter och filter.';

  @override
  String get tooltipFieldPiggyBank => 'Koppla raden till en sparbössa.';

  @override
  String get tooltipFieldTags =>
      'Taggar för snabb filtrering. Enter lägger till en, krysset tar bort den.';

  @override
  String get tooltipFieldSubscription => 'Koppla raden till ett abonnemang.';

  @override
  String get tooltipFieldInterestDate =>
      'Valfritt ränte- eller bokföringsdatum.';

  @override
  String get tooltipFieldAttachments =>
      'Bilagor visas, men uppladdning stöds inte ännu.';

  @override
  String get tooltipFieldNotes => 'Extra anteckningar för senare referens.';

  @override
  String get tooltipAddSplit => 'Lägg till ytterligare en splitrad.';

  @override
  String get tooltipRemoveSplit => 'Ta bort den här splitraden.';

  @override
  String get tooltipCancelTransaction => 'Avbryt ändringar och stäng.';

  @override
  String get tooltipSaveTransaction => 'Spara transaktionen.';

  @override
  String get tooltipCancel => 'Kasta ändringar och stäng utan att spara.';

  @override
  String get tooltipSave => 'Spara dina ändringar.';

  @override
  String get tooltipCreate => 'Skapa det nya objektet.';

  @override
  String get tooltipConfirmDelete => 'Ta bort detta objekt permanent.';

  @override
  String get tooltipConfirmChallenge =>
      'Skriv utmaningsordet för att bekräfta borttagning.';

  @override
  String get tooltipExpandDetails => 'Visa fler detaljer.';

  @override
  String get tooltipCollapseDetails => 'Dölj extra detaljer.';

  @override
  String get tooltipClearDate => 'Ta bort det valda datumet.';

  @override
  String get tooltipAccountName => 'Visningsnamn i listor och rapporter.';

  @override
  String get tooltipAccountCurrentBalance =>
      'Aktuellt saldo från Firefly per idag.';

  @override
  String get tooltipAccountEndOfMonthBalance =>
      'Prognostiserat saldo på det valda datumet, inklusive planerade transaktioner, upprepningar och räkningar.';

  @override
  String get tooltipBalanceDatePick => 'Visa saldon vid ett annat datum';

  @override
  String get tooltipBalanceDateReset => 'Tillbaka till månadens slut';

  @override
  String get tooltipBalanceBeyondForecast =>
      'Prognosen sträcker sig inte så långt fram, så detta är den sista beräknade siffran.';

  @override
  String get tooltipRecordedBalance =>
      'Saldo som bokföringen håller till och med detta datum, inklusive transaktioner som redan är daterade framåt.';

  @override
  String get tooltipBudgetName => 'Namn på denna utgiftsbudget.';

  @override
  String get tooltipBudgetAmount => 'Gränsbelopp för denna budgetperiod.';

  @override
  String get tooltipSubscriptionName =>
      'Namn på återkommande räkning eller prenumeration.';

  @override
  String get tooltipSubscriptionCurrency => 'Valuta för förväntade belopp.';

  @override
  String get tooltipSubscriptionAmountMin =>
      'Lägsta förväntade kostnad per period.';

  @override
  String get tooltipSubscriptionAmountMax =>
      'Högsta förväntade kostnad per period.';

  @override
  String get tooltipSubscriptionStartDate =>
      'Datum då prenumerationen börjar eller registrerades.';

  @override
  String get tooltipSubscriptionRepeats =>
      'Hur ofta denna prenumeration upprepas.';

  @override
  String get tooltipSubscriptionSkip =>
      'Hoppa över nästa N förekomster innan debitering.';

  @override
  String get tooltipSubscriptionEndDate =>
      'Valfritt datum när prenumerationen avslutas.';

  @override
  String get tooltipSubscriptionExtensionDate =>
      'Valfritt datum för förlängning eller paus.';

  @override
  String get tooltipSubscriptionGroup =>
      'Valfri gruppetikett för att organisera prenumerationer.';

  @override
  String get tooltipSubscriptionActive =>
      'Om denna prenumeration är aktiv just nu.';

  @override
  String get tooltipPiggyBankName => 'Namn på detta sparmål.';

  @override
  String get tooltipPiggyBankTargetAmount => 'Totalt belopp du vill spara.';

  @override
  String get tooltipPiggyBankCurrency => 'Valuta för mål och spårad besparing.';

  @override
  String get tooltipPiggyBankAccounts =>
      'Konton vars saldon räknas mot detta mål.';

  @override
  String tooltipPiggyBankAccount(String name) {
    return 'Inkludera $name i denna spargris.';
  }

  @override
  String get tooltipPiggyBankStartDate => 'När du började följa detta mål.';

  @override
  String get tooltipPiggyBankTargetDate => 'Valfri deadline för att nå målet.';

  @override
  String get tooltipPiggyBankGroup =>
      'Valfri gruppetikett för att organisera spargrisar.';

  @override
  String get tooltipThemeLight => 'Använd ljust färgschema.';

  @override
  String get tooltipThemeDark => 'Använd mörkt färgschema.';

  @override
  String get tooltipThemePaletteClassic =>
      'Klassisk palett inspirerad av Firefly.';

  @override
  String get tooltipThemePaletteSpectrum =>
      'Livfull flerfärgad kategoripalett.';

  @override
  String get tooltipThemePaletteRaccoon => 'Lekfull tvättbjörnstema-palett.';

  @override
  String get tooltipThemeAccent =>
      'Accentfärg för knappar, länkar och markeringar.';

  @override
  String tooltipThemeAccentOption(String name) {
    return 'Använd $name som accentfärg.';
  }

  @override
  String get tooltipThemeDone => 'Stäng och behåll valt tema.';

  @override
  String get repeatIntervalLabel => 'Intervall';

  @override
  String get repeatIntervalHelp =>
      'Hur ofta upprepningen sker, t.ex. var tredje månad.';

  @override
  String repeatEveryNDays(int count) {
    return 'Var $count:e dag';
  }

  @override
  String repeatEveryNWeeks(int count) {
    return 'Var $count:e vecka';
  }

  @override
  String repeatEveryNMonths(int count) {
    return 'Var $count:e månad';
  }

  @override
  String repeatEveryNYears(int count) {
    return 'Vart $count:e år';
  }

  @override
  String get writeAheadDays => 'Skriv återkommande transaktioner i förväg';

  @override
  String get writeAheadDaysDescription =>
      'Skapa kommande återkommande transaktioner så här många dagar i förväg.';

  @override
  String get writeAheadOff => 'Av';

  @override
  String writeAheadNDays(int count) {
    return '$count dagar';
  }

  @override
  String get plannedLabel => 'Planerad';

  @override
  String get navHistory => 'Historik';

  @override
  String get navHistoryRaccoon => 'Kaptr replay';

  @override
  String get tooltipOpenHistory => 'Öppna historik för ångra/gör om.';

  @override
  String get tooltipUndo => 'Ångra den senaste åtgärden.';

  @override
  String get tooltipRedo => 'Gör om den senast ångrade åtgärden.';

  @override
  String get undo => 'Ångra';

  @override
  String get redo => 'Gör om';

  @override
  String get clear => 'Rensa';

  @override
  String get advanced => 'Avancerat';

  @override
  String get undoHistorySize => 'Storlek på ångra/gör om-historik';

  @override
  String undoHistoryStoredEntries(int count, int limit) {
    return 'Lagrade poster: $count / $limit';
  }

  @override
  String get openHistoryScreen => 'Öppna historikskärmen';

  @override
  String undoHistoryLimitRange(int min, int defaultValue, int max) {
    return 'Min $min  •  Standard $defaultValue  •  Max $max';
  }

  @override
  String get searchHistory => 'Sök i historik';

  @override
  String get allActions => 'Alla åtgärder';

  @override
  String get noHistoryEntriesMatchFilters => 'Inga poster matchar filtren.';

  @override
  String get historyEntryWhatChanged => 'Vad som ändrades';

  @override
  String get historyEntryNothingRecorded =>
      'Inget registrerades för den här ändringen.';

  @override
  String get historyEntryRevert => 'Ångra den här ändringen';

  @override
  String get historyEntryReverted => 'Ändringen är ångrad';

  @override
  String historyEntryRevertFailed(String error) {
    return 'Kunde inte ångra ändringen: $error';
  }

  @override
  String historyEntryCleared(String before) {
    return '$before (rensat)';
  }

  @override
  String historyExportedTo(String path) {
    return 'Historik exporterad till $path';
  }

  @override
  String get historyExportedAndShared =>
      'Historik exporterad och delningsvy öppnad';

  @override
  String get exportJson => 'Exportera JSON';

  @override
  String get jumpToCurrent => 'Hoppa till aktuell';

  @override
  String get historyExportSubject => 'Historikexport';

  @override
  String get historyExportText => 'FireRaccoon-historikexport';

  @override
  String get historySectionToday => 'Idag';

  @override
  String get historySectionYesterday => 'Igår';

  @override
  String get historySectionOlder => 'Äldre';

  @override
  String get historyStateUndone => 'Ångrad';

  @override
  String get historyStateLatest => 'Senaste';

  @override
  String get historyYouAreHere => 'Du är här';

  @override
  String historyEntriesCount(int count, int limit) {
    return '$count / $limit';
  }

  @override
  String get historyUndoExplainer =>
      'Ångrat dig? Ångra går tillbaka ett steg i taget, även efter en omstart. Gör om går framåt igen.';

  @override
  String historyKeepLimitTitle(int count) {
    return 'Behåller de senaste $count ändringarna';
  }

  @override
  String historyKeepLimitStored(int count) {
    return '$count sparade just nu. Ändra gränsen under Inställningar.';
  }

  @override
  String get historyOpenSettings => 'Öppna inställningar';

  @override
  String get undoActionTypeThemeMode => 'Temaläge';

  @override
  String get undoActionTypeThemePalette => 'Temapalett';

  @override
  String get undoActionTypeThemeAccent => 'Temaccent';

  @override
  String get undoActionTypeThemeFunMode => 'Roligt läge';

  @override
  String get undoActionTypeLocale => 'Språk';

  @override
  String get undoActionTypeViewMode => 'Visningsläge';

  @override
  String get undoActionTypeTransactionPageSize => 'Transaktioner per sida';

  @override
  String get undoActionTypePrognosisHorizon => 'Prognoshorisont';

  @override
  String get undoActionTypePrognosisInclusion => 'Prognosinkludering';

  @override
  String get undoActionTypePrognosisMarginPercent => 'Prognosmarginal';

  @override
  String get undoActionTypeAccountCreate => 'Konto skapat';

  @override
  String get undoActionTypeAccountUpdate => 'Konto uppdaterat';

  @override
  String get undoActionTypeAccountDelete => 'Konto raderat';

  @override
  String get undoActionTypeBudgetCreate => 'Budget skapat';

  @override
  String get undoActionTypeBudgetUpdate => 'Budget uppdaterat';

  @override
  String get undoActionTypeBudgetDelete => 'Budget raderat';

  @override
  String get undoActionTypeTransactionCreate => 'Transaktion skapad';

  @override
  String get undoActionTypeTransactionUpdate => 'Transaktion uppdaterad';

  @override
  String get undoActionTypeTransactionDelete => 'Transaktion raderad';

  @override
  String get undoActionTypeBillCreate => 'Abonnemang skapat';

  @override
  String get undoActionTypeBillUpdate => 'Abonnemang uppdaterat';

  @override
  String get undoActionTypeBillDelete => 'Abonnemang raderat';

  @override
  String get undoActionTypeRecurrenceCreate =>
      'Återkommande transaktion skapad';

  @override
  String get undoActionTypeRecurrenceUpdate =>
      'Återkommande transaktion uppdaterad';

  @override
  String get undoActionTypeRecurrenceDelete =>
      'Återkommande transaktion raderad';

  @override
  String get undoActionTypePiggyBankCreate => 'Spargris skapad';

  @override
  String get undoActionTypePiggyBankUpdate => 'Spargris uppdaterad';

  @override
  String get undoActionTypePiggyBankDelete => 'Spargris raderad';

  @override
  String get undoActionTypeLiabilityCreate => 'Skuld skapad';

  @override
  String get searchHintTitle => 'Börja skriva för att söka';

  @override
  String get searchHintSubtitle =>
      'Skriv för att filtrera efter beskrivning, konto, kategori, tagg, anteckning eller belopp.';

  @override
  String get noSuggestions => 'Inga matchande förslag';

  @override
  String get invalidAmount =>
      'Beloppet måste vara ett giltigt tal större än 0.';

  @override
  String get invalidForeignAmount =>
      'Utländska beloppet måste vara ett giltigt tal större än 0.';

  @override
  String get exportFireflyData => 'Säkerhetskopiera Firefly-data';

  @override
  String get exportFireflyDataDescription =>
      'Sparar en ögonblicksbild av dina Firefly-data till en JSON-fil: konton, transaktioner med varje delpost, budgetar, kategorier, etiketter, räkningar, spargrisar, återkommande regler och valutor.\n\nDetta är inte en fullständig säkerhetskopia. Firefly III har ingen inbyggd säkerhetskopiering, och en app som går via dess API kan inte nå databasen eller instansnyckeln. Bilagor listas, men filerna följer inte med. För att återställa ett fungerande Firefly krävs ett volymarkiv taget på servern; se distributionsguiden.';

  @override
  String fireflyDataExportedTo(String path) {
    return 'Firefly-data exporterade till $path';
  }

  @override
  String get missingInformation => 'Saknad information';

  @override
  String get missingDescription => 'Ange en beskrivning.';

  @override
  String get missingAmount => 'Ange ett belopp.';

  @override
  String get numberFormat => 'Talformat';

  @override
  String get dateFormat => 'Datumformat';

  @override
  String get followsLanguage => 'Följer språket';

  @override
  String get followsSystem => 'Följer systemet';

  @override
  String get formattingDescription =>
      'Hur belopp och datum skrivs, vilket är ett separat val från språket appen visas på.';

  @override
  String get selectNumberFormat => 'Talformat';

  @override
  String get selectDateFormat => 'Datumformat';

  @override
  String get recentProblems => 'Senaste problem';

  @override
  String get recentProblemsDescription =>
      'Vad som har misslyckats sedan appen startade, det senaste sist. Inget lämnar enheten förrän du kopierar det.';

  @override
  String get noRecentProblems => 'Inget har misslyckats sedan appen startade.';

  @override
  String get copyProblems => 'Kopiera';

  @override
  String get clearProblems => 'Rensa';

  @override
  String problemsCopied(int count) {
    return 'Kopierade $count rader.';
  }

  @override
  String get missingForeignAmount => 'Ange beloppet i utländsk valuta.';

  @override
  String get missingAccounts => 'Välj både käll- och destinationskonto.';

  @override
  String get appUsers => 'Appanvändare';

  @override
  String get enableAppUsers => 'Aktivera appanvändare';

  @override
  String get enableAppUsersDescription =>
      'Add password-protected profiles for the people who use this app. Everyone still shares the same Firefly III data.';

  @override
  String get createAdmin => 'Skapa administratörskonto';

  @override
  String get createAdminDescription =>
      'You will be the first admin. You can add more accounts afterwards.';

  @override
  String get addUser => 'Lägg till användare';

  @override
  String get editUser => 'Redigera användare';

  @override
  String get deleteUser => 'Ta bort användare';

  @override
  String get role => 'Roll';

  @override
  String get roleAdmin => 'Administratör';

  @override
  String get roleUser => 'Användare';

  @override
  String get roleViewer => 'Granskare';

  @override
  String get roleAdminDescription =>
      'Full access, including Firefly settings and user management.';

  @override
  String get roleUserDescription => 'Can add and edit financial data.';

  @override
  String get roleViewerDescription => 'Read-only access.';

  @override
  String get requireLogin => 'Kräv inloggning vid varje start';

  @override
  String get requireLoginDescription =>
      'When off, signed-in users stay signed in between launches.';

  @override
  String get switchUser => 'Switch user';

  @override
  String get selectUserSubtitle =>
      'Välj vilken profil du vill använda. Personer med lösenord måste ange det för att fortsätta.';

  @override
  String enterPersonPassword(String name) {
    return 'Lösenord för $name';
  }

  @override
  String get assignPerson => 'Kopplad person';

  @override
  String get noPersonAssigned => 'Ingen';

  @override
  String get myAccount => 'Mitt konto';

  @override
  String get changePassword => 'Byt lösenord';

  @override
  String get setPassword => 'Ange lösenord';

  @override
  String get clearPassword => 'Ta bort lösenord';

  @override
  String get passwordOptionalHint =>
      'Valfritt. Lämna tomt för att hoppa över. Krävs bara om inloggning med lösenord är aktiverad.';

  @override
  String get currentPassword => 'Nuvarande lösenord';

  @override
  String get newPassword => 'Nytt lösenord';

  @override
  String get confirmNewPassword => 'Bekräfta nytt lösenord';

  @override
  String get logout => 'Logga ut';

  @override
  String get login => 'Logga in';

  @override
  String get username => 'Användarnamn';

  @override
  String get password => 'Lösenord';

  @override
  String get loginSubtitle => 'Logga in för att fortsätta till FireRaccoon.';

  @override
  String get loginMissingFields => 'Ange användarnamn och lösenord.';

  @override
  String get loginInvalidCredentials => 'Fel användarnamn eller lösenord.';

  @override
  String get signInWithPassword => 'Logga in med ett lösenord';

  @override
  String get backToProfiles => 'Tillbaka till profilerna';

  @override
  String get passwordTooWeak =>
      'Password must be at least 10 characters and include an uppercase letter, a lowercase letter, a digit, and a special character.';

  @override
  String get passwordRequirements =>
      'At least 10 characters, with uppercase, lowercase, a digit, and a special character.';

  @override
  String passwordMissingRequirements(String requirements) {
    return 'Password is missing $requirements.';
  }

  @override
  String get passwordReqMinLength => 'at least 10 characters';

  @override
  String get passwordReqUpper => 'an uppercase letter';

  @override
  String get passwordReqLower => 'a lowercase letter';

  @override
  String get passwordReqDigit => 'a digit';

  @override
  String get passwordReqSpecial => 'a special character';

  @override
  String get passwordPwned =>
      'This password has appeared in a known data breach. Please choose another one.';

  @override
  String get passwordsDoNotMatch => 'Lösenorden matchar inte.';

  @override
  String get usernameTaken => 'Användarnamnet är redan taget.';

  @override
  String get currentPasswordIncorrect => 'Nuvarande lösenord är felaktigt.';

  @override
  String get userCreated => 'Användare skapad.';

  @override
  String get userUpdated => 'Användare uppdaterad.';

  @override
  String get userDeleted => 'Användare borttagen.';

  @override
  String get passwordChanged => 'Lösenord uppdaterat.';

  @override
  String get passwordCleared => 'Lösenordet har tagits bort.';

  @override
  String get deleteUserConfirmTitle => 'Ta bort användare';

  @override
  String deleteUserConfirmMessage(String username) {
    return 'This removes $username\'s app profile. Their Firefly III data is not affected.';
  }

  @override
  String signedInAs(String username) {
    return 'Inloggad som $username';
  }

  @override
  String get usernameRequired => 'Ange ett användarnamn.';

  @override
  String get unlockWithBiometrics => 'Lås upp med biometri';

  @override
  String get unlockWithBiometricsDescription =>
      'Använd Face ID, Touch ID, fingeravtryck eller enhetens PIN på inloggningsskärmen.';

  @override
  String get biometricUnlockReason => 'Lås upp FireRaccoon';

  @override
  String get biometricEnableReason =>
      'Bekräfta för att aktivera biometrisk upplåsning';

  @override
  String get biometricUnlockFailed =>
      'Biometrisk upplåsning avbröts eller misslyckades.';

  @override
  String get biometricTouchReader => 'Lägg fingret på fingeravtrycksläsaren';

  @override
  String get peopleMissingPasswordsTitle => 'Lösenord krävs';

  @override
  String peopleMissingPasswordsMessage(String names) {
    return 'Ange ett lösenord för dessa personer innan du aktiverar inloggning med lösenord: $names.';
  }

  @override
  String get hasPassword => 'Lösenord angivet';

  @override
  String get noPasswordSet => 'Inget lösenord';

  @override
  String get cropAvatarTitle => 'Justera foto';

  @override
  String get saveAvatar => 'Spara foto';

  @override
  String get chooseAvatar => 'Profilbild';

  @override
  String get uploadAvatar => 'Ladda upp foto';

  @override
  String get avatarPresets => 'Tvättbjörnsförval';

  @override
  String get avatarTooSmall => 'Bilden är för liten (minst 10 KB).';

  @override
  String get avatarTooLarge => 'Bilden är för stor (högst 5 MB).';

  @override
  String get avatarInvalidFormat =>
      'Det gick inte att läsa bilden. Använd en JPG- eller PNG-fil.';

  @override
  String get personAppearance => 'Utseende';

  @override
  String get personLanguage => 'Språk';

  @override
  String get allPeople => 'Alla personer';

  @override
  String get filterByPersonTooltip => 'Filtrera efter person';

  @override
  String get peopleAndOwnership => 'Personer';

  @override
  String get peopleAndOwnershipSubtitle =>
      'Profiler, roller, lösenord och kontoägande';

  @override
  String get addPerson => 'Lägg till person';

  @override
  String get editPerson => 'Redigera person';

  @override
  String get deletePerson => 'Radera person';

  @override
  String get cannotDeleteOnlyAdmin =>
      'Den enda administratören kan inte raderas. Befordra någon annan först.';

  @override
  String get cannotDemoteOnlyAdmin =>
      'Den enda administratören kan inte degraderas. Befordra någon annan först.';

  @override
  String get personName => 'Personens namn';

  @override
  String get selectOwners => 'Tilldela ägare';

  @override
  String get customSplit => 'Anpassad procentuell fördelning';

  @override
  String get accountAssignments => 'Kontotilldelningar och fördelningsandelar';

  @override
  String get colorBadge => 'Färgmärke';

  @override
  String get settingsBackup => 'Säkerhetskopiering och återställning';

  @override
  String get exportSettingsDisclosureTitle => 'Vad ingår i filen?';

  @override
  String get exportSettingsDisclosure =>
      'INGÅR:\n• Personer, deras roller och kontotilldelningar\n• Kontoklassificeringar, layout och inställningar\n• Prognosinställningar och Firefly-adressen\n\nINGÅR INTE:\n• MCP-agentnycklar. De lämnar aldrig den här enheten, så en agent behöver en nyckel utfärdad där den körs.\n• Själva Firefly-datan: konton, transaktioner, budgetar. Den stannar i Firefly III.\n• Egna profilbilder och biometrisk upplåsning\n• Firefly API-token och lösenordshashar, om du inte anger en lösenfras för säkerhetskopian på nästa skärm, som förseglar dem i filen';

  @override
  String get exportSettingsContinue => 'Exportera';

  @override
  String get exportSettings => 'Exportera inställningar';

  @override
  String get exportSettingsDescription =>
      'Sparar personer och deras roller, kontotilldelningar och klassificeringar, layout, inställningar, prognosinställningar och Firefly-adressen till en JSON-fil.\n\nUtelämnas: MCP-agentnycklar, som aldrig lämnar den här enheten; själva Firefly-datan (konton, transaktioner, budgetar), som stannar i Firefly III; egna profilbilder; och biometrisk upplåsning. Firefly API-token och lösenordshashar ingår bara om du anger en lösenfras för säkerhetskopian, som krypterar dem.';

  @override
  String get importSettings => 'Importera inställningar';

  @override
  String get importSettingsDescription =>
      'Ersätter det som finns på den här enheten med en tidigare exporterad fil: personer och deras roller, kontotilldelningar och klassificeringar, layout, inställningar, prognosinställningar och Firefly-anslutningen om filen har någon.\n\nTar efteråt bort MCP-agentnycklar vars ägare inte längre finns. En nyckel som skapades innan Personer ställdes in tillhör \"den här enheten\", så import av personer tar bort den och alla agenter som använder den slutar fungera.\n\nÅterställer inte egna profilbilder eller biometrisk upplåsning. Inloggning med lösenord förblir avstängd om inte filen innehåller portabla lösenordshashar och du anger dess lösenfras.';

  @override
  String get importConnectionTitle => 'Är det här din server?';

  @override
  String importConnectionMessage(String url) {
    return 'Säkerhetskopian gjordes av en äldre version, som inte skyddade adressen den ansluter till. Din Firefly III-token skickas till:\n\n$url\n\nFortsätt bara om det är din server.';
  }

  @override
  String get importSettingsConfirmTitle => 'Skriva över inställningar?';

  @override
  String get importSettingsConfirmMessage =>
      'ERSÄTTS på den här enheten:\n• Personer, deras roller och kontotilldelningar\n• Kontoklassificeringar\n• Layout: sidomeny, kolumner, visningsläge, radtäthet\n• Tema, språk, instrumentpanelens period, sidstorlek, dagar framåt, ångragräns\n• Prognosinställningar\n• Firefly-anslutningen, om filen innehåller en\n\nRADERAS:\n• MCP-agentnycklar vars ägare inte längre finns efteråt. En nyckel som skapades innan Personer ställdes in tillhör \"den här enheten\" och tas bort, så alla agenter som använder den slutar fungera och behöver en ny nyckel.\n\nÅTERSTÄLLS INTE:\n• Egna profilbilder och biometrisk upplåsning\n• Inloggning med lösenord, om inte filen innehåller portabla lösenordshashar och du anger dess lösenfras';

  @override
  String get backupPassphraseExportTitle => 'Skydda säkerhetskopian';

  @override
  String get backupPassphraseExportMessage =>
      'Välj en lösenfras som krypterar Firefly API-token och lösenordshashar i den här filen. Du behöver samma lösenfras vid import.';

  @override
  String get backupPassphraseImportTitle => 'Lås upp säkerhetskopian';

  @override
  String get backupPassphraseImportMessage =>
      'Ange lösenfrasen som användes när inställningsfilen exporterades.';

  @override
  String get backupPassphrase => 'Lösenfras för säkerhetskopia';

  @override
  String get backupPassphraseRequired =>
      'Ange lösenfrasen för säkerhetskopian.';

  @override
  String get backupPassphraseShow => 'Visa lösenfras';

  @override
  String get backupPassphraseHide => 'Dölj lösenfras';

  @override
  String settingsExportedTo(String path) {
    return 'Inställningar exporterade till $path';
  }

  @override
  String get settingsImported => 'Inställningar importerade.';

  @override
  String settingsImportFailed(String error) {
    return 'Det gick inte att importera inställningar: $error';
  }

  @override
  String get settingsExportSubject => 'FireRaccoon-inställningar';

  @override
  String get settingsExportText =>
      'Säkerhetskopia av FireRaccoon-inställningar';

  @override
  String get recordedBalance => 'Bokfört';

  @override
  String get upcoming => 'Kommande';

  @override
  String get fireflyBackups => 'Firefly-säkerhetskopior';

  @override
  String get fireflyBackupsHint =>
      'En säkerhetskopia tar med det som Firefly-API:et lämnar ifrån sig: konton, transaktioner, budgetar, räkningar, spargrisar, upprepningar och bilagor, plus Fireflys egen export, som är enda kopian av regler och budgettak. Den når varken databasen eller instansnyckeln, så en förstörd instans behöver fortfarande sitt volymarkiv.';

  @override
  String get backupTakeNow => 'Ta en säkerhetskopia';

  @override
  String backupReading(String stage) {
    return 'Läser $stage…';
  }

  @override
  String get backupNone => 'Inga säkerhetskopior än';

  @override
  String get backupUnavailableHere =>
      'Den här versionen har ingenstans att lägga en säkerhetskopia, så ingen kan tas här.';

  @override
  String get backupKeptInBrowser =>
      'Säkerhetskopiorna sparas i den här webbläsaren. Rensas webbplatsdata försvinner de, så ladda ner dem som är viktiga.';

  @override
  String get backupIncomplete => 'Delar saknas';

  @override
  String backupSize(int files, String kilobytes) {
    return '$files filer, $kilobytes kB';
  }

  @override
  String backupCountsSummary(int transactions, int accounts) {
    return '$transactions transaktioner, $accounts konton';
  }

  @override
  String get backupDeleteTitle => 'Ta bort säkerhetskopian?';

  @override
  String backupDeleteBody(String id) {
    return '$id försvinner med allt i den, och ingen annanstans finns en kopia.';
  }

  @override
  String get backupPrune => 'Ta bort äldre säkerhetskopior';

  @override
  String get backupPruneTitle => 'Ta bort säkerhetskopior äldre än';

  @override
  String backupPruneDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get backupPruneYear => '1 år';

  @override
  String get backupPruneCustom => 'Dagar';

  @override
  String backupPrunePreview(int count, String kilobytes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count säkerhetskopior',
      one: '1 säkerhetskopia',
    );
    return '$_temp0, $kilobytes kB. Den senaste fullständiga säkerhetskopian behålls alltid.';
  }

  @override
  String get backupPruneNothing =>
      'Ingen säkerhetskopia är så gammal, utöver den senaste fullständiga.';

  @override
  String backupSelected(int count) {
    return '$count valda';
  }

  @override
  String get backupSelectAll => 'Markera alla';

  @override
  String get backupDownloadSelected => 'Ladda ner';

  @override
  String backupDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ta bort $count säkerhetskopior?',
      one: 'Ta bort 1 säkerhetskopia?',
    );
    return '$_temp0';
  }

  @override
  String backupDeleteManyBody(String kilobytes) {
    return '$kilobytes kB försvinner, och ingen kopia finns någon annanstans.';
  }

  @override
  String backupsDeleted(int deleted, int failed) {
    return '$deleted borttagna, $failed misslyckades';
  }

  @override
  String backupTaken(String id) {
    return 'Säkerhetskopia $id tagen';
  }

  @override
  String backupFailed(String error) {
    return 'Kunde inte ta en säkerhetskopia: $error';
  }

  @override
  String get backupSaveSnapshot => 'Spara ögonblicksbild';

  @override
  String backupSavedTo(String path) {
    return 'Ögonblicksbild sparad i $path';
  }

  @override
  String get backupRestore => 'Återställ';

  @override
  String get backupRestoreTitle => 'Återställa från den här säkerhetskopian?';

  @override
  String get backupRestorePlanning => 'Räknar ut vad som skulle ändras…';

  @override
  String get backupRestoreNothing =>
      'Inget att lägga tillbaka: liggaren stämmer redan med säkerhetskopian.';

  @override
  String backupRestoreSummary(int creates, int updates, int deletes) {
    return '$creates att lägga tillbaka, $updates att skriva över, $deletes att ta bort.';
  }

  @override
  String get backupRestoreDeletes =>
      'Ta även bort rader som tillkommit sedan säkerhetskopian';

  @override
  String get backupRestoreNote =>
      'Rader som läggs tillbaka får nya identifierare, och en ny säkerhetskopia tas innan något skrivs. Regler, budgettak och valutor går inte att skriva tillbaka via API:et.';

  @override
  String backupRestoreDone(int applied, int failed) {
    return '$applied rader återställda, $failed misslyckades';
  }

  @override
  String backupRestoreFailed(String error) {
    return 'Kunde inte återställa: $error';
  }

  @override
  String get backupRestoreWrongLedger =>
      'Säkerhetskopian togs av en annan Firefly-användare och kan inte återställas här.';

  @override
  String backupRestoring(int done, int total) {
    return 'Återställer $done av $total';
  }

  @override
  String get backupTakeProtected => 'Ta en skyddad säkerhetskopia';

  @override
  String get backupEncryptedBadge => 'Lösenordsskyddad';

  @override
  String get backupPasswordNeeded =>
      'Den här säkerhetskopian är lösenordsskyddad.';

  @override
  String get backupPasswordWrong =>
      'Lösenordet öppnar inte den här säkerhetskopian.';

  @override
  String get backupVerify => 'Kontrollera';

  @override
  String get backupVerifyIntact => 'Hel, och stämmer med liggaren';

  @override
  String backupVerifyDrifted(int creates, int updates, int deletes) {
    return 'Hel. Liggaren har ändrats: $creates saknas, $updates ändrade, $deletes tillkomna sedan dess.';
  }

  @override
  String backupVerifyBroken(int count, String first) {
    return '$count problem med säkerhetskopian: $first';
  }

  @override
  String get backupOpen => 'Öppna';

  @override
  String get notConnectedTitle => 'Oj, ingen server ännu';

  @override
  String get notConnectedBody =>
      'FireRaccoon är inte ansluten till Firefly III, så det finns inget att visa. Anslut din server så dyker dina konton upp här.';

  @override
  String get notConnectedAction => 'Öppna inställningar';

  @override
  String get notConnectedTitleRaccoon => 'Oj, soptunnorna är tomma';

  @override
  String get notConnectedBodyRaccoon =>
      'Inget att rota i ännu. Peka FireRaccoon mot din Firefly III-server så dyker godsakerna upp här.';

  @override
  String get credentialsLockedTitle => 'Väntar på din nyckelring';

  @override
  String get credentialsLockedBody =>
      'Din anslutning är sparad, men systemets nyckelring lämnar inte ut den förrän den är upplåst. Lås upp den och försök igen.';

  @override
  String get credentialsLockedAction => 'Försök igen';

  @override
  String get credentialsLockedRetrying => 'Försöker igen...';

  @override
  String get credentialsLockedTitleRaccoon => 'Gömstället är låst';

  @override
  String get credentialsLockedBodyRaccoon =>
      'Den här tvättbjörnen vet var allt finns, men locket rör sig inte. Lås upp din nyckelring så gör den ett nytt försök.';

  @override
  String get insecureConnectionBadge => 'Okrypterad';

  @override
  String get insecureConnectionWarning =>
      'Din token och alla svar går i klartext över http://. Vem som helst på nätverket mellan dig och servern kan läsa dem. Använd https:// om du inte förstår risken.';

  @override
  String get secureConnectionTooltip => 'Krypterad anslutning (https)';

  @override
  String get cosmosSsoTitle => 'Cosmos SSO';

  @override
  String get cosmosSsoNotSignedIn => 'Inte inloggad';

  @override
  String cosmosSsoSignedIn(String host) {
    return 'Inloggad på $host';
  }

  @override
  String get cosmosSsoSignIn => 'Logga in';

  @override
  String get cosmosSsoSignOut => 'Logga ut';

  @override
  String get cosmosSsoUnsupported =>
      'Inloggning på Cosmos finns inte på den här plattformen';

  @override
  String get cosmosSsoWebNote => 'Din webbläsare bär redan Cosmos-sessionen';

  @override
  String get cosmosSsoExplainer =>
      'Logga in när din Firefly III-server ligger bakom en Cosmos Cloud-rutt som kräver inloggning. Firefly-token används fortfarande för Firefly självt.';

  @override
  String get cosmosSsoCancelled => 'Inloggningen stängdes innan den blev klar';

  @override
  String get connectionFailedCosmos =>
      'Den servern ligger bakom en Cosmos Cloud-inloggning. Logga in på Cosmos och testa igen.';

  @override
  String get cosmosSsoSignInAction => 'Logga in på Cosmos';

  @override
  String get mcpBasePortLabel => 'Startport';

  @override
  String mcpBasePortHelp(int count) {
    return 'Servern tar första lediga porten härifrån och provar $count. Ändra den om något annat redan upptar intervallet.';
  }

  @override
  String mcpBasePortInvalid(int min, int max) {
    return 'Ange en port mellan $min och $max';
  }

  @override
  String get mcpBasePortReset => 'Återställ till standard';

  @override
  String get scheduleRuleSection => 'Bankdagsregel';

  @override
  String get scheduleRuleEnable => 'Använd en bankdagsregel';

  @override
  String get scheduleRuleHelp =>
      'FireRaccoons prognos och raderna den skriver i förväg följer den här regeln i stället för dagnumret ovan. Firefly III behåller dagnumret för det den själv skapar, så håll det så nära regeln som det går.';

  @override
  String get scheduleAnchorKind => 'Infaller';

  @override
  String get scheduleAnchorDayOfMonth => 'En dag i månaden';

  @override
  String get scheduleAnchorWeekday => 'En veckodag i månaden';

  @override
  String get scheduleAnchorDay => 'Dag i månaden';

  @override
  String get scheduleAnchorDayHelp =>
      '31 betyder sista dagen, och backar i en kortare månad.';

  @override
  String get scheduleAnchorWhich => 'Vilken';

  @override
  String get scheduleNthFirst => 'Första';

  @override
  String get scheduleNthSecond => 'Andra';

  @override
  String get scheduleNthThird => 'Tredje';

  @override
  String get scheduleNthFourth => 'Fjärde';

  @override
  String get scheduleNthFifth => 'Femte';

  @override
  String get scheduleNthLast => 'Sista';

  @override
  String scheduleNthFromLast(int count) {
    return '$count före den sista';
  }

  @override
  String get scheduleAnchorWeekdayName => 'Veckodag';

  @override
  String get scheduleAdjustment => 'Flytta sedan till';

  @override
  String get scheduleAdjustNone => 'Låt den ligga kvar';

  @override
  String get scheduleAdjustPreviousBanking => 'Bankdagen före';

  @override
  String get scheduleAdjustNextBanking => 'Bankdagen efter';

  @override
  String get scheduleCalendar => 'Bankkalender';

  @override
  String get scheduleCalendarWeekend => 'Bara helger';

  @override
  String get scheduleCalendarSweden => 'Sverige';

  @override
  String get scheduleCalendarHelp =>
      'Vilka dagar som räknas som stängda. Sverige räknar midsommarafton, julafton och nyårsafton tillsammans med helgdagarna.';

  @override
  String scheduleRuleNextDates(String dates) {
    return 'Nästa: $dates';
  }

  @override
  String get scheduleRuleNoDates => 'Regeln ger inga datum.';

  @override
  String get navStats => 'Statistik';

  @override
  String get navStatsRaccoon => 'Bytesrapport';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get statsTitleRaccoon => 'Bytesrapport';

  @override
  String get filterTag => 'Tagg';

  @override
  String get noTagsFound => 'Inga taggar hittades.';

  @override
  String get filterBudget => 'Budget';

  @override
  String get noBudgetsFound => 'Inga budgetar hittades.';

  @override
  String get noCategoriesFound => 'Inga kategorier hittades.';

  @override
  String get filterWords => 'Ord';

  @override
  String get filterWordsHint => 'Varje ord måste finnas med';

  @override
  String get applyFilter => 'Använd';

  @override
  String get netFlow => 'Netto';

  @override
  String get prognosisLeaveOut => 'Utelämna';

  @override
  String get prognosisLeaveOutHelp =>
      'Flöden i dessa kategorier eller taggar, eller som innehåller vart och ett av dessa ord, hålls utanför prognosen.';

  @override
  String filterSelectedCount(int count) {
    return '$count valda';
  }

  @override
  String get statsByCategory => 'Per kategori';

  @override
  String get statsOverTime => 'Över tid';

  @override
  String get statsIntervalAuto => 'Automatiskt';

  @override
  String get statsIntervalDay => 'Dag för dag';

  @override
  String get statsIntervalWeek => 'Vecka för vecka';

  @override
  String get statsIntervalMonth => 'Månad för månad';

  @override
  String get statsIntervalQuarter => 'Kvartal för kvartal';

  @override
  String get statsIntervalYear => 'År för år';

  @override
  String get statsChartBars => 'Staplar';

  @override
  String get statsChartLine => 'Linjer';

  @override
  String get statsTableTotal => 'Totalt';

  @override
  String get statsTablePeriod => 'Period';

  @override
  String statsQuarterLabel(int quarter, int year) {
    return 'K$quarter $year';
  }

  @override
  String statsWeekOf(String date) {
    return 'Veckan från $date';
  }

  @override
  String get statsByTag => 'Per tagg';

  @override
  String get statsByBudget => 'Per budget';

  @override
  String get statsByAccount => 'Per konto';

  @override
  String get statsByPayee => 'Per mottagare';

  @override
  String get statsStackedByCategory => 'Staplat per kategori';

  @override
  String get statsStackedByTag => 'Staplat per tagg';

  @override
  String get statsStackedByBudget => 'Staplat per budget';

  @override
  String get statsChartDonut => 'Ring';

  @override
  String get statsOtherSplit => 'Övrigt';

  @override
  String statsStackOrder(String types) {
    return 'Staplar, från vänster till höger: $types';
  }

  @override
  String get statsLevelTypes => 'Typer';

  @override
  String get statsLevelTypesHint =>
      'Utgifter, inkomster och överföringar som helhet';

  @override
  String get statsLevelGroups => 'I detalj';

  @override
  String get statsLevelGroupsHint =>
      'Vad varje typ består av: kategorier, taggar och så vidare';

  @override
  String get statsSeparated => 'Separerade';

  @override
  String get statsMerged => 'Sammanslagna';

  @override
  String get sidebarMoveUp => 'Flytta upp';

  @override
  String get sidebarMoveDown => 'Flytta ner';

  @override
  String get sidebarHide => 'Dölj';

  @override
  String get sidebarCustomize => 'Anpassa sidofältet';

  @override
  String sidebarHidden(String name) {
    return '$name dold';
  }

  @override
  String sidebarFoldSection(String name) {
    return 'Fäll ihop $name';
  }

  @override
  String sidebarUnfoldSection(String name) {
    return 'Fäll ut $name';
  }

  @override
  String get mainAccounts => 'Huvudkonton';

  @override
  String get mainAccountsSubtitle =>
      'Kontona som översikt, Framöver och Statistik utgår från';

  @override
  String get mainAccountsDefaultHint =>
      'Inga valda ännu, så standardkontot används';

  @override
  String mainAccountsCombined(int count) {
    return 'Huvudkonton ($count)';
  }

  @override
  String get mainAccountsNoneToPick => 'Inga tillgångskonton som du kan se än';

  @override
  String get mainAccountsOtherPersonHint =>
      'Bara den inloggade personen eller en administratör kan ändra detta';

  @override
  String get debtFreeTitle => 'Skuldfri datum för alla skulder';

  @override
  String get debtFreeBudgetLabel => 'Månadsbudget för skulder';

  @override
  String debtFreeBudgetHint(String amount) {
    return 'Förslag $amount i månaden: de vanliga betalningarna under de senaste 3 månaderna';
  }

  @override
  String get debtFreeBudgetReset => 'Använd förslaget';

  @override
  String get debtFreeAvalanche => 'Högst ränta först';

  @override
  String get debtFreeSnowball => 'Lägst saldo först';

  @override
  String get debtFreeAvalancheShort => 'Ränta först';

  @override
  String get debtFreeSnowballShort => 'Saldo först';

  @override
  String get debtFreeRecommended => 'Rekommenderas';

  @override
  String get debtFreeBy => 'Skuldfri i';

  @override
  String get debtFreeInterest => 'Total ränta';

  @override
  String get debtFreeDebtsTitle => 'Skulder';

  @override
  String get debtFreeAddRate => 'Lägg till en ränta';

  @override
  String get debtFreeInterestUnknown => 'Okänd';

  @override
  String debtFreeNeedsRate(String debts) {
    return 'Lägg till en ränta på $debts för ett riktigt datum och total ränta.';
  }

  @override
  String get debtFreeBelowMinimums =>
      'Budgeten räcker inte till alla minimibetalningar, så skulderna blir aldrig betalda.';

  @override
  String liabilityFixedRateEnds(String date) {
    return 'Bunden ränta slutar $date';
  }

  @override
  String liabilityFixedRatePayment(
    String now,
    String rate,
    String after,
    String change,
  ) {
    return 'Nu $now i månaden. Med $rate efteråt: $after ($change i månaden).';
  }

  @override
  String get liabilityFixedRateEndsLabel => 'Bunden ränta slutar';

  @override
  String get liabilityFixedRateAfterLabel => 'Ränta efteråt (%)';

  @override
  String get liabilityFixedRateNotSet => 'Inte angiven';

  @override
  String get liabilityFixedRateClear => 'Rensa';

  @override
  String cardPaymentExpected(String amount, String date, String account) {
    return 'Förväntad betalning $amount $date från $account';
  }

  @override
  String cardPaymentNothingYet(String account) {
    return 'Inget att betala än från $account';
  }

  @override
  String get cardPaymentChoose => 'Välj kontot som betalar det här kortet';

  @override
  String get cardPaymentChange => 'Ändra';

  @override
  String get cardPaymentCount => 'Räkna med i prognosen';

  @override
  String get cardPaymentPickTitle => 'Betalas från';

  @override
  String get cardPaymentMonthEnd =>
      'Ingen betaldag är satt, så den infaller sista dagen i månaden';

  @override
  String cardPaymentUpcomingRow(String card) {
    return 'Förväntad betalning till $card';
  }

  @override
  String get cardPaymentExpectedTag => 'Förväntad';

  @override
  String get cardPaymentExpectedNotCounted => 'Förväntad, räknas inte med';

  @override
  String get recurrenceEndsOn => 'Slutar den';

  @override
  String get aheadIncomeEndsMarker => 'Slut';

  @override
  String aheadIncomeEndsLine(String name, String date) {
    return '$name upphör $date.';
  }

  @override
  String aheadIncomeEndsRunwayLine(String name, String date, String months) {
    return '$name upphör $date. Efter det räcker sparandet i $months månader med dina vanliga utgifter.';
  }

  @override
  String get periodLengthPayCycle => 'Löneperiod';

  @override
  String get paydayDay => 'Löningsdag';

  @override
  String get paydayDayDescription =>
      'Dagen lönen kommer. En löneperiod går från löningsdagen till dagen före nästa. Faller löningsdagen på en helg börjar perioden fredagen före.';

  @override
  String get jarGoalOnTrack => 'I fas';

  @override
  String get jarGoalBehind => 'Efter';

  @override
  String get jarGoalAhead => 'Före';

  @override
  String get jarGoalPassed => 'Måldatumet har passerat';

  @override
  String jarNeededPerMonth(String amount) {
    return 'Behövs: $amount i månaden';
  }

  @override
  String jarPutInPerMonth(String amount) {
    return 'Du sätter in: $amount i månaden';
  }

  @override
  String jarReachingAtPace(String month) {
    return 'Målet nås i detta tempo: $month';
  }

  @override
  String get fireTitle => 'FIRE-tal';

  @override
  String get fireHint =>
      'Vad du behöver ha investerat för att leva på avkastningen, utifrån dina utgifter de senaste 12 hela månaderna.';

  @override
  String get fireNumberLabel => 'Ditt FIRE-tal';

  @override
  String fireProgress(String percent) {
    return '$percent % av vägen';
  }

  @override
  String fireAssetsLine(String amount) {
    return '$amount investerat och sparat';
  }

  @override
  String get fireAssetsNote =>
      'Räknar alla tillgångskonton. Bostad och pension ingår, eftersom konton inte är klassade så.';

  @override
  String get fireNoSpending =>
      'Inga utgifter de senaste 12 månaderna, så det finns inget tal att nå.';

  @override
  String fireYearsLine(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Ungefär $years år kvar',
      one: 'Ungefär 1 år kvar',
    );
    return '$_temp0';
  }

  @override
  String get fireYearsReached => 'Du är framme';

  @override
  String get fireYearsOver => 'Mer än 60 år med ditt nuvarande sparande';

  @override
  String get fireYearsNever => 'Utom räckhåll med ditt nuvarande sparande';

  @override
  String fireYearsBasis(String rate) {
    return 'Med ditt sparande de senaste 12 månaderna och en real avkastning på $rate %';
  }

  @override
  String get fireSavingsRateTitle => 'Sparkvot';

  @override
  String fireSavingsRateNow(String percent) {
    return '$percent % förra månaden';
  }

  @override
  String get fireSavingsRateNone => 'Ingen inkomst förra månaden';

  @override
  String get fireSavingsRateHint =>
      'Andel av inkomsten du behåller varje månad, utan överföringar.';

  @override
  String get fireWithdrawalRateLabel => 'Uttagsnivå';

  @override
  String get fireRealReturnLabel => 'Real avkastning';

  @override
  String get scenarioTabScenarios => 'Scenarier';

  @override
  String get scenarioTitle => 'Långsiktiga scenarier';

  @override
  String get scenarioHint =>
      'Lägg förändringar ovanpå dagens läge och jämför upp till fyra vägar, ett till tio år fram.';

  @override
  String get scenarioYears => 'År framåt';

  @override
  String scenarioYearsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count år',
      one: '1 år',
    );
    return '$_temp0';
  }

  @override
  String get scenarioAdd => 'Lägg till scenario';

  @override
  String get scenarioEmpty =>
      'Spara två till fyra scenarier för att jämföra dem här. Varje scenario är en uppsättning förändringar på dagens läge.';

  @override
  String get scenarioBaseline => 'Dagens läge';

  @override
  String get scenarioFull =>
      'Högst fyra scenarier. Ta bort ett för att lägga till ett nytt.';

  @override
  String get scenarioNewTitle => 'Nytt scenario';

  @override
  String get scenarioEditTitle => 'Redigera scenario';

  @override
  String get scenarioChangesTitle => 'Förändringar';

  @override
  String get scenarioNoChanges =>
      'Inga förändringar än. Just nu är detta samma som dagens läge.';

  @override
  String get scenarioAddChange => 'Lägg till förändring';

  @override
  String get scenarioChangeTitle => 'Ny förändring';

  @override
  String get scenarioChangeKind => 'Typ';

  @override
  String get changeIncome => 'Inkomstförändring';

  @override
  String get changeSpending => 'Utgiftsförändring';

  @override
  String get changeOneOff => 'Engångsbelopp';

  @override
  String get changeNewLoan => 'Nytt lån';

  @override
  String get changeLoanRate => 'Ränteförändring på lån';

  @override
  String get changeMonthlyAmount => 'Belopp per månad';

  @override
  String get changeFromDate => 'Från';

  @override
  String get changeStartDate => 'Start';

  @override
  String get changeDate => 'Datum';

  @override
  String get changeMonths => 'Månader (tomt för hela perioden)';

  @override
  String get changeIncomeHint =>
      'Minus för en sänkning, till exempel lägre lön under föräldraledigheten.';

  @override
  String get changeSpendingHint =>
      'Extra utgifter per månad. Ange ett positivt belopp.';

  @override
  String get changeOneOffHint =>
      'Minus för pengar som går ut, till exempel en kontantinsats.';

  @override
  String get changePrincipal => 'Lånat belopp';

  @override
  String get changeRate => 'Årsränta (%)';

  @override
  String get changeTerm => 'Löptid (månader)';

  @override
  String get changeLoan => 'Lån';

  @override
  String get changeNewRate => 'Ny årsränta (%)';

  @override
  String get changeNoLoans => 'Inga lån med skuld att räkna om.';

  @override
  String changeRecurringDetail(String amount, String from) {
    return '$amount per månad från $from';
  }

  @override
  String changeRecurringDetailFor(String amount, String from, String months) {
    return '$amount per månad från $from i $months månader';
  }

  @override
  String changeOneOffDetail(String amount, String date) {
    return '$amount den $date';
  }

  @override
  String changeNewLoanDetail(
    String amount,
    String rate,
    String months,
    String start,
  ) {
    return '$amount till $rate % på $months månader från $start';
  }

  @override
  String changeLoanRateDetail(String account, String rate, String from) {
    return '$account till $rate % från $from';
  }

  @override
  String get scenarioChartTitle => 'Nettoförmögenhet per scenario';

  @override
  String get scenarioColScenario => 'Scenario';

  @override
  String get scenarioColEnd => 'Nettoförmögenhet i slutet';

  @override
  String get scenarioColLowest => 'Lägsta saldo på huvudkonton';

  @override
  String get scenarioColBelow => 'Månader under buffert';

  @override
  String get scenarioCushionMissing =>
      'Ställ in en buffert i Ahead för att räkna månaderna under den.';

  @override
  String scenarioRowChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count förändringar',
      one: '1 förändring',
      zero: 'Inga förändringar',
    );
    return '$_temp0';
  }

  @override
  String get scenarioNeedTwo => 'Lägg till ett andra scenario för att jämföra.';

  @override
  String get accessNow => 'Nu';

  @override
  String get accessWithinDays => 'Inom dagar';

  @override
  String get accessLocked => 'Låst';

  @override
  String get accessNowHint => 'Lönekonto, sparkonto och kontanter';

  @override
  String get accessWithinDaysHint => 'Fonder och investeringar';

  @override
  String get accessLockedHint => 'Pension och bostad';

  @override
  String get accessSpeedTitle => 'Hur snabbt pengarna går att nå';

  @override
  String get accessSpeedField => 'Hur snabbt det går att nå';

  @override
  String get accessSpeedAuto => 'Automatiskt';

  @override
  String get emergencyFundTitle => 'Buffert';

  @override
  String emergencyFundProgress(String months, int target) {
    return '$months av $target månader';
  }

  @override
  String emergencyFundSaveAside(String amount, int target, String month) {
    return 'Lägg undan $amount i månaden för att nå $target månader till $month';
  }

  @override
  String emergencyFundReached(int target) {
    return 'Du klarar $target månaders nödvändiga utgifter.';
  }

  @override
  String get emergencyFundSetUp =>
      'Markera nödvändiga kategorier i Inställningar för att se hur många månader pengarna räcker.';

  @override
  String get emergencySettingsSubtitle =>
      'Nödvändiga kategorier och målet i månader';

  @override
  String emergencyTargetMonths(int count) {
    return 'Mål: $count månader';
  }

  @override
  String get emergencyNoCategories => 'Inga kategorier än';

  @override
  String get emergencyEssentialCategory => 'Nödvändig för bufferten';

  @override
  String get emergencyEssentialCategoryHint =>
      'Räknas med i nödvändiga utgifter per månad';

  @override
  String get navWealth => 'Förmögenhet';

  @override
  String get navWealthRaccoon => 'Skattkammarräkning';

  @override
  String get wealthChartTitle => 'Förmögenhet över tid';

  @override
  String get wealthMoveTitle => 'Vad som flyttade din nettoförmögenhet';

  @override
  String get wealthMoveIntro =>
      'Varje månads förändring, uppdelad i pengar kvar av inkomsten efter utgifter och kursrörelser på investeringar. Välj en månad för dess siffror.';

  @override
  String wealthChangeOverPeriod(String amount) {
    return '$amount under perioden';
  }

  @override
  String wealthMoveSentence(
    String change,
    String start,
    String end,
    String month,
    String saved,
    String market,
  ) {
    return '$month: nettoförmögenhet $change, från $start till $end. Kvar av inkomsten: $saved. Marknaden: $market.';
  }

  @override
  String get wealthLegendCash => 'Kontanter';

  @override
  String get wealthLegendInvestments => 'Investeringar';

  @override
  String get wealthLegendHome => 'Bostad';

  @override
  String get wealthLegendPension => 'Pension';

  @override
  String get wealthLegendDebts => 'Skulder';

  @override
  String get wealthMoveKept => 'Kvar av inkomsten';

  @override
  String get wealthMoveMarket => 'Marknaden';

  @override
  String get wealthNoHistory =>
      'Ännu inte tillräckligt med saldohistorik för perioden.';

  @override
  String get wealthNoMonthMove =>
      'Behöver föregående månad för att dela upp förändringen.';

  @override
  String get investmentValues => 'Investeringsvärden';

  @override
  String investmentPaidIn(String amount) {
    return 'Insatt $amount';
  }

  @override
  String get investmentHoldingColumn => 'Innehav';

  @override
  String get investmentValueColumn => 'Värde';

  @override
  String get investmentReturnColumn => 'Mot insatt';

  @override
  String get investmentImportAvanza => 'Importera Avanza-export';

  @override
  String get investmentUpdateValue => 'Uppdatera värde';

  @override
  String get investmentImportTitle => 'Importera innehav';

  @override
  String investmentImportMessage(String count, String value, String delta) {
    return '$count innehav värda $value. En värdeförändring på $delta bokförs så att saldot stämmer.';
  }

  @override
  String get investmentPostChange => 'Bokför förändring';

  @override
  String investmentImportFailed(String reason) {
    return 'Den här filen är inte en Avanza-export av innehav: $reason';
  }

  @override
  String get investmentNoHoldings =>
      'Inga innehav importerade än. Importera en Avanza-export eller uppdatera värdet.';

  @override
  String get investmentValueUpdated => 'Värdet uppdaterat';

  @override
  String get investmentAlreadyAtValue => 'Kontot har redan det värdet';

  @override
  String get investmentNewValue => 'Nytt värde';

  @override
  String get homeEquity => 'Eget kapital i bostaden';

  @override
  String get homeTrack => 'Följ som bostad';

  @override
  String get homeStopTracking => 'Sluta följa';

  @override
  String get homeSettings => 'Bostadsinställningar';

  @override
  String get homeMortgage => 'Bolån';

  @override
  String get homeNoMortgage => 'Inget bolån kopplat';

  @override
  String get homeAssociationDebt => 'Föreningens skuld per andel';

  @override
  String homeEquityAmount(String amount) {
    return 'Eget kapital $amount';
  }

  @override
  String get homeLoanPart => 'Lån';

  @override
  String get homeAssociationPart => 'Förening';

  @override
  String get homeYourPart => 'Din del';

  @override
  String get currencyEffectTitle => 'Valutaeffekt';

  @override
  String currencyEffectSpent(String amount) {
    return 'Spenderat $amount';
  }

  @override
  String currencyEffectReceived(String amount) {
    return 'Mottaget $amount';
  }

  @override
  String currencyEffectRate(String amount) {
    return 'Växelkurs $amount';
  }

  @override
  String currencyEffectFell(String currency, String percent, String primary) {
    return '$currency föll $percent % mot $primary under perioden.';
  }

  @override
  String currencyEffectRose(String currency, String percent, String primary) {
    return '$currency steg $percent % mot $primary under perioden.';
  }

  @override
  String currencyEffectSteady(String currency, String primary) {
    return '$currency låg stilla mot $primary under perioden.';
  }

  @override
  String get currencyEffectUnavailable =>
      'Inga växelkurser för perioden, så valutaeffekten är dold.';

  @override
  String get navReview => 'Granskning';

  @override
  String get reviewBankTitle => 'Kontona stämmer med banken';

  @override
  String get reviewBankClear => 'Alla konton stämmer';

  @override
  String reviewBankPending(int count) {
    return '$count kvar att kontrollera';
  }

  @override
  String reviewBankAttention(int count) {
    return '$count skiljer sig från banken';
  }

  @override
  String get reviewUncategorisedTitle => 'Transaktioner utan kategori';

  @override
  String get reviewUncategorisedClear => 'Allt har en kategori';

  @override
  String reviewUncategorisedCount(int count) {
    return '$count att kategorisera';
  }

  @override
  String get reviewShowTransactions => 'Visa transaktioner';

  @override
  String get reviewUnusualTitle => 'Ovanliga utgifter';

  @override
  String get reviewUnusualClear => 'Inget ovanligt';

  @override
  String reviewUnusualCount(int count) {
    return '$count klart över det vanliga';
  }

  @override
  String reviewUnusualLine(String amount, String payee, String usual) {
    return '$amount hos $payee, normalt $usual';
  }

  @override
  String get reviewBudgetsTitle => 'Så gick budgetarna';

  @override
  String reviewBudgetsSummary(int onTrack, int counted) {
    return '$onTrack av $counted på rätt spår';
  }

  @override
  String get reviewBudgetsNone => 'Inga budgetar hade någon gräns';

  @override
  String get reviewLoading => 'Laddar…';

  @override
  String get reviewNetWorthTitle => 'Nettoförmögenhet';

  @override
  String reviewNetWorthChange(String change) {
    return '$change under månaden';
  }

  @override
  String get reviewCloseMonth => 'Avsluta månaden';

  @override
  String reviewClosedOn(String month, String date) {
    return '$month avslutad $date';
  }

  @override
  String get reviewReopen => 'Öppna igen';

  @override
  String get reviewRecapTitle => 'Jämfört med vanligt';

  @override
  String get recapShowAll => 'Visa alla';

  @override
  String get recapShowFewer => 'Visa färre';

  @override
  String get moreStatusReview => 'Granska månaden';

  @override
  String recapKept(String month, String amount) {
    return '$month är avslutad. Du sparade $amount.';
  }

  @override
  String recapKeptBest(String month, String amount, String since) {
    return '$month är avslutad. Du sparade $amount, din bästa månad sedan $since!';
  }

  @override
  String recapSpentMore(String month, String amount) {
    return '$month är avslutad. Du spenderade $amount mer än det som kom in.';
  }

  @override
  String get recapAboutUsual => 'Ungefär som vanligt';

  @override
  String get recapBestThisYear => 'Bäst i år';

  @override
  String get recapNewThisMonth => 'Nytt den här månaden';

  @override
  String recapMoreThanUsual(int percent) {
    return '$percent % mer än vanligt';
  }

  @override
  String recapLessThanUsual(int percent) {
    return '$percent % mindre än vanligt';
  }

  @override
  String get recapEarlierMonth => 'Tidigare månad';

  @override
  String get recapLaterMonth => 'Senare månad';

  @override
  String get recapSwipeHint => 'Svep för tidigare månader';

  @override
  String ruleSuggestionPrompt(String payee, String category) {
    return 'Du har lagt $payee under $category två gånger. Göra så varje gång?';
  }

  @override
  String get ruleSuggestionMake => 'Gör en regel';

  @override
  String get ruleSuggestionNotNow => 'Inte nu';

  @override
  String get ruleSuggestionStemLabel => 'Namnet innehåller';

  @override
  String ruleSuggestionCreated(String payee, String category) {
    return 'Regel skapad: $payee hamnar nu under $category.';
  }

  @override
  String ruleSuggestionFailed(String error) {
    return 'Det gick inte att skapa regeln: $error';
  }

  @override
  String get householdSplitTitle => 'Hushållsfördelning';

  @override
  String get householdSplitSubtitle =>
      'Gemensamma utgifter, vem som betalade och vad som återstår';

  @override
  String get householdSplitSettings => 'Fördelningsinställningar';

  @override
  String get householdSplitTagLabel => 'Delad tagg';

  @override
  String householdSplitRatioLabel(String name) {
    return '${name}s andel';
  }

  @override
  String get householdSplitRatioHint =>
      'Relativa vikter: 60 och 40 delar 60/40.';

  @override
  String get householdSplitMonthPrevious => 'Föregående månad';

  @override
  String get householdSplitMonthNext => 'Nästa månad';

  @override
  String householdSplitTotals(String paid, String share) {
    return 'Betalat $paid · rättvis andel $share';
  }

  @override
  String get householdSplitEmptyMonth =>
      'Inga gemensamma utgifter den här månaden.';

  @override
  String householdSplitPaidBy(String name) {
    return 'Betald av $name';
  }

  @override
  String get householdSplitNoPayer => 'Ingen betalare: kontot har ingen ägare';

  @override
  String householdSplitOwesYou(String name, String amount) {
    return '$name är skyldig dig $amount';
  }

  @override
  String householdSplitYouOwe(String name, String amount) {
    return 'Du är skyldig $name $amount';
  }

  @override
  String get householdSplitSettled => 'Allt jämnt. Inget att betala.';

  @override
  String get householdSplitSettleUp => 'Gör upp';

  @override
  String householdSplitSettleConfirmTitle(String name) {
    return 'Göra upp med $name?';
  }

  @override
  String householdSplitSettleConfirmBody(
    String amount,
    String from,
    String to,
  ) {
    return 'Flyttar $amount från $from till $to, märkt settlement.';
  }

  @override
  String householdSplitSettledSnack(String amount) {
    return '$amount uppgjort.';
  }

  @override
  String get householdSplitNoSettleAccount =>
      'Ingen av er har ett tillgångskonto att göra upp från.';

  @override
  String get householdSplitSettleFailed =>
      'Det gick inte att registrera uppgörelsen.';

  @override
  String get householdSplitNeedsTwo =>
      'Lägg till en andra person för att dela kostnader.';

  @override
  String get importStatement => 'Importera kontoutdrag';

  @override
  String get importStatementChooseFile => 'Välj bankexport';

  @override
  String get importStatementAccount => 'Konto';

  @override
  String get importStatementNotRecognised =>
      'FireRaccoon känner inte igen filen. Den läser export från Handelsbanken, Revolut, Bank Norwegian och Avanza.';

  @override
  String get importStatementAlreadyInFirefly => 'Finns redan i Firefly';

  @override
  String get importStatementNew => 'Ny';

  @override
  String importStatementLikePayee(String payee) {
    return 'Som $payee';
  }

  @override
  String get importStatementNoSuggestion =>
      'Ingen liknande betalning. Bankens text används.';

  @override
  String importStatementCounts(int existing, int fresh) {
    return '$existing finns redan i Firefly, $fresh nya';
  }

  @override
  String importStatementSkipped(int count) {
    return '$count rader utelämnade: väntande, annan valuta eller oläsliga';
  }

  @override
  String importStatementAddNew(int count) {
    return 'Lägg till $count nya';
  }

  @override
  String importStatementAdded(int count) {
    return '$count transaktioner tillagda.';
  }

  @override
  String importStatementStopped(int added, String error) {
    return 'Avbröts efter $added transaktioner: $error';
  }

  @override
  String get importStatementNothingNew =>
      'Alla rader i kontoutdraget finns redan i Firefly.';

  @override
  String get accountDetails => 'Kontouppgifter';

  @override
  String get passwordChangeEndsKeys =>
      'När du byter upphör även agentnycklarna som skapades med det gamla lösenordet.';

  @override
  String get mcpKeyIssuedBodyServer =>
      'Skicka nyckeln till servern som bearer-token. Den är redan ifylld i uppgifterna nedan. Du kan öppna den igen senare från listan.';

  @override
  String get mcpServerHint =>
      'Servern svarar agenter själv, så det fungerar även från en webbläsare.';

  @override
  String undoPartlyRestored(int count, String error) {
    return 'Kontot är tillbaka, men $count av raderna som försvann med det saknas. Återställ posten i historiken för att försöka igen. Firefly III svarade: $error';
  }

  @override
  String undoFilesNotRestored(int count, String error) {
    return 'Transaktionen är tillbaka, men $count av dess filer nekades. Firefly III svarade: $error';
  }
}
