// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FireRaccoon';

  @override
  String get appTagline => 'The brightest bandit for your budget.';

  @override
  String get appNameFire => 'Fire';

  @override
  String get appNameRaccoon => 'Raccoon';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navDashboardShort => 'Dash';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navPayees => 'Payees';

  @override
  String get navCategoriesTags => 'Categories and tags';

  @override
  String get navSubscriptions => 'Subscriptions & Recurring';

  @override
  String get navPiggyBanks => 'Piggy banks';

  @override
  String get navLiabilities => 'Liabilities';

  @override
  String get navProjection => 'Projection';

  @override
  String get navPrognosis => 'Prognosis';

  @override
  String get navSettings => 'Settings';

  @override
  String get netWorth => 'Net worth';

  @override
  String get search => 'Search...';

  @override
  String get loading => 'Loading…';

  @override
  String get fireflyUser => 'Firefly user';

  @override
  String get fireflyConnected => 'Firefly III · connected';

  @override
  String get fireflyDisconnected => 'Firefly III · disconnected';

  @override
  String get fireflyConnectionChecking => 'Firefly III · checking…';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Make it yours, and keep it running';

  @override
  String get makeItYours => 'Make it yours';

  @override
  String get languageAndFormats => 'Language and formats';

  @override
  String get historySection => 'History';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select language';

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
  String get defaultCurrency => 'Default Currency';

  @override
  String get selectCurrency => 'Select currency';

  @override
  String get primaryCurrencyChangeWarning =>
      'Firefly III may recalculate stored amounts when the default currency changes.';

  @override
  String primaryCurrencyChanged(String code) {
    return 'Default currency set to $code';
  }

  @override
  String failedToSetPrimaryCurrency(String error) {
    return 'Failed to set default currency: $error';
  }

  @override
  String get primaryCurrencyCurrent => 'Current';

  @override
  String get changePrimaryCurrencyTitle => 'Change default currency';

  @override
  String changePrimaryCurrencyMessage(String code, String warning) {
    return 'Change the default currency to $code? $warning';
  }

  @override
  String get changePrimaryCurrencyConfirm => 'Change';

  @override
  String get connectToFireflyToLoad => 'Connect to Firefly III to load';

  @override
  String get managedInFirefly => 'Managed in Firefly III';

  @override
  String get appearance => 'Appearance';

  @override
  String get raccoonMode => 'Raccoon Mode';

  @override
  String get themeStyle => 'Theme Style';

  @override
  String get navGroupMoney => 'Your money';

  @override
  String get navGroupPlaces => 'Where it lives';

  @override
  String get navGroupTidy => 'Keep it tidy';

  @override
  String get navTabHome => 'Home';

  @override
  String get navTabActivity => 'Activity';

  @override
  String get navTabMore => 'More';

  @override
  String get moreNote =>
      'Everything else lives here. Hold any tile to pin it to the tab bar.';

  @override
  String moreStatusLowPoint(String amount) {
    return 'Low point $amount';
  }

  @override
  String moreStatusNet(String amount) {
    return 'Net $amount';
  }

  @override
  String moreStatusOwe(String amount) {
    return 'Owe $amount';
  }

  @override
  String moreStatusPutAside(String amount) {
    return '$amount put aside';
  }

  @override
  String moreStatusBudgets(String spent, String budgeted) {
    return '$spent of $budgeted';
  }

  @override
  String moreStatusSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return '$_temp0';
  }

  @override
  String moreStatusPayees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payees',
      one: '1 payee',
    );
    return '$_temp0';
  }

  @override
  String moreStatusCategories(int categories, int tags) {
    return '$categories categories, $tags tags';
  }

  @override
  String get moreStatusHistory => 'Undo and redo';

  @override
  String get moreStatusSettings => 'Formats, server, backups';

  @override
  String get navTabAdd => 'Add a transaction';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get addButton => 'Add';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeSubtitle =>
      'Bigger text everywhere. Layouts reflow to fit.';

  @override
  String get textSizeStandard => 'Standard';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeLarger => 'Larger';

  @override
  String get themeStyleSubtitle =>
      'Pick a palette, accent colour, and brightness. Changes apply instantly.';

  @override
  String get systemDefault => 'System Default';

  @override
  String get themeBrightness => 'Brightness';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themePalette => 'Palette';

  @override
  String get paletteClassic => 'Classic';

  @override
  String get paletteSpectrum => 'Spectrum';

  @override
  String get paletteRaccoon => 'Raccoon';

  @override
  String get themeAccentColor => 'Accent colour';

  @override
  String get themePreview => 'Preview';

  @override
  String get done => 'Done';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentBlue => 'Blue';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentRed => 'Red';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentSky => 'Sky';

  @override
  String get accentCharcoal => 'Charcoal';

  @override
  String get accentSilver => 'Silver';

  @override
  String get accentTan => 'Tan';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentSlate => 'Slate';

  @override
  String get accentMidnight => 'Midnight';

  @override
  String get accentSmoke => 'Smoke';

  @override
  String get accentPearl => 'Pearl';

  @override
  String get backendConnection => 'Backend Connection (Firefly III)';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get notConnected => 'Not connected';

  @override
  String get oauth2Connection => 'OAuth2 Connection';

  @override
  String get personalAccessToken => 'Personal Access Token';

  @override
  String get notSet => 'Not set';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get fireflyConnectionTitle => 'Firefly III Connection';

  @override
  String get serverUrlLabel =>
      'Server URL (e.g. https://firefly.my-domain.com)';

  @override
  String get allowHttpConnections => 'Allow HTTP connections';

  @override
  String get authenticationMethod => 'Authentication Method';

  @override
  String get oauth2 => 'OAuth2';

  @override
  String get oauthClientId => 'OAuth Client ID';

  @override
  String get testConnection => 'Test Connection';

  @override
  String get connectionSuccessful => 'Connection successful!';

  @override
  String get connectionFailed =>
      'Connection failed. Please check your URL and Token.';

  @override
  String get loginViaBrowser => 'Login via Browser';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String errorGeneric(String error) {
    return 'Error: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Error loading data: $error';
  }

  @override
  String get tabInsights => 'Insights';

  @override
  String get tabAccounts => 'Accounts';

  @override
  String get tabFocus => 'Focus';

  @override
  String get totalBalance => 'Total balance';

  @override
  String incomeMonth(String month) {
    return 'Income · $month';
  }

  @override
  String spendingMonth(String month) {
    return 'Spending · $month';
  }

  @override
  String savedMonth(String month) {
    return 'Saved · $month';
  }

  @override
  String get stash => 'Stash';

  @override
  String get snatched => 'Snatched';

  @override
  String get burnt => 'Burnt';

  @override
  String get navDashboardRaccoon => 'The Den';

  @override
  String get navDashboardShortRaccoon => 'Den';

  @override
  String get navAccountsRaccoon => 'Stashes';

  @override
  String get navTransactionsRaccoon => 'Heist Log';

  @override
  String get navBudgetsRaccoon => 'Hoard Plans';

  @override
  String get navSubscriptionsRaccoon => 'Recurring Raids';

  @override
  String get navPiggyBanksRaccoon => 'Mini Stashes';

  @override
  String get navProjectionRaccoon => 'Crystal Stash';

  @override
  String get navPrognosisRaccoon => 'Month-end loot';

  @override
  String get navSettingsRaccoon => 'Den Rules';

  @override
  String get netWorthRaccoon => 'Total Hoard';

  @override
  String get searchRaccoon => 'Sniff around…';

  @override
  String get accountsTitleRaccoon => 'Stashes';

  @override
  String get transactionsTitleRaccoon => 'Heist Log';

  @override
  String get budgetsTitleRaccoon => 'Hoard Plans';

  @override
  String get projectionTitleRaccoon => 'Crystal Stash';

  @override
  String get settingsTitleRaccoon => 'Den Rules';

  @override
  String get tabInsightsRaccoon => 'Loot Intel';

  @override
  String get tabAccountsRaccoon => 'Stashes';

  @override
  String get tabFocusRaccoon => 'Heist HQ';

  @override
  String get totalBalanceRaccoon => 'Full Stash';

  @override
  String incomeMonthRaccoon(String month) {
    return 'Snatched · $month';
  }

  @override
  String spendingMonthRaccoon(String month) {
    return 'Burnt · $month';
  }

  @override
  String savedMonthRaccoon(String month) {
    return 'Stashed · $month';
  }

  @override
  String get cashFlowRaccoon => 'Loot Flow';

  @override
  String get whereMoneyGoesRaccoon => 'Where loot goes';

  @override
  String get recentActivityRaccoon => 'Recent Raids';

  @override
  String get yourAccountsRaccoon => 'Your Stashes';

  @override
  String get budgetsAtGlanceRaccoon => 'Hoard at a glance';

  @override
  String get viewAllAccountsRaccoon => 'All stashes';

  @override
  String get assetAccountsRaccoon => 'Treasure Stashes';

  @override
  String get liabilityAccountsRaccoon => 'Debts & IOUs';

  @override
  String get stocksAndFundsAccountsRaccoon => 'Market Stashes';

  @override
  String get allAccountsRaccoon => 'All Stashes';

  @override
  String get accountsRaccoon => 'Stashes';

  @override
  String get newTransactionRaccoon => 'Plan a Heist';

  @override
  String get editTransactionRaccoon => 'Edit Heist';

  @override
  String transactionsCountRaccoon(int count) {
    return '$count heists';
  }

  @override
  String get oneTransactionRaccoon => '1 heist';

  @override
  String get transactionTypeDepositRaccoon => 'Snatch';

  @override
  String get transactionTypeWithdrawalRaccoon => 'Burn';

  @override
  String get transactionTypeTransferRaccoon => 'Stash Shuffle';

  @override
  String get expenseLabelRaccoon => 'Burn';

  @override
  String get spentRaccoon => 'Burnt';

  @override
  String get newBudgetRaccoon => 'New Hoard Plan';

  @override
  String get projectedBalanceRaccoon => 'Future Hoard';

  @override
  String get piggyBankRaccoon => 'Mini Stash';

  @override
  String get transfersRaccoon => 'Stash Shuffles';

  @override
  String get expensesFilterRaccoon => 'Burns';

  @override
  String get noTransactionsYetRaccoon => 'No heists yet';

  @override
  String get lookingAheadRaccoon => 'Peeking Ahead';

  @override
  String get openProjectionRaccoon => 'Peek the Future';

  @override
  String get editAccountRaccoon => 'Edit Stash';

  @override
  String get accountNameRaccoon => 'Stash name';

  @override
  String get filterAccountRaccoon => 'Filter Stash';

  @override
  String get sourceAccountRaccoon => 'From Stash';

  @override
  String get destinationAccountRaccoon => 'To Stash';

  @override
  String get totalSpentPeriodRaccoon => 'Total burnt this period';

  @override
  String get totalIncomePeriodRaccoon => 'Total snatched this period';

  @override
  String get totalTransferredPeriodRaccoon => 'Total shuffled this period';

  @override
  String get newAccount => 'New Account';

  @override
  String get newLiability => 'New Liability';

  @override
  String get newExpense => 'New Expense';

  @override
  String get newAccountRaccoon => 'New Stash';

  @override
  String get newLiabilityRaccoon => 'New IOU';

  @override
  String get newExpenseRaccoon => 'Plan a Burn';

  @override
  String get income => 'Income';

  @override
  String get spending => 'Spending';

  @override
  String get saved => 'Saved';

  @override
  String get cashFlow => 'Cash flow';

  @override
  String get whereMoneyGoes => 'Where money goes';

  @override
  String get moneyFlowTitle => 'Where it came from, where it went';

  @override
  String get pulseSafeToSpend => 'Safe to spend';

  @override
  String get pulseIncomeSupports => 'What your income supports';

  @override
  String pulseShortfall(String amount) {
    return 'Spending runs $amount a month ahead of income.';
  }

  @override
  String pulsePerDay(String amount) {
    return '$amount a day';
  }

  @override
  String pulseUntil(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days away',
      one: '1 day away',
    );
    return 'until $date, $_temp0';
  }

  @override
  String get pulseEverydayAccount => 'Everyday account';

  @override
  String pulseSavedInJar(String amount) {
    return '$amount saved in the jar';
  }

  @override
  String pulseSafeHero(String amount, String date) {
    return '$amount a day is safe to spend until $date';
  }

  @override
  String pulseNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'for the next $days days',
      one: 'for the next day',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgets => 'Budgets this month';

  @override
  String pulseBudgetsOnTrack(int within, int total) {
    return '$within of $total on track';
  }

  @override
  String pulseBudgetsOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count past their limit',
      one: '1 past its limit',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgetsAllWithin => 'all within their limits';

  @override
  String get pulseLowestPoint => 'Lowest point ahead';

  @override
  String pulseLowestOn(String date) {
    return 'on $date';
  }

  @override
  String pulseBelowZeroOn(String date) {
    return 'below zero from $date';
  }

  @override
  String get moneyFlowCameIn => 'Came in';

  @override
  String get moneyFlowWentOut => 'Went out';

  @override
  String get moneyFlowKept => 'Kept';

  @override
  String get moneyFlowFromReserves => 'From savings';

  @override
  String get moneyFlowEverythingElse => 'Everything else';

  @override
  String get moneyFlowCameInFrom => 'Came in from';

  @override
  String get moneyFlowWentOutTo => 'Went out to';

  @override
  String get moneyFlowEmpty => 'Nothing came in or went out in this period.';

  @override
  String moneyFlowSummary(String cameIn, String wentOut) {
    return '$cameIn came in and $wentOut went out.';
  }

  @override
  String get moneyFlowEverything => 'Everything';

  @override
  String moneyFlowShareIn(int percent) {
    return '$percent% of everything that came in';
  }

  @override
  String moneyFlowShareOut(int percent) {
    return '$percent% of everything that went out';
  }

  @override
  String moneyFlowShareKept(int percent) {
    return '$percent% of what came in stayed with you';
  }

  @override
  String get moneyFlowLastSixMonths => 'Last six months';

  @override
  String get moneyFlowWhatIsInside => 'What is inside';

  @override
  String moneyFlowSeeTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $count transactions',
      one: 'See 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowSortTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sort $count transactions',
      one: 'Sort 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowAverageNote(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions, $average on average',
      one: '1 transaction, $average on average',
    );
    return '$_temp0';
  }

  @override
  String get moneyFlowVsUsualSame => 'About usual';

  @override
  String moneyFlowVsUsualUp(int percent) {
    return '$percent% more than usual';
  }

  @override
  String moneyFlowVsUsualDown(int percent) {
    return '$percent% less than usual';
  }

  @override
  String get moneyFlowVsPreviousSame => 'About the same as before';

  @override
  String moneyFlowVsPreviousUp(int percent) {
    return '$percent% more than before';
  }

  @override
  String moneyFlowVsPreviousDown(int percent) {
    return '$percent% less than before';
  }

  @override
  String get noSpendingThisMonth => 'No spending this month yet';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get viewAll => 'View all';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get lookingAhead => 'Looking ahead';

  @override
  String get spendingPaceWarning =>
      'Spending pace may exceed income this month';

  @override
  String get openProjection => 'Open projection';

  @override
  String get yourAccounts => 'Your Accounts';

  @override
  String get budgetsAtGlance => 'Budgets at a glance';

  @override
  String get viewAllAccounts => 'View all accounts';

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
  String get monthEndPrognosis => 'Month-end prognosis';

  @override
  String get projectedEndOfMonth => 'End of month';

  @override
  String get includeCreditCardPayments => 'Include credit card payments';

  @override
  String prognosisDeltaPositive(String amount) {
    return '+$amount expected';
  }

  @override
  String prognosisDeltaNegative(String amount) {
    return '$amount expected';
  }

  @override
  String get prognosisLowBalanceWarning => 'Projected balance may go negative';

  @override
  String get prognosisDebtWarning => 'Projected debt may increase';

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
  String get prognosisIncludeCreditCards => 'Credit cards';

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
  String get prognosisIncludeLiabilities => 'Loans and debts';

  @override
  String prognosisCountsLine(String items) {
    return 'Counts: $items.';
  }

  @override
  String prognosisLeavesOutLine(String items) {
    return 'Leaves out: $items.';
  }

  @override
  String get prognosisChangeSources => 'Change what counts';

  @override
  String prognosisNegativeOn(String date) {
    return 'Negative on $date';
  }

  @override
  String get prognosisCurrentBalance => 'Current balance';

  @override
  String get aheadTitle => 'Ahead';

  @override
  String get aheadCushionTitle => 'Your cushion';

  @override
  String get aheadCushionHint => 'The balance you never want to dip under.';

  @override
  String get aheadCushionBelow => 'Dips below your cushion';

  @override
  String get aheadCushionAbove => 'Stays above your cushion';

  @override
  String aheadCushionLine(String amount) {
    return 'Your cushion, $amount';
  }

  @override
  String get aheadWhatIfTitle => 'What if?';

  @override
  String get aheadWhatIfHint =>
      'Add an amount to see how the line changes. Nothing is saved.';

  @override
  String get aheadWhatIfAmount => 'Amount';

  @override
  String get aheadWhatIfSignHint => 'Use a minus for money going out.';

  @override
  String get aheadWhatIfOnce => 'One-off';

  @override
  String get aheadWhatIfMonthly => 'Every month';

  @override
  String aheadWhatIfResult(String low, String base, String end) {
    return 'Lowest point would be $low, not $base. You would end at $end.';
  }

  @override
  String get aheadWhatIfClear => 'Clear';

  @override
  String get aheadJarsTitle => 'Jars you are filling';

  @override
  String aheadJarProgress(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String aheadJarReadyBy(String date) {
    return 'Ready by $date';
  }

  @override
  String get aheadCushionField => 'Cushion';

  @override
  String get prognosisLowestPoint => 'Lowest point';

  @override
  String get prognosisWhereItEnds => 'Where it ends';

  @override
  String get prognosisPredictedBalances => 'Predicted balances';

  @override
  String get noChangeVsLastMonth => 'No change vs last month';

  @override
  String get newActivityThisMonth => 'New activity this month';

  @override
  String percentVsLastMonth(String arrow, String percent) {
    return '$arrow$percent% vs last month';
  }

  @override
  String projectedSavingsHeadline(String amount) {
    return '$amount projected savings this month';
  }

  @override
  String onPaceDetail(String amount) {
    return 'On pace for $amount saved by month end';
  }

  @override
  String spendingOutpacingDetail(String amount) {
    return 'Spending is outpacing income by $amount';
  }

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get assetAccounts => 'Asset Accounts';

  @override
  String get stocksAndFundsAccounts => 'Stocks & Funds Accounts';

  @override
  String get liabilityAccounts => 'Liability Accounts';

  @override
  String get noAccountsFound => 'No accounts found.';

  @override
  String get allAccounts => 'All accounts';

  @override
  String get assetsOnly => 'Assets only';

  @override
  String get liabilitiesOnly => 'Liabilities only';

  @override
  String get accountName => 'Account name';

  @override
  String get accountRoleDefault => 'Checking account';

  @override
  String get accountRoleShared => 'Shared account';

  @override
  String get accountRoleSaving => 'Savings account';

  @override
  String get accountRoleCreditCard => 'Credit card';

  @override
  String get holdingAccountFundLabel => '(Fund)';

  @override
  String get holdingAccountStockLabel => '(Stock)';

  @override
  String fireflyCannotEmpty(String fields) {
    return 'Firefly III cannot empty this through its API: $fields. Put it back to save, or remove it in Firefly III.';
  }

  @override
  String failedToUpdate(String error) {
    return 'Failed to update: $error';
  }

  @override
  String get name => 'Name';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get activityTitle => 'Activity';

  @override
  String comingUpCount(int count) {
    return 'Coming up: $count';
  }

  @override
  String get needsCategoryChip => 'Needs a category';

  @override
  String get serverSetupTitle => 'Hello! Let\'s set things up';

  @override
  String get serverSetupSubtitle => 'Three things and FireRaccoon is ready.';

  @override
  String get serverSetupStepFirefly => '1. Firefly III';

  @override
  String get serverSetupStepYou => '2. You';

  @override
  String get serverSetupStepLock => '3. Lock it';

  @override
  String get serverSetupFireflyUrl => 'Firefly III URL';

  @override
  String get serverSetupTokenLabel => 'Firefly personal access token';

  @override
  String get serverSetupTokenHint => 'Paste it from Firefly, Options, Profile';

  @override
  String get serverSetupAdminName => 'Admin name';

  @override
  String get serverSetupAdminPassword => 'Admin password';

  @override
  String get serverSetupAdminPasswordHint => 'Min 10 characters';

  @override
  String get serverSetupDataPassword => 'Data password';

  @override
  String get serverSetupDataPasswordHint =>
      'Seals your data on this device. Write it down, it cannot be recovered.';

  @override
  String get serverSetupSubmit => 'Create admin and connect';

  @override
  String get serverSetupInsecureTitle => 'Allow insecure HTTP';

  @override
  String get serverSetupInsecureHint => 'Only for a server on your own network';

  @override
  String get serverShowPassword => 'Show password';

  @override
  String get serverHidePassword => 'Hide password';

  @override
  String serverUnlockUnreachable(String error) {
    return 'Could not reach server: $error';
  }

  @override
  String get serverUnlockLockedTitle => 'Storage locked';

  @override
  String get serverUnlockLockedBody =>
      'Encrypted data was found on this server. Set DATA_PASSWORD in your Docker Compose (or secrets) to the storage password and restart the container. After that, users only sign in with their own account password.';

  @override
  String get serverUnlockShowEmergency => 'Emergency unlock (operator)';

  @override
  String get serverUnlockHideEmergency => 'Hide emergency unlock';

  @override
  String get serverUnlockEmergencyHint =>
      'Unlocks this process only. Prefer DATA_PASSWORD so the next restart does not need this again.';

  @override
  String get serverUnlockStoragePassword => 'Storage password';

  @override
  String get serverUnlockOnce => 'Unlock once';

  @override
  String get serverUnlockCreateTitle => 'Create encrypted storage';

  @override
  String get serverUnlockCreateBody =>
      'No encrypted data was found. Choose a storage password, then set the same value as DATA_PASSWORD in Compose so restarts unlock automatically. Users will only enter their account password after that.';

  @override
  String get serverUnlockNewPassword => 'New storage password';

  @override
  String get serverUnlockNewPasswordHint => 'At least 10 characters';

  @override
  String get serverUnlockConfirm => 'Confirm password';

  @override
  String get serverUnlockCreate => 'Create storage';

  @override
  String get serverUnlockFirstTime => 'First time here? Create storage';

  @override
  String get serverUnlockHaveStorage => 'I already have storage';

  @override
  String get serverUnlockCreateLinkBody =>
      'Choose a storage password. Then set the same value as DATA_PASSWORD in Compose so restarts unlock automatically. Users will only enter their account password after that.';

  @override
  String categoriesNeedCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions need a category.',
      one: '1 transaction needs a category.',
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
      other: '$count transactions need a category',
      one: '1 transaction needs a category',
    );
    return '$_temp0, $inPeriod in $period.';
  }

  @override
  String get categoriesSortIt => 'Sort it';

  @override
  String get raccoonNoteTagTidy => 'Tidy up';

  @override
  String get raccoonNoteTagPace => 'Watch the pace';

  @override
  String get raccoonNoteTagJar => 'Almost there';

  @override
  String get raccoonNoteTidyBody =>
      'Sorting them makes every figure here sharper.';

  @override
  String get raccoonNoteSortNow => 'Sort them now';

  @override
  String raccoonNoteJarTitle(int percent, String name) {
    return '$percent% of $name saved';
  }

  @override
  String raccoonNoteJarBody(String amount) {
    return '$amount left to reach the target.';
  }

  @override
  String get raccoonNoteJarCta => 'Look inside the jar';

  @override
  String get raccoonNotePaceTitle => 'Spending runs ahead of the month';

  @override
  String raccoonNotePaceBody(String amount) {
    return '$amount more is spent than the month has earned so far.';
  }

  @override
  String get raccoonNotePaceCta => 'Open budgets';

  @override
  String get raccoonNoteTagTopUp => 'Top up';

  @override
  String raccoonNoteTopUpTitle(String account, String amount, String date) {
    return 'Top up $account with $amount before $date';
  }

  @override
  String raccoonNoteTopUpBody(String low, String date, String payments) {
    return 'It reaches $low on $date, after $payments.';
  }

  @override
  String raccoonNoteTopUpIncome(String income, String date) {
    return '$income comes in on $date.';
  }

  @override
  String get raccoonNoteTopUpCta => 'See the forecast';

  @override
  String raccoonNoteCounter(int index, int total) {
    return 'Next note, $index of $total';
  }

  @override
  String get categoriesMoneyOut => 'Money out';

  @override
  String get categoriesMoneyIn => 'Money in';

  @override
  String categoriesUsual(String amount) {
    return 'usual $amount';
  }

  @override
  String get categoryDetailThisMonth => 'This month';

  @override
  String get categoryDetailUsualMonth => 'Usual month';

  @override
  String get categoryDetailSixMonths => 'Last six months';

  @override
  String get categoryDetailWhere => 'Where it went';

  @override
  String get categoryDetailLatest => 'Latest';

  @override
  String categoryDetailTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String categoryDetailSeeAll(int count) {
    return 'See all $count';
  }

  @override
  String get categoryDetailEmpty => 'Nothing filed here yet.';

  @override
  String categoriesBudgetMonthly(String amount) {
    return 'Budget $amount a month';
  }

  @override
  String get filtersTooltip => 'Filters';

  @override
  String filteredBy(String account) {
    return 'Filtered by: $account';
  }

  @override
  String get balance => 'Balance:';

  @override
  String get balanceCheckMode => 'Check balance';

  @override
  String get balanceCheckExpected => 'Expected balance';

  @override
  String get balanceCheckStatement => 'Your balance';

  @override
  String get balanceCheckStatementHint => 'Enter balance from your statement';

  @override
  String get accountsBankCheckTitle => 'Check against your bank';

  @override
  String get accountsBankCheckHint =>
      'Type what your bank app says. FireRaccoon compares it with what it has.';

  @override
  String get balanceCheckMatch => 'Balances match';

  @override
  String balanceCheckDifference(String amount) {
    return 'Difference: $amount';
  }

  @override
  String get balanceCheckEnterBalance => 'Enter a balance to compare';

  @override
  String get balanceCheckInvalidAmount => 'Enter a valid amount';

  @override
  String get balanceCheckSelectedBalance => 'Balance from selected';

  @override
  String get balanceCheckReconcile => 'Reconcile selected';

  @override
  String get balanceCheckReconciled => 'Selected transactions reconciled';

  @override
  String get balanceCheckNothingToReconcile =>
      'Nothing to reconcile. Select unreconciled transactions to include them.';

  @override
  String get balanceCheckPaymentAccount => 'Payment account';

  @override
  String get balanceCheckPaybackDate => 'Payback date';

  @override
  String get balanceCheckSelectPaymentAccount => 'Select payment account';

  @override
  String get balanceCheckNoPaymentAccounts => 'No eligible payment accounts';

  @override
  String balanceCheckPaybackSummary(
    String amount,
    String account,
    String date,
  ) {
    return 'Payback: $amount from $account on $date';
  }

  @override
  String get balanceCheckPaybackReconciled =>
      'Purchases reconciled and payback transfer created';

  @override
  String balanceCheckUnlinkedPaybacks(int count) {
    return 'Paybacks on this card with no link to what they settled: $count';
  }

  @override
  String get balanceCheckNoEligiblePurchases =>
      'Select at least one credit card purchase';

  @override
  String get tooltipBalanceCheckMode =>
      'Compare your statement balance with Firefly';

  @override
  String get tooltipBalanceCheckIncludePending => 'Include in balance check';

  @override
  String get tooltipBalanceCheckExcludeReconciled =>
      'Exclude from balance check';

  @override
  String get transactionReconciled => 'Reconciled';

  @override
  String get partiallyReconciled => 'Partially reconciled';

  @override
  String get tooltipTransactionReconciled =>
      'Verified against your bank statement';

  @override
  String get transactionReconciledUpdated => 'Reconciliation updated';

  @override
  String failedToUpdateReconciliation(String error) {
    return 'Failed to update reconciliation: $error';
  }

  @override
  String get reconciledFilter => 'Reconciliation';

  @override
  String get reconciledFilterAll => 'All transactions';

  @override
  String get reconciledFilterReconciled => 'Reconciled only';

  @override
  String get reconciledFilterUnreconciled => 'Unreconciled only';

  @override
  String get reconcile => 'Reconcile';

  @override
  String reconcileExpectedBalance(String amount) {
    return 'Expected balance: $amount';
  }

  @override
  String get reconcileClickHint => 'Click to reconcile';

  @override
  String get reconciliationTitle => 'Reconcile account';

  @override
  String get reconciliationSubtitle => 'Match your statement with Firefly III';

  @override
  String get reconciliationAccount => 'Account';

  @override
  String get reconciliationStartDate => 'Start date';

  @override
  String get reconciliationEndDate => 'End date';

  @override
  String get reconciliationStartBalance => 'Opening balance';

  @override
  String get reconciliationEndBalance => 'Closing balance';

  @override
  String get reconciliationStart => 'Start reconciling';

  @override
  String get reconciliationRestart => 'Restart';

  @override
  String get reconciliationOptions => 'Reconciliation options';

  @override
  String get reconciliationGapZero =>
      'Your checked transactions match the statement. You can store this reconciliation.';

  @override
  String reconciliationGapPositive(String amount) {
    return 'Firefly has $amount less than your statement. A correction transaction can be created when you store.';
  }

  @override
  String reconciliationGapNegative(String amount) {
    return 'Firefly has $amount more than your statement. A correction transaction can be created when you store.';
  }

  @override
  String get reconciliationStore => 'Store reconciliation';

  @override
  String get reconciliationStoreTitle => 'Store reconciliation?';

  @override
  String reconciliationStoreBody(int count) {
    return 'Mark $count transactions as reconciled.';
  }

  @override
  String get reconciliationCreateCorrectionTitle =>
      'Create correction transaction?';

  @override
  String reconciliationCreateCorrectionBody(String amount) {
    return 'There is a remaining difference of $amount. FireRaccoon will create a reconciliation transaction to correct it.';
  }

  @override
  String get reconciliationStored => 'Reconciliation stored';

  @override
  String reconciliationStoreFailed(String error) {
    return 'Failed to store reconciliation: $error';
  }

  @override
  String get reconciliationSelectAccount =>
      'Select an asset account to reconcile';

  @override
  String get reconciliationInvalidBalances =>
      'Enter valid opening and closing balances';

  @override
  String get reconciliationInvalidDateRange =>
      'End date must be on or after the start date';

  @override
  String get reconciliationSelectTransactions =>
      'Check at least one transaction from your statement';

  @override
  String get reconciliationNoTransactions =>
      'No transactions found for this period';

  @override
  String get reconciliationUnreconciled => 'Unreconciled';

  @override
  String get reconciliationFutureTransaction => 'After period end';

  @override
  String get futureTransactions => 'Future transactions';

  @override
  String get reconciliationOpenWizard => 'Reconcile account';

  @override
  String get tooltipReconciliationWizard =>
      'Match transactions against your bank statement';

  @override
  String get reconciliationUseFireflyBalances => 'Use Firefly balances';

  @override
  String get reconciliationLoadingBalances => 'Loading balances from Firefly…';

  @override
  String get reconciliationBalancesFilled => 'Balances filled from Firefly';

  @override
  String reconciliationBalancesFailed(String error) {
    return 'Could not load balances: $error';
  }

  @override
  String get notAvailable => 'N/A';

  @override
  String get groupBy => 'Group By';

  @override
  String get groupByDate => 'Group by Date';

  @override
  String get groupByAccount => 'Group by Account';

  @override
  String get groupByPayee => 'Group by Payee';

  @override
  String get groupByType => 'Group by Type';

  @override
  String get groupByCategory => 'Group by Category';

  @override
  String get filterAccount => 'Filter Account';

  @override
  String get amount => 'Amount';

  @override
  String get accounts => 'Accounts';

  @override
  String get description => 'Description';

  @override
  String get sourceAccount => 'Source Account';

  @override
  String get fromAccount => 'From';

  @override
  String get destinationAccount => 'Destination Account';

  @override
  String get toAccount => 'To';

  @override
  String get payee => 'Payee';

  @override
  String get savingNotSupported => 'Saving is not supported in read-only mode.';

  @override
  String transactionDateCategory(String category, String date) {
    return '$category · $date';
  }

  @override
  String foreignAmount(String amount) {
    return '($amount)';
  }

  @override
  String get budgetsTitle => 'Budgets';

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
    return 'Are you sure you want to delete the subscription \"$name\"? You can bring it back from the history.';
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
  String get nextPayment => 'Next payment';

  @override
  String get payeeSortLabel => 'Sort';

  @override
  String get payeeSortSpent => 'Most spent';

  @override
  String get payeeSortRecent => 'Recent';

  @override
  String get payeeSortName => 'A to Z';

  @override
  String payeePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String payeeLastPaid(String date) {
    return 'Last paid $date';
  }

  @override
  String get payeeEachTime => 'Each time';

  @override
  String get payeeUsualCategory => 'Usually filed under';

  @override
  String get payeeNeedsCategory => 'Needs a category';

  @override
  String get payeeRecent => 'Recent payments';

  @override
  String get payeeNoPayments => 'No payments yet';

  @override
  String get payeeSeeTransactions => 'See transactions';

  @override
  String get payeeMonthly => 'Month by month';

  @override
  String get subscriptionsEveryMonth => 'Every month';

  @override
  String get subscriptionsEveryYear => 'Every year';

  @override
  String subscriptionsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subscriptions',
      one: '1 subscription',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsCalendarTitle(String month) {
    return '$month, day by day';
  }

  @override
  String get subscriptionsCalendarLegend => 'Money out';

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
  String get subscriptionsShowLabel => 'Show';

  @override
  String get subscriptionsFilterSubscriptions => 'Subscriptions';

  @override
  String get subscriptionsFilterRepeating => 'Repeating transactions';

  @override
  String subscriptionsWriteAheadFootnote(int count) {
    return 'Repeating transactions are written into the ledger $count days ahead. Change that in Settings.';
  }

  @override
  String get subscriptionsWriteAheadOffFootnote =>
      'Repeating transactions are not written ahead. Change that in Settings.';

  @override
  String get recurringTransactionPause => 'Pause';

  @override
  String get recurringTransactionResume => 'Resume';

  @override
  String get recurringTransactionPaused => 'Paused';

  @override
  String recurringTransactionPausedMessage(String name) {
    return 'Recurring transaction \"$name\" paused.';
  }

  @override
  String recurringTransactionResumedMessage(String name) {
    return 'Recurring transaction \"$name\" resumed.';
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
    return 'Are you sure you want to delete the recurring transaction \"$name\"? You can bring it back from the history.';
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
      'Open subscriptions and recurring transactions.';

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
    return 'Are you sure you want to delete the piggy bank \"$name\"? You can bring it back from the history.';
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
      other: '$count jars',
      one: '1 jar',
    );
    return '$saved put aside of $target, in $_temp0';
  }

  @override
  String get jarFull => 'Full';

  @override
  String get jarAddMoney => 'Add money';

  @override
  String get jarTakeOut => 'Take some out';

  @override
  String get jarUpdated => 'Jar updated.';

  @override
  String jarUpdateFailed(String error) {
    return 'Could not update the jar: $error';
  }

  @override
  String jarFilledIn(String month) {
    return 'Filled in $month';
  }

  @override
  String get jarNoPace => 'No saving pace yet';

  @override
  String get jarPace => 'Pace';

  @override
  String get jarGoal => 'Goal';

  @override
  String get jarSavedSoFar => 'Saved';

  @override
  String get jarLeftToSave => 'Left to save';

  @override
  String jarMonthlyAmount(String amount) {
    return '$amount a month';
  }

  @override
  String get jarMovesTitle => 'Moves';

  @override
  String get jarNoMoves => 'No moves yet.';

  @override
  String get jarMoveIn => 'Into the jar';

  @override
  String get jarMoveOut => 'Taken out';

  @override
  String get jarShowTransactions => 'Show transactions';

  @override
  String jarHistoryUnavailable(String error) {
    return 'Could not load the moves: $error';
  }

  @override
  String jarChartLabel(String name, String saved, String target) {
    return '$name: $saved saved of $target';
  }

  @override
  String get jarClosePanel => 'Close';

  @override
  String jarRaccoonNote(String name, int percent, int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months more months',
      one: 'One more month',
    );
    return '$name is $percent% full. $_temp0 of $amount and it is done.';
  }

  @override
  String get piggyBanksTitleRaccoon => 'Mini Stashes';

  @override
  String get newPiggyBankRaccoon => 'New Mini Stash';

  @override
  String get newBudget => 'New Budget';

  @override
  String get deleteBudget => 'Delete Budget';

  @override
  String deleteBudgetMessage(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String budgetDeleted(String name) {
    return 'Budget \"$name\" deleted.';
  }

  @override
  String get budgetSuggestionsTitle => 'Worth a decision';

  @override
  String get budgetSuggestionsSubtitle =>
      'The raccoon spotted these patterns. One tap to act, or leave them be.';

  @override
  String budgetSuggestionRaiseTitle(String months, String window) {
    return 'Over the limit in $months of the last $window months';
  }

  @override
  String budgetSuggestionRaiseBody(String average, String limit) {
    return 'You average $average against a $limit limit. A limit you can keep is more useful than one you always break.';
  }

  @override
  String budgetSuggestionLowerTitle(String percent, String window) {
    return 'Never above $percent of the limit in the last $window months';
  }

  @override
  String budgetSuggestionLowerBody(String peak, String limit, String freed) {
    return 'The highest month was $peak against a $limit limit. A smaller limit frees $freed a month without much risk.';
  }

  @override
  String budgetSuggestionAccept(String amount) {
    return 'Set it to $amount';
  }

  @override
  String get budgetSuggestionLeave => 'Leave it';

  @override
  String failedToDeleteBudget(String error) {
    return 'Failed to delete budget: $error';
  }

  @override
  String get spent => 'Spent';

  @override
  String ofAmount(String amount) {
    return 'of $amount';
  }

  @override
  String overBudget(String amount) {
    return '$amount over budget';
  }

  @override
  String leftInBudget(String amount) {
    return '$amount left';
  }

  @override
  String get budgetPaceAhead => 'Ahead of pace';

  @override
  String budgetLandsNear(String amount) {
    return 'Lands near $amount';
  }

  @override
  String budgetPerDayLeft(String amount) {
    return '$amount a day left';
  }

  @override
  String get budgetTodayMark => 'Where today falls in the period';

  @override
  String get budgetYearTitle => 'The year so far';

  @override
  String budgetYearSummary(int within, int total) {
    return 'Inside the limit $within times out of $total this year';
  }

  @override
  String get budgetYearLegendUnder => 'Under 90%';

  @override
  String get budgetYearLegendNear => '90 to 100%';

  @override
  String get budgetYearLegendOver => 'Over the limit';

  @override
  String get budgetYearBudgetColumn => 'Budget';

  @override
  String get budgetYearTotalColumn => 'Year';

  @override
  String get budgetYearCurrentMonthNote =>
      'The outlined month has not finished, so it is not counted.';

  @override
  String budgetOverInMonths(int over, int total) {
    return 'Over in $over of $total months';
  }

  @override
  String get budgetNeverOverThisYear => 'Never over this year';

  @override
  String get budgetOverThisYear => 'Over this year';

  @override
  String budgetMonthAverage(String amount) {
    return 'Average $amount a month';
  }

  @override
  String get budgetMonthPickHint => 'Pick a month to see its transactions.';

  @override
  String get budgetMonthBackToPeriod => 'Back to the period';

  @override
  String get budgetMonthBarsTitle => 'Every month this year, against its limit';

  @override
  String get budgetMonthBarsLimitNote =>
      'The tick on each bar is that month’s limit.';

  @override
  String budgetMonthBarTooltip(String month, String spent, String limit) {
    return '$month: $spent of $limit';
  }

  @override
  String budgetYearCellLabel(String name, String month, int percent) {
    return '$name, $month: $percent% used';
  }

  @override
  String budgetSummaryTitle(String period) {
    return 'Used so far, $period';
  }

  @override
  String budgetSummaryUsed(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String budgetSummaryPerDay(String amount) {
    return 'You can still spend $amount a day across every budget';
  }

  @override
  String budgetPerPeriod(String amount, String period) {
    return '$amount per $period';
  }

  @override
  String budgetLimitForPeriod(String amount, String period) {
    return '$amount for $period';
  }

  @override
  String get budgetCadenceDaily => 'day';

  @override
  String get budgetCadenceWeekly => 'week';

  @override
  String get budgetCadenceMonthly => 'month';

  @override
  String get budgetCadenceQuarterly => 'quarter';

  @override
  String get budgetCadenceHalfYear => 'half-year';

  @override
  String get budgetCadenceYearly => 'year';

  @override
  String get budgetAmount => 'Budget amount';

  @override
  String get editBudget => 'Edit Budget';

  @override
  String get createBudget => 'Create Budget';

  @override
  String get createPayee => 'Create Payee';

  @override
  String get createCategory => 'Create Category';

  @override
  String get budgetLimit => 'Budget limit';

  @override
  String get autoBudget => 'Auto-budget amount';

  @override
  String get budgetAmountMode => 'Limit type';

  @override
  String get budgetAmountModeAuto => 'Repeating period';

  @override
  String get budgetAmountModeDateRange => 'Fixed date range';

  @override
  String get budgetAmountModeNone => 'No amount';

  @override
  String get budgetRepeatPeriod => 'Repeats every';

  @override
  String get budgetAutoType => 'Auto-budget behavior';

  @override
  String get budgetAutoTypeReset => 'Reset each period';

  @override
  String get budgetAutoTypeRollover => 'Roll over unused';

  @override
  String get budgetAutoTypeAdjusted => 'Adjust to spending';

  @override
  String get budgetAutoTypeNone => 'None';

  @override
  String get budgetActive => 'Active';

  @override
  String get budgetPeriodDaily => 'Daily';

  @override
  String get budgetPeriodWeekly => 'Weekly';

  @override
  String get budgetPeriodMonthly => 'Monthly';

  @override
  String get budgetPeriodQuarterly => 'Quarterly';

  @override
  String get budgetPeriodHalfYear => 'Every half year';

  @override
  String get budgetPeriodYearly => 'Yearly';

  @override
  String get tooltipBudgetAmountMode =>
      'Choose a repeating auto-budget, a fixed date range, or no limit';

  @override
  String get tooltipBudgetRepeatPeriod =>
      'How often the budget amount applies (e.g. monthly)';

  @override
  String get tooltipBudgetAutoType =>
      'What happens at the start of each budget period';

  @override
  String get tooltipBudgetStartDate => 'First day this budget limit applies';

  @override
  String get tooltipBudgetEndDate => 'Last day this budget limit applies';

  @override
  String get tooltipBudgetActive =>
      'Inactive budgets are hidden from default views in Firefly';

  @override
  String get tooltipBudgetNotes => 'Optional notes stored with the budget';

  @override
  String get tooltipBudgetCurrency => 'Currency for the budget amount';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get overview => 'Overview';

  @override
  String get allTypes => 'All Types';

  @override
  String get expensesFilter => 'Expenses';

  @override
  String get transfers => 'Transfers';

  @override
  String get expensePeriodAll => 'All Time';

  @override
  String get dashboardPeriodThisWeek => 'This week';

  @override
  String get dashboardPeriodLastWeek => 'Last week';

  @override
  String get dashboardPeriodThisMonth => 'This month';

  @override
  String get dashboardPeriodLastMonth => 'Last month';

  @override
  String get dashboardPeriodThisQuarter => 'This quarter';

  @override
  String get dashboardPeriodLastQuarter => 'Last quarter';

  @override
  String get dashboardPeriodThisYear => 'This year';

  @override
  String get dashboardPeriodLastYear => 'Last year';

  @override
  String get dashboardPeriodLast2Years => 'Last 2 years';

  @override
  String get dashboardPeriodLast5Years => 'Last 5 years';

  @override
  String get dashboardPeriodLast10Years => 'Last 10 years';

  @override
  String get dashboardPeriodAll => 'All';

  @override
  String get periodPrevious => 'Previous period';

  @override
  String get periodNext => 'Next period';

  @override
  String get periodChoose => 'Choose period';

  @override
  String get periodLengthWeek => 'Week';

  @override
  String get periodLengthMonth => 'Month';

  @override
  String get periodLengthQuarter => 'Quarter';

  @override
  String get periodLengthYear => 'Year';

  @override
  String periodWeekLabel(int week, int year) {
    return 'Week $week, $year';
  }

  @override
  String get deltaComparisonPreviousWeek => 'previous week';

  @override
  String get deltaComparisonPreviousMonth => 'previous month';

  @override
  String get deltaComparisonPreviousQuarter => 'previous quarter';

  @override
  String get deltaComparisonPreviousYear => 'previous year';

  @override
  String get deltaComparisonPrevious2Years => 'previous 2 years';

  @override
  String get deltaComparisonPrevious5Years => 'previous 5 years';

  @override
  String get deltaComparisonPrevious10Years => 'previous 10 years';

  @override
  String get deltaComparisonCustomPeriod => 'previous period';

  @override
  String noChangeVsComparisonPeriod(String period) {
    return 'No change vs $period';
  }

  @override
  String newActivityVsComparisonPeriod(String period) {
    return 'New activity vs $period';
  }

  @override
  String percentVsComparisonPeriod(
    String arrow,
    String percent,
    String period,
  ) {
    return '$arrow$percent% vs $period';
  }

  @override
  String get dateRangeSeparator => '–';

  @override
  String get dateEllipsis => '…';

  @override
  String get projectionTitle => 'Projection';

  @override
  String get projectedBalance => 'Projected balance';

  @override
  String get visualization => 'Visualization';

  @override
  String get parameters => 'Parameters';

  @override
  String predictedBalances(String period) {
    return 'Predicted balances · $period';
  }

  @override
  String get noAccountsLoaded => 'No accounts loaded';

  @override
  String get scenarioSummary => 'Scenario summary';

  @override
  String nowAmount(String amount) {
    return 'now $amount';
  }

  @override
  String get worstCase => 'Worst case';

  @override
  String get expected => 'Expected';

  @override
  String get bestCase => 'Best case';

  @override
  String get moveSliderToSeeImpact => 'Move the slider to see impact';

  @override
  String whatIfImpact(String amount, String period) {
    return '+$amount over $period';
  }

  @override
  String get projectionPeriod3Months => '3 Months';

  @override
  String get projectionPeriod6Months => '6 Months';

  @override
  String get projectionPeriod1Year => '1 Year';

  @override
  String get projectionPeriod3Years => '3 Years';

  @override
  String get projectionTypeSavings => 'Savings rate';

  @override
  String get projectionTypeCompound => 'Compound growth';

  @override
  String get projectionTypePortfolio => 'Portfolio (volatile)';

  @override
  String get projectionTypeCashflow => 'Cash flow';

  @override
  String get projectionTypeSavingsDesc =>
      'Linear projection from your historical net savings';

  @override
  String get projectionTypeCompoundDesc =>
      'Balance grows with compound interest plus contributions';

  @override
  String get projectionTypePortfolioDesc =>
      'Expected return with worst/best bands from volatility';

  @override
  String get projectionTypeCashflowDesc =>
      'Income minus expenses with discretionary adjustments';

  @override
  String get chartStyleFan => 'Fan chart';

  @override
  String get chartStyleLines => 'Three lines';

  @override
  String get chartStyleScenarios => 'Scenario cards';

  @override
  String get whatIfSpending => 'What-if spending';

  @override
  String get annualReturn => 'Annual return';

  @override
  String get volatility => 'Volatility';

  @override
  String projectionAlertLiability(String name, String balance) {
    return 'At worst case, $name may reach $balance sooner than expected.';
  }

  @override
  String get projectionAlertBelowZero =>
      'Worst-case projection dips below zero within the selected period.';

  @override
  String get projectionAlertActionLiability =>
      'Consider moving funds from a savings account.';

  @override
  String get projectionAlertActionSpending =>
      'Review discretionary spending or increase savings.';

  @override
  String get confirmTypeWord => 'Type ';

  @override
  String get confirmToConfirm => ' to confirm:';

  @override
  String get confirmHint => 'Type the word above…';

  @override
  String currencyPair(String name, String symbol) {
    return '$name ($symbol)';
  }

  @override
  String budgetSpentFraction(String spent, String total) {
    return '$spent / $total';
  }

  @override
  String get editAccount => 'Edit Account';

  @override
  String get editAction => 'Edit';

  @override
  String get filterAllShort => 'All';

  @override
  String get filterAssetsShort => 'Assets';

  @override
  String get filterLiabilitiesShort => 'Liabilities';

  @override
  String get showInactiveAccounts => 'Show inactive accounts';

  @override
  String get showInactiveAccountsShort => 'Inactive';

  @override
  String get accountInactive => 'Inactive';

  @override
  String get unknown => 'Unknown';

  @override
  String showingTransactionsOfTotal(int loaded, int total) {
    return 'Showing $loaded of $total transactions';
  }

  @override
  String transactionsCount(int count) {
    return '$count transactions';
  }

  @override
  String get oneTransaction => '1 transaction';

  @override
  String deleteBudgetConfirmBody(String name) {
    return 'Are you sure you want to delete the budget \"$name\"? You can bring it back from the history.';
  }

  @override
  String get scrollForMore => 'Scroll for more…';

  @override
  String get noTransactionsMatchFilters =>
      'No transactions match the current filters.';

  @override
  String get category => 'Category';

  @override
  String get totalSpentPeriod => 'Total spent this period';

  @override
  String get totalIncomePeriod => 'Total income this period';

  @override
  String get totalTransferredPeriod => 'Total transferred this period';

  @override
  String get totalPeriod => 'Total this period';

  @override
  String get volatilityUncertainty => 'Volatility / uncertainty';

  @override
  String get editTransaction => 'Edit Transaction';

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
  String get expenseLabel => 'Expense';

  @override
  String get tallyIntoJars => 'Into the jars';

  @override
  String tallyPaymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String tallyJarMoveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get transactionTypeDeposit => 'Deposit';

  @override
  String get transactionTypeWithdrawal => 'Withdrawal';

  @override
  String get transactionTypeTransfer => 'Transfer';

  @override
  String get dataAndLoading => 'Data & loading';

  @override
  String get transactionPageSize => 'Transactions per page';

  @override
  String get transactionPageSizeDescription =>
      'How many transactions to load each time you scroll. Applies to the transactions list.';

  @override
  String transactionPageSizeValue(int count) {
    return '$count per page';
  }

  @override
  String get customDateRange => 'Custom Range';

  @override
  String get pickDates => 'Pick Dates';

  @override
  String get budgetStatusOnTrack => 'On track';

  @override
  String get budgetStatusOver => 'Over budget';

  @override
  String whatIfCutSpending(int percent) {
    return 'What if I cut discretionary spending by $percent%?';
  }

  @override
  String get usesAveragePatterns =>
      'Uses your average income and expense patterns from transactions.';

  @override
  String get historicalNetSavingsNote =>
      'Based on historical net savings. Adjust uncertainty to widen or narrow the band.';

  @override
  String get accountFilterLabel => 'Account';

  @override
  String get noTransactionsForBudget => 'No transactions for this budget.';

  @override
  String get noTransactionsForAccount => 'No transactions for this account.';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String deletePayeeConfirmBody(String name) {
    return 'Delete the payee \"$name\"? Firefly III also deletes every transaction with this payee, and the recurring transactions that use it. You can bring it back from the history.';
  }

  @override
  String deleteAccountConfirmBody(String name) {
    return 'Delete the account \"$name\"? Firefly III also deletes every transaction to or from it, and the recurring transactions that use it. You can bring it back from the history.';
  }

  @override
  String accountDeleted(String name) {
    return 'Account \"$name\" deleted.';
  }

  @override
  String failedToDeleteAccount(String error) {
    return 'Failed to delete account: $error';
  }

  @override
  String get budgetNameHint => 'Budget name';

  @override
  String budgetAmountWithSymbol(String symbol) {
    return 'Budget Amount ($symbol)';
  }

  @override
  String get chartLegendActual => 'Actual';

  @override
  String get chartLegendWorst => 'Worst';

  @override
  String get chartLegendBest => 'Best';

  @override
  String get chartLegendWorstBest => 'Worst ↔ Best';

  @override
  String get today => 'today';

  @override
  String get mcpServer => 'MCP server';

  @override
  String mcpStatusFailed(String error) {
    return 'Failed: $error';
  }

  @override
  String mcpStatusRunning(int port) {
    return 'Running on port $port';
  }

  @override
  String get mcpStatusStarting => 'Starting…';

  @override
  String get mcpStatusNoKeys => 'No agent keys yet, so the server is idle';

  @override
  String get mcpAgentKeys => 'Agent keys';

  @override
  String get mcpAgentKeysHint =>
      'Agents authenticate with a FireRaccoon key, not your Firefly III token. Each key acts as the person who created it.';

  @override
  String get mcpNoAgentKeys => 'No agent keys yet';

  @override
  String get mcpCreateKey => 'Create key';

  @override
  String get mcpKeyLabel => 'Label';

  @override
  String get mcpKeyLabelHint => 'Claude Desktop';

  @override
  String get mcpKeyIssuedTitle => 'Copy your agent key';

  @override
  String get mcpForgetKey => 'Forget this key';

  @override
  String get mcpPickKeyTitle => 'Which key should it use?';

  @override
  String get mcpWithoutKey => 'Without a key';

  @override
  String get mcpShowKey => 'Show key';

  @override
  String get mcpKeyNotRecoverable =>
      'This key was created before keys could be read back. Revoke it and create a new one.';

  @override
  String get mcpKeyIssuedBody =>
      'Paste this into your MCP client as initialize.params.apiKey, or set FIRERACCOON_API_KEY. You can reopen it later from this list.';

  @override
  String get mcpCopyKey => 'Copy';

  @override
  String get mcpKeyCopied => 'Agent key copied';

  @override
  String get mcpRevokeKey => 'Revoke';

  @override
  String get mcpRevokeKeyTitle => 'Revoke agent key?';

  @override
  String mcpRevokeKeyBody(String label) {
    return '$label stops working immediately and its open connections drop.';
  }

  @override
  String mcpKeyCreatedAt(String date) {
    return 'Created $date';
  }

  @override
  String mcpKeyRevokedAt(String date) {
    return 'Revoked $date';
  }

  @override
  String get mcpServerCredentials => 'MCP server credentials';

  @override
  String get mcpAddress => 'Address';

  @override
  String get mcpNotRunning => 'Not running';

  @override
  String get mcpAuthParameter => 'Auth parameter';

  @override
  String get mcpTransportLabel => 'Transport';

  @override
  String get mcpTransportTcp => 'TCP (localhost only)';

  @override
  String get mcpCopyConnection => 'Copy connection details';

  @override
  String get mcpConnectionCopied => 'Connection details copied';

  @override
  String mcpKeyLastUsedAt(String date) {
    return 'Last used $date';
  }

  @override
  String get mcpKeyNeverUsed => 'Never used';

  @override
  String mcpKeyOwner(String name, String role) {
    return 'Acts as $name ($role)';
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
    return 'Added $time';
  }

  @override
  String budgetLeftHelper(String budget, String amount) {
    return '$budget, $amount left';
  }

  @override
  String budgetOverHelper(String budget, String amount) {
    return '$budget, $amount over';
  }

  @override
  String budgetLeftHint(String budget, String amount, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$budget has $amount left for $_temp0. That is about $perDay a day.';
  }

  @override
  String get piggyBank => 'Piggy bank';

  @override
  String get noPiggyBank => '(no piggy bank)';

  @override
  String get tags => 'Tags';

  @override
  String get addTag => 'Add a tag';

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
    return 'Are you sure you want to delete \"$description\"? You can bring it back from the history.';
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
    return 'Saved, but marking it reconciled again failed: $error. Tick reconciled and save to finish.';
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
  String get splitMainAmount => 'Total amount';

  @override
  String get tooltipSplitMainAmount =>
      'Main transaction total. Split amounts must add up to this before saving.';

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
  String get liabilityOwe => 'You owe';

  @override
  String get liabilityPaidBack => 'Paid back';

  @override
  String get liabilityLimit => 'Limit';

  @override
  String liabilityPaidInFullStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paid in full $count months in a row',
      one: 'Paid in full 1 month in a row',
    );
    return '$_temp0';
  }

  @override
  String liabilityPaidBackOf(String percent, String total) {
    return '$percent% of $total paid back';
  }

  @override
  String liabilityInterestAbout(String rate) {
    return 'About $rate interest';
  }

  @override
  String get liabilityExtraTitle => 'Pay a little extra each month';

  @override
  String liabilityBaselineNote(String amount) {
    return 'Worked out as $amount a month over ten years';
  }

  @override
  String get liabilityPaidOff => 'Paid off';

  @override
  String get liabilityInterestLeft => 'Interest still to pay';

  @override
  String get liabilitySoonerBy => 'Sooner by';

  @override
  String get liabilityNeverPaidOff => 'Not at this payment';

  @override
  String liabilityYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String liabilityMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get liabilityYearByYear => 'What is left, year by year';

  @override
  String get liabilityNoRate => 'Add an interest rate to see a payoff plan.';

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
    return 'Open $section.';
  }

  @override
  String get tooltipOpenDashboard => 'Open the dashboard with your key KPIs.';

  @override
  String get tooltipOpenAccounts => 'Open your accounts and balances.';

  @override
  String get tooltipOpenTransactions => 'Open all transactions and filters.';

  @override
  String get tooltipOpenBudgets => 'Open your budgets and spending progress.';

  @override
  String get tooltipOpenPiggyBanks =>
      'Open your savings goals and piggy banks.';

  @override
  String get tooltipOpenExpenses => 'Open expense analytics and breakdowns.';

  @override
  String get tooltipOpenIncome => 'Open income analytics and trends.';

  @override
  String get tooltipOpenTransfers => 'Open transfer analytics and history.';

  @override
  String get tooltipOpenLiabilities => 'Open liabilities and debt overview.';

  @override
  String get tooltipOpenProjection =>
      'Open projection scenarios and forecasts.';

  @override
  String get tooltipOpenPrognosis =>
      'Open month-end account balance prognosis.';

  @override
  String get projectionTabLongTerm => 'Long-term forecast';

  @override
  String get tooltipOpenSettings => 'Open app settings and Firefly connection.';

  @override
  String get tooltipToggleSidebar => 'Expand or collapse the sidebar.';

  @override
  String get tooltipSearchTransactions => 'Search by text in the current page.';

  @override
  String get tooltipToggleViewMode => 'Switch between list and grid view.';

  @override
  String get refreshFromFirefly => 'Refresh';

  @override
  String get tooltipRefreshFromFirefly => 'Re-fetch data from Firefly III';

  @override
  String get viewModeCards => 'Cards';

  @override
  String get viewModeRows => 'Rows';

  @override
  String get viewModeTightRows => 'Tight rows';

  @override
  String get columnSelection => 'Select columns';

  @override
  String get columnDate => 'Date';

  @override
  String get columnAccount => 'Account';

  @override
  String get columnType => 'Mode';

  @override
  String get columnPayee => 'Payee';

  @override
  String get columnDescription => 'Comment';

  @override
  String get columnCategory => 'Category';

  @override
  String get columnBudget => 'Budget';

  @override
  String get columnAmount => 'Amount';

  @override
  String get columnReconciled => 'Reconciled';

  @override
  String get columnBalance => 'Balance';

  @override
  String get tooltipTransactionType => 'Choose the transaction type.';

  @override
  String get tooltipFieldDescription => 'What happened in this transaction.';

  @override
  String get tooltipFieldSourceAccount => 'Account money comes from.';

  @override
  String get tooltipFieldDestinationAccount => 'Account money goes to.';

  @override
  String get tooltipSwapTransferAccounts => 'Swap the two accounts.';

  @override
  String get tooltipTurnDirectionRound =>
      'Turn it round: the money goes the other way.';

  @override
  String get disconnectConfirmTitle => 'Disconnect Firefly III';

  @override
  String get connectionFailedNotFirefly =>
      'That address answered, but not with the Firefly III API. Check the server URL: a user interface address, or one behind a sign-in page, answers every path with a web page.';

  @override
  String get connectionFailedUnauthorized =>
      'The server answered and refused the token. Check the personal access token.';

  @override
  String get connectionFailedUnreachable =>
      'Could not reach that server. Check the address and that it is running.';

  @override
  String connectionFailedServer(String status) {
    return 'The server answered with an error (HTTP $status). Look at its logs, then try again.';
  }

  @override
  String get connectionFailedInsecure =>
      'That is a plain http:// address. Turn on Allow HTTP connections if you mean it.';

  @override
  String get disconnectConfirmMessage =>
      'This deletes the server URL and the personal access token from this device\'s keychain. You will have to enter them again to reconnect.';

  @override
  String get tooltipFieldDate => 'Date and time of the transaction.';

  @override
  String get tooltipFieldAmount => 'Main amount in the selected currency.';

  @override
  String get tooltipFieldForeignAmount =>
      'Optional amount in another currency.';

  @override
  String get tooltipFieldForeignCurrency => 'Currency used for foreign amount.';

  @override
  String get tooltipFieldBudget => 'Assign this split to a budget.';

  @override
  String get tooltipFieldCategory => 'Category for reporting and filters.';

  @override
  String get tooltipFieldPiggyBank => 'Link this split to a piggy bank.';

  @override
  String get tooltipFieldTags =>
      'Tags for quick filtering. Enter adds one, the cross takes it off.';

  @override
  String get tooltipFieldSubscription => 'Link this split to a subscription.';

  @override
  String get tooltipFieldInterestDate => 'Optional interest or booking date.';

  @override
  String get tooltipFieldAttachments =>
      'Attachments are shown but not uploaded yet.';

  @override
  String get tooltipFieldNotes => 'Extra details for future reference.';

  @override
  String get tooltipAddSplit => 'Add another split to this transaction.';

  @override
  String get tooltipRemoveSplit => 'Remove this split line.';

  @override
  String get tooltipCancelTransaction => 'Discard changes and close.';

  @override
  String get tooltipSaveTransaction => 'Save this transaction.';

  @override
  String get tooltipCancel => 'Discard changes and close without saving.';

  @override
  String get tooltipSave => 'Save your changes.';

  @override
  String get tooltipCreate => 'Create the new item.';

  @override
  String get tooltipConfirmDelete => 'Permanently delete this item.';

  @override
  String get tooltipConfirmChallenge =>
      'Type the challenge word to confirm deletion.';

  @override
  String get tooltipExpandDetails => 'Show more details.';

  @override
  String get tooltipCollapseDetails => 'Hide extra details.';

  @override
  String get tooltipClearDate => 'Remove the selected date.';

  @override
  String get tooltipAccountName => 'Display name shown in lists and reports.';

  @override
  String get tooltipAccountCurrentBalance =>
      'Current balance from Firefly as of today.';

  @override
  String get tooltipAccountEndOfMonthBalance =>
      'Projected balance at the selected date, including scheduled transactions, recurrences, and bills.';

  @override
  String get tooltipBalanceDatePick => 'Show balances at another date';

  @override
  String get tooltipBalanceDateReset => 'Back to the end of this month';

  @override
  String get tooltipBalanceBeyondForecast =>
      'The forecast does not reach this far ahead, so this is the last projected figure.';

  @override
  String get tooltipRecordedBalance =>
      'Balance the ledger holds through this date, including transactions already dated ahead.';

  @override
  String get tooltipBudgetName => 'Name for this spending budget.';

  @override
  String get tooltipBudgetAmount => 'Limit amount for this budget period.';

  @override
  String get tooltipSubscriptionName =>
      'Name of the recurring bill or subscription.';

  @override
  String get tooltipSubscriptionCurrency =>
      'Currency used for expected amounts.';

  @override
  String get tooltipSubscriptionAmountMin =>
      'Lowest expected charge per period.';

  @override
  String get tooltipSubscriptionAmountMax =>
      'Highest expected charge per period.';

  @override
  String get tooltipSubscriptionStartDate =>
      'Date the subscription begins or was first recorded.';

  @override
  String get tooltipSubscriptionRepeats =>
      'How often this subscription repeats.';

  @override
  String get tooltipSubscriptionSkip =>
      'Skip the next N occurrences before charging again.';

  @override
  String get tooltipSubscriptionEndDate =>
      'Optional date when this subscription stops.';

  @override
  String get tooltipSubscriptionExtensionDate =>
      'Optional date to extend or pause billing.';

  @override
  String get tooltipSubscriptionGroup =>
      'Optional group label for organizing subscriptions.';

  @override
  String get tooltipSubscriptionActive =>
      'Whether this subscription is currently active.';

  @override
  String get tooltipPiggyBankName => 'Name of this savings goal.';

  @override
  String get tooltipPiggyBankTargetAmount =>
      'Amount you want to save in total.';

  @override
  String get tooltipPiggyBankCurrency =>
      'Currency for the target and tracked savings.';

  @override
  String get tooltipPiggyBankAccounts =>
      'Accounts whose balances count toward this goal.';

  @override
  String tooltipPiggyBankAccount(String name) {
    return 'Include $name in this piggy bank.';
  }

  @override
  String get tooltipPiggyBankStartDate =>
      'When you started tracking this goal.';

  @override
  String get tooltipPiggyBankTargetDate =>
      'Optional deadline to reach the target.';

  @override
  String get tooltipPiggyBankGroup =>
      'Optional group label for organizing piggy banks.';

  @override
  String get tooltipThemeLight => 'Use the light color scheme.';

  @override
  String get tooltipThemeDark => 'Use the dark color scheme.';

  @override
  String get tooltipThemePaletteClassic => 'Firefly-inspired classic palette.';

  @override
  String get tooltipThemePaletteSpectrum =>
      'Vivid multi-color category palette.';

  @override
  String get tooltipThemePaletteRaccoon => 'Playful raccoon-themed palette.';

  @override
  String get tooltipThemeAccent =>
      'Accent color for buttons, links, and highlights.';

  @override
  String tooltipThemeAccentOption(String name) {
    return 'Use $name as the accent color.';
  }

  @override
  String get tooltipThemeDone => 'Close and keep the selected theme.';

  @override
  String get repeatIntervalLabel => 'Interval';

  @override
  String get repeatIntervalHelp =>
      'How often this repeats, e.g. every 3 months.';

  @override
  String repeatEveryNDays(int count) {
    return 'Every $count days';
  }

  @override
  String repeatEveryNWeeks(int count) {
    return 'Every $count weeks';
  }

  @override
  String repeatEveryNMonths(int count) {
    return 'Every $count months';
  }

  @override
  String repeatEveryNYears(int count) {
    return 'Every $count years';
  }

  @override
  String get writeAheadDays => 'Write recurring transactions in advance';

  @override
  String get writeAheadDaysDescription =>
      'Create upcoming recurring transactions this many days ahead.';

  @override
  String get writeAheadOff => 'Off';

  @override
  String writeAheadNDays(int count) {
    return '$count days';
  }

  @override
  String get plannedLabel => 'Planned';

  @override
  String get navHistory => 'History';

  @override
  String get navHistoryRaccoon => 'Heist Replay';

  @override
  String get tooltipOpenHistory => 'Open undo/redo history.';

  @override
  String get tooltipUndo => 'Undo the last action.';

  @override
  String get tooltipRedo => 'Redo the last undone action.';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get clear => 'Clear';

  @override
  String get advanced => 'Advanced';

  @override
  String get undoHistorySize => 'Undo/Redo history size';

  @override
  String undoHistoryStoredEntries(int count, int limit) {
    return 'Stored entries: $count / $limit';
  }

  @override
  String get openHistoryScreen => 'Open history screen';

  @override
  String undoHistoryLimitRange(int min, int defaultValue, int max) {
    return 'Min $min  •  Default $defaultValue  •  Max $max';
  }

  @override
  String get searchHistory => 'Search history';

  @override
  String get allActions => 'All actions';

  @override
  String get noHistoryEntriesMatchFilters =>
      'No history entries match your filters.';

  @override
  String get historyEntryWhatChanged => 'What changed';

  @override
  String get historyEntryNothingRecorded =>
      'Nothing was recorded for this change.';

  @override
  String get historyEntryRevert => 'Revert this change';

  @override
  String get historyEntryReverted => 'Change reverted';

  @override
  String historyEntryRevertFailed(String error) {
    return 'Could not revert this change: $error';
  }

  @override
  String historyEntryCleared(String before) {
    return '$before (cleared)';
  }

  @override
  String historyExportedTo(String path) {
    return 'History exported to $path';
  }

  @override
  String get historyExportedAndShared =>
      'History exported and share sheet opened';

  @override
  String get exportJson => 'Export JSON';

  @override
  String get jumpToCurrent => 'Jump to current';

  @override
  String get historyExportSubject => 'History export';

  @override
  String get historyExportText => 'FireRaccoon history export';

  @override
  String get historySectionToday => 'Today';

  @override
  String get historySectionYesterday => 'Yesterday';

  @override
  String get historySectionOlder => 'Older';

  @override
  String get historyStateUndone => 'Undone';

  @override
  String get historyStateLatest => 'Latest';

  @override
  String get historyYouAreHere => 'You are here';

  @override
  String historyEntriesCount(int count, int limit) {
    return '$count / $limit';
  }

  @override
  String get historyUndoExplainer =>
      'Changed your mind? Undo walks back one step at a time, even after a restart. Redo walks forward again.';

  @override
  String historyKeepLimitTitle(int count) {
    return 'Keeping the last $count changes';
  }

  @override
  String historyKeepLimitStored(int count) {
    return '$count stored right now. Change the limit in Settings.';
  }

  @override
  String get historyOpenSettings => 'Open Settings';

  @override
  String get undoActionTypeThemeMode => 'Theme mode';

  @override
  String get undoActionTypeThemePalette => 'Theme palette';

  @override
  String get undoActionTypeThemeAccent => 'Theme accent';

  @override
  String get undoActionTypeThemeFunMode => 'Fun mode';

  @override
  String get undoActionTypeLocale => 'Language';

  @override
  String get undoActionTypeViewMode => 'View mode';

  @override
  String get undoActionTypeTransactionPageSize => 'Transaction page size';

  @override
  String get undoActionTypePrognosisHorizon => 'Projection horizon';

  @override
  String get undoActionTypePrognosisInclusion => 'Projection inclusion';

  @override
  String get undoActionTypePrognosisMarginPercent => 'Projection margin';

  @override
  String get undoActionTypeAccountCreate => 'Account created';

  @override
  String get undoActionTypeAccountUpdate => 'Account updated';

  @override
  String get undoActionTypeAccountDelete => 'Account deleted';

  @override
  String get undoActionTypeBudgetCreate => 'Budget created';

  @override
  String get undoActionTypeBudgetUpdate => 'Budget updated';

  @override
  String get undoActionTypeBudgetDelete => 'Budget deleted';

  @override
  String get undoActionTypeTransactionCreate => 'Transaction created';

  @override
  String get undoActionTypeTransactionUpdate => 'Transaction updated';

  @override
  String get undoActionTypeTransactionDelete => 'Transaction deleted';

  @override
  String get undoActionTypeBillCreate => 'Subscription created';

  @override
  String get undoActionTypeBillUpdate => 'Subscription updated';

  @override
  String get undoActionTypeBillDelete => 'Subscription deleted';

  @override
  String get undoActionTypeRecurrenceCreate => 'Recurring transaction created';

  @override
  String get undoActionTypeRecurrenceUpdate => 'Recurring transaction updated';

  @override
  String get undoActionTypeRecurrenceDelete => 'Recurring transaction deleted';

  @override
  String get undoActionTypePiggyBankCreate => 'Piggy bank created';

  @override
  String get undoActionTypePiggyBankUpdate => 'Piggy bank updated';

  @override
  String get undoActionTypePiggyBankDelete => 'Piggy bank deleted';

  @override
  String get undoActionTypeLiabilityCreate => 'Liability created';

  @override
  String get searchHintTitle => 'Start typing to search';

  @override
  String get searchHintSubtitle =>
      'Search by description, account, category, tag, note, or amount.';

  @override
  String get noSuggestions => 'No matching suggestions';

  @override
  String get invalidAmount => 'Amount must be a valid number greater than 0.';

  @override
  String get invalidForeignAmount =>
      'Foreign amount must be a valid number greater than 0.';

  @override
  String get exportFireflyData => 'Back up Firefly data';

  @override
  String get exportFireflyDataDescription =>
      'Saves a snapshot of your Firefly data to a JSON file: accounts, transactions with every split, budgets, categories, tags, bills, piggy banks, recurring rules and currencies.\n\nThis is not a full backup. Firefly III has no backup feature, and an app talking to its API cannot reach the database or the instance key. Attached files are listed, not included. Restoring a working Firefly needs a volume archive taken on the server; see the deployment guide.';

  @override
  String fireflyDataExportedTo(String path) {
    return 'Firefly data exported to $path';
  }

  @override
  String get missingInformation => 'Missing information';

  @override
  String get missingDescription => 'Please enter a description.';

  @override
  String get missingAmount => 'Please enter an amount.';

  @override
  String get numberFormat => 'Number format';

  @override
  String get dateFormat => 'Date format';

  @override
  String get followsLanguage => 'Follows the language';

  @override
  String get followsSystem => 'Follows the system';

  @override
  String get formattingDescription =>
      'How amounts and dates are written, which is a separate choice from the language the app is in.';

  @override
  String get selectNumberFormat => 'Number format';

  @override
  String get selectDateFormat => 'Date format';

  @override
  String get recentProblems => 'Recent problems';

  @override
  String get recentProblemsDescription =>
      'What has failed since this app started, newest last. Nothing here leaves the device until you copy it.';

  @override
  String get noRecentProblems => 'Nothing has failed since this app started.';

  @override
  String get copyProblems => 'Copy';

  @override
  String get clearProblems => 'Clear';

  @override
  String problemsCopied(int count) {
    return 'Copied $count lines.';
  }

  @override
  String get missingForeignAmount => 'Please enter the foreign amount.';

  @override
  String get missingAccounts =>
      'Please select both source and destination accounts.';

  @override
  String get appUsers => 'People';

  @override
  String get enableAppUsers => 'Add people';

  @override
  String get enableAppUsersDescription =>
      'Add household members who can use this app and own shares of accounts. Everyone still shares the same Firefly III data.';

  @override
  String get createAdmin => 'Add first person';

  @override
  String get createAdminDescription =>
      'The first person becomes an admin. You can add more people afterwards.';

  @override
  String get addUser => 'Add person';

  @override
  String get editUser => 'Edit person';

  @override
  String get deleteUser => 'Delete person';

  @override
  String get role => 'Role';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleUser => 'User';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get roleAdminDescription =>
      'Full access, including Firefly settings and people management.';

  @override
  String get roleUserDescription => 'Can add and edit financial data.';

  @override
  String get roleViewerDescription => 'Read-only access.';

  @override
  String get requireLogin => 'Login with password';

  @override
  String get requireLoginDescription =>
      'When on, every launch requires a password (or biometrics), and so do 15 minutes without use. Every person must have a password before this can be enabled.';

  @override
  String get switchUser => 'Switch person';

  @override
  String get selectUserSubtitle =>
      'Choose whose profile to use. People with a password enter it to continue.';

  @override
  String enterPersonPassword(String name) {
    return 'Password for $name';
  }

  @override
  String get assignPerson => 'Linked person';

  @override
  String get noPersonAssigned => 'None';

  @override
  String get myAccount => 'My profile';

  @override
  String get changePassword => 'Change password';

  @override
  String get setPassword => 'Set password';

  @override
  String get clearPassword => 'Remove password';

  @override
  String get passwordOptionalHint =>
      'Optional. Leave blank to skip. Required only if login with password is enabled.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get logout => 'Log out';

  @override
  String get login => 'Log in';

  @override
  String get username => 'Name';

  @override
  String get password => 'Password';

  @override
  String get loginSubtitle => 'Sign in to continue to FireRaccoon.';

  @override
  String get loginMissingFields => 'Enter your name and password.';

  @override
  String get loginInvalidCredentials => 'Incorrect name or password.';

  @override
  String get signInWithPassword => 'Sign in with a password instead';

  @override
  String get backToProfiles => 'Back to profiles';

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
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get usernameTaken => 'That name is already taken.';

  @override
  String get currentPasswordIncorrect => 'Current password is incorrect.';

  @override
  String get userCreated => 'Person created.';

  @override
  String get userUpdated => 'Person updated.';

  @override
  String get userDeleted => 'Person deleted.';

  @override
  String get passwordChanged => 'Password updated.';

  @override
  String get passwordCleared => 'Password removed.';

  @override
  String get deleteUserConfirmTitle => 'Delete person';

  @override
  String deleteUserConfirmMessage(String username) {
    return 'This removes $username and their ownership shares. Firefly III data is not affected.';
  }

  @override
  String signedInAs(String username) {
    return 'Signed in as $username';
  }

  @override
  String get usernameRequired => 'Please enter a name.';

  @override
  String get unlockWithBiometrics => 'Unlock with biometrics';

  @override
  String get unlockWithBiometricsDescription =>
      'Use Face ID, Touch ID, fingerprint, or your device PIN on the login screen.';

  @override
  String get biometricUnlockReason => 'Unlock FireRaccoon';

  @override
  String get biometricEnableReason => 'Confirm to enable biometric unlock';

  @override
  String get biometricUnlockFailed =>
      'Biometric unlock was cancelled or failed.';

  @override
  String get biometricTouchReader => 'Touch the fingerprint reader';

  @override
  String get peopleMissingPasswordsTitle => 'Passwords required';

  @override
  String peopleMissingPasswordsMessage(String names) {
    return 'Set a password for these people before enabling login with password: $names.';
  }

  @override
  String get hasPassword => 'Password set';

  @override
  String get noPasswordSet => 'No password';

  @override
  String get cropAvatarTitle => 'Adjust photo';

  @override
  String get saveAvatar => 'Save photo';

  @override
  String get chooseAvatar => 'Profile picture';

  @override
  String get uploadAvatar => 'Upload photo';

  @override
  String get avatarPresets => 'Raccoon presets';

  @override
  String get avatarTooSmall => 'Image is too small (minimum 10 KB).';

  @override
  String get avatarTooLarge => 'Image is too large (maximum 5 MB).';

  @override
  String get avatarInvalidFormat =>
      'Could not read image. Use a JPG or PNG file.';

  @override
  String get personAppearance => 'Appearance';

  @override
  String get personLanguage => 'Language';

  @override
  String get allPeople => 'All People';

  @override
  String get filterByPersonTooltip => 'Filter by Person';

  @override
  String get peopleAndOwnership => 'People';

  @override
  String get peopleAndOwnershipSubtitle =>
      'Profiles, roles, passwords, and account ownership';

  @override
  String get addPerson => 'Add Person';

  @override
  String get editPerson => 'Edit Person';

  @override
  String get deletePerson => 'Delete Person';

  @override
  String get cannotDeleteOnlyAdmin =>
      'Cannot delete the only admin. Promote someone else first.';

  @override
  String get cannotDemoteOnlyAdmin =>
      'Cannot demote the only admin. Promote someone else first.';

  @override
  String get personName => 'Person Name';

  @override
  String get selectOwners => 'Assign Owners';

  @override
  String get customSplit => 'Custom Percentage Split';

  @override
  String get accountAssignments => 'Account Assignments & Split Ratios';

  @override
  String get colorBadge => 'Color Badge';

  @override
  String get settingsBackup => 'Backup & restore';

  @override
  String get exportSettingsDisclosureTitle => 'What goes into the file?';

  @override
  String get exportSettingsDisclosure =>
      'INCLUDED:\n• People, their roles, and account assignments\n• Account classifications, layout, and preferences\n• Prognosis settings and the Firefly URL\n\nNOT INCLUDED:\n• MCP agent keys. They never leave this device, so an agent needs a key issued where it will run.\n• Your Firefly data itself: accounts, transactions, budgets. That stays in Firefly III.\n• Custom profile photos and biometric unlock\n• The Firefly API token and password hashes, unless you set a backup passphrase on the next screen, which seals them into the file';

  @override
  String get exportSettingsContinue => 'Export';

  @override
  String get exportSettings => 'Export settings';

  @override
  String get exportSettingsDescription =>
      'Saves people and their roles, account assignments and classifications, layout, preferences, prognosis settings, and the Firefly URL to a JSON file.\n\nLeft out: MCP agent keys, which never leave this device; your Firefly data itself (accounts, transactions, budgets), which stays in Firefly III; custom profile photos; and biometric unlock. The Firefly API token and password hashes are only included if you set a backup passphrase, which encrypts them.';

  @override
  String get importSettings => 'Import settings';

  @override
  String get importSettingsDescription =>
      'Replaces what is on this device with a previously exported file: people and their roles, account assignments and classifications, layout, preferences, prognosis settings, and the Firefly connection if the file has one.\n\nDeletes MCP agent keys whose owner no longer exists afterwards. A key created before People were set up belongs to \"this device\", so importing people removes it and any agent using it stops working.\n\nDoes not restore custom profile photos or biometric unlock. Password login stays off unless the file carries portable password hashes and you enter its passphrase.';

  @override
  String get importConnectionTitle => 'Is this your server?';

  @override
  String importConnectionMessage(String url) {
    return 'This backup was made by an older version, which did not protect the address it connects to. Your Firefly III token will be sent to:\n\n$url\n\nContinue only if that is your server.';
  }

  @override
  String get importSettingsConfirmTitle => 'Overwrite settings?';

  @override
  String get importSettingsConfirmMessage =>
      'REPLACED on this device:\n• People, their roles, and account assignments\n• Account classifications\n• Layout: side menu, columns, view mode, row density\n• Theme, language, dashboard period, page size, write-ahead days, undo limit\n• Prognosis settings\n• The Firefly connection, if the file carries one\n\nDELETED:\n• MCP agent keys whose owner no longer exists afterwards. A key created before People were set up belongs to \"this device\" and will be removed, so any agent using it stops working and needs a new key.\n\nNOT RESTORED:\n• Custom profile photos and biometric unlock\n• Password login, unless the file carries portable password hashes and you enter its passphrase';

  @override
  String get backupPassphraseExportTitle => 'Protect backup';

  @override
  String get backupPassphraseExportMessage =>
      'Choose a passphrase to encrypt the Firefly API token and password hashes in this file. You will need the same passphrase to import.';

  @override
  String get backupPassphraseImportTitle => 'Unlock backup';

  @override
  String get backupPassphraseImportMessage =>
      'Enter the passphrase used when this settings file was exported.';

  @override
  String get backupPassphrase => 'Backup passphrase';

  @override
  String get backupPassphraseRequired => 'Enter the backup passphrase.';

  @override
  String get backupPassphraseShow => 'Show passphrase';

  @override
  String get backupPassphraseHide => 'Hide passphrase';

  @override
  String settingsExportedTo(String path) {
    return 'Settings exported to $path';
  }

  @override
  String get settingsImported => 'Settings imported.';

  @override
  String settingsImportFailed(String error) {
    return 'Could not import settings: $error';
  }

  @override
  String get settingsExportSubject => 'FireRaccoon settings';

  @override
  String get settingsExportText => 'FireRaccoon settings backup';

  @override
  String get recordedBalance => 'Recorded';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get fireflyBackups => 'Firefly backups';

  @override
  String get fireflyBackupsHint =>
      'A backup copies what the Firefly API will hand over: accounts, transactions, budgets, bills, piggy banks, recurrences and attached files, plus Firefly\'s own export, which is the only copy of rules and budget limits. It cannot reach the database or the instance key, so a destroyed instance still needs its volume archive.';

  @override
  String get backupTakeNow => 'Take a backup';

  @override
  String backupReading(String stage) {
    return 'Reading $stage…';
  }

  @override
  String get backupNone => 'No backups yet';

  @override
  String get backupUnavailableHere =>
      'This build has nowhere to keep a backup, so none can be taken here.';

  @override
  String get backupKeptInBrowser =>
      'Backups are kept in this browser. Clearing its site data deletes them, so download the ones that matter.';

  @override
  String get backupIncomplete => 'Parts missing';

  @override
  String backupSize(int files, String kilobytes) {
    return '$files files, $kilobytes kB';
  }

  @override
  String backupCountsSummary(int transactions, int accounts) {
    return '$transactions transactions, $accounts accounts';
  }

  @override
  String get backupDeleteTitle => 'Delete this backup?';

  @override
  String backupDeleteBody(String id) {
    return '$id and everything in it goes, and nothing else keeps a copy.';
  }

  @override
  String get backupPrune => 'Delete older backups';

  @override
  String get backupPruneTitle => 'Delete backups older than';

  @override
  String backupPruneDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get backupPruneYear => '1 year';

  @override
  String get backupPruneCustom => 'Days';

  @override
  String backupPrunePreview(int count, String kilobytes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups',
      one: '1 backup',
    );
    return '$_temp0, $kilobytes kB. The newest complete backup is always kept.';
  }

  @override
  String get backupPruneNothing =>
      'No backup is that old, besides the newest complete one.';

  @override
  String backupSelected(int count) {
    return '$count selected';
  }

  @override
  String get backupSelectAll => 'Select all';

  @override
  String get backupDownloadSelected => 'Download';

  @override
  String backupDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count backups?',
      one: 'Delete 1 backup?',
    );
    return '$_temp0';
  }

  @override
  String backupDeleteManyBody(String kilobytes) {
    return '$kilobytes kB goes, and nothing else keeps a copy.';
  }

  @override
  String backupsDeleted(int deleted, int failed) {
    return '$deleted deleted, $failed failed';
  }

  @override
  String backupTaken(String id) {
    return 'Backup $id taken';
  }

  @override
  String backupFailed(String error) {
    return 'Could not take a backup: $error';
  }

  @override
  String get backupSaveSnapshot => 'Save snapshot';

  @override
  String backupSavedTo(String path) {
    return 'Snapshot saved to $path';
  }

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupRestoreTitle => 'Restore from this backup?';

  @override
  String get backupRestorePlanning => 'Working out what would change…';

  @override
  String get backupRestoreNothing =>
      'Nothing to put back: the ledger already matches this backup.';

  @override
  String backupRestoreSummary(int creates, int updates, int deletes) {
    return '$creates to put back, $updates to write over, $deletes to remove.';
  }

  @override
  String get backupRestoreDeletes => 'Also remove rows added since this backup';

  @override
  String get backupRestoreNote =>
      'Rows put back come back under new identifiers, and a fresh backup is taken before anything is written. Rules, budget limits and currencies cannot be written back through the API.';

  @override
  String backupRestoreDone(int applied, int failed) {
    return 'Restored $applied rows, $failed failed';
  }

  @override
  String backupRestoreFailed(String error) {
    return 'Could not restore: $error';
  }

  @override
  String get backupRestoreWrongLedger =>
      'This backup was taken from a different Firefly user, so it cannot be restored here.';

  @override
  String backupRestoring(int done, int total) {
    return 'Restoring $done of $total';
  }

  @override
  String get backupTakeProtected => 'Take a protected backup';

  @override
  String get backupEncryptedBadge => 'Password protected';

  @override
  String get backupPasswordNeeded => 'This backup is password protected.';

  @override
  String get backupPasswordWrong => 'That password does not open this backup.';

  @override
  String get backupVerify => 'Verify';

  @override
  String get backupVerifyIntact => 'Intact, and it matches the ledger';

  @override
  String backupVerifyDrifted(int creates, int updates, int deletes) {
    return 'Intact. The ledger has moved on: $creates missing, $updates changed, $deletes added since.';
  }

  @override
  String backupVerifyBroken(int count, String first) {
    return '$count problems with this backup: $first';
  }

  @override
  String get backupOpen => 'Open';

  @override
  String get notConnectedTitle => 'Uh oh, no server yet';

  @override
  String get notConnectedBody =>
      'FireRaccoon is not connected to Firefly III, so there is nothing to show yet. Connect your server and your accounts turn up here.';

  @override
  String get notConnectedAction => 'Open settings';

  @override
  String get notConnectedTitleRaccoon => 'Uh oh, the bins are empty';

  @override
  String get notConnectedBodyRaccoon =>
      'Nothing to rummage through yet. Point FireRaccoon at your Firefly III server and the good stuff turns up here.';

  @override
  String get credentialsLockedTitle => 'Waiting on your keychain';

  @override
  String get credentialsLockedBody =>
      'Your connection is saved, but the system keychain will not hand it back until it is unlocked. Unlock it, then ask again.';

  @override
  String get credentialsLockedAction => 'Try again';

  @override
  String get credentialsLockedRetrying => 'Asking again...';

  @override
  String get credentialsLockedTitleRaccoon => 'The stash is locked';

  @override
  String get credentialsLockedBodyRaccoon =>
      'This raccoon knows where everything is, but the lid will not budge. Unlock your keychain and it will have another go.';

  @override
  String get insecureConnectionBadge => 'Not encrypted';

  @override
  String get insecureConnectionWarning =>
      'Your token and every answer travel in the clear over http://. Anyone on the network between here and your server can read them. Use https:// unless you understand the risk.';

  @override
  String get secureConnectionTooltip => 'Encrypted connection (https)';

  @override
  String get cosmosSsoTitle => 'Cosmos SSO';

  @override
  String get cosmosSsoNotSignedIn => 'Not signed in';

  @override
  String cosmosSsoSignedIn(String host) {
    return 'Signed in to $host';
  }

  @override
  String get cosmosSsoSignIn => 'Sign in';

  @override
  String get cosmosSsoSignOut => 'Sign out';

  @override
  String get cosmosSsoUnsupported =>
      'Signing in to Cosmos is not available on this platform';

  @override
  String get cosmosSsoWebNote =>
      'Your browser already carries the Cosmos session';

  @override
  String get cosmosSsoExplainer =>
      'Sign in when your Firefly III server sits behind a Cosmos Cloud route that requires a login. The Firefly token is still used for Firefly itself.';

  @override
  String get cosmosSsoCancelled => 'Sign-in was closed before it finished';

  @override
  String get connectionFailedCosmos =>
      'That server sits behind a Cosmos Cloud sign-in. Sign in to Cosmos, then test again.';

  @override
  String get cosmosSsoSignInAction => 'Sign in to Cosmos';

  @override
  String get mcpBasePortLabel => 'Starting port';

  @override
  String mcpBasePortHelp(int count) {
    return 'The server binds the first free port from here, trying $count. Change it when something else already holds this range.';
  }

  @override
  String mcpBasePortInvalid(int min, int max) {
    return 'Enter a port between $min and $max';
  }

  @override
  String get mcpBasePortReset => 'Reset to default';

  @override
  String get scheduleRuleSection => 'Banking-day rule';

  @override
  String get scheduleRuleEnable => 'Use a banking-day rule';

  @override
  String get scheduleRuleHelp =>
      'FireRaccoon\'s forecast and the rows it writes ahead follow this rule instead of the day number above. Firefly III keeps that day number for what it generates itself, so leave it as close to the rule as it can get.';

  @override
  String get scheduleAnchorKind => 'Falls on';

  @override
  String get scheduleAnchorDayOfMonth => 'A day of the month';

  @override
  String get scheduleAnchorWeekday => 'A weekday of the month';

  @override
  String get scheduleAnchorDay => 'Day of the month';

  @override
  String get scheduleAnchorDayHelp =>
      '31 means the last day, falling back in a shorter month.';

  @override
  String get scheduleAnchorWhich => 'Which one';

  @override
  String get scheduleNthFirst => 'First';

  @override
  String get scheduleNthSecond => 'Second';

  @override
  String get scheduleNthThird => 'Third';

  @override
  String get scheduleNthFourth => 'Fourth';

  @override
  String get scheduleNthFifth => 'Fifth';

  @override
  String get scheduleNthLast => 'Last';

  @override
  String scheduleNthFromLast(int count) {
    return '$count back from the last';
  }

  @override
  String get scheduleAnchorWeekdayName => 'Weekday';

  @override
  String get scheduleAdjustment => 'Then move it to';

  @override
  String get scheduleAdjustNone => 'Leave it where it falls';

  @override
  String get scheduleAdjustPreviousBanking => 'The banking day before';

  @override
  String get scheduleAdjustNextBanking => 'The banking day after';

  @override
  String get scheduleCalendar => 'Banking calendar';

  @override
  String get scheduleCalendarWeekend => 'Weekends only';

  @override
  String get scheduleCalendarSweden => 'Sweden';

  @override
  String get scheduleCalendarHelp =>
      'Which days count as closed. Sweden counts Midsummer Eve, Christmas Eve and New Year\'s Eve alongside the public holidays.';

  @override
  String scheduleRuleNextDates(String dates) {
    return 'Next: $dates';
  }

  @override
  String get scheduleRuleNoDates => 'This rule produces no dates.';

  @override
  String get navStats => 'Stats';

  @override
  String get navStatsRaccoon => 'Heist Report';

  @override
  String get statsTitle => 'Stats';

  @override
  String get statsTitleRaccoon => 'Heist Report';

  @override
  String get filterTag => 'Tag';

  @override
  String get noTagsFound => 'No tags found.';

  @override
  String get filterBudget => 'Budget';

  @override
  String get noBudgetsFound => 'No budgets found.';

  @override
  String get noCategoriesFound => 'No categories found.';

  @override
  String get filterWords => 'Words';

  @override
  String get filterWordsHint => 'Every word has to appear';

  @override
  String get applyFilter => 'Apply';

  @override
  String get netFlow => 'Net';

  @override
  String get prognosisLeaveOut => 'Leave out';

  @override
  String get prognosisLeaveOutHelp =>
      'Flows in these categories or tags, or carrying every one of these words, stay out of the forecast.';

  @override
  String filterSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get statsByCategory => 'By category';

  @override
  String get statsOverTime => 'Over time';

  @override
  String get statsIntervalAuto => 'Automatic';

  @override
  String get statsIntervalDay => 'Day by day';

  @override
  String get statsIntervalWeek => 'Week by week';

  @override
  String get statsIntervalMonth => 'Month by month';

  @override
  String get statsIntervalQuarter => 'Quarter by quarter';

  @override
  String get statsIntervalYear => 'Year by year';

  @override
  String get statsChartBars => 'Bars';

  @override
  String get statsChartLine => 'Lines';

  @override
  String get statsTableTotal => 'Total';

  @override
  String get statsTablePeriod => 'Period';

  @override
  String statsQuarterLabel(int quarter, int year) {
    return 'Q$quarter $year';
  }

  @override
  String statsWeekOf(String date) {
    return 'Week of $date';
  }

  @override
  String get statsByTag => 'By tag';

  @override
  String get statsByBudget => 'By budget';

  @override
  String get statsByAccount => 'By account';

  @override
  String get statsByPayee => 'By payee';

  @override
  String get statsStackedByCategory => 'Stacked by category';

  @override
  String get statsStackedByTag => 'Stacked by tag';

  @override
  String get statsStackedByBudget => 'Stacked by budget';

  @override
  String get statsChartDonut => 'Donut';

  @override
  String get statsOtherSplit => 'Other';

  @override
  String statsStackOrder(String types) {
    return 'Bars, left to right: $types';
  }

  @override
  String get statsLevelTypes => 'Types';

  @override
  String get statsLevelTypesHint => 'Expenses, income and transfers as a whole';

  @override
  String get statsLevelGroups => 'In detail';

  @override
  String get statsLevelGroupsHint =>
      'What each type is made of: categories, tags and so on';

  @override
  String get statsSeparated => 'Separated';

  @override
  String get statsMerged => 'Merged';

  @override
  String get sidebarMoveUp => 'Move up';

  @override
  String get sidebarMoveDown => 'Move down';

  @override
  String get sidebarHide => 'Hide';

  @override
  String get sidebarCustomize => 'Customize sidebar';

  @override
  String sidebarHidden(String name) {
    return '$name hidden';
  }

  @override
  String sidebarFoldSection(String name) {
    return 'Fold $name';
  }

  @override
  String sidebarUnfoldSection(String name) {
    return 'Unfold $name';
  }

  @override
  String get mainAccounts => 'Main accounts';

  @override
  String get mainAccountsSubtitle =>
      'The accounts the overview, Ahead and Stats start from';

  @override
  String get mainAccountsDefaultHint =>
      'Nothing picked yet, so your default account is used';

  @override
  String mainAccountsCombined(int count) {
    return 'Main accounts ($count)';
  }

  @override
  String get mainAccountsNoneToPick => 'No asset accounts you can see yet';

  @override
  String get mainAccountsOtherPersonHint =>
      'Only the signed-in person or an admin can change these';

  @override
  String get debtFreeTitle => 'Debt-free date across all debts';

  @override
  String get debtFreeBudgetLabel => 'Monthly debt budget';

  @override
  String debtFreeBudgetHint(String amount) {
    return 'Suggested $amount a month: the usual payments of the last 3 months';
  }

  @override
  String get debtFreeBudgetReset => 'Use suggested';

  @override
  String get debtFreeAvalanche => 'Highest interest first';

  @override
  String get debtFreeSnowball => 'Smallest balance first';

  @override
  String get debtFreeAvalancheShort => 'Interest first';

  @override
  String get debtFreeSnowballShort => 'Balance first';

  @override
  String get debtFreeRecommended => 'Recommended';

  @override
  String get debtFreeBy => 'Debt-free by';

  @override
  String get debtFreeInterest => 'Total interest';

  @override
  String get debtFreeDebtsTitle => 'Debts';

  @override
  String get debtFreeAddRate => 'Add an interest rate';

  @override
  String get debtFreeInterestUnknown => 'Unknown';

  @override
  String debtFreeNeedsRate(String debts) {
    return 'Add an interest rate to $debts for a real date and total interest.';
  }

  @override
  String get debtFreeBelowMinimums =>
      'This budget does not cover every minimum payment, so the debts are never cleared.';

  @override
  String liabilityFixedRateEnds(String date) {
    return 'Fixed rate ends $date';
  }

  @override
  String liabilityFixedRatePayment(
    String now,
    String rate,
    String after,
    String change,
  ) {
    return 'Now $now a month. At $rate after that: $after ($change a month).';
  }

  @override
  String get liabilityFixedRateEndsLabel => 'Fixed rate ends';

  @override
  String get liabilityFixedRateAfterLabel => 'Rate after it (%)';

  @override
  String get liabilityFixedRateNotSet => 'Not set';

  @override
  String get liabilityFixedRateClear => 'Clear';

  @override
  String cardPaymentExpected(String amount, String date, String account) {
    return 'Expected payment $amount on $date from $account';
  }

  @override
  String cardPaymentNothingYet(String account) {
    return 'Nothing to pay yet from $account';
  }

  @override
  String get cardPaymentChoose => 'Choose the account that pays this card';

  @override
  String get cardPaymentChange => 'Change';

  @override
  String get cardPaymentCount => 'Count in forecast';

  @override
  String get cardPaymentPickTitle => 'Pays this card from';

  @override
  String get cardPaymentMonthEnd =>
      'No payment day is set, so it falls on month end';

  @override
  String cardPaymentUpcomingRow(String card) {
    return 'Expected payment to $card';
  }

  @override
  String get cardPaymentExpectedTag => 'Expected';

  @override
  String get cardPaymentExpectedNotCounted => 'Expected, not counted';

  @override
  String get recurrenceEndsOn => 'Ends on';

  @override
  String get aheadIncomeEndsMarker => 'Ends';

  @override
  String aheadIncomeEndsLine(String name, String date) {
    return '$name ends $date.';
  }

  @override
  String aheadIncomeEndsRunwayLine(String name, String date, String months) {
    return '$name ends $date. After that, savings cover $months months at your usual spending.';
  }

  @override
  String get periodLengthPayCycle => 'Pay cycle';

  @override
  String get paydayDay => 'Payday';

  @override
  String get paydayDayDescription =>
      'The day your salary arrives. A pay cycle runs from payday to the day before the next one. A payday on a weekend starts the cycle on the Friday before.';

  @override
  String get jarGoalOnTrack => 'On track';

  @override
  String get jarGoalBehind => 'Behind';

  @override
  String get jarGoalAhead => 'Ahead';

  @override
  String get jarGoalPassed => 'Target date passed';

  @override
  String jarNeededPerMonth(String amount) {
    return 'Needed: $amount a month';
  }

  @override
  String jarPutInPerMonth(String amount) {
    return 'You put in: $amount a month';
  }

  @override
  String jarReachingAtPace(String month) {
    return 'Reaching it at this pace: $month';
  }

  @override
  String get fireTitle => 'FIRE number';

  @override
  String get fireHint =>
      'What you would need invested to live off the returns, from your spending over the last 12 complete months.';

  @override
  String get fireNumberLabel => 'Your FIRE number';

  @override
  String fireProgress(String percent) {
    return '$percent% of the way';
  }

  @override
  String fireAssetsLine(String amount) {
    return '$amount invested and saved';
  }

  @override
  String get fireAssetsNote =>
      'Counts every asset account. Home and pension are included, because accounts are not classified that way.';

  @override
  String get fireNoSpending =>
      'No spending recorded in the last 12 months, so there is no number to reach.';

  @override
  String fireYearsLine(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'About $years years to go',
      one: 'About 1 year to go',
    );
    return '$_temp0';
  }

  @override
  String get fireYearsReached => 'You are there';

  @override
  String get fireYearsOver => 'More than 60 years at your current savings';

  @override
  String get fireYearsNever => 'Out of reach at your current savings';

  @override
  String fireYearsBasis(String rate) {
    return 'At your savings over the last 12 months and a real return of $rate%';
  }

  @override
  String get fireSavingsRateTitle => 'Savings rate';

  @override
  String fireSavingsRateNow(String percent) {
    return '$percent% last month';
  }

  @override
  String get fireSavingsRateNone => 'No income last month';

  @override
  String get fireSavingsRateHint =>
      'Share of income kept each month, transfers left out.';

  @override
  String get fireWithdrawalRateLabel => 'Withdrawal rate';

  @override
  String get fireRealReturnLabel => 'Real return';

  @override
  String get scenarioTabScenarios => 'Scenarios';

  @override
  String get scenarioTitle => 'Long-term scenarios';

  @override
  String get scenarioHint =>
      'Lay changes over today\'s baseline and compare up to four paths, one to ten years out.';

  @override
  String get scenarioYears => 'Years ahead';

  @override
  String scenarioYearsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get scenarioAdd => 'Add scenario';

  @override
  String get scenarioEmpty =>
      'Save two to four scenarios to compare them here. Each one is a set of changes over today\'s baseline.';

  @override
  String get scenarioBaseline => 'Today\'s baseline';

  @override
  String get scenarioFull =>
      'Four scenarios at most. Delete one to add another.';

  @override
  String get scenarioNewTitle => 'New scenario';

  @override
  String get scenarioEditTitle => 'Edit scenario';

  @override
  String get scenarioChangesTitle => 'Changes';

  @override
  String get scenarioNoChanges =>
      'No changes yet. For now this is today\'s baseline.';

  @override
  String get scenarioAddChange => 'Add change';

  @override
  String get scenarioChangeTitle => 'New change';

  @override
  String get scenarioChangeKind => 'Kind';

  @override
  String get changeIncome => 'Income change';

  @override
  String get changeSpending => 'Spending change';

  @override
  String get changeOneOff => 'One-off amount';

  @override
  String get changeNewLoan => 'New loan';

  @override
  String get changeLoanRate => 'Loan rate change';

  @override
  String get changeMonthlyAmount => 'Amount per month';

  @override
  String get changeFromDate => 'From';

  @override
  String get changeStartDate => 'Start';

  @override
  String get changeDate => 'Date';

  @override
  String get changeMonths => 'Months (blank runs to the end)';

  @override
  String get changeIncomeHint =>
      'Negative for a cut, such as a lower salary during leave.';

  @override
  String get changeSpendingHint =>
      'Extra spending per month. Enter a positive amount.';

  @override
  String get changeOneOffHint =>
      'Negative for money out, such as a down payment.';

  @override
  String get changePrincipal => 'Amount borrowed';

  @override
  String get changeRate => 'Annual rate (%)';

  @override
  String get changeTerm => 'Term (months)';

  @override
  String get changeLoan => 'Loan';

  @override
  String get changeNewRate => 'New annual rate (%)';

  @override
  String get changeNoLoans => 'No loan with money owed to re-price.';

  @override
  String changeRecurringDetail(String amount, String from) {
    return '$amount a month from $from';
  }

  @override
  String changeRecurringDetailFor(String amount, String from, String months) {
    return '$amount a month from $from for $months months';
  }

  @override
  String changeOneOffDetail(String amount, String date) {
    return '$amount on $date';
  }

  @override
  String changeNewLoanDetail(
    String amount,
    String rate,
    String months,
    String start,
  ) {
    return '$amount at $rate% over $months months from $start';
  }

  @override
  String changeLoanRateDetail(String account, String rate, String from) {
    return '$account to $rate% from $from';
  }

  @override
  String get scenarioChartTitle => 'Net worth by scenario';

  @override
  String get scenarioColScenario => 'Scenario';

  @override
  String get scenarioColEnd => 'Net worth at end';

  @override
  String get scenarioColLowest => 'Lowest main balance';

  @override
  String get scenarioColBelow => 'Months below cushion';

  @override
  String get scenarioCushionMissing =>
      'Set a cushion on Ahead to count the months below it.';

  @override
  String scenarioRowChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
      zero: 'No changes',
    );
    return '$_temp0';
  }

  @override
  String get scenarioNeedTwo => 'Add a second scenario to compare.';

  @override
  String get accessNow => 'Now';

  @override
  String get accessWithinDays => 'Within days';

  @override
  String get accessLocked => 'Locked';

  @override
  String get accessNowHint => 'Checking, savings and cash';

  @override
  String get accessWithinDaysHint => 'Funds and investments';

  @override
  String get accessLockedHint => 'Pension and property';

  @override
  String get accessSpeedTitle => 'How quickly money can be reached';

  @override
  String get accessSpeedField => 'How quickly it can be reached';

  @override
  String get accessSpeedAuto => 'Automatic';

  @override
  String get emergencyFundTitle => 'Emergency fund';

  @override
  String emergencyFundProgress(String months, int target) {
    return '$months of $target months';
  }

  @override
  String emergencyFundSaveAside(String amount, int target, String month) {
    return 'Put $amount a month aside to reach $target months by $month';
  }

  @override
  String emergencyFundReached(int target) {
    return 'You can cover $target months of essential spending.';
  }

  @override
  String get emergencyFundSetUp =>
      'Mark essential categories in Settings to see how many months your money covers.';

  @override
  String get emergencySettingsSubtitle =>
      'Essential categories and the months to aim for';

  @override
  String emergencyTargetMonths(int count) {
    return 'Target: $count months';
  }

  @override
  String get emergencyNoCategories => 'No categories yet';

  @override
  String get emergencyEssentialCategory => 'Essential for the emergency fund';

  @override
  String get emergencyEssentialCategoryHint =>
      'Counts towards essential monthly spending';

  @override
  String get navWealth => 'Wealth';

  @override
  String get navWealthRaccoon => 'Hoard Tally';

  @override
  String get wealthChartTitle => 'Net worth over time';

  @override
  String get wealthMoveTitle => 'What moved your net worth';

  @override
  String get wealthMoveIntro =>
      'Each month\'s change, split into money kept from income after spending, and price moves on investments. Pick a month for its figures.';

  @override
  String wealthChangeOverPeriod(String amount) {
    return '$amount over the period';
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
    return '$month: net worth $change, from $start to $end. Kept from income: $saved. Market: $market.';
  }

  @override
  String get wealthLegendCash => 'Cash';

  @override
  String get wealthLegendInvestments => 'Investments';

  @override
  String get wealthLegendHome => 'Home';

  @override
  String get wealthLegendPension => 'Pension';

  @override
  String get wealthLegendDebts => 'Debts';

  @override
  String get wealthMoveKept => 'Kept from income';

  @override
  String get wealthMoveMarket => 'Market';

  @override
  String get wealthNoHistory =>
      'Not enough balance history for this period yet.';

  @override
  String get wealthNoMonthMove => 'Needs the month before to split the change.';

  @override
  String get investmentValues => 'Investment values';

  @override
  String investmentPaidIn(String amount) {
    return 'Paid in $amount';
  }

  @override
  String get investmentHoldingColumn => 'Holding';

  @override
  String get investmentValueColumn => 'Value';

  @override
  String get investmentReturnColumn => 'Versus paid in';

  @override
  String get investmentImportAvanza => 'Import Avanza export';

  @override
  String get investmentUpdateValue => 'Update value';

  @override
  String get investmentImportTitle => 'Import holdings';

  @override
  String investmentImportMessage(String count, String value, String delta) {
    return '$count holdings worth $value. This posts a change of $delta so the account balance matches.';
  }

  @override
  String get investmentPostChange => 'Post change';

  @override
  String investmentImportFailed(String reason) {
    return 'This file is not an Avanza holdings export: $reason';
  }

  @override
  String get investmentNoHoldings =>
      'No holdings imported yet. Import an Avanza export or update the value.';

  @override
  String get investmentValueUpdated => 'Value updated';

  @override
  String get investmentAlreadyAtValue => 'The account already holds that value';

  @override
  String get investmentNewValue => 'New value';

  @override
  String get homeEquity => 'Home equity';

  @override
  String get homeTrack => 'Track as home';

  @override
  String get homeStopTracking => 'Stop tracking';

  @override
  String get homeSettings => 'Home settings';

  @override
  String get homeMortgage => 'Mortgage';

  @override
  String get homeNoMortgage => 'No mortgage linked';

  @override
  String get homeAssociationDebt => 'Association\'s share of debt';

  @override
  String homeEquityAmount(String amount) {
    return 'Equity $amount';
  }

  @override
  String get homeLoanPart => 'Loan';

  @override
  String get homeAssociationPart => 'Association';

  @override
  String get homeYourPart => 'Yours';

  @override
  String get currencyEffectTitle => 'Currency effect';

  @override
  String currencyEffectSpent(String amount) {
    return 'Spent $amount';
  }

  @override
  String currencyEffectReceived(String amount) {
    return 'Received $amount';
  }

  @override
  String currencyEffectRate(String amount) {
    return 'Exchange rate $amount';
  }

  @override
  String currencyEffectFell(String currency, String percent, String primary) {
    return 'The $currency fell $percent% against the $primary this period.';
  }

  @override
  String currencyEffectRose(String currency, String percent, String primary) {
    return 'The $currency rose $percent% against the $primary this period.';
  }

  @override
  String currencyEffectSteady(String currency, String primary) {
    return 'The $currency held steady against the $primary this period.';
  }

  @override
  String get currencyEffectUnavailable =>
      'No exchange rates for this period, so the currency effect is hidden.';

  @override
  String get navReview => 'Review';

  @override
  String get reviewBankTitle => 'Accounts match the bank';

  @override
  String get reviewBankClear => 'All accounts match';

  @override
  String reviewBankPending(int count) {
    return '$count still to check';
  }

  @override
  String reviewBankAttention(int count) {
    return '$count differ from the bank';
  }

  @override
  String get reviewUncategorisedTitle => 'Transactions without a category';

  @override
  String get reviewUncategorisedClear => 'Everything has a category';

  @override
  String reviewUncategorisedCount(int count) {
    return '$count to categorise';
  }

  @override
  String get reviewShowTransactions => 'Show transactions';

  @override
  String get reviewUnusualTitle => 'Unusual spending';

  @override
  String get reviewUnusualClear => 'Nothing unusual';

  @override
  String reviewUnusualCount(int count) {
    return '$count well above the usual';
  }

  @override
  String reviewUnusualLine(String amount, String payee, String usual) {
    return '$amount at $payee, usually $usual';
  }

  @override
  String get reviewBudgetsTitle => 'How budgets ended';

  @override
  String reviewBudgetsSummary(int onTrack, int counted) {
    return '$onTrack of $counted on track';
  }

  @override
  String get reviewBudgetsNone => 'No budgets had a limit';

  @override
  String get reviewLoading => 'Loading…';

  @override
  String get reviewNetWorthTitle => 'Net worth';

  @override
  String reviewNetWorthChange(String change) {
    return '$change over the month';
  }

  @override
  String get reviewCloseMonth => 'Close the month';

  @override
  String reviewClosedOn(String month, String date) {
    return '$month closed on $date';
  }

  @override
  String get reviewReopen => 'Reopen';

  @override
  String get reviewRecapTitle => 'Compared to usual';

  @override
  String get recapShowAll => 'Show all';

  @override
  String get recapShowFewer => 'Show fewer';

  @override
  String get moreStatusReview => 'Check the month';

  @override
  String recapKept(String month, String amount) {
    return '$month is wrapped up. You kept $amount.';
  }

  @override
  String recapKeptBest(String month, String amount, String since) {
    return '$month is wrapped up. You kept $amount, your best month since $since!';
  }

  @override
  String recapSpentMore(String month, String amount) {
    return '$month is wrapped up. You spent $amount more than came in.';
  }

  @override
  String get recapAboutUsual => 'About usual';

  @override
  String get recapBestThisYear => 'Best this year';

  @override
  String get recapNewThisMonth => 'New this month';

  @override
  String recapMoreThanUsual(int percent) {
    return '$percent% more than usual';
  }

  @override
  String recapLessThanUsual(int percent) {
    return '$percent% less than usual';
  }

  @override
  String get recapEarlierMonth => 'Earlier month';

  @override
  String get recapLaterMonth => 'Later month';

  @override
  String get recapSwipeHint => 'Swipe for earlier months';

  @override
  String ruleSuggestionPrompt(String payee, String category) {
    return 'You put $payee under $category twice. Do that every time?';
  }

  @override
  String get ruleSuggestionMake => 'Make it a rule';

  @override
  String get ruleSuggestionNotNow => 'Not now';

  @override
  String get ruleSuggestionStemLabel => 'Name contains';

  @override
  String ruleSuggestionCreated(String payee, String category) {
    return 'Rule created: $payee now goes under $category.';
  }

  @override
  String ruleSuggestionFailed(String error) {
    return 'Could not create the rule: $error';
  }

  @override
  String get householdSplitTitle => 'Household split';

  @override
  String get householdSplitSubtitle =>
      'Shared expenses, who paid, and what is still owed';

  @override
  String get householdSplitSettings => 'Split settings';

  @override
  String get householdSplitTagLabel => 'Shared tag';

  @override
  String householdSplitRatioLabel(String name) {
    return 'Share of $name';
  }

  @override
  String get householdSplitRatioHint =>
      'Relative weights: 60 and 40 split 60/40.';

  @override
  String get householdSplitMonthPrevious => 'Previous month';

  @override
  String get householdSplitMonthNext => 'Next month';

  @override
  String householdSplitTotals(String paid, String share) {
    return 'Paid $paid · fair share $share';
  }

  @override
  String get householdSplitEmptyMonth => 'No shared expenses this month.';

  @override
  String householdSplitPaidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String get householdSplitNoPayer => 'No payer: the account has no owner';

  @override
  String householdSplitOwesYou(String name, String amount) {
    return '$name owes you $amount';
  }

  @override
  String householdSplitYouOwe(String name, String amount) {
    return 'You owe $name $amount';
  }

  @override
  String get householdSplitSettled => 'All square. Nothing owed.';

  @override
  String get householdSplitSettleUp => 'Settle up';

  @override
  String householdSplitSettleConfirmTitle(String name) {
    return 'Settle up with $name?';
  }

  @override
  String householdSplitSettleConfirmBody(
    String amount,
    String from,
    String to,
  ) {
    return 'Moves $amount from $from to $to, tagged settlement.';
  }

  @override
  String householdSplitSettledSnack(String amount) {
    return 'Settled $amount.';
  }

  @override
  String get householdSplitNoSettleAccount =>
      'Neither side has an asset account to settle from.';

  @override
  String get householdSplitSettleFailed => 'Could not record the settlement.';

  @override
  String get householdSplitNeedsTwo => 'Add a second person to split costs.';

  @override
  String get importStatement => 'Import statement';

  @override
  String get importStatementChooseFile => 'Choose bank export';

  @override
  String get importStatementAccount => 'Account';

  @override
  String get importStatementNotRecognised =>
      'FireRaccoon does not recognise this file. It reads Handelsbanken, Revolut, Bank Norwegian and Avanza exports.';

  @override
  String get importStatementAlreadyInFirefly => 'Already in Firefly';

  @override
  String get importStatementNew => 'New';

  @override
  String importStatementLikePayee(String payee) {
    return 'Like $payee';
  }

  @override
  String get importStatementNoSuggestion =>
      'No similar payment. The bank text is used.';

  @override
  String importStatementCounts(int existing, int fresh) {
    return '$existing already in Firefly, $fresh new';
  }

  @override
  String importStatementSkipped(int count) {
    return '$count lines left out: pending, another currency or unreadable';
  }

  @override
  String importStatementAddNew(int count) {
    return 'Add $count new';
  }

  @override
  String importStatementAdded(int count) {
    return 'Added $count transactions.';
  }

  @override
  String importStatementStopped(int added, String error) {
    return 'Stopped after $added transactions: $error';
  }

  @override
  String get importStatementNothingNew =>
      'Every line of this statement is already in Firefly.';

  @override
  String get accountDetails => 'Account details';

  @override
  String get categoriesTagsTitle => 'Categories & Tags';

  @override
  String get categoriesTagsSubtitle =>
      'Organize your spending by category and custom tags.';

  @override
  String get categoriesTabLabel => 'Categories';

  @override
  String get sideMenuAddContainer => 'Add New Container';

  @override
  String get sideMenuEditContainer => 'Edit Container';

  @override
  String get sideMenuContainerName => 'Container Name';

  @override
  String get sideMenuContainerNameHint => 'e.g. Reports, Personal, Tools';

  @override
  String get sideMenuContainerIcon => 'Container Icon';

  @override
  String get sideMenuCollapsibleContainer => 'Collapsible Container';

  @override
  String get sideMenuCollapsibleHelp =>
      'Allows collapsing and expanding items with a chevron arrow';

  @override
  String get sideMenuReset => 'Reset';

  @override
  String get sideMenuResetTitle => 'Reset Side Menu Layout';

  @override
  String get sideMenuResetMessage =>
      'Are you sure you want to reset the side menu layout to default?';

  @override
  String get sideMenuLayoutTitle => 'Side Menu Layout';

  @override
  String get sideMenuLayoutSubtitle =>
      'Reorganize menu items by long-pressing or dragging rows directly into or out of containers';

  @override
  String get sideMenuAddContainerAction => 'Add Container';

  @override
  String get sideMenuDeleteContainer => 'Delete Container';

  @override
  String get sideMenuMoveOutOfContainer => 'Move out of container';

  @override
  String get sideMenuMoveIntoContainer => 'Move into Container';

  @override
  String get sideMenuBadgeCollapsible => 'Collapsible';

  @override
  String get sideMenuBadgeStatic => 'Static Section';

  @override
  String get sideMenuIconFolder => 'Folder';

  @override
  String get sideMenuIconDashboard => 'Dashboard';

  @override
  String get sideMenuIconWallet => 'Wallet';

  @override
  String get sideMenuIconScale => 'Scale';

  @override
  String get sideMenuIconArrows => 'Arrows';

  @override
  String get sideMenuIconTarget => 'Target';

  @override
  String get sideMenuIconPiggyBank => 'Piggy Bank';

  @override
  String get sideMenuIconRepeat => 'Repeat';

  @override
  String get sideMenuIconPieChart => 'Pie Chart';

  @override
  String get sideMenuIconIncome => 'Income';

  @override
  String get sideMenuIconStore => 'Store';

  @override
  String get sideMenuIconSparkles => 'Sparkles';

  @override
  String get sideMenuIconHistory => 'History';

  @override
  String get sideMenuIconLayers => 'Layers';

  @override
  String get sideMenuIconList => 'List';

  @override
  String get sideMenuIconBookmark => 'Bookmark';

  @override
  String get sideMenuIconStar => 'Star';

  @override
  String get sideMenuIconBox => 'Box';

  @override
  String get sideMenuIconBriefcase => 'Briefcase';

  @override
  String get sideMenuIconBank => 'Bank';

  @override
  String get sideMenuIconCoins => 'Coins';

  @override
  String get sideMenuIconGrid => 'Grid';

  @override
  String get undoTitleLiabilityDeleted => 'Liability deleted';

  @override
  String get navPayeesSubtitle =>
      'Shops, people and companies your money goes to';

  @override
  String get newPayeeLabel => 'New Payee';

  @override
  String get deleteCategoryTitle => 'Delete Category';

  @override
  String deleteCategoryMessage(String name) {
    return 'Are you sure you want to delete the category \"$name\"? It will be removed from all transactions.';
  }

  @override
  String get deleteTagTitle => 'Delete Tag';

  @override
  String deleteTagMessage(String name) {
    return 'Are you sure you want to delete the tag \"$name\"? It will be removed from all transactions.';
  }

  @override
  String failedToDeleteCategory(String error) {
    return 'Failed to delete category: $error';
  }

  @override
  String failedToDeleteTag(String error) {
    return 'Failed to delete tag: $error';
  }

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get tagNameLabel => 'Tag Name';

  @override
  String get payeeNameLabel => 'Payee / Destination Name';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get accountTypeLabel => 'Account Type';

  @override
  String get accountTypeAsset => 'Asset Account';

  @override
  String get accountTypeExpense => 'Expense Account';

  @override
  String get accountTypeRevenue => 'Revenue Account';

  @override
  String get accountTypeLiability => 'Liability Account';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get fireflyAssetRoleLabel => 'Firefly Asset Role';

  @override
  String get liabilitySubtypeLabel => 'Liability Subtype';

  @override
  String get creditCardSubtype => 'Credit Card';

  @override
  String get directionLabel => 'Direction';

  @override
  String get directionOwe => 'I owe (Credit)';

  @override
  String get directionOwed => 'Owed to me (Debit)';

  @override
  String get customClassificationLabel => 'Custom Classification';

  @override
  String get customClassificationHelp =>
      'Determines which section this account appears in';

  @override
  String get savingsAccountsGroup => 'Savings Accounts';

  @override
  String get creditCardsGroup => 'Credit Cards';

  @override
  String get investmentAccountsGroup => 'Investment Accounts';

  @override
  String get loansLiabilitiesGroup => 'Loans (liabilities)';

  @override
  String get openingBalanceLabel => 'Opening Balance';

  @override
  String get virtualBalanceLabel => 'Virtual Balance';

  @override
  String get virtualBalanceHelp =>
      'Custom balance overlay used in calculations';

  @override
  String get accountNumberField => 'Account Number';

  @override
  String get activeAccountTitle => 'Active Account';

  @override
  String get includeInNetWorthTitle => 'Include in Net Worth';

  @override
  String get interestRateLabel => 'Interest Rate (%)';

  @override
  String get interestPeriodLabel => 'Interest Period';

  @override
  String get accountOwnerLabel => 'Account Owner';

  @override
  String get inactiveAccountsHelp =>
      'Inactive accounts are hidden from default views';

  @override
  String get netWorthHelp => 'Calculate this account in total net worth';

  @override
  String get bulkLinkConfirmTitle => 'Confirm Bulk Link & Assign';

  @override
  String bulkLinkConfirmBody(
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  ) {
    return 'You are about to assign $targetType \"$target\" to $txCount transaction(s) matching $sourceType \"$source\".';
  }

  @override
  String bulkLinkConfirmBodyRecurring(
    int recCount,
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  ) {
    return 'You are about to assign $targetType \"$target\" to $txCount transaction(s) and $recCount recurring transaction(s) matching $sourceType \"$source\".';
  }

  @override
  String get bulkLinkApplyAction => 'Apply Bulk Link';

  @override
  String bulkLinkSuccess(int txCount) {
    return 'Successfully linked and updated $txCount transaction(s)!';
  }

  @override
  String bulkLinkSuccessRecurring(int recCount, int txCount) {
    return 'Successfully linked and updated $txCount transaction(s) and $recCount recurring transaction(s)!';
  }

  @override
  String get targetAttributeToAssign => 'Target Attribute to Assign';

  @override
  String get linkApplyAction => 'Apply Link';

  @override
  String get linkApplyingAction => 'Applying...';

  @override
  String linkSelectTarget(String type) {
    return 'Select Target $type';
  }

  @override
  String get linkChooseCategory => 'Choose category...';

  @override
  String get linkChooseTag => 'Choose tag...';

  @override
  String get linkChooseBudget => 'Choose budget...';

  @override
  String failedToLoadCategories(String error) {
    return 'Failed to load categories: $error';
  }

  @override
  String failedToLoadTags(String error) {
    return 'Failed to load tags: $error';
  }

  @override
  String failedToLoadBudgets(String error) {
    return 'Failed to load budgets: $error';
  }

  @override
  String get linkNotSelected => 'Not selected';

  @override
  String get linkTargetToAssign => 'Target to Assign:';

  @override
  String get linkImpactSummary => 'Impact Summary';

  @override
  String get linkMatchingTransactions => 'Matching Transactions:';

  @override
  String get linkMatchingRecurring => 'Matching Recurring Transactions:';

  @override
  String get linkRecurringDisabled => '0 (disabled)';

  @override
  String get linkApplyToRecurring =>
      'Apply to recurring transactions / subscriptions';

  @override
  String linkEntityTitle(String name, String type) {
    return 'Link $type: \"$name\"';
  }

  @override
  String get linkAutoAssignTooltip => 'Link / Auto-Assign...';

  @override
  String get personNameHint => 'e.g. Alex, Sam, Leo';

  @override
  String customSplitTitle(String name) {
    return 'Custom Split: $name';
  }

  @override
  String get resetEqualSplit => 'Reset Equal Split';

  @override
  String get saveSplit => 'Save Split';

  @override
  String filterChipAccountPayee(String value) {
    return 'Account/Payee: $value';
  }

  @override
  String filterChipSearch(String query) {
    return 'Search: \"$query\"';
  }

  @override
  String filterChipType(String type) {
    return 'Type: $type';
  }

  @override
  String get chartMarkerEndOfMonth => 'EOM';

  @override
  String get chartMarkerEndOfNextMonth => 'EOM+1';

  @override
  String get chartMarkerEnd => 'END';

  @override
  String get searchHintAccounts =>
      'Search by account name, type, role, IBAN, or number.';

  @override
  String get searchHintTransactions =>
      'Search by description, account, category, tag, or note.';

  @override
  String get fileTypeBankExport => 'Bank export';

  @override
  String get fileTypeImages => 'Images';

  @override
  String historyDetailSubscriptionDeleted(String name) {
    return 'Deleted subscription \"$name\"';
  }

  @override
  String historyDetailSubscriptionCreated(String name) {
    return 'Created subscription \"$name\"';
  }

  @override
  String historyDetailSubscriptionUpdated(String name) {
    return 'Updated subscription \"$name\"';
  }

  @override
  String historyDetailRecurrenceDeleted(String name) {
    return 'Deleted recurring transaction \"$name\"';
  }

  @override
  String historyDetailRecurrenceCreated(String name) {
    return 'Created recurring transaction \"$name\"';
  }

  @override
  String historyDetailRecurrenceUpdated(String name) {
    return 'Updated recurring transaction \"$name\"';
  }

  @override
  String historyDetailAccountDeleted(String name) {
    return 'Deleted account \"$name\"';
  }

  @override
  String historyDetailAccountCreated(String name) {
    return 'Created account \"$name\"';
  }

  @override
  String historyDetailAccountRenamed(String from, String to) {
    return 'Account name: $from -> $to';
  }

  @override
  String historyDetailBudgetDeleted(String name) {
    return 'Deleted budget \"$name\"';
  }

  @override
  String historyDetailBudgetCreated(String name) {
    return 'Created budget \"$name\"';
  }

  @override
  String historyDetailBudgetUpdated(String name) {
    return 'Updated budget \"$name\"';
  }

  @override
  String historyDetailLiabilityDeleted(String name) {
    return 'Deleted liability \"$name\"';
  }

  @override
  String historyDetailLiabilityCreated(String name) {
    return 'Created liability \"$name\"';
  }

  @override
  String historyDetailPiggyBankCreated(String name) {
    return 'Created piggy bank \"$name\"';
  }

  @override
  String historyDetailPiggyBankUpdated(String name) {
    return 'Updated piggy bank \"$name\"';
  }

  @override
  String historyDetailPiggyBankDeleted(String name) {
    return 'Deleted piggy bank \"$name\"';
  }

  @override
  String historyDetailTransactionCreated(String description) {
    return 'Created transaction \"$description\"';
  }

  @override
  String historyDetailTransactionUpdated(String description) {
    return 'Updated transaction \"$description\"';
  }

  @override
  String historyDetailTransactionDeleted(String description) {
    return 'Deleted transaction \"$description\"';
  }

  @override
  String historyDetailReconciled(String description) {
    return 'Reconciled \"$description\"';
  }

  @override
  String historyDetailUnreconciled(String description) {
    return 'Unreconciled \"$description\"';
  }

  @override
  String historyDetailProjectionMargin(String from, String to) {
    return 'Projection margin: $from -> $to';
  }

  @override
  String historyDetailProjectionHorizon(String from, String to) {
    return 'Projection horizon: $from -> $to';
  }

  @override
  String get historyDetailProjectionInclusion =>
      'Projection inclusion options updated';

  @override
  String historyDetailLanguage(String from, String to) {
    return 'Language: $from -> $to';
  }

  @override
  String historyDetailFunMode(String from, String to) {
    return 'Fun mode: $from -> $to';
  }

  @override
  String historyDetailTransactionPageSize(String from, String to) {
    return 'Transaction page size: $from -> $to';
  }

  @override
  String historyDetailThemeMode(String from, String to) {
    return 'Theme mode: $from -> $to';
  }

  @override
  String historyDetailThemePalette(String from, String to) {
    return 'Theme palette: $from -> $to';
  }

  @override
  String historyDetailThemeAccent(String from, String to) {
    return 'Theme accent: $from -> $to';
  }

  @override
  String historyRevertedText(String text) {
    return 'Reverted: $text';
  }

  @override
  String get searchHintBudgets => 'Search by budget name or category.';

  @override
  String get searchHintSubscriptions =>
      'Search by subscription name or category.';

  @override
  String get searchHintPiggyBanks => 'Search by piggy bank name.';

  @override
  String get deletePayeeTitle => 'Delete Payee';

  @override
  String get editPayeeTitle => 'Edit Payee';

  @override
  String get accountMismatchLiability =>
      'This account is a Liability in Firefly III. To classify it as an Asset or Investment account, please change the account type.';

  @override
  String get accountMismatchAsset =>
      'This account is an Asset in Firefly III. To classify it as a Loan (liability), please change the account type.';

  @override
  String get accountTabBasic => 'Basic';

  @override
  String get accountTabBanking => 'Banking';

  @override
  String get accountTabSettings => 'Settings';

  @override
  String get openingDateLabel => 'Opening Date';

  @override
  String get noPeopleConfiguredYet =>
      'No people configured yet. Add people in Settings → People & Ownership.';

  @override
  String failedToApplyLink(String error) {
    return 'Failed to apply link: $error';
  }

  @override
  String get activeFiltersLabel => 'Active Filters:';

  @override
  String filterChipReconciled(String value) {
    return 'Reconciled: $value';
  }

  @override
  String get undoRepeatingMoreLines =>
      'Not undone: this repeating transaction has more lines than the entry kept, and undoing it would delete them.';

  @override
  String get undoAccountHoldsTransactions =>
      'The account holds transactions, and deleting it would delete them too. Delete it from its own page if that is what you want.';

  @override
  String undoCannotEmptyFields(String fields) {
    return 'Not undone: Firefly III cannot empty $fields through its API. Remove it in Firefly III itself.';
  }

  @override
  String get noPayeesCreateFirst => 'No payees found. Create your first payee!';

  @override
  String noPayeesMatching(String query) {
    return 'No payees matching \"$query\".';
  }

  @override
  String get newCategoryLabel => 'New Category';

  @override
  String get newTagLabel => 'New Tag';

  @override
  String get noCategoriesCreateFirst =>
      'No categories found. Create your first category!';

  @override
  String noCategoriesMatching(String query) {
    return 'No categories matching \"$query\".';
  }

  @override
  String get noTagsCreateFirst => 'No tags found. Create your first tag!';

  @override
  String noTagsMatching(String query) {
    return 'No tags matching \"$query\".';
  }

  @override
  String noPiggyBanksMatching(String query) {
    return 'No piggy banks matching \"$query\".';
  }

  @override
  String failedToDeletePayee(String error) {
    return 'Failed to delete payee: $error';
  }

  @override
  String get confirmUnreconcileBody =>
      'Are you sure you want to mark this transaction as unreconciled?';

  @override
  String get confirmReconcileBody =>
      'Are you sure you want to mark this transaction as reconciled?';

  @override
  String loadMcpKeysFailed(String error) {
    return 'Loading MCP agent keys failed: $error';
  }

  @override
  String get inactiveShownStatus => 'Inactive: Shown';

  @override
  String get inactiveHiddenStatus => 'Inactive: Hidden';

  @override
  String get ownerSharePercentHint =>
      'Set percentage share for each owner (Total must equal 100%):';

  @override
  String writeAheadResultFailed(String created, String failed) {
    return 'Write-ahead created $created, failed $failed';
  }

  @override
  String get passwordChangeEndsKeys =>
      'Changing it also ends the agent keys made under the old password.';

  @override
  String get mcpKeyIssuedBodyServer =>
      'Send this to the server as a bearer token. The details below have it filled in. You can reopen it later from this list.';

  @override
  String get mcpServerHint =>
      'This server answers agents itself, so it works from a browser too.';

  @override
  String undoPartlyRestored(int count, String error) {
    return 'The account is back, but $count of the rows that went with it are not. Revert this entry in the history to try those again. Firefly III said: $error';
  }

  @override
  String undoFilesNotRestored(int count, String error) {
    return 'The transaction is back, but $count of its files were refused. Firefly III said: $error';
  }

  @override
  String nameAlreadyExists(String name) {
    return '\"$name\" already exists.';
  }

  @override
  String couldNotSave(String error) {
    return 'Could not save: $error';
  }

  @override
  String get editCategory => 'Edit Category';

  @override
  String get editTag => 'Edit Tag';

  @override
  String get linkDialogHint =>
      'Auto-assign budget, category, or tag to matching transactions.';

  @override
  String get sideMenuNewContainer => 'New Container';

  @override
  String get passwordNeededForLogin =>
      'A password cannot be removed while signing in with one is required.';

  @override
  String get passwordNotSavedByServer =>
      'The server did not save the new password.';

  @override
  String get serverNotConnected => 'Not connected to the FireRaccoon server.';

  @override
  String get agentKeyNotYours =>
      'Only its owner or an admin can change this key.';

  @override
  String get agentKeySignInFirst => 'Sign in to create an agent key.';

  @override
  String get backupsUnavailable =>
      'Backups need a connection to Firefly III and a place to keep them.';

  @override
  String get backupNothingToRestore =>
      'This backup holds nothing that can be restored.';

  @override
  String accountNotFound(String name) {
    return 'Account \"$name\" was not found.';
  }

  @override
  String get settingsPassphraseWrong =>
      'Wrong passphrase, or the file is damaged.';

  @override
  String get settingsFileNotReadable =>
      'this is not a settings file this version of FireRaccoon can read.';

  @override
  String get undoLinesChanged =>
      'Not reverted: lines were added or removed here since, and this would undo that too.';

  @override
  String get serverSetupCode => 'Setup code';

  @override
  String get serverSetupCodeHint =>
      'The server prints it in its log when it starts (docker logs fireraccoon).';

  @override
  String get undoNotConnected => 'Not connected to Firefly III.';

  @override
  String get undoOnlyTheAccount =>
      'The account is back, but there was too much on it to keep, so its transactions are not.';

  @override
  String get deletionLosesTitle => 'Not all of it can come back';

  @override
  String get credentialsNotSaved =>
      'Connected, but this device refused to store the connection. You will have to enter it again next time.';

  @override
  String get loginPasswordsUnread =>
      'The passwords could not be read from this device. Unlock its keychain, then try again.';

  @override
  String undoFilesNotKept(String names) {
    return 'The files were too large to keep and are not back: $names';
  }

  @override
  String deletionLosesFiles(String names) {
    return 'The history cannot keep these files, so they will be gone for good: $names. Delete anyway?';
  }

  @override
  String deletionLosesRows(int count) {
    return 'There is too much on this account to keep. The history can bring back the account, but its $count transactions will be gone for good. Delete anyway?';
  }

  @override
  String householdSplitOtherCurrency(int count) {
    return 'Not counted, because they are in another currency: $count';
  }

  @override
  String moreTransactions(int count) {
    return '…and $count more';
  }

  @override
  String get columnHeaderHint =>
      'Drag to move. On the keyboard, Left and Right move it, and with Shift they resize it.';

  @override
  String get columnMoveLeft => 'Move left';

  @override
  String get columnMoveRight => 'Move right';

  @override
  String get columnWiden => 'Make wider';

  @override
  String get columnNarrow => 'Make narrower';

  @override
  String clipboardClearsSoon(int minutes) {
    return 'Cleared from the clipboard in $minutes minutes.';
  }

  @override
  String totalsLeaveOut(String currencies) {
    return 'Not counted in the totals: $currencies. Firefly III has no exchange rate for that money.';
  }
}
