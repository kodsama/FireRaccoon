// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'FireRaccoon';

  @override
  String get appTagline => 'Le bandit le plus brillant pour votre budget.';

  @override
  String get appNameFire => 'Fire';

  @override
  String get appNameRaccoon => 'Raccoon';

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navDashboardShort => 'Aperçu';

  @override
  String get navAccounts => 'Comptes';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navPayees => 'Bénéficiaires';

  @override
  String get navCategoriesTags => 'Catégories et étiquettes';

  @override
  String get navSubscriptions => 'Abonnements et récurrences';

  @override
  String get navPiggyBanks => 'Tirelires';

  @override
  String get navLiabilities => 'Dettes';

  @override
  String get navProjection => 'Projection';

  @override
  String get navPrognosis => 'Prévisions';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get netWorth => 'Patrimoine net';

  @override
  String get search => 'Rechercher...';

  @override
  String get loading => 'Chargement…';

  @override
  String get fireflyUser => 'Utilisateur Firefly';

  @override
  String get fireflyConnected => 'Firefly III · connecté';

  @override
  String get fireflyDisconnected => 'Firefly III · déconnecté';

  @override
  String get fireflyConnectionChecking => 'Firefly III · vérification…';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsSubtitle => 'Personnalisez-le et gardez-le en marche';

  @override
  String get makeItYours => 'Personnalisez-le';

  @override
  String get languageAndFormats => 'Langue et formats';

  @override
  String get historySection => 'Historique';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get language => 'Langue';

  @override
  String get selectLanguage => 'Choisir la langue';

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
  String get defaultCurrency => 'Devise par défaut';

  @override
  String get selectCurrency => 'Choisir la devise';

  @override
  String get primaryCurrencyChangeWarning =>
      'Firefly III peut recalculer les montants enregistrés lorsque la devise par défaut change.';

  @override
  String primaryCurrencyChanged(String code) {
    return 'Devise par défaut définie sur $code';
  }

  @override
  String failedToSetPrimaryCurrency(String error) {
    return 'Impossible de définir la devise par défaut : $error';
  }

  @override
  String get primaryCurrencyCurrent => 'Actuelle';

  @override
  String get changePrimaryCurrencyTitle => 'Changer la devise par défaut';

  @override
  String changePrimaryCurrencyMessage(String code, String warning) {
    return 'Changer la devise par défaut pour $code ? $warning';
  }

  @override
  String get changePrimaryCurrencyConfirm => 'Changer';

  @override
  String get connectToFireflyToLoad => 'Connectez Firefly III pour charger';

  @override
  String get managedInFirefly => 'Géré dans Firefly III';

  @override
  String get appearance => 'Apparence';

  @override
  String get raccoonMode => 'Mode Raccoon';

  @override
  String get themeStyle => 'Style du thème';

  @override
  String get navGroupMoney => 'Votre argent';

  @override
  String get navGroupPlaces => 'Où il se trouve';

  @override
  String get navGroupTidy => 'Garder en ordre';

  @override
  String get navTabHome => 'Accueil';

  @override
  String get navTabActivity => 'Activité';

  @override
  String get navTabMore => 'Plus';

  @override
  String get moreNote =>
      'Le reste est ici. Maintenez une tuile pour l\'épingler à la barre d\'onglets.';

  @override
  String moreStatusLowPoint(String amount) {
    return 'Point bas $amount';
  }

  @override
  String moreStatusNet(String amount) {
    return 'Net $amount';
  }

  @override
  String moreStatusOwe(String amount) {
    return 'Doit $amount';
  }

  @override
  String moreStatusPutAside(String amount) {
    return '$amount mis de côté';
  }

  @override
  String moreStatusBudgets(String spent, String budgeted) {
    return '$spent sur $budgeted';
  }

  @override
  String moreStatusSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements',
      one: '1 abonnement',
    );
    return '$_temp0';
  }

  @override
  String moreStatusPayees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bénéficiaires',
      one: '1 bénéficiaire',
    );
    return '$_temp0';
  }

  @override
  String moreStatusCategories(int categories, int tags) {
    return '$categories catégories, $tags étiquettes';
  }

  @override
  String get moreStatusHistory => 'Annuler et rétablir';

  @override
  String get moreStatusSettings => 'Formats, serveur, sauvegardes';

  @override
  String get navTabAdd => 'Ajouter une transaction';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get addButton => 'Ajouter';

  @override
  String get textSize => 'Taille du texte';

  @override
  String get textSizeSubtitle =>
      'Texte plus grand partout. La mise en page s’adapte.';

  @override
  String get textSizeStandard => 'Standard';

  @override
  String get textSizeLarge => 'Grand';

  @override
  String get textSizeLarger => 'Très grand';

  @override
  String get themeStyleSubtitle =>
      'Choisissez une palette, une couleur d\'accent et la luminosité. Les changements s\'appliquent immédiatement.';

  @override
  String get systemDefault => 'Système par défaut';

  @override
  String get themeBrightness => 'Luminosité';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themePalette => 'Palette';

  @override
  String get paletteClassic => 'Classique';

  @override
  String get paletteSpectrum => 'Spectre';

  @override
  String get paletteRaccoon => 'Raton laveur';

  @override
  String get themeAccentColor => 'Couleur d\'accent';

  @override
  String get themePreview => 'Aperçu';

  @override
  String get done => 'Terminé';

  @override
  String get accentGreen => 'Vert';

  @override
  String get accentTeal => 'Sarcelle';

  @override
  String get accentBlue => 'Bleu';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentRed => 'Rouge';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentLime => 'Citron vert';

  @override
  String get accentSky => 'Ciel';

  @override
  String get accentCharcoal => 'Charbon';

  @override
  String get accentSilver => 'Argent';

  @override
  String get accentTan => 'Beige';

  @override
  String get accentAmber => 'Ambre';

  @override
  String get accentSlate => 'Ardoise';

  @override
  String get accentMidnight => 'Minuit';

  @override
  String get accentSmoke => 'Fumée';

  @override
  String get accentPearl => 'Perle';

  @override
  String get backendConnection => 'Connexion backend (Firefly III)';

  @override
  String get serverUrl => 'URL du serveur';

  @override
  String get notConnected => 'Non connecté';

  @override
  String get oauth2Connection => 'Connexion OAuth2';

  @override
  String get personalAccessToken => 'Jeton d\'accès personnel';

  @override
  String get notSet => 'Non défini';

  @override
  String get disconnect => 'Déconnecter';

  @override
  String get fireflyConnectionTitle => 'Connexion Firefly III';

  @override
  String get serverUrlLabel =>
      'URL du serveur (ex. https://firefly.mon-domaine.com)';

  @override
  String get allowHttpConnections => 'Autoriser les connexions HTTP';

  @override
  String get authenticationMethod => 'Méthode d\'authentification';

  @override
  String get oauth2 => 'OAuth2';

  @override
  String get oauthClientId => 'ID client OAuth';

  @override
  String get testConnection => 'Tester la connexion';

  @override
  String get connectionSuccessful => 'Connexion réussie !';

  @override
  String get connectionFailed =>
      'Échec de la connexion. Vérifiez l\'URL et le jeton.';

  @override
  String get loginViaBrowser => 'Connexion via navigateur';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String errorGeneric(String error) {
    return 'Erreur : $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Erreur de chargement : $error';
  }

  @override
  String get tabInsights => 'Aperçu';

  @override
  String get tabAccounts => 'Comptes';

  @override
  String get tabFocus => 'Focus';

  @override
  String get totalBalance => 'Solde total';

  @override
  String incomeMonth(String month) {
    return 'Revenus · $month';
  }

  @override
  String spendingMonth(String month) {
    return 'Dépenses · $month';
  }

  @override
  String savedMonth(String month) {
    return 'Épargne · $month';
  }

  @override
  String get stash => 'Planque';

  @override
  String get snatched => 'Chapardé';

  @override
  String get burnt => 'Cramé';

  @override
  String get navDashboardRaccoon => 'Le Repaire';

  @override
  String get navDashboardShortRaccoon => 'Repaire';

  @override
  String get navAccountsRaccoon => 'Planques';

  @override
  String get navTransactionsRaccoon => 'Journal de coups';

  @override
  String get navBudgetsRaccoon => 'Plans de butin';

  @override
  String get navSubscriptionsRaccoon => 'Razzias récurrentes';

  @override
  String get navPiggyBanksRaccoon => 'Mini-planques';

  @override
  String get navProjectionRaccoon => 'Butin de cristal';

  @override
  String get navPrognosisRaccoon => 'Butin de fin de mois';

  @override
  String get navSettingsRaccoon => 'Règles du repaire';

  @override
  String get netWorthRaccoon => 'Butin total';

  @override
  String get searchRaccoon => 'Renifler…';

  @override
  String get accountsTitleRaccoon => 'Planques';

  @override
  String get transactionsTitleRaccoon => 'Journal de coups';

  @override
  String get budgetsTitleRaccoon => 'Plans de butin';

  @override
  String get projectionTitleRaccoon => 'Butin de cristal';

  @override
  String get settingsTitleRaccoon => 'Règles du repaire';

  @override
  String get tabInsightsRaccoon => 'Infos butin';

  @override
  String get tabAccountsRaccoon => 'Planques';

  @override
  String get tabFocusRaccoon => 'QG des coups';

  @override
  String get totalBalanceRaccoon => 'Planque pleine';

  @override
  String incomeMonthRaccoon(String month) {
    return 'Chapardé · $month';
  }

  @override
  String spendingMonthRaccoon(String month) {
    return 'Cramé · $month';
  }

  @override
  String savedMonthRaccoon(String month) {
    return 'Planqué · $month';
  }

  @override
  String get cashFlowRaccoon => 'Flux de butin';

  @override
  String get whereMoneyGoesRaccoon => 'Où va le butin';

  @override
  String get recentActivityRaccoon => 'Derniers coups';

  @override
  String get yourAccountsRaccoon => 'Vos planques';

  @override
  String get budgetsAtGlanceRaccoon => 'Butin en un coup d\'œil';

  @override
  String get viewAllAccountsRaccoon => 'Toutes les planques';

  @override
  String get assetAccountsRaccoon => 'Planques au trésor';

  @override
  String get liabilityAccountsRaccoon => 'Dettes & IOU';

  @override
  String get stocksAndFundsAccountsRaccoon => 'Planques boursières';

  @override
  String get allAccountsRaccoon => 'Toutes les planques';

  @override
  String get accountsRaccoon => 'Planques';

  @override
  String get newTransactionRaccoon => 'Planifier un coup';

  @override
  String get editTransactionRaccoon => 'Modifier le coup';

  @override
  String transactionsCountRaccoon(int count) {
    return '$count coups';
  }

  @override
  String get oneTransactionRaccoon => '1 coup';

  @override
  String get transactionTypeDepositRaccoon => 'Chapardage';

  @override
  String get transactionTypeWithdrawalRaccoon => 'Crame';

  @override
  String get transactionTypeTransferRaccoon => 'Échange de planques';

  @override
  String get expenseLabelRaccoon => 'Crame';

  @override
  String get spentRaccoon => 'Cramé';

  @override
  String get newBudgetRaccoon => 'Nouveau plan de butin';

  @override
  String get projectedBalanceRaccoon => 'Butin futur';

  @override
  String get piggyBankRaccoon => 'Mini-planque';

  @override
  String get transfersRaccoon => 'Échanges de planques';

  @override
  String get expensesFilterRaccoon => 'Crames';

  @override
  String get noTransactionsYetRaccoon => 'Aucun coup pour l\'instant';

  @override
  String get lookingAheadRaccoon => 'Jeter un œil';

  @override
  String get openProjectionRaccoon => 'Voir l\'avenir';

  @override
  String get editAccountRaccoon => 'Modifier la planque';

  @override
  String get accountNameRaccoon => 'Nom de la planque';

  @override
  String get filterAccountRaccoon => 'Filtrer la planque';

  @override
  String get sourceAccountRaccoon => 'Depuis la planque';

  @override
  String get destinationAccountRaccoon => 'Vers la planque';

  @override
  String get totalSpentPeriodRaccoon => 'Total cramé sur la période';

  @override
  String get totalIncomePeriodRaccoon => 'Total chapardé sur la période';

  @override
  String get totalTransferredPeriodRaccoon => 'Total déplacé sur la période';

  @override
  String get newAccount => 'Nouveau compte';

  @override
  String get newLiability => 'Nouvelle dette';

  @override
  String get newExpense => 'Nouvelle dépense';

  @override
  String get newAccountRaccoon => 'Nouvelle planque';

  @override
  String get newLiabilityRaccoon => 'Nouvelle dette';

  @override
  String get newExpenseRaccoon => 'Planifier une crame';

  @override
  String get income => 'Revenus';

  @override
  String get spending => 'Dépenses';

  @override
  String get saved => 'Épargne';

  @override
  String get cashFlow => 'Flux de trésorerie';

  @override
  String get whereMoneyGoes => 'Où va l\'argent';

  @override
  String get moneyFlowTitle => 'D’où il vient, où il va';

  @override
  String get pulseSafeToSpend => 'Dépensable';

  @override
  String get pulseIncomeSupports => 'Ce que vos revenus permettent';

  @override
  String pulseShortfall(String amount) {
    return 'Les dépenses dépassent vos revenus de $amount par mois.';
  }

  @override
  String pulsePerDay(String amount) {
    return '$amount par jour';
  }

  @override
  String pulseUntil(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
      one: 'dans 1 jour',
    );
    return 'jusqu’au $date, $_temp0';
  }

  @override
  String get pulseEverydayAccount => 'Compte courant';

  @override
  String pulseSavedInJar(String amount) {
    return '$amount épargnés dans la cagnotte';
  }

  @override
  String pulseSafeHero(String amount, String date) {
    return '$amount par jour est dépensable jusqu’au $date';
  }

  @override
  String pulseNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'pour les $days prochains jours',
      one: 'pour le prochain jour',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgets => 'Budgets ce mois-ci';

  @override
  String pulseBudgetsOnTrack(int within, int total) {
    return '$within sur $total dans les temps';
  }

  @override
  String pulseBudgetsOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ont dépassé leur limite',
      one: '1 a dépassé sa limite',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgetsAllWithin => 'tous dans leurs limites';

  @override
  String get pulseLowestPoint => 'Point le plus bas à venir';

  @override
  String pulseLowestOn(String date) {
    return 'le $date';
  }

  @override
  String pulseBelowZeroOn(String date) {
    return 'sous zéro à partir du $date';
  }

  @override
  String get moneyFlowCameIn => 'Entrées';

  @override
  String get moneyFlowWentOut => 'Sorties';

  @override
  String get moneyFlowKept => 'Gardé';

  @override
  String get moneyFlowFromReserves => 'Pris sur l’épargne';

  @override
  String get moneyFlowEverythingElse => 'Tout le reste';

  @override
  String get moneyFlowCameInFrom => 'Provenance';

  @override
  String get moneyFlowWentOutTo => 'Destination';

  @override
  String get moneyFlowEmpty => 'Rien n’est entré ni sorti sur cette période.';

  @override
  String moneyFlowSummary(String cameIn, String wentOut) {
    return '$cameIn sont entrés et $wentOut sont sortis.';
  }

  @override
  String get moneyFlowEverything => 'Tout';

  @override
  String moneyFlowShareIn(int percent) {
    return '$percent % de tout ce qui est entré';
  }

  @override
  String moneyFlowShareOut(int percent) {
    return '$percent % de toutes les dépenses';
  }

  @override
  String moneyFlowShareKept(int percent) {
    return '$percent % de ce qui est entré vous est resté';
  }

  @override
  String get moneyFlowLastSixMonths => 'Les six derniers mois';

  @override
  String get moneyFlowWhatIsInside => 'Détail';

  @override
  String moneyFlowSeeTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count transactions',
      one: 'Voir 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowSortTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trier $count transactions',
      one: 'Trier 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowAverageNote(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions, $average en moyenne',
      one: '1 transaction, $average en moyenne',
    );
    return '$_temp0';
  }

  @override
  String get moneyFlowVsUsualSame => 'Habituel';

  @override
  String moneyFlowVsUsualUp(int percent) {
    return '$percent % de plus que d’habitude';
  }

  @override
  String moneyFlowVsUsualDown(int percent) {
    return '$percent % de moins que d’habitude';
  }

  @override
  String get moneyFlowVsPreviousSame => 'Environ comme avant';

  @override
  String moneyFlowVsPreviousUp(int percent) {
    return '$percent % de plus qu’avant';
  }

  @override
  String moneyFlowVsPreviousDown(int percent) {
    return '$percent % de moins qu’avant';
  }

  @override
  String get noSpendingThisMonth => 'Aucune dépense ce mois-ci';

  @override
  String get recentActivity => 'Activité récente';

  @override
  String get viewAll => 'Tout voir';

  @override
  String get noTransactionsYet => 'Aucune transaction';

  @override
  String get lookingAhead => 'Perspectives';

  @override
  String get spendingPaceWarning =>
      'Le rythme de dépenses pourrait dépasser les revenus ce mois-ci';

  @override
  String get openProjection => 'Ouvrir la projection';

  @override
  String get yourAccounts => 'Vos comptes';

  @override
  String get budgetsAtGlance => 'Budgets en un coup d\'œil';

  @override
  String get viewAllAccounts => 'Voir tous les comptes';

  @override
  String get ninetyDayOutlook => 'Perspective à 90 jours';

  @override
  String get whatIsComing => 'À venir';

  @override
  String get nothingScheduledAhead => 'Rien de prévu dans le mois à venir';

  @override
  String get budgetsInANutshell => 'Les budgets en bref';

  @override
  String get budgetsNoneSet => 'Aucun montant de budget défini';

  @override
  String outlookDeltaFromToday(String amount) {
    return '$amount par rapport à aujourd\'hui';
  }

  @override
  String outlookLowOn(String amount, String date) {
    return 'Minimum de $amount le $date';
  }

  @override
  String outlookNegativeFrom(String date) {
    return 'Sous zéro à partir du $date';
  }

  @override
  String budgetsWithinCount(int within, int total) {
    return '$within sur $total dans le budget';
  }

  @override
  String budgetsAheadOfPace(String amount) {
    return '$amount d\'avance sur le mois';
  }

  @override
  String budgetsWithinPace(String amount) {
    return '$amount de marge pour le mois';
  }

  @override
  String get monthEndPrognosis => 'Prévision de fin de mois';

  @override
  String get projectedEndOfMonth => 'Fin du mois';

  @override
  String get includeCreditCardPayments =>
      'Inclure les paiements de carte de crédit';

  @override
  String prognosisDeltaPositive(String amount) {
    return '+$amount prévu';
  }

  @override
  String prognosisDeltaNegative(String amount) {
    return '$amount prévu';
  }

  @override
  String get prognosisLowBalanceWarning =>
      'Le solde prévu peut devenir négatif';

  @override
  String get prognosisDebtWarning => 'La dette prévue peut augmenter';

  @override
  String get openPrognosis => 'Ouvrir les prévisions';

  @override
  String get prognosisMarginLabel => 'Marge d\'erreur';

  @override
  String prognosisMarginDetail(String percent) {
    return '±$percent % d\'incertitude sur les montants';
  }

  @override
  String get prognosisIncludeScheduled => 'Transactions planifiées';

  @override
  String get prognosisIncludeRecurring => 'Transactions récurrentes';

  @override
  String get prognosisIncludeBills => 'Abonnements';

  @override
  String get prognosisIncludeIncome => 'Revenus';

  @override
  String get prognosisIncludeExpenses => 'Dépenses';

  @override
  String get prognosisIncludeTransfers => 'Virements';

  @override
  String get prognosisIncludeCreditCards => 'Cartes de crédit';

  @override
  String get prognosisEndOfNextMonth => 'Fin du mois prochain';

  @override
  String get prognosisMinBalance => 'Prévision min.';

  @override
  String get prognosisMaxBalance => 'Prévision max.';

  @override
  String get prognosisExpectedBalance => 'Attendu';

  @override
  String get prognosisSelectAccount => 'Compte';

  @override
  String get prognosisBandLegend =>
      'La bande ombrée montre la plage min.–max. ; la ligne est la valeur attendue';

  @override
  String get prognosisSummaryHint =>
      'Soldes de fin de mois calculés à partir des soldes actuels, des transactions planifiées, des éléments récurrents et des factures';

  @override
  String get prognosisHorizonLabel => 'Horizon';

  @override
  String get prognosisHorizonTwoWeeks => '2 semaines';

  @override
  String get prognosisHorizonEndOfMonth => 'Fin du mois';

  @override
  String get prognosisHorizonMidNextMonth => 'Mi-mois prochain';

  @override
  String get prognosisHorizonEndOfNextMonth => 'Mois prochain';

  @override
  String get prognosisHorizonTwoMonths => '2 mois';

  @override
  String get prognosisHorizonThreeMonths => '3 mois';

  @override
  String get prognosisHorizonSixMonths => '6 mois';

  @override
  String get prognosisHorizonOneYear => '1 an';

  @override
  String get prognosisHorizonThreeYears => '3 ans';

  @override
  String get prognosisHorizonFiveYears => '5 ans';

  @override
  String get prognosisHorizonTenYears => '10 ans';

  @override
  String get prognosisHorizonCustomDate => 'Choisir une date';

  @override
  String prognosisHorizonUntil(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String get prognosisMilestoneThreeMonths => 'Au bout de 3 mois';

  @override
  String get prognosisMilestoneSixMonths => 'Au bout de 6 mois';

  @override
  String get prognosisMilestoneOneYear => 'Au bout de 1 an';

  @override
  String get prognosisIncludeSources => 'Inclure dans les prévisions';

  @override
  String get prognosisIncludeLiabilities => 'Prêts et dettes';

  @override
  String prognosisCountsLine(String items) {
    return 'Compte : $items.';
  }

  @override
  String prognosisLeavesOutLine(String items) {
    return 'Laisse de côté : $items.';
  }

  @override
  String get prognosisChangeSources => 'Changer ce qui compte';

  @override
  String prognosisNegativeOn(String date) {
    return 'Négatif le $date';
  }

  @override
  String get prognosisCurrentBalance => 'Solde actuel';

  @override
  String get aheadTitle => 'À venir';

  @override
  String get aheadCushionTitle => 'Votre coussin';

  @override
  String get aheadCushionHint =>
      'Le solde sous lequel vous ne voulez jamais descendre.';

  @override
  String get aheadCushionBelow => 'Passe sous votre coussin';

  @override
  String get aheadCushionAbove => 'Reste au-dessus de votre coussin';

  @override
  String aheadCushionLine(String amount) {
    return 'Votre coussin, $amount';
  }

  @override
  String get aheadWhatIfTitle => 'Et si ?';

  @override
  String get aheadWhatIfHint =>
      'Ajoutez un montant pour voir la courbe changer. Rien n\'est enregistré.';

  @override
  String get aheadWhatIfAmount => 'Montant';

  @override
  String get aheadWhatIfSignHint =>
      'Mettez un moins pour une sortie d\'argent.';

  @override
  String get aheadWhatIfOnce => 'Une fois';

  @override
  String get aheadWhatIfMonthly => 'Chaque mois';

  @override
  String aheadWhatIfResult(String low, String base, String end) {
    return 'Le point le plus bas serait $low, au lieu de $base. Vous finiriez à $end.';
  }

  @override
  String get aheadWhatIfClear => 'Effacer';

  @override
  String get aheadJarsTitle => 'Tirelires que vous remplissez';

  @override
  String aheadJarProgress(String saved, String target) {
    return '$saved sur $target';
  }

  @override
  String aheadJarReadyBy(String date) {
    return 'Prêt d\'ici le $date';
  }

  @override
  String get aheadCushionField => 'Coussin';

  @override
  String get prognosisLowestPoint => 'Point le plus bas';

  @override
  String get prognosisWhereItEnds => 'Solde de fin';

  @override
  String get prognosisPredictedBalances => 'Soldes prévus';

  @override
  String get noChangeVsLastMonth => 'Aucun changement vs le mois dernier';

  @override
  String get newActivityThisMonth => 'Nouvelle activité ce mois-ci';

  @override
  String percentVsLastMonth(String arrow, String percent) {
    return '$arrow$percent % vs le mois dernier';
  }

  @override
  String projectedSavingsHeadline(String amount) {
    return '$amount d\'épargne projetée ce mois-ci';
  }

  @override
  String onPaceDetail(String amount) {
    return 'En bonne voie pour $amount épargnés fin de mois';
  }

  @override
  String spendingOutpacingDetail(String amount) {
    return 'Les dépenses dépassent les revenus de $amount';
  }

  @override
  String get accountsTitle => 'Comptes';

  @override
  String get assetAccounts => 'Comptes d\'actifs';

  @override
  String get stocksAndFundsAccounts => 'Comptes actions et fonds';

  @override
  String get liabilityAccounts => 'Comptes de passifs';

  @override
  String get noAccountsFound => 'Aucun compte trouvé.';

  @override
  String get allAccounts => 'Tous les comptes';

  @override
  String get assetsOnly => 'Actifs uniquement';

  @override
  String get liabilitiesOnly => 'Passifs uniquement';

  @override
  String get accountName => 'Nom du compte';

  @override
  String get accountRoleDefault => 'Compte courant';

  @override
  String get accountRoleShared => 'Compte partagé';

  @override
  String get accountRoleSaving => 'Compte d\'épargne';

  @override
  String get accountRoleCreditCard => 'Carte de crédit';

  @override
  String get holdingAccountFundLabel => '(Fonds)';

  @override
  String get holdingAccountStockLabel => '(Action)';

  @override
  String fireflyCannotEmpty(String fields) {
    return 'Firefly III ne peut pas vider ceci par son API : $fields. Remettez-le pour enregistrer, ou supprimez-le dans Firefly III.';
  }

  @override
  String failedToUpdate(String error) {
    return 'Échec de la mise à jour : $error';
  }

  @override
  String get name => 'Nom';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get activityTitle => 'Activité';

  @override
  String comingUpCount(int count) {
    return 'À venir : $count';
  }

  @override
  String get needsCategoryChip => 'Catégorie manquante';

  @override
  String get serverSetupTitle => 'Bonjour ! Configurons tout ça';

  @override
  String get serverSetupSubtitle => 'Trois étapes et FireRaccoon est prêt.';

  @override
  String get serverSetupStepFirefly => '1. Firefly III';

  @override
  String get serverSetupStepYou => '2. Vous';

  @override
  String get serverSetupStepLock => '3. Verrouiller';

  @override
  String get serverSetupFireflyUrl => 'URL de Firefly III';

  @override
  String get serverSetupTokenLabel => 'Jeton d\'accès personnel Firefly';

  @override
  String get serverSetupTokenHint =>
      'Collez-le depuis Firefly, Options, Profil';

  @override
  String get serverSetupAdminName => 'Nom de l\'administrateur';

  @override
  String get serverSetupAdminPassword => 'Mot de passe administrateur';

  @override
  String get serverSetupAdminPasswordHint => '10 caractères minimum';

  @override
  String get serverSetupDataPassword => 'Mot de passe des données';

  @override
  String get serverSetupDataPasswordHint =>
      'Protège vos données sur cet appareil. Notez-le, il est impossible de le récupérer.';

  @override
  String get serverSetupSubmit => 'Créer l\'administrateur et se connecter';

  @override
  String get serverSetupInsecureTitle => 'Autoriser le HTTP non sécurisé';

  @override
  String get serverSetupInsecureHint =>
      'Uniquement pour un serveur sur votre propre réseau';

  @override
  String get serverShowPassword => 'Afficher le mot de passe';

  @override
  String get serverHidePassword => 'Masquer le mot de passe';

  @override
  String serverUnlockUnreachable(String error) {
    return 'Impossible de joindre le serveur : $error';
  }

  @override
  String get serverUnlockLockedTitle => 'Stockage verrouillé';

  @override
  String get serverUnlockLockedBody =>
      'Des données chiffrées ont été trouvées sur ce serveur. Définissez DATA_PASSWORD dans votre Docker Compose (ou vos secrets) avec le mot de passe de stockage, puis redémarrez le conteneur. Ensuite, chaque utilisateur se connecte uniquement avec le mot de passe de son compte.';

  @override
  String get serverUnlockShowEmergency =>
      'Déverrouillage d\'urgence (opérateur)';

  @override
  String get serverUnlockHideEmergency =>
      'Masquer le déverrouillage d\'urgence';

  @override
  String get serverUnlockEmergencyHint =>
      'Ne déverrouille que ce processus. Préférez DATA_PASSWORD pour ne pas avoir à recommencer au prochain redémarrage.';

  @override
  String get serverUnlockStoragePassword => 'Mot de passe de stockage';

  @override
  String get serverUnlockOnce => 'Déverrouiller une fois';

  @override
  String get serverUnlockCreateTitle => 'Créer le stockage chiffré';

  @override
  String get serverUnlockCreateBody =>
      'Aucune donnée chiffrée n\'a été trouvée. Choisissez un mot de passe de stockage, puis définissez la même valeur dans DATA_PASSWORD côté Compose pour que les redémarrages déverrouillent tout seuls. Ensuite, les utilisateurs saisiront uniquement le mot de passe de leur compte.';

  @override
  String get serverUnlockNewPassword => 'Nouveau mot de passe de stockage';

  @override
  String get serverUnlockNewPasswordHint => '10 caractères minimum';

  @override
  String get serverUnlockConfirm => 'Confirmer le mot de passe';

  @override
  String get serverUnlockCreate => 'Créer le stockage';

  @override
  String get serverUnlockFirstTime => 'Première fois ici ? Créer le stockage';

  @override
  String get serverUnlockHaveStorage => 'J\'ai déjà un stockage';

  @override
  String get serverUnlockCreateLinkBody =>
      'Choisissez un mot de passe de stockage, puis définissez la même valeur dans DATA_PASSWORD côté Compose pour que les redémarrages déverrouillent tout seuls. Ensuite, les utilisateurs saisiront uniquement le mot de passe de leur compte.';

  @override
  String categoriesNeedCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions ont besoin d\'une catégorie.',
      one: '1 transaction a besoin d\'une catégorie.',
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
      other: '$count transactions ont besoin d\'une catégorie',
      one: '1 transaction a besoin d\'une catégorie',
    );
    return '$_temp0, $inPeriod en $period.';
  }

  @override
  String get categoriesSortIt => 'Les trier';

  @override
  String get raccoonNoteTagTidy => 'Petit rangement';

  @override
  String get raccoonNoteTagPace => 'Garder le rythme';

  @override
  String get raccoonNoteTagJar => 'Presque là';

  @override
  String get raccoonNoteTidyBody =>
      'Les trier rend tous les chiffres d\'ici plus justes.';

  @override
  String get raccoonNoteSortNow => 'Les trier maintenant';

  @override
  String raccoonNoteJarTitle(int percent, String name) {
    return '$percent % de $name épargnés';
  }

  @override
  String raccoonNoteJarBody(String amount) {
    return 'Il reste $amount pour atteindre l\'objectif.';
  }

  @override
  String get raccoonNoteJarCta => 'Regarder dans la tirelire';

  @override
  String get raccoonNotePaceTitle => 'Les dépenses vont plus vite que le mois';

  @override
  String raccoonNotePaceBody(String amount) {
    return '$amount de plus sont dépensés que ce que le mois a permis jusqu\'ici.';
  }

  @override
  String get raccoonNotePaceCta => 'Ouvrir les budgets';

  @override
  String get raccoonNoteTagTopUp => 'Renflouer';

  @override
  String raccoonNoteTopUpTitle(String account, String amount, String date) {
    return 'Renflouez $account de $amount avant le $date';
  }

  @override
  String raccoonNoteTopUpBody(String low, String date, String payments) {
    return 'Il descend à $low le $date, après $payments.';
  }

  @override
  String raccoonNoteTopUpIncome(String income, String date) {
    return '$income arrive le $date.';
  }

  @override
  String get raccoonNoteTopUpCta => 'Voir la prévision';

  @override
  String raccoonNoteCounter(int index, int total) {
    return 'Note suivante, $index sur $total';
  }

  @override
  String get categoriesMoneyOut => 'Argent sorti';

  @override
  String get categoriesMoneyIn => 'Argent entré';

  @override
  String categoriesUsual(String amount) {
    return 'habituel $amount';
  }

  @override
  String get categoryDetailThisMonth => 'Ce mois-ci';

  @override
  String get categoryDetailUsualMonth => 'Mois habituel';

  @override
  String get categoryDetailSixMonths => 'Six derniers mois';

  @override
  String get categoryDetailWhere => 'Où ça est parti';

  @override
  String get categoryDetailLatest => 'Dernières';

  @override
  String categoryDetailTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages',
      one: '1 passage',
    );
    return '$_temp0';
  }

  @override
  String categoryDetailSeeAll(int count) {
    return 'Tout voir ($count)';
  }

  @override
  String get categoryDetailEmpty => 'Rien classé ici pour le moment.';

  @override
  String categoriesBudgetMonthly(String amount) {
    return 'Budget $amount par mois';
  }

  @override
  String get filtersTooltip => 'Filtres';

  @override
  String filteredBy(String account) {
    return 'Filtré par : $account';
  }

  @override
  String get balance => 'Solde :';

  @override
  String get balanceCheckMode => 'Vérifier le solde';

  @override
  String get balanceCheckExpected => 'Solde attendu';

  @override
  String get balanceCheckStatement => 'Votre solde';

  @override
  String get balanceCheckStatementHint => 'Saisissez le solde de votre relevé';

  @override
  String get accountsBankCheckTitle => 'Vérifier avec votre banque';

  @override
  String get accountsBankCheckHint =>
      'Saisissez le solde affiché dans votre application bancaire. FireRaccoon le compare à ce qu\'il a enregistré.';

  @override
  String get balanceCheckMatch => 'Les soldes correspondent';

  @override
  String balanceCheckDifference(String amount) {
    return 'Écart : $amount';
  }

  @override
  String get balanceCheckEnterBalance => 'Saisissez un solde à comparer';

  @override
  String get balanceCheckInvalidAmount => 'Saisissez un montant valide';

  @override
  String get balanceCheckSelectedBalance =>
      'Solde des opérations sélectionnées';

  @override
  String get balanceCheckReconcile => 'Rapprocher la sélection';

  @override
  String get balanceCheckReconciled => 'Opérations sélectionnées rapprochées';

  @override
  String get balanceCheckNothingToReconcile =>
      'Rien à rapprocher. Sélectionnez des opérations non rapprochées pour les inclure.';

  @override
  String get balanceCheckPaymentAccount => 'Compte de paiement';

  @override
  String get balanceCheckPaybackDate => 'Date de remboursement';

  @override
  String get balanceCheckSelectPaymentAccount =>
      'Sélectionner le compte de paiement';

  @override
  String get balanceCheckNoPaymentAccounts =>
      'Aucun compte de paiement éligible';

  @override
  String balanceCheckPaybackSummary(
    String amount,
    String account,
    String date,
  ) {
    return 'Remboursement : $amount depuis $account le $date';
  }

  @override
  String get balanceCheckPaybackReconciled =>
      'Achats rapprochés et virement de remboursement créé';

  @override
  String balanceCheckUnlinkedPaybacks(int count) {
    return 'Remboursements de cette carte sans lien vers ce qu’ils règlent : $count';
  }

  @override
  String get balanceCheckNoEligiblePurchases =>
      'Sélectionnez au moins un achat par carte';

  @override
  String get tooltipBalanceCheckMode =>
      'Comparez le solde de votre relevé avec Firefly';

  @override
  String get tooltipBalanceCheckIncludePending =>
      'Inclure dans la vérification du solde';

  @override
  String get tooltipBalanceCheckExcludeReconciled =>
      'Exclure de la vérification du solde';

  @override
  String get transactionReconciled => 'Rapproché';

  @override
  String get partiallyReconciled => 'Partiellement rapproché';

  @override
  String get tooltipTransactionReconciled =>
      'Vérifié par rapport à votre relevé bancaire';

  @override
  String get transactionReconciledUpdated => 'Rapprochement mis à jour';

  @override
  String failedToUpdateReconciliation(String error) {
    return 'Échec de la mise à jour du rapprochement : $error';
  }

  @override
  String get reconciledFilter => 'Rapprochement';

  @override
  String get reconciledFilterAll => 'Toutes les transactions';

  @override
  String get reconciledFilterReconciled => 'Rapprochées uniquement';

  @override
  String get reconciledFilterUnreconciled => 'Non rapprochées uniquement';

  @override
  String get reconcile => 'Rapprocher';

  @override
  String reconcileExpectedBalance(String amount) {
    return 'Solde attendu : $amount';
  }

  @override
  String get reconcileClickHint => 'Cliquer pour rapprocher';

  @override
  String get reconciliationTitle => 'Rapprocher le compte';

  @override
  String get reconciliationSubtitle =>
      'Faites correspondre votre relevé avec Firefly III';

  @override
  String get reconciliationAccount => 'Compte';

  @override
  String get reconciliationStartDate => 'Date de début';

  @override
  String get reconciliationEndDate => 'Date de fin';

  @override
  String get reconciliationStartBalance => 'Solde d\'ouverture';

  @override
  String get reconciliationEndBalance => 'Solde de clôture';

  @override
  String get reconciliationStart => 'Commencer le rapprochement';

  @override
  String get reconciliationRestart => 'Recommencer';

  @override
  String get reconciliationOptions => 'Options de rapprochement';

  @override
  String get reconciliationGapZero =>
      'Les transactions cochées correspondent au relevé.';

  @override
  String reconciliationGapPositive(String amount) {
    return 'Firefly a $amount de moins que votre relevé.';
  }

  @override
  String reconciliationGapNegative(String amount) {
    return 'Firefly a $amount de plus que votre relevé.';
  }

  @override
  String get reconciliationStore => 'Enregistrer le rapprochement';

  @override
  String get reconciliationStoreTitle => 'Enregistrer le rapprochement ?';

  @override
  String reconciliationStoreBody(int count) {
    return 'Marquer $count transactions comme rapprochées.';
  }

  @override
  String get reconciliationCreateCorrectionTitle =>
      'Créer une transaction de correction ?';

  @override
  String reconciliationCreateCorrectionBody(String amount) {
    return 'Il reste un écart de $amount. FireRaccoon créera une transaction de rapprochement.';
  }

  @override
  String get reconciliationStored => 'Rapprochement enregistré';

  @override
  String reconciliationStoreFailed(String error) {
    return 'Échec de l\'enregistrement : $error';
  }

  @override
  String get reconciliationSelectAccount => 'Sélectionnez un compte d\'actif';

  @override
  String get reconciliationInvalidBalances =>
      'Saisissez des soldes d\'ouverture et de clôture valides';

  @override
  String get reconciliationInvalidDateRange =>
      'La date de fin doit être postérieure ou égale à la date de début';

  @override
  String get reconciliationSelectTransactions =>
      'Cochez au moins une transaction du relevé';

  @override
  String get reconciliationNoTransactions =>
      'Aucune transaction trouvée pour cette période';

  @override
  String get reconciliationUnreconciled => 'Non rapprochée';

  @override
  String get reconciliationFutureTransaction => 'Après la fin de période';

  @override
  String get futureTransactions => 'Transactions futures';

  @override
  String get reconciliationOpenWizard => 'Rapprocher le compte';

  @override
  String get tooltipReconciliationWizard =>
      'Faire correspondre les transactions à votre relevé bancaire';

  @override
  String get reconciliationUseFireflyBalances => 'Utiliser les soldes Firefly';

  @override
  String get reconciliationLoadingBalances =>
      'Chargement des soldes depuis Firefly…';

  @override
  String get reconciliationBalancesFilled => 'Soldes remplis depuis Firefly';

  @override
  String reconciliationBalancesFailed(String error) {
    return 'Impossible de charger les soldes : $error';
  }

  @override
  String get notAvailable => 'N/D';

  @override
  String get groupBy => 'Grouper par';

  @override
  String get groupByDate => 'Grouper par date';

  @override
  String get groupByAccount => 'Grouper par compte';

  @override
  String get groupByPayee => 'Grouper par bénéficiaire';

  @override
  String get groupByType => 'Grouper par type';

  @override
  String get groupByCategory => 'Grouper par catégorie';

  @override
  String get filterAccount => 'Filtrer par compte';

  @override
  String get amount => 'Montant';

  @override
  String get accounts => 'Comptes';

  @override
  String get description => 'Description';

  @override
  String get sourceAccount => 'Compte source';

  @override
  String get fromAccount => 'De';

  @override
  String get destinationAccount => 'Compte destination';

  @override
  String get toAccount => 'Vers';

  @override
  String get payee => 'Bénéficiaire';

  @override
  String get savingNotSupported =>
      'L\'enregistrement n\'est pas pris en charge en mode lecture seule.';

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
  String get subscriptionsTitle => 'Abonnements et récurrences';

  @override
  String get newSubscription => 'Nouvel abonnement';

  @override
  String get createSubscription => 'Créer l\'abonnement';

  @override
  String get editSubscription => 'Modifier l\'abonnement';

  @override
  String get subscriptionCreated => 'Abonnement créé.';

  @override
  String subscriptionDeleted(String name) {
    return 'Abonnement « $name » supprimé.';
  }

  @override
  String failedToCreateSubscription(String error) {
    return 'Impossible de créer l\'abonnement : $error';
  }

  @override
  String failedToUpdateSubscription(String error) {
    return 'Impossible de modifier l\'abonnement : $error';
  }

  @override
  String failedToDeleteSubscription(String error) {
    return 'Impossible de supprimer l\'abonnement : $error';
  }

  @override
  String get deleteSubscription => 'Supprimer l\'abonnement';

  @override
  String deleteSubscriptionConfirmBody(String name) {
    return 'Supprimer l\'abonnement « $name » ? Vous pourrez l\'annuler depuis l\'historique.';
  }

  @override
  String get noSubscriptionsFound => 'Aucun abonnement trouvé.';

  @override
  String get subscriptionInactive => 'Inactif';

  @override
  String get subscriptionActive => 'Actif';

  @override
  String get mandatoryFields => 'Champs obligatoires';

  @override
  String get optionalFields => 'Champs facultatifs';

  @override
  String get minimumAmount => 'Montant minimum';

  @override
  String get maximumAmount => 'Montant maximum';

  @override
  String get startDate => 'Date de début';

  @override
  String get nextPayment => 'Prochain paiement';

  @override
  String get payeeSortLabel => 'Trier';

  @override
  String get payeeSortSpent => 'Plus dépensé';

  @override
  String get payeeSortRecent => 'Récent';

  @override
  String get payeeSortName => 'A à Z';

  @override
  String payeePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements',
      one: '1 paiement',
    );
    return '$_temp0';
  }

  @override
  String payeeLastPaid(String date) {
    return 'Dernier paiement le $date';
  }

  @override
  String get payeeEachTime => 'Chaque fois';

  @override
  String get payeeUsualCategory => 'Souvent classé dans';

  @override
  String get payeeNeedsCategory => 'À classer';

  @override
  String get payeeRecent => 'Paiements récents';

  @override
  String get payeeNoPayments => 'Aucun paiement pour l\'instant';

  @override
  String get payeeSeeTransactions => 'Voir les transactions';

  @override
  String get payeeMonthly => 'Mois par mois';

  @override
  String get subscriptionsEveryMonth => 'Chaque mois';

  @override
  String get subscriptionsEveryYear => 'Chaque année';

  @override
  String subscriptionsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abonnements',
      one: '1 abonnement',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsCalendarTitle(String month) {
    return '$month, jour par jour';
  }

  @override
  String get subscriptionsCalendarLegend => 'Argent sorti';

  @override
  String get repeats => 'Répétition';

  @override
  String get skip => 'Sauter';

  @override
  String get skipHelp =>
      'Sautez des périodes pour créer un rythme bimestriel (sauter = 1) ou un autre intervalle.';

  @override
  String get endDate => 'Date de fin';

  @override
  String get endDateHelp =>
      'Facultatif. L\'abonnement devrait se terminer à cette date.';

  @override
  String get extensionDate => 'Date de renouvellement';

  @override
  String get extensionDateHelp =>
      'Facultatif. L\'abonnement doit être renouvelé (ou résilié) au plus tard à cette date.';

  @override
  String get group => 'Groupe';

  @override
  String get notesMarkdownHint => 'Ce champ accepte le Markdown.';

  @override
  String get repeatWeekly => 'Chaque semaine';

  @override
  String get repeatMonthly => 'Chaque mois';

  @override
  String get repeatQuarterly => 'Chaque trimestre';

  @override
  String get repeatHalfYear => 'Chaque semestre';

  @override
  String get repeatYearly => 'Chaque année';

  @override
  String subscriptionAmountRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get tabSubscriptions => 'Abonnements';

  @override
  String get tabRecurringTransactions => 'Transactions récurrentes';

  @override
  String get badgeSubscription => 'Abonnement';

  @override
  String get badgeRecurringTransaction => 'Transaction récurrente';

  @override
  String get subscriptionsShowLabel => 'Afficher';

  @override
  String get subscriptionsFilterSubscriptions => 'Abonnements';

  @override
  String get subscriptionsFilterRepeating => 'Transactions récurrentes';

  @override
  String subscriptionsWriteAheadFootnote(int count) {
    return 'Les transactions récurrentes sont écrites dans le registre $count jours à l\'avance. Modifiez cela dans les paramètres.';
  }

  @override
  String get subscriptionsWriteAheadOffFootnote =>
      'Les transactions récurrentes ne sont pas écrites à l\'avance. Modifiez cela dans les paramètres.';

  @override
  String get recurringTransactionPause => 'Suspendre';

  @override
  String get recurringTransactionResume => 'Reprendre';

  @override
  String get recurringTransactionPaused => 'Suspendue';

  @override
  String recurringTransactionPausedMessage(String name) {
    return 'Transaction récurrente « $name » suspendue.';
  }

  @override
  String recurringTransactionResumedMessage(String name) {
    return 'Transaction récurrente « $name » reprise.';
  }

  @override
  String get addSubscription => 'Abonnement';

  @override
  String get addRecurringTransaction => 'Récurrente';

  @override
  String get noSubscriptionsOrRecurrencesFound =>
      'Aucun abonnement ni transaction récurrente.';

  @override
  String get newRecurringTransaction => 'Nouvelle transaction récurrente';

  @override
  String get createRecurringTransaction => 'Créer la transaction récurrente';

  @override
  String get editRecurringTransaction => 'Modifier la transaction récurrente';

  @override
  String get recurringTransactionCreated => 'Transaction récurrente créée.';

  @override
  String recurringTransactionDeleted(String name) {
    return 'Transaction récurrente « $name » supprimée.';
  }

  @override
  String failedToCreateRecurringTransaction(String error) {
    return 'Impossible de créer la transaction récurrente : $error';
  }

  @override
  String failedToUpdateRecurringTransaction(String error) {
    return 'Impossible de modifier la transaction récurrente : $error';
  }

  @override
  String failedToDeleteRecurringTransaction(String error) {
    return 'Impossible de supprimer la transaction récurrente : $error';
  }

  @override
  String get deleteRecurringTransaction =>
      'Supprimer la transaction récurrente';

  @override
  String deleteRecurringTransactionConfirmBody(String name) {
    return 'Supprimer la transaction récurrente « $name » ? Vous pourrez l\'annuler depuis l\'historique.';
  }

  @override
  String get noRecurringTransactionsFound =>
      'Aucune transaction récurrente trouvée.';

  @override
  String get recurringTransactionInactive => 'Inactive';

  @override
  String get mandatoryRecurrenceFields =>
      'Informations de récurrence obligatoires';

  @override
  String get optionalRecurrenceFields =>
      'Informations de récurrence facultatives';

  @override
  String get mandatoryTransactionFields =>
      'Informations de transaction obligatoires';

  @override
  String get optionalTransactionFields =>
      'Informations de transaction facultatives';

  @override
  String get recurrenceTitle => 'Titre';

  @override
  String get firstDate => 'Première date';

  @override
  String get firstDateHelp =>
      'Indiquez la première récurrence attendue. Elle doit être dans le futur.';

  @override
  String get typeOfRepetition => 'Type de répétition';

  @override
  String get typeOfRepetitionHelp =>
      'Changez la première date pour voir d\'autres options.';

  @override
  String get weekendHandling => 'Week-end';

  @override
  String get weekendCreateAnyway => 'Créer la transaction quand même';

  @override
  String get weekendSkip => 'Ne pas créer de transaction';

  @override
  String get weekendPreviousFriday => 'Avancer au vendredi précédent';

  @override
  String get weekendNextMonday => 'Reporter au lundi suivant';

  @override
  String get weekendHelp =>
      'Que doit faire Firefly III quand la transaction récurrente tombe un samedi ou un dimanche ?';

  @override
  String get repetitionEnds => 'Fin de la répétition';

  @override
  String get repeatForever => 'Répéter indéfiniment';

  @override
  String get repeatUntilDate => 'Répéter jusqu\'à une date';

  @override
  String get repeatCount => 'Répéter un nombre fixe de fois';

  @override
  String get numberOfRepetitions => 'Nombre de répétitions';

  @override
  String get applyRules => 'Appliquer les règles';

  @override
  String get applyRulesHelp =>
      'Exécuter les règles après la création de chaque transaction.';

  @override
  String get recurrenceDescription =>
      'Description de la transaction récurrente';

  @override
  String get repeatDaily => 'Chaque jour';

  @override
  String get repeatNdom => 'Chaque mois, au énième jour de semaine';

  @override
  String recurrenceAmount(String amount) {
    return '$amount';
  }

  @override
  String get tooltipOpenSubscriptions =>
      'Ouvrir les abonnements et factures récurrentes.';

  @override
  String get subscriptionsTitleRaccoon => 'Razzias récurrentes et calendrier';

  @override
  String get newSubscriptionRaccoon => 'Nouvelle razzia récurrente';

  @override
  String get piggyBanksTitle => 'Tirelires';

  @override
  String get newPiggyBank => 'Nouvelle tirelire';

  @override
  String get createPiggyBank => 'Créer la tirelire';

  @override
  String get editPiggyBank => 'Modifier la tirelire';

  @override
  String get piggyBankCreated => 'Tirelire créée.';

  @override
  String piggyBankDeleted(String name) {
    return 'Tirelire « $name » supprimée.';
  }

  @override
  String failedToCreatePiggyBank(String error) {
    return 'Impossible de créer la tirelire : $error';
  }

  @override
  String failedToUpdatePiggyBank(String error) {
    return 'Impossible de modifier la tirelire : $error';
  }

  @override
  String failedToDeletePiggyBank(String error) {
    return 'Impossible de supprimer la tirelire : $error';
  }

  @override
  String get deletePiggyBank => 'Supprimer la tirelire';

  @override
  String deletePiggyBankConfirmBody(String name) {
    return 'Supprimer la tirelire « $name » ? Vous pourrez l\'annuler depuis l\'historique.';
  }

  @override
  String get noPiggyBanksFound => 'Aucune tirelire trouvée.';

  @override
  String get targetAmount => 'Montant visé';

  @override
  String get piggyBankCurrencyHelp =>
      'Une tirelire n\'épargne que dans une seule devise.';

  @override
  String get saveOnAccounts => 'Épargner sur le(s) compte(s)';

  @override
  String get piggyBankAccountsHelp =>
      'Seuls les comptes dans la devise choisie ci-dessus sont acceptés.';

  @override
  String get targetDate => 'Date visée';

  @override
  String get targetDateHelp =>
      'La date à laquelle vous comptez avoir fini d\'épargner.';

  @override
  String get accountGroupDefaultAssets => 'Comptes d\'actifs par défaut';

  @override
  String get accountGroupSavings => 'Comptes d\'épargne';

  @override
  String get accountGroupCash => 'Portefeuilles en espèces';

  @override
  String get accountGroupLiabilities => 'Dettes';

  @override
  String get selectAtLeastOneAccount => 'Sélectionnez au moins un compte.';

  @override
  String piggyBankProgress(String current, String target) {
    return '$current / $target';
  }

  @override
  String jarsSummary(String saved, String target, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tirelires',
      one: '1 tirelire',
    );
    return '$saved mis de côté sur $target, dans $_temp0';
  }

  @override
  String get jarFull => 'Pleine';

  @override
  String get jarAddMoney => 'Ajouter de l\'argent';

  @override
  String get jarTakeOut => 'En retirer';

  @override
  String get jarUpdated => 'Tirelire mise à jour.';

  @override
  String jarUpdateFailed(String error) {
    return 'Impossible de mettre la tirelire à jour : $error';
  }

  @override
  String jarFilledIn(String month) {
    return 'Remplie en $month';
  }

  @override
  String get jarNoPace => 'Pas encore de rythme d\'épargne';

  @override
  String get jarPace => 'Rythme';

  @override
  String get jarGoal => 'Objectif';

  @override
  String get jarSavedSoFar => 'Épargné';

  @override
  String get jarLeftToSave => 'Reste à épargner';

  @override
  String jarMonthlyAmount(String amount) {
    return '$amount par mois';
  }

  @override
  String get jarMovesTitle => 'Mouvements';

  @override
  String get jarNoMoves => 'Aucun mouvement pour le moment.';

  @override
  String get jarMoveIn => 'Dans la cagnotte';

  @override
  String get jarMoveOut => 'Retiré';

  @override
  String get jarShowTransactions => 'Voir les transactions';

  @override
  String jarHistoryUnavailable(String error) {
    return 'Impossible de charger les mouvements : $error';
  }

  @override
  String jarChartLabel(String name, String saved, String target) {
    return '$name : $saved épargnés sur $target';
  }

  @override
  String get jarClosePanel => 'Fermer';

  @override
  String jarRaccoonNote(String name, int percent, int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months mois de plus',
      one: 'Un mois de plus',
    );
    return '$name est remplie à $percent %. $_temp0 à $amount et c\'est fini.';
  }

  @override
  String get piggyBanksTitleRaccoon => 'Mini-planques';

  @override
  String get newPiggyBankRaccoon => 'Nouvelle mini-planque';

  @override
  String get newBudget => 'Nouveau budget';

  @override
  String get deleteBudget => 'Supprimer le budget';

  @override
  String deleteBudgetMessage(String name) {
    return 'Voulez-vous vraiment supprimer « $name » ?';
  }

  @override
  String budgetDeleted(String name) {
    return 'Budget « $name » supprimé.';
  }

  @override
  String get budgetSuggestionsTitle => 'À trancher';

  @override
  String get budgetSuggestionsSubtitle =>
      'Le raton a repéré ces tendances. Un geste pour agir, ou laissez-les de côté.';

  @override
  String budgetSuggestionRaiseTitle(String months, String window) {
    return 'Au-dessus de la limite $months fois sur les $window derniers mois';
  }

  @override
  String budgetSuggestionRaiseBody(String average, String limit) {
    return 'Vous dépensez en moyenne $average pour une limite de $limit. Une limite que vous tenez sert mieux qu\'une limite toujours dépassée.';
  }

  @override
  String budgetSuggestionLowerTitle(String percent, String window) {
    return 'Jamais au-delà de $percent de la limite sur les $window derniers mois';
  }

  @override
  String budgetSuggestionLowerBody(String peak, String limit, String freed) {
    return 'Le mois le plus chargé a atteint $peak pour une limite de $limit. Une limite plus basse libère $freed par mois sans grand risque.';
  }

  @override
  String budgetSuggestionAccept(String amount) {
    return 'La fixer à $amount';
  }

  @override
  String get budgetSuggestionLeave => 'Laisser';

  @override
  String failedToDeleteBudget(String error) {
    return 'Échec de la suppression : $error';
  }

  @override
  String get spent => 'Dépensé';

  @override
  String ofAmount(String amount) {
    return 'sur $amount';
  }

  @override
  String overBudget(String amount) {
    return '$amount au-dessus du budget';
  }

  @override
  String leftInBudget(String amount) {
    return '$amount restants';
  }

  @override
  String get budgetPaceAhead => 'En avance sur le rythme';

  @override
  String budgetLandsNear(String amount) {
    return 'Devrait finir vers $amount';
  }

  @override
  String budgetPerDayLeft(String amount) {
    return '$amount par jour restant';
  }

  @override
  String get budgetTodayMark => 'Où se situe aujourd’hui dans la période';

  @override
  String get budgetYearTitle => 'L’année jusqu’ici';

  @override
  String budgetYearSummary(int within, int total) {
    return 'Dans la limite $within fois sur $total cette année';
  }

  @override
  String get budgetYearLegendUnder => 'Moins de 90 %';

  @override
  String get budgetYearLegendNear => '90 à 100 %';

  @override
  String get budgetYearLegendOver => 'Au-dessus de la limite';

  @override
  String get budgetYearBudgetColumn => 'Budget';

  @override
  String get budgetYearTotalColumn => 'Année';

  @override
  String get budgetYearCurrentMonthNote =>
      'Le mois encadré n’est pas terminé, il n’est donc pas compté.';

  @override
  String budgetOverInMonths(int over, int total) {
    return 'Dépassé dans $over mois sur $total';
  }

  @override
  String get budgetNeverOverThisYear => 'Jamais dépassé cette année';

  @override
  String get budgetOverThisYear => 'Dépassé cette année';

  @override
  String budgetMonthAverage(String amount) {
    return 'Moyenne de $amount par mois';
  }

  @override
  String get budgetMonthPickHint =>
      'Choisissez un mois pour voir ses transactions.';

  @override
  String get budgetMonthBackToPeriod => 'Revenir à la période';

  @override
  String get budgetMonthBarsTitle => 'Chaque mois de l’année, face à la limite';

  @override
  String get budgetMonthBarsLimitNote =>
      'Le trait sur chaque barre est la limite du mois.';

  @override
  String budgetMonthBarTooltip(String month, String spent, String limit) {
    return '$month : $spent sur $limit';
  }

  @override
  String budgetYearCellLabel(String name, String month, int percent) {
    return '$name, $month : $percent % utilisé';
  }

  @override
  String budgetSummaryTitle(String period) {
    return 'Utilisé jusqu’ici, $period';
  }

  @override
  String budgetSummaryUsed(String spent, String limit) {
    return '$spent sur $limit';
  }

  @override
  String budgetSummaryPerDay(String amount) {
    return 'Il vous reste $amount par jour à dépenser sur tous les budgets';
  }

  @override
  String budgetPerPeriod(String amount, String period) {
    return '$amount par $period';
  }

  @override
  String budgetLimitForPeriod(String amount, String period) {
    return '$amount pour $period';
  }

  @override
  String get budgetCadenceDaily => 'jour';

  @override
  String get budgetCadenceWeekly => 'semaine';

  @override
  String get budgetCadenceMonthly => 'mois';

  @override
  String get budgetCadenceQuarterly => 'trimestre';

  @override
  String get budgetCadenceHalfYear => 'semestre';

  @override
  String get budgetCadenceYearly => 'an';

  @override
  String get budgetAmount => 'Montant du budget';

  @override
  String get editBudget => 'Modifier le budget';

  @override
  String get createBudget => 'Créer un budget';

  @override
  String get createPayee => 'Créer un bénéficiaire';

  @override
  String get createCategory => 'Créer une catégorie';

  @override
  String get budgetLimit => 'Limite du budget';

  @override
  String get autoBudget => 'Montant auto-budget';

  @override
  String get budgetAmountMode => 'Type de limite';

  @override
  String get budgetAmountModeAuto => 'Période récurrente';

  @override
  String get budgetAmountModeDateRange => 'Plage de dates fixe';

  @override
  String get budgetAmountModeNone => 'Sans montant';

  @override
  String get budgetRepeatPeriod => 'Répétition';

  @override
  String get budgetAutoType => 'Comportement auto-budget';

  @override
  String get budgetAutoTypeReset => 'Réinitialiser chaque période';

  @override
  String get budgetAutoTypeRollover => 'Reporter le non utilisé';

  @override
  String get budgetAutoTypeAdjusted => 'Ajuster selon les dépenses';

  @override
  String get budgetAutoTypeNone => 'Aucun';

  @override
  String get budgetActive => 'Actif';

  @override
  String get budgetPeriodDaily => 'Quotidien';

  @override
  String get budgetPeriodWeekly => 'Hebdomadaire';

  @override
  String get budgetPeriodMonthly => 'Mensuel';

  @override
  String get budgetPeriodQuarterly => 'Trimestriel';

  @override
  String get budgetPeriodHalfYear => 'Semestriel';

  @override
  String get budgetPeriodYearly => 'Annuel';

  @override
  String get tooltipBudgetAmountMode =>
      'Auto-budget récurrent, plage de dates fixe ou sans limite';

  @override
  String get tooltipBudgetRepeatPeriod => 'Fréquence du budget (ex. mensuel)';

  @override
  String get tooltipBudgetAutoType => 'Comportement au début de chaque période';

  @override
  String get tooltipBudgetStartDate => 'Premier jour de la limite';

  @override
  String get tooltipBudgetEndDate => 'Dernier jour de la limite';

  @override
  String get tooltipBudgetActive =>
      'Les budgets inactifs sont masqués par défaut dans Firefly';

  @override
  String get tooltipBudgetNotes => 'Notes optionnelles du budget';

  @override
  String get tooltipBudgetCurrency => 'Devise du montant du budget';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get overview => 'Aperçu';

  @override
  String get allTypes => 'Tous les types';

  @override
  String get expensesFilter => 'Dépenses';

  @override
  String get transfers => 'Virements';

  @override
  String get expensePeriodAll => 'Tout';

  @override
  String get dashboardPeriodThisWeek => 'Cette semaine';

  @override
  String get dashboardPeriodLastWeek => 'Semaine dernière';

  @override
  String get dashboardPeriodThisMonth => 'Ce mois';

  @override
  String get dashboardPeriodLastMonth => 'Mois dernier';

  @override
  String get dashboardPeriodThisQuarter => 'Ce trimestre';

  @override
  String get dashboardPeriodLastQuarter => 'Trimestre dernier';

  @override
  String get dashboardPeriodThisYear => 'Cette année';

  @override
  String get dashboardPeriodLastYear => 'Année dernière';

  @override
  String get dashboardPeriodLast2Years => '2 dernières années';

  @override
  String get dashboardPeriodLast5Years => '5 dernières années';

  @override
  String get dashboardPeriodLast10Years => '10 dernières années';

  @override
  String get dashboardPeriodAll => 'Tout';

  @override
  String get periodPrevious => 'Période précédente';

  @override
  String get periodNext => 'Période suivante';

  @override
  String get periodChoose => 'Choisir la période';

  @override
  String get periodLengthWeek => 'Semaine';

  @override
  String get periodLengthMonth => 'Mois';

  @override
  String get periodLengthQuarter => 'Trimestre';

  @override
  String get periodLengthYear => 'Année';

  @override
  String periodWeekLabel(int week, int year) {
    return 'Semaine $week, $year';
  }

  @override
  String get deltaComparisonPreviousWeek => 'semaine précédente';

  @override
  String get deltaComparisonPreviousMonth => 'mois précédent';

  @override
  String get deltaComparisonPreviousQuarter => 'trimestre précédent';

  @override
  String get deltaComparisonPreviousYear => 'année précédente';

  @override
  String get deltaComparisonPrevious2Years => '2 années précédentes';

  @override
  String get deltaComparisonPrevious5Years => '5 années précédentes';

  @override
  String get deltaComparisonPrevious10Years => '10 années précédentes';

  @override
  String get deltaComparisonCustomPeriod => 'période précédente';

  @override
  String noChangeVsComparisonPeriod(String period) {
    return 'Aucun changement vs $period';
  }

  @override
  String newActivityVsComparisonPeriod(String period) {
    return 'Nouvelle activité vs $period';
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
  String get projectedBalance => 'Solde projeté';

  @override
  String get visualization => 'Visualisation';

  @override
  String get parameters => 'Paramètres';

  @override
  String predictedBalances(String period) {
    return 'Soldes prévus · $period';
  }

  @override
  String get noAccountsLoaded => 'Aucun compte chargé';

  @override
  String get scenarioSummary => 'Résumé du scénario';

  @override
  String nowAmount(String amount) {
    return 'maintenant $amount';
  }

  @override
  String get worstCase => 'Pire cas';

  @override
  String get expected => 'Attendu';

  @override
  String get bestCase => 'Meilleur cas';

  @override
  String get moveSliderToSeeImpact => 'Déplacez le curseur pour voir l\'impact';

  @override
  String whatIfImpact(String amount, String period) {
    return '+$amount sur $period';
  }

  @override
  String get projectionPeriod3Months => '3 mois';

  @override
  String get projectionPeriod6Months => '6 mois';

  @override
  String get projectionPeriod1Year => '1 an';

  @override
  String get projectionPeriod3Years => '3 ans';

  @override
  String get projectionTypeSavings => 'Taux d\'épargne';

  @override
  String get projectionTypeCompound => 'Croissance composée';

  @override
  String get projectionTypePortfolio => 'Portefeuille (volatile)';

  @override
  String get projectionTypeCashflow => 'Flux de trésorerie';

  @override
  String get projectionTypeSavingsDesc =>
      'Projection linéaire à partir de votre épargne nette historique';

  @override
  String get projectionTypeCompoundDesc =>
      'Le solde croît avec les intérêts composés et les contributions';

  @override
  String get projectionTypePortfolioDesc =>
      'Rendement attendu avec bandes pire/meilleur selon la volatilité';

  @override
  String get projectionTypeCashflowDesc =>
      'Revenus moins dépenses avec ajustements discrétionnaires';

  @override
  String get chartStyleFan => 'Graphique en éventail';

  @override
  String get chartStyleLines => 'Trois lignes';

  @override
  String get chartStyleScenarios => 'Cartes de scénarios';

  @override
  String get whatIfSpending => 'Dépenses hypothétiques';

  @override
  String get annualReturn => 'Rendement annuel';

  @override
  String get volatility => 'Volatilité';

  @override
  String projectionAlertLiability(String name, String balance) {
    return 'Dans le pire des cas, $name pourrait atteindre $balance plus tôt que prévu.';
  }

  @override
  String get projectionAlertBelowZero =>
      'La projection pessimiste passe sous zéro sur la période sélectionnée.';

  @override
  String get projectionAlertActionLiability =>
      'Envisagez de transférer des fonds depuis un compte épargne.';

  @override
  String get projectionAlertActionSpending =>
      'Révisez les dépenses discrétionnaires ou augmentez l\'épargne.';

  @override
  String get confirmTypeWord => 'Tapez ';

  @override
  String get confirmToConfirm => ' pour confirmer :';

  @override
  String get confirmHint => 'Tapez le mot ci-dessus…';

  @override
  String currencyPair(String name, String symbol) {
    return '$name ($symbol)';
  }

  @override
  String budgetSpentFraction(String spent, String total) {
    return '$spent / $total';
  }

  @override
  String get editAccount => 'Modifier le compte';

  @override
  String get editAction => 'Modifier';

  @override
  String get filterAllShort => 'Tous';

  @override
  String get filterAssetsShort => 'Actifs';

  @override
  String get filterLiabilitiesShort => 'Passifs';

  @override
  String get showInactiveAccounts => 'Afficher les comptes inactifs';

  @override
  String get showInactiveAccountsShort => 'Inactifs';

  @override
  String get accountInactive => 'Inactif';

  @override
  String get unknown => 'Inconnu';

  @override
  String showingTransactionsOfTotal(int loaded, int total) {
    return 'Affichage de $loaded sur $total transactions';
  }

  @override
  String transactionsCount(int count) {
    return '$count transactions';
  }

  @override
  String get oneTransaction => '1 transaction';

  @override
  String deleteBudgetConfirmBody(String name) {
    return 'Voulez-vous vraiment supprimer le budget « $name » ? Vous pourrez l\'annuler depuis l\'historique.';
  }

  @override
  String get scrollForMore => 'Faites défiler pour en voir plus…';

  @override
  String get noTransactionsMatchFilters =>
      'Aucune transaction ne correspond aux filtres actuels.';

  @override
  String get category => 'Catégorie';

  @override
  String get totalSpentPeriod => 'Total dépensé sur la période';

  @override
  String get totalIncomePeriod => 'Total des revenus sur la période';

  @override
  String get totalTransferredPeriod => 'Total transféré sur la période';

  @override
  String get totalPeriod => 'Total sur la période';

  @override
  String get volatilityUncertainty => 'Volatilité / incertitude';

  @override
  String get editTransaction => 'Modifier la transaction';

  @override
  String get newDeposit => 'Créer un dépôt';

  @override
  String get editDeposit => 'Modifier le dépôt';

  @override
  String get newWithdrawal => 'Créer un retrait';

  @override
  String get editWithdrawal => 'Modifier le retrait';

  @override
  String get newTransfer => 'Créer un virement';

  @override
  String get editTransfer => 'Modifier le virement';

  @override
  String get revenueAccount => 'Compte de revenus';

  @override
  String get assetAccount => 'Compte d\'actif';

  @override
  String get expenseAccount => 'Compte de dépenses';

  @override
  String get expenseLabel => 'Dépense';

  @override
  String get tallyIntoJars => 'Dans les tirelires';

  @override
  String tallyPaymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements',
      one: '1 paiement',
    );
    return '$_temp0';
  }

  @override
  String tallyJarMoveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mouvements',
      one: '1 mouvement',
    );
    return '$_temp0';
  }

  @override
  String get transactionTypeDeposit => 'Dépôt';

  @override
  String get transactionTypeWithdrawal => 'Retrait';

  @override
  String get transactionTypeTransfer => 'Virement';

  @override
  String get dataAndLoading => 'Données et chargement';

  @override
  String get transactionPageSize => 'Transactions par page';

  @override
  String get transactionPageSizeDescription =>
      'Nombre de transactions chargées à chaque défilement. S\'applique à la liste des transactions.';

  @override
  String transactionPageSizeValue(int count) {
    return '$count par page';
  }

  @override
  String get customDateRange => 'Plage personnalisée';

  @override
  String get pickDates => 'Choisir des dates';

  @override
  String get budgetStatusOnTrack => 'Dans les clous';

  @override
  String get budgetStatusOver => 'Budget dépassé';

  @override
  String whatIfCutSpending(int percent) {
    return 'Et si je réduisais les dépenses discrétionnaires de $percent % ?';
  }

  @override
  String get usesAveragePatterns =>
      'Utilise vos revenus et dépenses moyens issus des transactions.';

  @override
  String get historicalNetSavingsNote =>
      'Basé sur l\'épargne nette historique. Ajustez l\'incertitude pour élargir ou réduire la bande.';

  @override
  String get accountFilterLabel => 'Compte';

  @override
  String get noTransactionsForBudget => 'Aucune transaction pour ce budget.';

  @override
  String get noTransactionsForAccount => 'Aucune transaction pour ce compte.';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String deletePayeeConfirmBody(String name) {
    return 'Supprimer le bénéficiaire « $name » ? Firefly III supprime aussi toutes les transactions avec ce bénéficiaire, ainsi que les transactions récurrentes qui l\'utilisent. Vous pourrez l\'annuler depuis l\'historique.';
  }

  @override
  String deleteAccountConfirmBody(String name) {
    return 'Supprimer le compte « $name » ? Firefly III supprime aussi toutes les transactions vers ou depuis ce compte, ainsi que les transactions récurrentes qui l\'utilisent. Vous pourrez l\'annuler depuis l\'historique.';
  }

  @override
  String accountDeleted(String name) {
    return 'Compte « $name » supprimé.';
  }

  @override
  String failedToDeleteAccount(String error) {
    return 'Échec de la suppression du compte : $error';
  }

  @override
  String get budgetNameHint => 'Nom du budget';

  @override
  String budgetAmountWithSymbol(String symbol) {
    return 'Montant du budget ($symbol)';
  }

  @override
  String get chartLegendActual => 'Réel';

  @override
  String get chartLegendWorst => 'Pire';

  @override
  String get chartLegendBest => 'Meilleur';

  @override
  String get chartLegendWorstBest => 'Pire ↔ Meilleur';

  @override
  String get today => 'aujourd\'hui';

  @override
  String get mcpServer => 'Serveur MCP';

  @override
  String mcpStatusFailed(String error) {
    return 'Échec : $error';
  }

  @override
  String mcpStatusRunning(int port) {
    return 'En cours sur le port $port';
  }

  @override
  String get mcpStatusStarting => 'Démarrage…';

  @override
  String get mcpStatusNoKeys =>
      'Aucune clé d\'agent pour l\'instant, le serveur est inactif';

  @override
  String get mcpAgentKeys => 'Clés d\'agent';

  @override
  String get mcpAgentKeysHint =>
      'Les agents s\'authentifient avec une clé FireRaccoon, pas avec votre jeton Firefly III. Chaque clé agit au nom de la personne qui l\'a créée.';

  @override
  String get mcpNoAgentKeys => 'Aucune clé d\'agent';

  @override
  String get mcpCreateKey => 'Créer une clé';

  @override
  String get mcpKeyLabel => 'Libellé';

  @override
  String get mcpKeyLabelHint => 'Claude Desktop';

  @override
  String get mcpKeyIssuedTitle => 'Copiez votre clé d\'agent';

  @override
  String get mcpForgetKey => 'Oublier cette clé';

  @override
  String get mcpPickKeyTitle => 'Quelle clé utiliser ?';

  @override
  String get mcpWithoutKey => 'Sans clé';

  @override
  String get mcpShowKey => 'Afficher la clé';

  @override
  String get mcpKeyNotRecoverable =>
      'Cette clé a été créée avant que les clés puissent être relues. Révoquez-la et créez-en une nouvelle.';

  @override
  String get mcpKeyIssuedBody =>
      'Collez ceci dans votre client MCP comme initialize.params.apiKey, ou définissez FIRERACCOON_API_KEY. Vous pourrez la rouvrir plus tard depuis cette liste.';

  @override
  String get mcpCopyKey => 'Copier';

  @override
  String get mcpKeyCopied => 'Clé d\'agent copiée';

  @override
  String get mcpRevokeKey => 'Révoquer';

  @override
  String get mcpRevokeKeyTitle => 'Révoquer la clé d\'agent ?';

  @override
  String mcpRevokeKeyBody(String label) {
    return '$label cesse de fonctionner immédiatement et ses connexions ouvertes sont coupées.';
  }

  @override
  String mcpKeyCreatedAt(String date) {
    return 'Créée le $date';
  }

  @override
  String mcpKeyRevokedAt(String date) {
    return 'Révoquée le $date';
  }

  @override
  String get mcpServerCredentials => 'Identifiants du serveur MCP';

  @override
  String get mcpAddress => 'Adresse';

  @override
  String get mcpNotRunning => 'Arrêté';

  @override
  String get mcpAuthParameter => 'Paramètre d\'authentification';

  @override
  String get mcpTransportLabel => 'Transport';

  @override
  String get mcpTransportTcp => 'TCP (localhost uniquement)';

  @override
  String get mcpCopyConnection => 'Copier les détails de connexion';

  @override
  String get mcpConnectionCopied => 'Détails de connexion copiés';

  @override
  String mcpKeyLastUsedAt(String date) {
    return 'Dernière utilisation le $date';
  }

  @override
  String get mcpKeyNeverUsed => 'Jamais utilisée';

  @override
  String mcpKeyOwner(String name, String role) {
    return 'Agit comme $name ($role)';
  }

  @override
  String get transactionDate => 'Date';

  @override
  String get moreOptions => 'Plus';

  @override
  String get foreignAmountLabel => 'Montant en devise étrangère';

  @override
  String get budgetLabel => 'Budget';

  @override
  String addedAt(String time) {
    return 'Ajouté $time';
  }

  @override
  String budgetLeftHelper(String budget, String amount) {
    return '$budget, reste $amount';
  }

  @override
  String budgetOverHelper(String budget, String amount) {
    return '$budget, dépassé de $amount';
  }

  @override
  String budgetLeftHint(String budget, String amount, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'Il reste $amount sur $budget pour $_temp0. Soit environ $perDay par jour.';
  }

  @override
  String get piggyBank => 'Tirelire';

  @override
  String get noPiggyBank => '(aucune tirelire)';

  @override
  String get tags => 'Étiquettes';

  @override
  String get addTag => 'Ajouter un tag';

  @override
  String get subscription => 'Abonnement';

  @override
  String get interestDate => 'Date de valeur';

  @override
  String get attachments => 'Pièces jointes';

  @override
  String get notes => 'Notes';

  @override
  String get none => '(aucun)';

  @override
  String get attachmentsNotSupported =>
      'L\'application ne permet pas encore d\'ajouter des pièces jointes.';

  @override
  String get deleteTransaction => 'Supprimer la transaction';

  @override
  String deleteTransactionConfirmBody(String description) {
    return 'Supprimer « $description » ? Vous pourrez l\'annuler depuis l\'historique.';
  }

  @override
  String get transactionDeleted => 'Transaction supprimée.';

  @override
  String failedToDeleteTransaction(String error) {
    return 'Impossible de supprimer la transaction : $error';
  }

  @override
  String get transactionSaved => 'Transaction enregistrée.';

  @override
  String savedButLeftUnreconciled(String error) {
    return 'Enregistrée, mais le rapprochement n\'a pas pu être rétabli : $error. Cochez rapprochée et enregistrez pour terminer.';
  }

  @override
  String failedToSaveTransaction(String error) {
    return 'Impossible d\'enregistrer la transaction : $error';
  }

  @override
  String get transactionDuplicated => 'Transaction dupliquée.';

  @override
  String failedToDuplicateTransaction(String error) {
    return 'Impossible de dupliquer la transaction : $error';
  }

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get newTransaction => 'Nouvelle transaction';

  @override
  String get transactionCreated => 'Transaction créée.';

  @override
  String failedToCreateTransaction(String error) {
    return 'Impossible de créer la transaction : $error';
  }

  @override
  String get transactionFormIncomplete =>
      'Renseignez la description, le montant et les deux comptes.';

  @override
  String get transactionInformation => 'Informations sur la transaction';

  @override
  String get addAnotherSplit => 'Ajouter une ventilation';

  @override
  String splitLabel(int number) {
    return 'Ventilation $number';
  }

  @override
  String get removeSplit => 'Retirer la ventilation';

  @override
  String splitCount(int count) {
    return '$count ventilations';
  }

  @override
  String splitCategoriesCount(int count) {
    return '$count catégories';
  }

  @override
  String get splitMainAmount => 'Montant total';

  @override
  String get tooltipSplitMainAmount =>
      'Total de la transaction. Les montants des lignes doivent correspondre avant l\'enregistrement.';

  @override
  String splitTotalLabel(String amount) {
    return 'Total ventilé : $amount';
  }

  @override
  String splitRemainder(String amount) {
    return 'Reste : $amount';
  }

  @override
  String splitsTotalMismatch(String expected) {
    return 'Le total des ventilations doit être de $expected.';
  }

  @override
  String get splitOptionalFields => 'Champs facultatifs';

  @override
  String get foreignCurrency => 'Devise étrangère';

  @override
  String get noSubscriptionsHint =>
      'Vous n\'avez pas encore d\'abonnement. Créez-en sur la page Abonnements pour y lier vos dépenses récurrentes.';

  @override
  String get newTransferAction => 'Nouveau virement';

  @override
  String get liabilitiesTitle => 'Dettes';

  @override
  String get newIncome => 'Nouveau revenu';

  @override
  String get newIncomeRaccoon => 'Nouveau larcin';

  @override
  String get create => 'Créer';

  @override
  String get accountCreated => 'Compte créé.';

  @override
  String get liabilityCreated => 'Dette créée.';

  @override
  String get budgetCreated => 'Budget créé.';

  @override
  String failedToCreateAccount(String error) {
    return 'Impossible de créer le compte : $error';
  }

  @override
  String failedToCreateBudget(String error) {
    return 'Impossible de créer le budget : $error';
  }

  @override
  String get noLiabilitiesFound => 'Aucune dette trouvée.';

  @override
  String get liabilityOwe => 'Vous devez';

  @override
  String get liabilityPaidBack => 'Déjà remboursé';

  @override
  String get liabilityLimit => 'Plafond';

  @override
  String liabilityPaidInFullStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Intégralement payé $count mois de suite',
      one: 'Intégralement payé 1 mois de suite',
    );
    return '$_temp0';
  }

  @override
  String liabilityPaidBackOf(String percent, String total) {
    return '$percent % de $total remboursés';
  }

  @override
  String liabilityInterestAbout(String rate) {
    return 'Environ $rate d\'intérêts';
  }

  @override
  String get liabilityExtraTitle => 'Payer un peu plus chaque mois';

  @override
  String liabilityBaselineNote(String amount) {
    return 'Calculé à $amount par mois sur dix ans';
  }

  @override
  String get liabilityPaidOff => 'Remboursé en';

  @override
  String get liabilityInterestLeft => 'Intérêts restant à payer';

  @override
  String get liabilitySoonerBy => 'Plus tôt de';

  @override
  String get liabilityNeverPaidOff => 'Pas à ce rythme';

  @override
  String liabilityYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String liabilityMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String get liabilityYearByYear => 'Ce qui reste, année par année';

  @override
  String get liabilityNoRate =>
      'Ajoutez un taux d\'intérêt pour voir un plan de remboursement.';

  @override
  String get liabilityType => 'Type de dette';

  @override
  String get liabilityTypeDebt => 'Dette';

  @override
  String get liabilityTypeLoan => 'Prêt';

  @override
  String get liabilityTypeMortgage => 'Prêt immobilier';

  @override
  String get liabilityDirection => 'Sens de la dette';

  @override
  String get liabilityDirectionOwe => 'Je dois cette somme à quelqu\'un';

  @override
  String get liabilityDirectionOwed => 'Quelqu\'un me doit cette somme';

  @override
  String get amountOwed => 'Montant dû';

  @override
  String get debtStartDate => 'Date de début de la dette';

  @override
  String get interestRate => 'Intérêts';

  @override
  String get interestPeriod => 'Période d\'intérêt';

  @override
  String get interestPeriodDaily => 'Par jour';

  @override
  String get includeInNetWorth => 'Inclure dans la valeur nette';

  @override
  String get accountNumber => 'Numéro de compte';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get liabilityCurrencyHelp =>
      'Devise par défaut de ce compte de dette.';

  @override
  String get interestPeriodHelp =>
      'À titre indicatif : Firefly III ne calcule pas les intérêts automatiquement.';

  @override
  String failedToCreateLiability(String error) {
    return 'Impossible de créer la dette : $error';
  }

  @override
  String get navLiabilitiesRaccoon => 'Dettes';

  @override
  String get newTransferActionRaccoon => 'Nouveau déplacement de butin';

  @override
  String get liabilitiesTitleRaccoon => 'Dettes à rembourser';

  @override
  String tooltipOpenSection(String section) {
    return 'Ouvrir $section.';
  }

  @override
  String get tooltipOpenDashboard =>
      'Ouvrir le tableau de bord et les indicateurs clés.';

  @override
  String get tooltipOpenAccounts => 'Ouvrir vos comptes et soldes.';

  @override
  String get tooltipOpenTransactions =>
      'Ouvrir toutes les transactions et filtres.';

  @override
  String get tooltipOpenBudgets =>
      'Ouvrir vos budgets et la progression des dépenses.';

  @override
  String get tooltipOpenPiggyBanks =>
      'Ouvrir vos objectifs d\'épargne et tirelires.';

  @override
  String get tooltipOpenExpenses => 'Ouvrir les analyses des dépenses.';

  @override
  String get tooltipOpenIncome => 'Ouvrir les analyses des revenus.';

  @override
  String get tooltipOpenTransfers =>
      'Ouvrir l\'historique et les analyses des virements.';

  @override
  String get tooltipOpenLiabilities => 'Ouvrir la vue des dettes et passifs.';

  @override
  String get tooltipOpenProjection => 'Ouvrir les scénarios et prévisions.';

  @override
  String get tooltipOpenPrognosis =>
      'Ouvrir le pronostic de solde en fin de mois.';

  @override
  String get projectionTabLongTerm => 'Prévisions à long terme';

  @override
  String get tooltipOpenSettings =>
      'Ouvrir les paramètres et la connexion Firefly.';

  @override
  String get tooltipToggleSidebar => 'Déplier ou replier la barre latérale.';

  @override
  String get tooltipSearchTransactions =>
      'Rechercher du texte dans la page actuelle.';

  @override
  String get tooltipToggleViewMode => 'Basculer entre vue liste et grille.';

  @override
  String get refreshFromFirefly => 'Actualiser';

  @override
  String get tooltipRefreshFromFirefly =>
      'Recharger les données depuis Firefly III';

  @override
  String get viewModeCards => 'Cartes';

  @override
  String get viewModeRows => 'Lignes';

  @override
  String get viewModeTightRows => 'Lignes compactes';

  @override
  String get columnSelection => 'Sélectionner les colonnes';

  @override
  String get columnDate => 'Date';

  @override
  String get columnAccount => 'Compte';

  @override
  String get columnType => 'Type';

  @override
  String get columnPayee => 'Bénéficiaire';

  @override
  String get columnDescription => 'Commentaire';

  @override
  String get columnCategory => 'Catégorie';

  @override
  String get columnBudget => 'Budget';

  @override
  String get columnAmount => 'Montant';

  @override
  String get columnReconciled => 'Rapproché';

  @override
  String get columnBalance => 'Solde';

  @override
  String get tooltipTransactionType => 'Choisir le type de transaction.';

  @override
  String get tooltipFieldDescription =>
      'Ce qui s\'est passé dans cette transaction.';

  @override
  String get tooltipFieldSourceAccount => 'Compte d\'où vient l\'argent.';

  @override
  String get tooltipFieldDestinationAccount => 'Compte où va l\'argent.';

  @override
  String get tooltipSwapTransferAccounts => 'Échanger les deux comptes.';

  @override
  String get tooltipTurnDirectionRound =>
      'Inverser le sens : l\'argent va dans l\'autre sens.';

  @override
  String get disconnectConfirmTitle => 'Déconnecter Firefly III';

  @override
  String get connectionFailedNotFirefly =>
      'Cette adresse a répondu, mais pas avec l\'API Firefly III. Vérifiez l\'URL du serveur : une adresse d\'interface, ou une page de connexion, répond à tous les chemins par une page web.';

  @override
  String get connectionFailedUnauthorized =>
      'Le serveur a répondu et a refusé le jeton. Vérifiez le jeton d’accès personnel.';

  @override
  String get connectionFailedUnreachable =>
      'Impossible de joindre ce serveur. Vérifiez l\'adresse et qu\'il fonctionne.';

  @override
  String connectionFailedServer(String status) {
    return 'Le serveur a répondu par une erreur (HTTP $status). Consultez ses journaux, puis réessayez.';
  }

  @override
  String get connectionFailedInsecure =>
      'C\'est une adresse http:// non sécurisée. Activez Autoriser les connexions HTTP si c\'est voulu.';

  @override
  String get disconnectConfirmMessage =>
      'Cela supprime l\'URL du serveur et le jeton d\'accès personnel du porte-clés de cet appareil. Vous devrez les saisir à nouveau pour vous reconnecter.';

  @override
  String get tooltipFieldDate => 'Date et heure de la transaction.';

  @override
  String get tooltipFieldAmount => 'Montant principal dans la devise choisie.';

  @override
  String get tooltipFieldForeignAmount =>
      'Montant facultatif dans une autre devise.';

  @override
  String get tooltipFieldForeignCurrency =>
      'Devise utilisée pour le montant étranger.';

  @override
  String get tooltipFieldBudget => 'Associer cette ligne à un budget.';

  @override
  String get tooltipFieldCategory => 'Catégorie pour rapports et filtres.';

  @override
  String get tooltipFieldPiggyBank => 'Associer cette ligne à une tirelire.';

  @override
  String get tooltipFieldTags =>
      'Tags pour filtrer vite. Entrée en ajoute un, la croix l\'enlève.';

  @override
  String get tooltipFieldSubscription =>
      'Associer cette ligne à un abonnement.';

  @override
  String get tooltipFieldInterestDate =>
      'Date d\'intérêt ou de comptabilisation facultative.';

  @override
  String get tooltipFieldAttachments =>
      'Pièces jointes visibles mais envoi non pris en charge.';

  @override
  String get tooltipFieldNotes => 'Détails supplémentaires pour plus tard.';

  @override
  String get tooltipAddSplit => 'Ajouter une autre ligne à la transaction.';

  @override
  String get tooltipRemoveSplit => 'Supprimer cette ligne de ventilation.';

  @override
  String get tooltipCancelTransaction => 'Annuler les modifications et fermer.';

  @override
  String get tooltipSaveTransaction => 'Enregistrer cette transaction.';

  @override
  String get tooltipCancel =>
      'Annuler les modifications et fermer sans enregistrer.';

  @override
  String get tooltipSave => 'Enregistrer vos modifications.';

  @override
  String get tooltipCreate => 'Créer le nouvel élément.';

  @override
  String get tooltipConfirmDelete => 'Supprimer définitivement cet élément.';

  @override
  String get tooltipConfirmChallenge =>
      'Saisissez le mot demandé pour confirmer la suppression.';

  @override
  String get tooltipExpandDetails => 'Afficher plus de détails.';

  @override
  String get tooltipCollapseDetails => 'Masquer les détails supplémentaires.';

  @override
  String get tooltipClearDate => 'Supprimer la date sélectionnée.';

  @override
  String get tooltipAccountName => 'Nom affiché dans les listes et rapports.';

  @override
  String get tooltipAccountCurrentBalance =>
      'Solde actuel dans Firefly à ce jour.';

  @override
  String get tooltipAccountEndOfMonthBalance =>
      'Solde prévu à la date sélectionnée, y compris les transactions planifiées, les récurrences et les factures.';

  @override
  String get tooltipBalanceDatePick => 'Afficher les soldes à une autre date';

  @override
  String get tooltipBalanceDateReset => 'Revenir à la fin du mois';

  @override
  String get tooltipBalanceBeyondForecast =>
      'La prévision ne va pas aussi loin, il s\'agit donc du dernier montant projeté.';

  @override
  String get tooltipRecordedBalance =>
      'Solde enregistré dans le grand livre jusqu\'à cette date, y compris les transactions déjà datées à l\'avance.';

  @override
  String get tooltipBudgetName => 'Nom de ce budget de dépenses.';

  @override
  String get tooltipBudgetAmount =>
      'Montant limite pour cette période de budget.';

  @override
  String get tooltipSubscriptionName =>
      'Nom de la facture ou abonnement récurrent.';

  @override
  String get tooltipSubscriptionCurrency =>
      'Devise utilisée pour les montants prévus.';

  @override
  String get tooltipSubscriptionAmountMin =>
      'Montant minimum prévu par période.';

  @override
  String get tooltipSubscriptionAmountMax =>
      'Montant maximum prévu par période.';

  @override
  String get tooltipSubscriptionStartDate =>
      'Date de début ou de première saisie de l\'abonnement.';

  @override
  String get tooltipSubscriptionRepeats =>
      'Fréquence de répétition de cet abonnement.';

  @override
  String get tooltipSubscriptionSkip =>
      'Ignorer les N prochaines occurrences avant facturation.';

  @override
  String get tooltipSubscriptionEndDate =>
      'Date facultative de fin de l\'abonnement.';

  @override
  String get tooltipSubscriptionExtensionDate =>
      'Date facultative de prolongation ou pause.';

  @override
  String get tooltipSubscriptionGroup =>
      'Libellé de groupe facultatif pour organiser les abonnements.';

  @override
  String get tooltipSubscriptionActive =>
      'Indique si cet abonnement est actuellement actif.';

  @override
  String get tooltipPiggyBankName => 'Nom de cet objectif d\'épargne.';

  @override
  String get tooltipPiggyBankTargetAmount =>
      'Montant total que vous souhaitez épargner.';

  @override
  String get tooltipPiggyBankCurrency =>
      'Devise de l\'objectif et de l\'épargne suivie.';

  @override
  String get tooltipPiggyBankAccounts =>
      'Comptes dont les soldes comptent pour cet objectif.';

  @override
  String tooltipPiggyBankAccount(String name) {
    return 'Inclure $name dans cette tirelire.';
  }

  @override
  String get tooltipPiggyBankStartDate =>
      'Date de début du suivi de cet objectif.';

  @override
  String get tooltipPiggyBankTargetDate =>
      'Échéance facultative pour atteindre l\'objectif.';

  @override
  String get tooltipPiggyBankGroup =>
      'Libellé de groupe facultatif pour organiser les tirelires.';

  @override
  String get tooltipThemeLight => 'Utiliser le thème clair.';

  @override
  String get tooltipThemeDark => 'Utiliser le thème sombre.';

  @override
  String get tooltipThemePaletteClassic =>
      'Palette classique inspirée de Firefly.';

  @override
  String get tooltipThemePaletteSpectrum =>
      'Palette multicolore vive pour les catégories.';

  @override
  String get tooltipThemePaletteRaccoon =>
      'Palette ludique sur le thème du raton laveur.';

  @override
  String get tooltipThemeAccent =>
      'Couleur d\'accent pour boutons, liens et surbrillances.';

  @override
  String tooltipThemeAccentOption(String name) {
    return 'Utiliser $name comme couleur d\'accent.';
  }

  @override
  String get tooltipThemeDone => 'Fermer et conserver le thème sélectionné.';

  @override
  String get repeatIntervalLabel => 'Intervalle';

  @override
  String get repeatIntervalHelp =>
      'Fréquence de répétition, p. ex. tous les 3 mois.';

  @override
  String repeatEveryNDays(int count) {
    return 'Tous les $count jours';
  }

  @override
  String repeatEveryNWeeks(int count) {
    return 'Toutes les $count semaines';
  }

  @override
  String repeatEveryNMonths(int count) {
    return 'Tous les $count mois';
  }

  @override
  String repeatEveryNYears(int count) {
    return 'Tous les $count ans';
  }

  @override
  String get writeAheadDays =>
      'Écrire les transactions récurrentes à l\'avance';

  @override
  String get writeAheadDaysDescription =>
      'Créer les transactions récurrentes à venir avec cette avance.';

  @override
  String get writeAheadOff => 'Désactivé';

  @override
  String writeAheadNDays(int count) {
    return '$count jours';
  }

  @override
  String get plannedLabel => 'Prévu';

  @override
  String get navHistory => 'Historique';

  @override
  String get navHistoryRaccoon => 'Replay de coups';

  @override
  String get tooltipOpenHistory =>
      'Ouvrir l\'historique d\'annulation/rétablissement.';

  @override
  String get tooltipUndo => 'Annuler la dernière action.';

  @override
  String get tooltipRedo => 'Rétablir la dernière action annulée.';

  @override
  String get undo => 'Annuler';

  @override
  String get redo => 'Rétablir';

  @override
  String get clear => 'Effacer';

  @override
  String get advanced => 'Avancé';

  @override
  String get undoHistorySize => 'Taille de l\'historique Annuler/Rétablir';

  @override
  String undoHistoryStoredEntries(int count, int limit) {
    return 'Entrées enregistrées : $count / $limit';
  }

  @override
  String get openHistoryScreen => 'Ouvrir l\'écran Historique';

  @override
  String undoHistoryLimitRange(int min, int defaultValue, int max) {
    return 'Min $min  •  Défaut $defaultValue  •  Max $max';
  }

  @override
  String get searchHistory => 'Rechercher dans l\'historique';

  @override
  String get allActions => 'Toutes les actions';

  @override
  String get noHistoryEntriesMatchFilters =>
      'Aucune entrée ne correspond à vos filtres.';

  @override
  String get historyEntryWhatChanged => 'Ce qui a changé';

  @override
  String get historyEntryNothingRecorded =>
      'Rien n\'a été enregistré pour ce changement.';

  @override
  String get historyEntryRevert => 'Annuler ce changement';

  @override
  String get historyEntryReverted => 'Changement annulé';

  @override
  String historyEntryRevertFailed(String error) {
    return 'Impossible d\'annuler ce changement : $error';
  }

  @override
  String historyEntryCleared(String before) {
    return '$before (vidé)';
  }

  @override
  String historyExportedTo(String path) {
    return 'Historique exporté vers $path';
  }

  @override
  String get historyExportedAndShared =>
      'Historique exporté et feuille de partage ouverte';

  @override
  String get exportJson => 'Exporter JSON';

  @override
  String get jumpToCurrent => 'Aller à l\'entrée actuelle';

  @override
  String get historyExportSubject => 'Export de l\'historique';

  @override
  String get historyExportText => 'Export historique FireRaccoon';

  @override
  String get historySectionToday => 'Aujourd\'hui';

  @override
  String get historySectionYesterday => 'Hier';

  @override
  String get historySectionOlder => 'Plus ancien';

  @override
  String get historyStateUndone => 'Annulé';

  @override
  String get historyStateLatest => 'Dernier';

  @override
  String get historyYouAreHere => 'Vous êtes ici';

  @override
  String historyEntriesCount(int count, int limit) {
    return '$count / $limit';
  }

  @override
  String get historyUndoExplainer =>
      'Vous avez changé d\'avis ? Annuler revient en arrière pas à pas, même après un redémarrage. Rétablir avance à nouveau.';

  @override
  String historyKeepLimitTitle(int count) {
    return 'Conservation des $count dernières modifications';
  }

  @override
  String historyKeepLimitStored(int count) {
    return '$count enregistrées pour l\'instant. Modifiez la limite dans Paramètres.';
  }

  @override
  String get historyOpenSettings => 'Ouvrir les paramètres';

  @override
  String get undoActionTypeThemeMode => 'Mode du thème';

  @override
  String get undoActionTypeThemePalette => 'Palette du thème';

  @override
  String get undoActionTypeThemeAccent => 'Couleur d\'accent';

  @override
  String get undoActionTypeThemeFunMode => 'Mode Raccoon';

  @override
  String get undoActionTypeLocale => 'Langue';

  @override
  String get undoActionTypeViewMode => 'Mode d\'affichage';

  @override
  String get undoActionTypeTransactionPageSize => 'Transactions par page';

  @override
  String get undoActionTypePrognosisHorizon => 'Horizon de projection';

  @override
  String get undoActionTypePrognosisInclusion => 'Inclusions de projection';

  @override
  String get undoActionTypePrognosisMarginPercent => 'Marge de projection';

  @override
  String get undoActionTypeAccountCreate => 'Compte créé';

  @override
  String get undoActionTypeAccountUpdate => 'Compte mis à jour';

  @override
  String get undoActionTypeAccountDelete => 'Compte supprimé';

  @override
  String get undoActionTypeBudgetCreate => 'Budget créé';

  @override
  String get undoActionTypeBudgetUpdate => 'Budget mis à jour';

  @override
  String get undoActionTypeBudgetDelete => 'Budget supprimé';

  @override
  String get undoActionTypeTransactionCreate => 'Transaction créée';

  @override
  String get undoActionTypeTransactionUpdate => 'Transaction mise à jour';

  @override
  String get undoActionTypeTransactionDelete => 'Transaction supprimée';

  @override
  String get undoActionTypeBillCreate => 'Abonnement créé';

  @override
  String get undoActionTypeBillUpdate => 'Abonnement mis à jour';

  @override
  String get undoActionTypeBillDelete => 'Abonnement supprimé';

  @override
  String get undoActionTypeRecurrenceCreate => 'Transaction récurrente créée';

  @override
  String get undoActionTypeRecurrenceUpdate =>
      'Transaction récurrente mise à jour';

  @override
  String get undoActionTypeRecurrenceDelete =>
      'Transaction récurrente supprimée';

  @override
  String get undoActionTypePiggyBankCreate => 'Tirelire créée';

  @override
  String get undoActionTypePiggyBankUpdate => 'Tirelire mise à jour';

  @override
  String get undoActionTypePiggyBankDelete => 'Tirelire supprimée';

  @override
  String get undoActionTypeLiabilityCreate => 'Passif créé';

  @override
  String get searchHintTitle => 'Tapez pour rechercher';

  @override
  String get searchHintSubtitle =>
      'Recherchez par description, compte, catégorie, tag, note ou montant.';

  @override
  String get noSuggestions => 'Aucune suggestion correspondante';

  @override
  String get invalidAmount =>
      'Le montant doit être un nombre valide supérieur à 0.';

  @override
  String get invalidForeignAmount =>
      'Le montant en devise étrangère doit être un nombre valide supérieur à 0.';

  @override
  String get exportFireflyData => 'Sauvegarder les données Firefly';

  @override
  String get exportFireflyDataDescription =>
      'Enregistre un instantané de vos données Firefly dans un fichier JSON : comptes, transactions avec chaque ventilation, budgets, catégories, étiquettes, factures, tirelires, règles récurrentes et devises.\n\nCe n\'est pas une sauvegarde complète. Firefly III n\'a pas de fonction de sauvegarde, et une application qui passe par son API ne peut atteindre ni la base de données ni la clé de l\'instance. Les pièces jointes sont listées, sans leur contenu. Restaurer un Firefly fonctionnel exige une archive de volumes prise sur le serveur ; voir le guide de déploiement.';

  @override
  String fireflyDataExportedTo(String path) {
    return 'Données Firefly exportées vers $path';
  }

  @override
  String get missingInformation => 'Informations manquantes';

  @override
  String get missingDescription => 'Veuillez saisir une description.';

  @override
  String get missingAmount => 'Veuillez saisir un montant.';

  @override
  String get numberFormat => 'Format des nombres';

  @override
  String get dateFormat => 'Format des dates';

  @override
  String get followsLanguage => 'Suit la langue';

  @override
  String get followsSystem => 'Suit le système';

  @override
  String get formattingDescription =>
      'Comment les montants et les dates s\'écrivent, indépendamment de la langue de l\'application.';

  @override
  String get selectNumberFormat => 'Format des nombres';

  @override
  String get selectDateFormat => 'Format des dates';

  @override
  String get recentProblems => 'Problèmes récents';

  @override
  String get recentProblemsDescription =>
      'Ce qui a échoué depuis le lancement de l\'application, le plus récent en dernier. Rien ne quitte l\'appareil tant que vous ne le copiez pas.';

  @override
  String get noRecentProblems =>
      'Rien n\'a échoué depuis le lancement de l\'application.';

  @override
  String get copyProblems => 'Copier';

  @override
  String get clearProblems => 'Effacer';

  @override
  String problemsCopied(int count) {
    return '$count lignes copiées.';
  }

  @override
  String get missingForeignAmount =>
      'Veuillez saisir le montant en devise étrangère.';

  @override
  String get missingAccounts =>
      'Veuillez sélectionner les comptes source et destination.';

  @override
  String get appUsers => 'Utilisateurs de l\'application';

  @override
  String get enableAppUsers => 'Activer les utilisateurs de l\'application';

  @override
  String get enableAppUsersDescription =>
      'Ajoutez les membres du foyer qui utilisent cette application et détiennent des parts de comptes. Tout le monde partage les mêmes données Firefly III.';

  @override
  String get createAdmin => 'Créer un compte administrateur';

  @override
  String get createAdminDescription =>
      'La première personne devient administratrice. Vous pourrez en ajouter d\'autres ensuite.';

  @override
  String get addUser => 'Ajouter un utilisateur';

  @override
  String get editUser => 'Modifier l\'utilisateur';

  @override
  String get deleteUser => 'Supprimer l\'utilisateur';

  @override
  String get role => 'Rôle';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get roleUser => 'Utilisateur';

  @override
  String get roleViewer => 'Lecteur';

  @override
  String get roleAdminDescription =>
      'Accès complet, y compris les réglages Firefly et la gestion des personnes.';

  @override
  String get roleUserDescription =>
      'Peut ajouter et modifier les données financières.';

  @override
  String get roleViewerDescription => 'Accès en lecture seule.';

  @override
  String get requireLogin => 'Exiger la connexion à chaque lancement';

  @override
  String get requireLoginDescription =>
      'Si activé, chaque lancement demande un mot de passe (ou la biométrie), tout comme 15 minutes sans utilisation. Chaque personne doit avoir un mot de passe avant l\'activation.';

  @override
  String get switchUser => 'Changer de personne';

  @override
  String get selectUserSubtitle =>
      'Choisissez le profil à utiliser. Les personnes avec un mot de passe doivent le saisir.';

  @override
  String enterPersonPassword(String name) {
    return 'Mot de passe de $name';
  }

  @override
  String get assignPerson => 'Personne liée';

  @override
  String get noPersonAssigned => 'Aucune';

  @override
  String get myAccount => 'Mon compte';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get setPassword => 'Définir le mot de passe';

  @override
  String get clearPassword => 'Supprimer le mot de passe';

  @override
  String get passwordOptionalHint =>
      'Facultatif. Laissez vide pour ignorer. Requis uniquement si la connexion par mot de passe est activée.';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get login => 'Se connecter';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get password => 'Mot de passe';

  @override
  String get loginSubtitle => 'Connectez-vous pour continuer vers FireRaccoon.';

  @override
  String get loginMissingFields =>
      'Saisissez votre nom d\'utilisateur et votre mot de passe.';

  @override
  String get loginInvalidCredentials =>
      'Nom d\'utilisateur ou mot de passe incorrect.';

  @override
  String get signInWithPassword => 'Se connecter avec un mot de passe';

  @override
  String get backToProfiles => 'Retour aux profils';

  @override
  String get passwordTooWeak =>
      'Le mot de passe doit contenir au moins 10 caractères, dont une majuscule, une minuscule, un chiffre et un caractère spécial.';

  @override
  String get passwordRequirements =>
      'Au moins 10 caractères, avec majuscule, minuscule, chiffre et caractère spécial.';

  @override
  String passwordMissingRequirements(String requirements) {
    return 'Il manque au mot de passe : $requirements.';
  }

  @override
  String get passwordReqMinLength => 'au moins 10 caractères';

  @override
  String get passwordReqUpper => 'une majuscule';

  @override
  String get passwordReqLower => 'une minuscule';

  @override
  String get passwordReqDigit => 'un chiffre';

  @override
  String get passwordReqSpecial => 'un caractère spécial';

  @override
  String get passwordPwned =>
      'Ce mot de passe figure dans une fuite de données connue. Choisissez-en un autre.';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get usernameTaken => 'Ce nom d\'utilisateur est déjà utilisé.';

  @override
  String get currentPasswordIncorrect =>
      'Le mot de passe actuel est incorrect.';

  @override
  String get userCreated => 'Utilisateur créé.';

  @override
  String get userUpdated => 'Utilisateur mis à jour.';

  @override
  String get userDeleted => 'Utilisateur supprimé.';

  @override
  String get passwordChanged => 'Mot de passe mis à jour.';

  @override
  String get passwordCleared => 'Mot de passe supprimé.';

  @override
  String get deleteUserConfirmTitle => 'Supprimer l\'utilisateur';

  @override
  String deleteUserConfirmMessage(String username) {
    return '$username et ses parts de comptes seront supprimés. Les données Firefly III ne changent pas.';
  }

  @override
  String signedInAs(String username) {
    return 'Connecté en tant que $username';
  }

  @override
  String get usernameRequired => 'Veuillez saisir un nom d\'utilisateur.';

  @override
  String get unlockWithBiometrics => 'Déverrouiller avec la biométrie';

  @override
  String get unlockWithBiometricsDescription =>
      'Utilisez Face ID, Touch ID, une empreinte ou le code de l’appareil sur l’écran de connexion.';

  @override
  String get biometricUnlockReason => 'Déverrouiller FireRaccoon';

  @override
  String get biometricEnableReason =>
      'Confirmez pour activer le déverrouillage biométrique';

  @override
  String get biometricUnlockFailed =>
      'Le déverrouillage biométrique a été annulé ou a échoué.';

  @override
  String get biometricTouchReader =>
      'Posez le doigt sur le lecteur d\'empreintes';

  @override
  String get peopleMissingPasswordsTitle => 'Mots de passe requis';

  @override
  String peopleMissingPasswordsMessage(String names) {
    return 'Définissez un mot de passe pour ces personnes avant d\'activer la connexion par mot de passe : $names.';
  }

  @override
  String get hasPassword => 'Mot de passe défini';

  @override
  String get noPasswordSet => 'Aucun mot de passe';

  @override
  String get cropAvatarTitle => 'Ajuster la photo';

  @override
  String get saveAvatar => 'Enregistrer la photo';

  @override
  String get chooseAvatar => 'Photo de profil';

  @override
  String get uploadAvatar => 'Importer une photo';

  @override
  String get avatarPresets => 'Raccoons prédéfinis';

  @override
  String get avatarTooSmall => 'L\'image est trop petite (minimum 10 Ko).';

  @override
  String get avatarTooLarge => 'L\'image est trop grande (maximum 5 Mo).';

  @override
  String get avatarInvalidFormat =>
      'Impossible de lire l\'image. Utilisez un fichier JPG ou PNG.';

  @override
  String get personAppearance => 'Apparence';

  @override
  String get personLanguage => 'Langue';

  @override
  String get allPeople => 'Toutes les personnes';

  @override
  String get filterByPersonTooltip => 'Filtrer par personne';

  @override
  String get peopleAndOwnership => 'Personnes';

  @override
  String get peopleAndOwnershipSubtitle =>
      'Profils, rôles, mots de passe et propriété des comptes';

  @override
  String get addPerson => 'Ajouter une personne';

  @override
  String get editPerson => 'Modifier la personne';

  @override
  String get deletePerson => 'Supprimer la personne';

  @override
  String get cannotDeleteOnlyAdmin =>
      'Impossible de supprimer le seul administrateur. Promouvez d\'abord quelqu\'un d\'autre.';

  @override
  String get cannotDemoteOnlyAdmin =>
      'Impossible de rétrograder le seul administrateur. Promouvez d\'abord quelqu\'un d\'autre.';

  @override
  String get personName => 'Nom de la personne';

  @override
  String get selectOwners => 'Attribuer les propriétaires';

  @override
  String get customSplit => 'Répartition personnalisée en pourcentage';

  @override
  String get accountAssignments =>
      'Attribution des comptes et ratios de répartition';

  @override
  String get colorBadge => 'Pastille de couleur';

  @override
  String get settingsBackup => 'Sauvegarde et restauration';

  @override
  String get exportSettingsDisclosureTitle => 'Que contient le fichier ?';

  @override
  String get exportSettingsDisclosure =>
      'INCLUS :\n• Les personnes, leurs rôles et l\'attribution des comptes\n• La classification des comptes, la mise en page et les préférences\n• Les réglages de prévision et l\'URL de Firefly\n\nNON INCLUS :\n• Les clés d\'agent MCP. Elles ne quittent jamais cet appareil, donc un agent a besoin d\'une clé émise là où il s\'exécute.\n• Vos données Firefly elles-mêmes : comptes, transactions, budgets. Elles restent dans Firefly III.\n• Les photos de profil personnalisées et le déverrouillage biométrique\n• Le jeton d\'API Firefly et les empreintes de mots de passe, sauf si vous définissez une phrase secrète de sauvegarde à l\'écran suivant, qui les scelle dans le fichier';

  @override
  String get exportSettingsContinue => 'Exporter';

  @override
  String get exportSettings => 'Exporter les réglages';

  @override
  String get exportSettingsDescription =>
      'Enregistre les personnes et leurs rôles, l\'attribution et la classification des comptes, la mise en page, les préférences, les réglages de prévision et l\'URL de Firefly dans un fichier JSON.\n\nNon inclus : les clés d\'agent MCP, qui ne quittent jamais cet appareil ; vos données Firefly elles-mêmes (comptes, transactions, budgets), qui restent dans Firefly III ; les photos de profil personnalisées ; et le déverrouillage biométrique. Le jeton d\'API Firefly et les empreintes de mots de passe ne sont inclus que si vous définissez une phrase secrète de sauvegarde, qui les chiffre.';

  @override
  String get importSettings => 'Importer les réglages';

  @override
  String get importSettingsDescription =>
      'Remplace le contenu de cet appareil par un fichier exporté précédemment : personnes et leurs rôles, attribution et classification des comptes, mise en page, préférences, réglages de prévision, et connexion Firefly si le fichier en contient une.\n\nSupprime ensuite les clés d\'agent MCP dont le propriétaire n\'existe plus. Une clé créée avant la configuration des personnes appartient à « cet appareil » : importer des personnes la supprime, et tout agent qui l\'utilise cesse de fonctionner.\n\nNe restaure pas les photos de profil personnalisées ni le déverrouillage biométrique. La connexion par mot de passe reste désactivée sauf si le fichier contient des empreintes de mots de passe portables et que vous saisissez sa phrase secrète.';

  @override
  String get importConnectionTitle => 'Est-ce votre serveur ?';

  @override
  String importConnectionMessage(String url) {
    return 'Cette sauvegarde vient d\'une version plus ancienne, qui ne protégeait pas l\'adresse de connexion. Votre jeton Firefly III sera envoyé à :\n\n$url\n\nNe continuez que s\'il s\'agit de votre serveur.';
  }

  @override
  String get importSettingsConfirmTitle => 'Écraser les réglages ?';

  @override
  String get importSettingsConfirmMessage =>
      'REMPLACÉ sur cet appareil :\n• Les personnes, leurs rôles et l\'attribution des comptes\n• La classification des comptes\n• La mise en page : menu latéral, colonnes, mode d\'affichage, densité des lignes\n• Thème, langue, période du tableau de bord, taille de page, jours d\'avance d\'écriture, limite d\'annulation\n• Les réglages de prévision\n• La connexion Firefly, si le fichier en contient une\n\nSUPPRIMÉ :\n• Les clés d\'agent MCP dont le propriétaire n\'existe plus. Une clé créée avant la configuration des personnes appartient à « cet appareil » et sera supprimée : tout agent qui l\'utilise cesse de fonctionner et a besoin d\'une nouvelle clé.\n\nNON RESTAURÉ :\n• Les photos de profil personnalisées et le déverrouillage biométrique\n• La connexion par mot de passe, sauf si le fichier contient des empreintes de mots de passe portables et que vous saisissez sa phrase secrète';

  @override
  String get backupPassphraseExportTitle => 'Protéger la sauvegarde';

  @override
  String get backupPassphraseExportMessage =>
      'Choisissez une phrase secrète pour chiffrer le jeton d\'API Firefly et les empreintes de mots de passe de ce fichier. La même phrase sera nécessaire à l\'import.';

  @override
  String get backupPassphraseImportTitle => 'Déverrouiller la sauvegarde';

  @override
  String get backupPassphraseImportMessage =>
      'Saisissez la phrase secrète utilisée lors de l\'export de ce fichier de réglages.';

  @override
  String get backupPassphrase => 'Phrase secrète de sauvegarde';

  @override
  String get backupPassphraseRequired =>
      'Saisissez la phrase secrète de sauvegarde.';

  @override
  String get backupPassphraseShow => 'Afficher la phrase secrète';

  @override
  String get backupPassphraseHide => 'Masquer la phrase secrète';

  @override
  String settingsExportedTo(String path) {
    return 'Réglages exportés vers $path';
  }

  @override
  String get settingsImported => 'Réglages importés.';

  @override
  String settingsImportFailed(String error) {
    return 'Impossible d\'importer les réglages : $error';
  }

  @override
  String get settingsExportSubject => 'Réglages FireRaccoon';

  @override
  String get settingsExportText => 'Sauvegarde des réglages FireRaccoon';

  @override
  String get recordedBalance => 'Enregistré';

  @override
  String get upcoming => 'À venir';

  @override
  String get fireflyBackups => 'Sauvegardes Firefly';

  @override
  String get fireflyBackupsHint =>
      'Une sauvegarde copie ce que l\'API Firefly veut bien donner : comptes, transactions, budgets, factures, tirelires, récurrences et pièces jointes, plus l\'export de Firefly lui-même, seule copie des règles et des plafonds de budget. Elle n\'atteint ni la base de données ni la clé de l\'instance : une instance détruite a toujours besoin de son archive de volume.';

  @override
  String get backupTakeNow => 'Créer une sauvegarde';

  @override
  String backupReading(String stage) {
    return 'Lecture de $stage…';
  }

  @override
  String get backupNone => 'Aucune sauvegarde';

  @override
  String get backupUnavailableHere =>
      'Cette version n\'a nulle part où ranger une sauvegarde, aucune ne peut être créée ici.';

  @override
  String get backupKeptInBrowser =>
      'Les sauvegardes sont conservées dans ce navigateur. Effacer les données du site les supprime : téléchargez celles qui comptent.';

  @override
  String get backupIncomplete => 'Éléments manquants';

  @override
  String backupSize(int files, String kilobytes) {
    return '$files fichiers, $kilobytes ko';
  }

  @override
  String backupCountsSummary(int transactions, int accounts) {
    return '$transactions transactions, $accounts comptes';
  }

  @override
  String get backupDeleteTitle => 'Supprimer cette sauvegarde ?';

  @override
  String backupDeleteBody(String id) {
    return '$id disparaît avec tout son contenu, et rien d\'autre n\'en garde de copie.';
  }

  @override
  String get backupPrune => 'Supprimer les anciennes sauvegardes';

  @override
  String get backupPruneTitle => 'Supprimer les sauvegardes de plus de';

  @override
  String backupPruneDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get backupPruneYear => '1 an';

  @override
  String get backupPruneCustom => 'Jours';

  @override
  String backupPrunePreview(int count, String kilobytes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sauvegardes',
      one: '1 sauvegarde',
    );
    return '$_temp0, $kilobytes ko. La sauvegarde complète la plus récente est toujours conservée.';
  }

  @override
  String get backupPruneNothing =>
      'Aucune sauvegarde n\'est aussi ancienne, hormis la plus récente complète.';

  @override
  String backupSelected(int count) {
    return '$count sélectionnée(s)';
  }

  @override
  String get backupSelectAll => 'Tout sélectionner';

  @override
  String get backupDownloadSelected => 'Télécharger';

  @override
  String backupDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count sauvegardes ?',
      one: 'Supprimer 1 sauvegarde ?',
    );
    return '$_temp0';
  }

  @override
  String backupDeleteManyBody(String kilobytes) {
    return '$kilobytes ko disparaissent, et aucune copie n\'existe ailleurs.';
  }

  @override
  String backupsDeleted(int deleted, int failed) {
    return '$deleted supprimée(s), $failed en échec';
  }

  @override
  String backupTaken(String id) {
    return 'Sauvegarde $id créée';
  }

  @override
  String backupFailed(String error) {
    return 'Impossible de créer la sauvegarde : $error';
  }

  @override
  String get backupSaveSnapshot => 'Enregistrer l\'instantané';

  @override
  String backupSavedTo(String path) {
    return 'Instantané enregistré dans $path';
  }

  @override
  String get backupRestore => 'Restaurer';

  @override
  String get backupRestoreTitle => 'Restaurer depuis cette sauvegarde ?';

  @override
  String get backupRestorePlanning => 'Calcul de ce qui changerait…';

  @override
  String get backupRestoreNothing =>
      'Rien à remettre : le registre correspond déjà à cette sauvegarde.';

  @override
  String backupRestoreSummary(int creates, int updates, int deletes) {
    return '$creates à remettre, $updates à réécrire, $deletes à supprimer.';
  }

  @override
  String get backupRestoreDeletes =>
      'Supprimer aussi les lignes ajoutées depuis cette sauvegarde';

  @override
  String get backupRestoreNote =>
      'Les lignes remises reviennent sous de nouveaux identifiants, et une nouvelle sauvegarde est prise avant toute écriture. Les règles, les plafonds de budget et les devises ne peuvent pas être réécrits via l\'API.';

  @override
  String backupRestoreDone(int applied, int failed) {
    return '$applied lignes restaurées, $failed en échec';
  }

  @override
  String backupRestoreFailed(String error) {
    return 'Restauration impossible : $error';
  }

  @override
  String get backupRestoreWrongLedger =>
      'Cette sauvegarde vient d\'un autre utilisateur Firefly, elle ne peut pas être restaurée ici.';

  @override
  String backupRestoring(int done, int total) {
    return 'Restauration de $done sur $total';
  }

  @override
  String get backupTakeProtected => 'Créer une sauvegarde protégée';

  @override
  String get backupEncryptedBadge => 'Protégée par mot de passe';

  @override
  String get backupPasswordNeeded =>
      'Cette sauvegarde est protégée par un mot de passe.';

  @override
  String get backupPasswordWrong =>
      'Ce mot de passe n\'ouvre pas cette sauvegarde.';

  @override
  String get backupVerify => 'Vérifier';

  @override
  String get backupVerifyIntact => 'Intacte, et conforme au registre';

  @override
  String backupVerifyDrifted(int creates, int updates, int deletes) {
    return 'Intacte. Le registre a changé : $creates manquantes, $updates modifiées, $deletes ajoutées depuis.';
  }

  @override
  String backupVerifyBroken(int count, String first) {
    return '$count problèmes avec cette sauvegarde : $first';
  }

  @override
  String get backupOpen => 'Ouvrir';

  @override
  String get notConnectedTitle => 'Oups, aucun serveur pour le moment';

  @override
  String get notConnectedBody =>
      'FireRaccoon n\'est pas connecté à Firefly III, il n\'y a donc rien à afficher. Connectez votre serveur et vos comptes apparaîtront ici.';

  @override
  String get notConnectedAction => 'Ouvrir les paramètres';

  @override
  String get notConnectedTitleRaccoon => 'Oups, les poubelles sont vides';

  @override
  String get notConnectedBodyRaccoon =>
      'Rien à fouiller pour l\'instant. Branchez FireRaccoon sur votre serveur Firefly III et les bonnes choses arriveront ici.';

  @override
  String get credentialsLockedTitle => 'En attente de votre trousseau';

  @override
  String get credentialsLockedBody =>
      'Votre connexion est enregistrée, mais le trousseau du système ne la rendra pas tant qu\'il est verrouillé. Déverrouillez-le, puis réessayez.';

  @override
  String get credentialsLockedAction => 'Réessayer';

  @override
  String get credentialsLockedRetrying => 'Nouvelle tentative...';

  @override
  String get credentialsLockedTitleRaccoon => 'Le magot est verrouillé';

  @override
  String get credentialsLockedBodyRaccoon =>
      'Ce raton laveur sait où tout se trouve, mais le couvercle ne bouge pas. Déverrouillez votre trousseau et il réessaiera.';

  @override
  String get insecureConnectionBadge => 'Non chiffré';

  @override
  String get insecureConnectionWarning =>
      'Votre jeton et toutes les réponses circulent en clair via http://. N\'importe qui sur le réseau entre vous et votre serveur peut les lire. Utilisez https:// sauf si vous mesurez le risque.';

  @override
  String get secureConnectionTooltip => 'Connexion chiffrée (https)';

  @override
  String get cosmosSsoTitle => 'SSO Cosmos';

  @override
  String get cosmosSsoNotSignedIn => 'Non connecté';

  @override
  String cosmosSsoSignedIn(String host) {
    return 'Connecté à $host';
  }

  @override
  String get cosmosSsoSignIn => 'Se connecter';

  @override
  String get cosmosSsoSignOut => 'Se déconnecter';

  @override
  String get cosmosSsoUnsupported =>
      'La connexion à Cosmos n\'est pas disponible sur cette plateforme';

  @override
  String get cosmosSsoWebNote =>
      'Votre navigateur porte déjà la session Cosmos';

  @override
  String get cosmosSsoExplainer =>
      'Connectez-vous si votre serveur Firefly III se trouve derrière une route Cosmos Cloud qui exige une authentification. Le jeton Firefly reste utilisé pour Firefly lui-même.';

  @override
  String get cosmosSsoCancelled => 'La connexion a été fermée avant la fin';

  @override
  String get connectionFailedCosmos =>
      'Ce serveur se trouve derrière une authentification Cosmos Cloud. Connectez-vous à Cosmos, puis réessayez.';

  @override
  String get cosmosSsoSignInAction => 'Se connecter à Cosmos';

  @override
  String get mcpBasePortLabel => 'Port de départ';

  @override
  String mcpBasePortHelp(int count) {
    return 'Le serveur prend le premier port libre à partir d\'ici, en essayant $count. Changez-le si quelque chose occupe déjà cette plage.';
  }

  @override
  String mcpBasePortInvalid(int min, int max) {
    return 'Entrez un port entre $min et $max';
  }

  @override
  String get mcpBasePortReset => 'Rétablir la valeur par défaut';

  @override
  String get scheduleRuleSection => 'Règle de jour bancaire';

  @override
  String get scheduleRuleEnable => 'Utiliser une règle de jour bancaire';

  @override
  String get scheduleRuleHelp =>
      'Les prévisions de FireRaccoon et les lignes écrites à l\'avance suivent cette règle plutôt que le numéro de jour ci-dessus. Firefly III conserve ce numéro pour ce qu\'il génère lui-même : gardez-le aussi proche de la règle que possible.';

  @override
  String get scheduleAnchorKind => 'Tombe le';

  @override
  String get scheduleAnchorDayOfMonth => 'Un jour du mois';

  @override
  String get scheduleAnchorWeekday => 'Un jour de semaine du mois';

  @override
  String get scheduleAnchorDay => 'Jour du mois';

  @override
  String get scheduleAnchorDayHelp =>
      '31 signifie le dernier jour, ramené au précédent dans un mois plus court.';

  @override
  String get scheduleAnchorWhich => 'Lequel';

  @override
  String get scheduleNthFirst => 'Premier';

  @override
  String get scheduleNthSecond => 'Deuxième';

  @override
  String get scheduleNthThird => 'Troisième';

  @override
  String get scheduleNthFourth => 'Quatrième';

  @override
  String get scheduleNthFifth => 'Cinquième';

  @override
  String get scheduleNthLast => 'Dernier';

  @override
  String scheduleNthFromLast(int count) {
    return '$count avant le dernier';
  }

  @override
  String get scheduleAnchorWeekdayName => 'Jour de la semaine';

  @override
  String get scheduleAdjustment => 'Puis déplacer vers';

  @override
  String get scheduleAdjustNone => 'Laisser où il tombe';

  @override
  String get scheduleAdjustPreviousBanking => 'Le jour bancaire précédent';

  @override
  String get scheduleAdjustNextBanking => 'Le jour bancaire suivant';

  @override
  String get scheduleCalendar => 'Calendrier bancaire';

  @override
  String get scheduleCalendarWeekend => 'Week-ends seulement';

  @override
  String get scheduleCalendarSweden => 'Suède';

  @override
  String get scheduleCalendarHelp =>
      'Quels jours comptent comme fermés. La Suède ajoute la veille de la Saint-Jean, le réveillon de Noël et la Saint-Sylvestre aux jours fériés.';

  @override
  String scheduleRuleNextDates(String dates) {
    return 'Prochaines : $dates';
  }

  @override
  String get scheduleRuleNoDates => 'Cette règle ne produit aucune date.';

  @override
  String get navStats => 'Statistiques';

  @override
  String get navStatsRaccoon => 'Rapport de butin';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get statsTitleRaccoon => 'Rapport de butin';

  @override
  String get filterTag => 'Étiquette';

  @override
  String get noTagsFound => 'Aucune étiquette trouvée.';

  @override
  String get filterBudget => 'Budget';

  @override
  String get noBudgetsFound => 'Aucun budget trouvé.';

  @override
  String get noCategoriesFound => 'Aucune catégorie trouvée.';

  @override
  String get filterWords => 'Mots';

  @override
  String get filterWordsHint => 'Chaque mot doit apparaître';

  @override
  String get applyFilter => 'Appliquer';

  @override
  String get netFlow => 'Solde net';

  @override
  String get prognosisLeaveOut => 'Exclure';

  @override
  String get prognosisLeaveOutHelp =>
      'Les flux de ces catégories ou étiquettes, ou portant chacun de ces mots, restent hors de la prévision.';

  @override
  String filterSelectedCount(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get statsByCategory => 'Par catégorie';

  @override
  String get statsOverTime => 'Dans le temps';

  @override
  String get statsIntervalAuto => 'Automatique';

  @override
  String get statsIntervalDay => 'Jour par jour';

  @override
  String get statsIntervalWeek => 'Semaine par semaine';

  @override
  String get statsIntervalMonth => 'Mois par mois';

  @override
  String get statsIntervalQuarter => 'Trimestre par trimestre';

  @override
  String get statsIntervalYear => 'Année par année';

  @override
  String get statsChartBars => 'Barres';

  @override
  String get statsChartLine => 'Courbes';

  @override
  String get statsTableTotal => 'Total';

  @override
  String get statsTablePeriod => 'Période';

  @override
  String statsQuarterLabel(int quarter, int year) {
    return 'T$quarter $year';
  }

  @override
  String statsWeekOf(String date) {
    return 'Semaine du $date';
  }

  @override
  String get statsByTag => 'Par étiquette';

  @override
  String get statsByBudget => 'Par budget';

  @override
  String get statsByAccount => 'Par compte';

  @override
  String get statsByPayee => 'Par bénéficiaire';

  @override
  String get statsStackedByCategory => 'Empilé par catégorie';

  @override
  String get statsStackedByTag => 'Empilé par étiquette';

  @override
  String get statsStackedByBudget => 'Empilé par budget';

  @override
  String get statsChartDonut => 'Anneau';

  @override
  String get statsOtherSplit => 'Autres';

  @override
  String statsStackOrder(String types) {
    return 'Barres, de gauche à droite : $types';
  }

  @override
  String get statsLevelTypes => 'Types';

  @override
  String get statsLevelTypesHint => 'Dépenses, revenus et virements en bloc';

  @override
  String get statsLevelGroups => 'En détail';

  @override
  String get statsLevelGroupsHint =>
      'Ce dont chaque type est fait : catégories, étiquettes, etc.';

  @override
  String get statsSeparated => 'Séparés';

  @override
  String get statsMerged => 'Fusionnés';

  @override
  String get sidebarMoveUp => 'Monter';

  @override
  String get sidebarMoveDown => 'Descendre';

  @override
  String get sidebarHide => 'Masquer';

  @override
  String get sidebarCustomize => 'Personnaliser la barre latérale';

  @override
  String sidebarHidden(String name) {
    return '$name masqué';
  }

  @override
  String sidebarFoldSection(String name) {
    return 'Replier $name';
  }

  @override
  String sidebarUnfoldSection(String name) {
    return 'Déplier $name';
  }

  @override
  String get mainAccounts => 'Comptes principaux';

  @override
  String get mainAccountsSubtitle =>
      'Les comptes dont partent l\'aperçu, À venir et les statistiques';

  @override
  String get mainAccountsDefaultHint =>
      'Aucun choisi pour l\'instant, on prend votre compte par défaut';

  @override
  String mainAccountsCombined(int count) {
    return 'Comptes principaux ($count)';
  }

  @override
  String get mainAccountsNoneToPick =>
      'Aucun compte d\'actif visible pour l\'instant';

  @override
  String get mainAccountsOtherPersonHint =>
      'Seule la personne connectée ou un administrateur peut les modifier';

  @override
  String get debtFreeTitle => 'Date sans dette pour toutes les dettes';

  @override
  String get debtFreeBudgetLabel => 'Budget mensuel pour les dettes';

  @override
  String debtFreeBudgetHint(String amount) {
    return 'Suggéré : $amount par mois, les paiements habituels des 3 derniers mois';
  }

  @override
  String get debtFreeBudgetReset => 'Utiliser la suggestion';

  @override
  String get debtFreeAvalanche => 'Intérêt le plus élevé d\'abord';

  @override
  String get debtFreeSnowball => 'Plus petit solde d\'abord';

  @override
  String get debtFreeAvalancheShort => 'Intérêt d\'abord';

  @override
  String get debtFreeSnowballShort => 'Solde d\'abord';

  @override
  String get debtFreeRecommended => 'Recommandé';

  @override
  String get debtFreeBy => 'Sans dette en';

  @override
  String get debtFreeInterest => 'Intérêts totaux';

  @override
  String get debtFreeDebtsTitle => 'Dettes';

  @override
  String get debtFreeAddRate => 'Ajoutez un taux d\'intérêt';

  @override
  String get debtFreeInterestUnknown => 'Inconnu';

  @override
  String debtFreeNeedsRate(String debts) {
    return 'Ajoutez un taux d\'intérêt à $debts pour obtenir une vraie date et le total des intérêts.';
  }

  @override
  String get debtFreeBelowMinimums =>
      'Ce budget ne couvre pas toutes les mensualités minimales, les dettes ne seront donc jamais remboursées.';

  @override
  String liabilityFixedRateEnds(String date) {
    return 'Taux fixe jusqu\'au $date';
  }

  @override
  String liabilityFixedRatePayment(
    String now,
    String rate,
    String after,
    String change,
  ) {
    return 'Actuellement $now par mois. À $rate ensuite : $after ($change par mois).';
  }

  @override
  String get liabilityFixedRateEndsLabel => 'Fin du taux fixe';

  @override
  String get liabilityFixedRateAfterLabel => 'Taux après (%)';

  @override
  String get liabilityFixedRateNotSet => 'Non défini';

  @override
  String get liabilityFixedRateClear => 'Effacer';

  @override
  String cardPaymentExpected(String amount, String date, String account) {
    return 'Paiement prévu de $amount le $date depuis $account';
  }

  @override
  String cardPaymentNothingYet(String account) {
    return 'Rien à payer pour l\'instant depuis $account';
  }

  @override
  String get cardPaymentChoose => 'Choisissez le compte qui paie cette carte';

  @override
  String get cardPaymentChange => 'Modifier';

  @override
  String get cardPaymentCount => 'Compter dans la prévision';

  @override
  String get cardPaymentPickTitle => 'Cette carte est payée depuis';

  @override
  String get cardPaymentMonthEnd =>
      'Aucun jour de paiement n\'est défini, il tombe en fin de mois';

  @override
  String cardPaymentUpcomingRow(String card) {
    return 'Paiement prévu vers $card';
  }

  @override
  String get cardPaymentExpectedTag => 'Prévu';

  @override
  String get cardPaymentExpectedNotCounted => 'Prévu, non compté';

  @override
  String get recurrenceEndsOn => 'Se termine le';

  @override
  String get aheadIncomeEndsMarker => 'Fin';

  @override
  String aheadIncomeEndsLine(String name, String date) {
    return '$name se termine le $date.';
  }

  @override
  String aheadIncomeEndsRunwayLine(String name, String date, String months) {
    return '$name se termine le $date. Ensuite, votre épargne couvre $months mois à votre rythme de dépenses habituel.';
  }

  @override
  String get periodLengthPayCycle => 'Cycle de paie';

  @override
  String get paydayDay => 'Jour de paie';

  @override
  String get paydayDayDescription =>
      'Le jour où votre salaire arrive. Un cycle de paie va du jour de paie à la veille du suivant. Un jour de paie tombant un week-end fait commencer le cycle le vendredi précédent.';

  @override
  String get jarGoalOnTrack => 'Dans les temps';

  @override
  String get jarGoalBehind => 'En retard';

  @override
  String get jarGoalAhead => 'En avance';

  @override
  String get jarGoalPassed => 'Date cible dépassée';

  @override
  String jarNeededPerMonth(String amount) {
    return 'Nécessaire : $amount par mois';
  }

  @override
  String jarPutInPerMonth(String amount) {
    return 'Vous versez : $amount par mois';
  }

  @override
  String jarReachingAtPace(String month) {
    return 'Atteint à ce rythme : $month';
  }

  @override
  String get fireTitle => 'Nombre FIRE';

  @override
  String get fireHint =>
      'Le capital à investir pour vivre des rendements, d\'après vos dépenses des 12 derniers mois complets.';

  @override
  String get fireNumberLabel => 'Votre nombre FIRE';

  @override
  String fireProgress(String percent) {
    return '$percent % du chemin';
  }

  @override
  String fireAssetsLine(String amount) {
    return '$amount investis et épargnés';
  }

  @override
  String get fireAssetsNote =>
      'Compte tous les comptes d\'actifs. Le logement et la retraite y sont inclus, car les comptes ne sont pas classés ainsi.';

  @override
  String get fireNoSpending =>
      'Aucune dépense enregistrée sur 12 mois, donc aucun nombre à atteindre.';

  @override
  String fireYearsLine(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Environ $years ans restants',
      one: 'Environ 1 an restant',
    );
    return '$_temp0';
  }

  @override
  String get fireYearsReached => 'Vous y êtes';

  @override
  String get fireYearsOver => 'Plus de 60 ans au rythme d\'épargne actuel';

  @override
  String get fireYearsNever => 'Hors de portée au rythme d\'épargne actuel';

  @override
  String fireYearsBasis(String rate) {
    return 'Avec votre épargne des 12 derniers mois et un rendement réel de $rate %';
  }

  @override
  String get fireSavingsRateTitle => 'Taux d\'épargne';

  @override
  String fireSavingsRateNow(String percent) {
    return '$percent % le mois dernier';
  }

  @override
  String get fireSavingsRateNone => 'Aucun revenu le mois dernier';

  @override
  String get fireSavingsRateHint =>
      'Part des revenus conservée chaque mois, virements exclus.';

  @override
  String get fireWithdrawalRateLabel => 'Taux de retrait';

  @override
  String get fireRealReturnLabel => 'Rendement réel';

  @override
  String get scenarioTabScenarios => 'Scénarios';

  @override
  String get scenarioTitle => 'Scénarios à long terme';

  @override
  String get scenarioHint =>
      'Superposez des changements à la situation actuelle et comparez jusqu\'à quatre trajectoires, sur un à dix ans.';

  @override
  String get scenarioYears => 'Années à venir';

  @override
  String scenarioYearsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String get scenarioAdd => 'Ajouter un scénario';

  @override
  String get scenarioEmpty =>
      'Enregistrez deux à quatre scénarios pour les comparer ici. Chacun est un ensemble de changements sur la situation actuelle.';

  @override
  String get scenarioBaseline => 'Situation actuelle';

  @override
  String get scenarioFull =>
      'Quatre scénarios au maximum. Supprimez-en un pour en ajouter un autre.';

  @override
  String get scenarioNewTitle => 'Nouveau scénario';

  @override
  String get scenarioEditTitle => 'Modifier le scénario';

  @override
  String get scenarioChangesTitle => 'Changements';

  @override
  String get scenarioNoChanges =>
      'Aucun changement pour l\'instant. Ce scénario correspond à la situation actuelle.';

  @override
  String get scenarioAddChange => 'Ajouter un changement';

  @override
  String get scenarioChangeTitle => 'Nouveau changement';

  @override
  String get scenarioChangeKind => 'Type';

  @override
  String get changeIncome => 'Changement de revenu';

  @override
  String get changeSpending => 'Changement de dépenses';

  @override
  String get changeOneOff => 'Montant ponctuel';

  @override
  String get changeNewLoan => 'Nouveau prêt';

  @override
  String get changeLoanRate => 'Changement de taux d\'un prêt';

  @override
  String get changeMonthlyAmount => 'Montant par mois';

  @override
  String get changeFromDate => 'À partir de';

  @override
  String get changeStartDate => 'Début';

  @override
  String get changeDate => 'Date';

  @override
  String get changeMonths => 'Mois (vide pour jusqu\'à la fin)';

  @override
  String get changeIncomeHint =>
      'Négatif pour une baisse, comme un salaire réduit pendant un congé.';

  @override
  String get changeSpendingHint =>
      'Dépense supplémentaire par mois. Saisissez un montant positif.';

  @override
  String get changeOneOffHint =>
      'Négatif pour une sortie d\'argent, comme un apport immobilier.';

  @override
  String get changePrincipal => 'Montant emprunté';

  @override
  String get changeRate => 'Taux annuel (%)';

  @override
  String get changeTerm => 'Durée (mois)';

  @override
  String get changeLoan => 'Prêt';

  @override
  String get changeNewRate => 'Nouveau taux annuel (%)';

  @override
  String get changeNoLoans => 'Aucun prêt à renégocier.';

  @override
  String changeRecurringDetail(String amount, String from) {
    return '$amount par mois à partir de $from';
  }

  @override
  String changeRecurringDetailFor(String amount, String from, String months) {
    return '$amount par mois à partir de $from pendant $months mois';
  }

  @override
  String changeOneOffDetail(String amount, String date) {
    return '$amount le $date';
  }

  @override
  String changeNewLoanDetail(
    String amount,
    String rate,
    String months,
    String start,
  ) {
    return '$amount à $rate % sur $months mois à partir de $start';
  }

  @override
  String changeLoanRateDetail(String account, String rate, String from) {
    return '$account à $rate % à partir de $from';
  }

  @override
  String get scenarioChartTitle => 'Patrimoine par scénario';

  @override
  String get scenarioColScenario => 'Scénario';

  @override
  String get scenarioColEnd => 'Patrimoine à la fin';

  @override
  String get scenarioColLowest => 'Solde principal le plus bas';

  @override
  String get scenarioColBelow => 'Mois sous le coussin';

  @override
  String get scenarioCushionMissing =>
      'Définissez un coussin dans Ahead pour compter les mois en dessous.';

  @override
  String scenarioRowChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changements',
      one: '1 changement',
      zero: 'Aucun changement',
    );
    return '$_temp0';
  }

  @override
  String get scenarioNeedTwo => 'Ajoutez un second scénario pour comparer.';

  @override
  String get accessNow => 'Tout de suite';

  @override
  String get accessWithinDays => 'Sous quelques jours';

  @override
  String get accessLocked => 'Bloqué';

  @override
  String get accessNowHint => 'Compte courant, épargne et espèces';

  @override
  String get accessWithinDaysHint => 'Fonds et placements';

  @override
  String get accessLockedHint => 'Retraite et immobilier';

  @override
  String get accessSpeedTitle => 'À quelle vitesse l\'argent est accessible';

  @override
  String get accessSpeedField => 'Rapidité d’accès';

  @override
  String get accessSpeedAuto => 'Automatique';

  @override
  String get emergencyFundTitle => 'Fonds d\'urgence';

  @override
  String emergencyFundProgress(String months, int target) {
    return '$months mois sur $target';
  }

  @override
  String emergencyFundSaveAside(String amount, int target, String month) {
    return 'Mettez $amount de côté par mois pour atteindre $target mois d’ici $month';
  }

  @override
  String emergencyFundReached(int target) {
    return 'Vous couvrez $target mois de dépenses essentielles.';
  }

  @override
  String get emergencyFundSetUp =>
      'Marquez des catégories essentielles dans les Réglages pour voir combien de mois votre argent couvre.';

  @override
  String get emergencySettingsSubtitle =>
      'Catégories essentielles et nombre de mois visé';

  @override
  String emergencyTargetMonths(int count) {
    return 'Objectif : $count mois';
  }

  @override
  String get emergencyNoCategories => 'Aucune catégorie pour le moment';

  @override
  String get emergencyEssentialCategory =>
      'Essentielle pour le fonds d\'urgence';

  @override
  String get emergencyEssentialCategoryHint =>
      'Comptée dans les dépenses essentielles mensuelles';

  @override
  String get navWealth => 'Patrimoine';

  @override
  String get navWealthRaccoon => 'Compte du butin';

  @override
  String get wealthChartTitle => 'Patrimoine net au fil du temps';

  @override
  String get wealthMoveTitle => 'Ce qui a fait bouger votre patrimoine';

  @override
  String get wealthMoveIntro =>
      'Le changement de chaque mois, réparti entre l\'argent gardé sur les revenus après dépenses et les variations de prix des placements. Choisissez un mois pour ses chiffres.';

  @override
  String wealthChangeOverPeriod(String amount) {
    return '$amount sur la période';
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
    return '$month : patrimoine $change, de $start à $end. Gardé sur les revenus : $saved. Marché : $market.';
  }

  @override
  String get wealthLegendCash => 'Liquidités';

  @override
  String get wealthLegendInvestments => 'Placements';

  @override
  String get wealthLegendHome => 'Logement';

  @override
  String get wealthLegendPension => 'Retraite';

  @override
  String get wealthLegendDebts => 'Dettes';

  @override
  String get wealthMoveKept => 'Gardé sur les revenus';

  @override
  String get wealthMoveMarket => 'Marché';

  @override
  String get wealthNoHistory =>
      'Pas encore assez d\'historique de soldes pour cette période.';

  @override
  String get wealthNoMonthMove =>
      'Il faut le mois précédent pour répartir la variation.';

  @override
  String get investmentValues => 'Valeurs du portefeuille';

  @override
  String investmentPaidIn(String amount) {
    return 'Versé $amount';
  }

  @override
  String get investmentHoldingColumn => 'Titre';

  @override
  String get investmentValueColumn => 'Valeur';

  @override
  String get investmentReturnColumn => 'Par rapport au versé';

  @override
  String get investmentImportAvanza => 'Importer l\'export Avanza';

  @override
  String get investmentUpdateValue => 'Mettre à jour la valeur';

  @override
  String get investmentImportTitle => 'Importer les titres';

  @override
  String investmentImportMessage(String count, String value, String delta) {
    return '$count titres valant $value. Une variation de $delta sera enregistrée pour que le solde corresponde.';
  }

  @override
  String get investmentPostChange => 'Enregistrer';

  @override
  String investmentImportFailed(String reason) {
    return 'Ce fichier n\'est pas un export de titres Avanza : $reason';
  }

  @override
  String get investmentNoHoldings =>
      'Aucun titre importé. Importez un export Avanza ou mettez la valeur à jour.';

  @override
  String get investmentValueUpdated => 'Valeur mise à jour';

  @override
  String get investmentAlreadyAtValue => 'Le compte affiche déjà cette valeur';

  @override
  String get investmentNewValue => 'Nouvelle valeur';

  @override
  String get homeEquity => 'Valeur nette du logement';

  @override
  String get homeTrack => 'Suivre comme logement';

  @override
  String get homeStopTracking => 'Arrêter le suivi';

  @override
  String get homeSettings => 'Paramètres du logement';

  @override
  String get homeMortgage => 'Prêt immobilier';

  @override
  String get homeNoMortgage => 'Aucun prêt lié';

  @override
  String get homeAssociationDebt => 'Part de la dette de l\'association';

  @override
  String homeEquityAmount(String amount) {
    return 'Valeur nette $amount';
  }

  @override
  String get homeLoanPart => 'Prêt';

  @override
  String get homeAssociationPart => 'Association';

  @override
  String get homeYourPart => 'Votre part';

  @override
  String get currencyEffectTitle => 'Effet de change';

  @override
  String currencyEffectSpent(String amount) {
    return 'Dépensé $amount';
  }

  @override
  String currencyEffectReceived(String amount) {
    return 'Reçu $amount';
  }

  @override
  String currencyEffectRate(String amount) {
    return 'Taux de change $amount';
  }

  @override
  String currencyEffectFell(String currency, String percent, String primary) {
    return 'Le $currency a perdu $percent % face au $primary sur la période.';
  }

  @override
  String currencyEffectRose(String currency, String percent, String primary) {
    return 'Le $currency a gagné $percent % face au $primary sur la période.';
  }

  @override
  String currencyEffectSteady(String currency, String primary) {
    return 'Le $currency est resté stable face au $primary sur la période.';
  }

  @override
  String get currencyEffectUnavailable =>
      'Aucun taux de change pour cette période : l\'effet de change est masqué.';

  @override
  String get navReview => 'Revue';

  @override
  String get reviewBankTitle => 'Les comptes correspondent à la banque';

  @override
  String get reviewBankClear => 'Tous les comptes correspondent';

  @override
  String reviewBankPending(int count) {
    return '$count à vérifier';
  }

  @override
  String reviewBankAttention(int count) {
    return '$count diffèrent de la banque';
  }

  @override
  String get reviewUncategorisedTitle => 'Opérations sans catégorie';

  @override
  String get reviewUncategorisedClear => 'Tout a une catégorie';

  @override
  String reviewUncategorisedCount(int count) {
    return '$count à catégoriser';
  }

  @override
  String get reviewShowTransactions => 'Voir les opérations';

  @override
  String get reviewUnusualTitle => 'Dépenses inhabituelles';

  @override
  String get reviewUnusualClear => 'Rien d’inhabituel';

  @override
  String reviewUnusualCount(int count) {
    return '$count nettement au-dessus de l’habitude';
  }

  @override
  String reviewUnusualLine(String amount, String payee, String usual) {
    return '$amount chez $payee, d’habitude $usual';
  }

  @override
  String get reviewBudgetsTitle => 'Bilan des budgets';

  @override
  String reviewBudgetsSummary(int onTrack, int counted) {
    return '$onTrack sur $counted dans les clous';
  }

  @override
  String get reviewBudgetsNone => 'Aucun budget n’avait de plafond';

  @override
  String get reviewLoading => 'Chargement…';

  @override
  String get reviewNetWorthTitle => 'Patrimoine net';

  @override
  String reviewNetWorthChange(String change) {
    return '$change sur le mois';
  }

  @override
  String get reviewCloseMonth => 'Clôturer le mois';

  @override
  String reviewClosedOn(String month, String date) {
    return '$month clôturé le $date';
  }

  @override
  String get reviewReopen => 'Rouvrir';

  @override
  String get reviewRecapTitle => 'Par rapport à l’habitude';

  @override
  String get recapShowAll => 'Tout afficher';

  @override
  String get recapShowFewer => 'Afficher moins';

  @override
  String get moreStatusReview => 'Vérifier le mois';

  @override
  String recapKept(String month, String amount) {
    return '$month est bouclé. Vous avez gardé $amount.';
  }

  @override
  String recapKeptBest(String month, String amount, String since) {
    return '$month est bouclé. Vous avez gardé $amount, votre meilleur mois depuis $since !';
  }

  @override
  String recapSpentMore(String month, String amount) {
    return '$month est bouclé. Vous avez dépensé $amount de plus que ce qui est entré.';
  }

  @override
  String get recapAboutUsual => 'Dans l’habitude';

  @override
  String get recapBestThisYear => 'Meilleur de l’année';

  @override
  String get recapNewThisMonth => 'Nouveau ce mois-ci';

  @override
  String recapMoreThanUsual(int percent) {
    return '$percent % de plus que d’habitude';
  }

  @override
  String recapLessThanUsual(int percent) {
    return '$percent % de moins que d’habitude';
  }

  @override
  String get recapEarlierMonth => 'Mois précédent';

  @override
  String get recapLaterMonth => 'Mois suivant';

  @override
  String get recapSwipeHint => 'Glissez pour les mois précédents';

  @override
  String ruleSuggestionPrompt(String payee, String category) {
    return 'Vous avez classé $payee dans $category deux fois. Le faire à chaque fois ?';
  }

  @override
  String get ruleSuggestionMake => 'En faire une règle';

  @override
  String get ruleSuggestionNotNow => 'Pas maintenant';

  @override
  String get ruleSuggestionStemLabel => 'Le nom contient';

  @override
  String ruleSuggestionCreated(String payee, String category) {
    return 'Règle créée : $payee ira désormais dans $category.';
  }

  @override
  String ruleSuggestionFailed(String error) {
    return 'Impossible de créer la règle : $error';
  }

  @override
  String get householdSplitTitle => 'Partage du foyer';

  @override
  String get householdSplitSubtitle =>
      'Dépenses partagées, qui a payé et ce qui reste à rembourser';

  @override
  String get householdSplitSettings => 'Réglages du partage';

  @override
  String get householdSplitTagLabel => 'Étiquette partagée';

  @override
  String householdSplitRatioLabel(String name) {
    return 'Part de $name';
  }

  @override
  String get householdSplitRatioHint =>
      'Poids relatifs : 60 et 40 donnent 60/40.';

  @override
  String get householdSplitMonthPrevious => 'Mois précédent';

  @override
  String get householdSplitMonthNext => 'Mois suivant';

  @override
  String householdSplitTotals(String paid, String share) {
    return 'Payé $paid · part juste $share';
  }

  @override
  String get householdSplitEmptyMonth => 'Aucune dépense partagée ce mois-ci.';

  @override
  String householdSplitPaidBy(String name) {
    return 'Payé par $name';
  }

  @override
  String get householdSplitNoPayer =>
      'Pas de payeur : le compte n\'a pas de propriétaire';

  @override
  String householdSplitOwesYou(String name, String amount) {
    return '$name vous doit $amount';
  }

  @override
  String householdSplitYouOwe(String name, String amount) {
    return 'Vous devez $amount à $name';
  }

  @override
  String get householdSplitSettled => 'Tout est réglé. Rien à payer.';

  @override
  String get householdSplitSettleUp => 'Régler';

  @override
  String householdSplitSettleConfirmTitle(String name) {
    return 'Régler avec $name ?';
  }

  @override
  String householdSplitSettleConfirmBody(
    String amount,
    String from,
    String to,
  ) {
    return 'Transfère $amount de $from vers $to, étiqueté settlement.';
  }

  @override
  String householdSplitSettledSnack(String amount) {
    return '$amount réglé.';
  }

  @override
  String get householdSplitNoSettleAccount =>
      'Aucun des deux n\'a de compte courant pour régler.';

  @override
  String get householdSplitSettleFailed =>
      'Impossible d\'enregistrer le règlement.';

  @override
  String get householdSplitNeedsTwo =>
      'Ajoutez une deuxième personne pour partager les frais.';

  @override
  String get importStatement => 'Importer un relevé';

  @override
  String get importStatementChooseFile => 'Choisir un export bancaire';

  @override
  String get importStatementAccount => 'Compte';

  @override
  String get importStatementNotRecognised =>
      'FireRaccoon ne reconnaît pas ce fichier. Il lit les exports de Handelsbanken, Revolut, Bank Norwegian et Avanza.';

  @override
  String get importStatementAlreadyInFirefly => 'Déjà dans Firefly';

  @override
  String get importStatementNew => 'Nouveau';

  @override
  String importStatementLikePayee(String payee) {
    return 'Comme $payee';
  }

  @override
  String get importStatementNoSuggestion =>
      'Aucun paiement similaire. Le texte de la banque est utilisé.';

  @override
  String importStatementCounts(int existing, int fresh) {
    return '$existing déjà dans Firefly, $fresh nouvelles';
  }

  @override
  String importStatementSkipped(int count) {
    return '$count lignes écartées : en attente, autre devise ou illisibles';
  }

  @override
  String importStatementAddNew(int count) {
    return 'Ajouter $count';
  }

  @override
  String importStatementAdded(int count) {
    return '$count transactions ajoutées.';
  }

  @override
  String importStatementStopped(int added, String error) {
    return 'Arrêté après $added transactions : $error';
  }

  @override
  String get importStatementNothingNew =>
      'Chaque ligne de ce relevé est déjà dans Firefly.';

  @override
  String get accountDetails => 'Détails du compte';

  @override
  String get categoriesTagsTitle => 'Catégories et étiquettes';

  @override
  String get categoriesTagsSubtitle =>
      'Classez vos dépenses par catégorie et par étiquettes personnalisées.';

  @override
  String get categoriesTabLabel => 'Catégories';

  @override
  String get sideMenuAddContainer => 'Nouveau conteneur';

  @override
  String get sideMenuEditContainer => 'Modifier le conteneur';

  @override
  String get sideMenuContainerName => 'Nom du conteneur';

  @override
  String get sideMenuContainerNameHint => 'ex. Rapports, Personnel, Outils';

  @override
  String get sideMenuContainerIcon => 'Icône du conteneur';

  @override
  String get sideMenuCollapsibleContainer => 'Conteneur repliable';

  @override
  String get sideMenuCollapsibleHelp =>
      'Permet de replier et de déployer les éléments avec une flèche';

  @override
  String get sideMenuReset => 'Réinitialiser';

  @override
  String get sideMenuResetTitle =>
      'Réinitialiser la disposition du menu latéral';

  @override
  String get sideMenuResetMessage =>
      'Voulez-vous vraiment rétablir la disposition par défaut du menu latéral ?';

  @override
  String get sideMenuLayoutTitle => 'Disposition du menu latéral';

  @override
  String get sideMenuLayoutSubtitle =>
      'Réorganisez les éléments en appuyant longuement ou en faisant glisser les lignes dans un conteneur ou hors de celui-ci';

  @override
  String get sideMenuAddContainerAction => 'Ajouter un conteneur';

  @override
  String get sideMenuDeleteContainer => 'Supprimer le conteneur';

  @override
  String get sideMenuMoveOutOfContainer => 'Sortir du conteneur';

  @override
  String get sideMenuMoveIntoContainer => 'Déplacer dans un conteneur';

  @override
  String get sideMenuBadgeCollapsible => 'Repliable';

  @override
  String get sideMenuBadgeStatic => 'Section fixe';

  @override
  String get sideMenuIconFolder => 'Dossier';

  @override
  String get sideMenuIconDashboard => 'Tableau de bord';

  @override
  String get sideMenuIconWallet => 'Portefeuille';

  @override
  String get sideMenuIconScale => 'Balance';

  @override
  String get sideMenuIconArrows => 'Flèches';

  @override
  String get sideMenuIconTarget => 'Cible';

  @override
  String get sideMenuIconPiggyBank => 'Tirelire';

  @override
  String get sideMenuIconRepeat => 'Répéter';

  @override
  String get sideMenuIconPieChart => 'Camembert';

  @override
  String get sideMenuIconIncome => 'Revenus';

  @override
  String get sideMenuIconStore => 'Boutique';

  @override
  String get sideMenuIconSparkles => 'Étincelles';

  @override
  String get sideMenuIconHistory => 'Historique';

  @override
  String get sideMenuIconLayers => 'Calques';

  @override
  String get sideMenuIconList => 'Liste';

  @override
  String get sideMenuIconBookmark => 'Signet';

  @override
  String get sideMenuIconStar => 'Étoile';

  @override
  String get sideMenuIconBox => 'Boîte';

  @override
  String get sideMenuIconBriefcase => 'Mallette';

  @override
  String get sideMenuIconBank => 'Banque';

  @override
  String get sideMenuIconCoins => 'Pièces';

  @override
  String get sideMenuIconGrid => 'Grille';

  @override
  String get undoTitleLiabilityDeleted => 'Passif supprimé';

  @override
  String get navPayeesSubtitle =>
      'Commerces, personnes et entreprises qui reçoivent votre argent';

  @override
  String get newPayeeLabel => 'Nouveau bénéficiaire';

  @override
  String get deleteCategoryTitle => 'Supprimer la catégorie';

  @override
  String deleteCategoryMessage(String name) {
    return 'Voulez-vous vraiment supprimer la catégorie « $name » ? Elle sera retirée de toutes les transactions.';
  }

  @override
  String get deleteTagTitle => 'Supprimer l\'étiquette';

  @override
  String deleteTagMessage(String name) {
    return 'Voulez-vous vraiment supprimer l\'étiquette « $name » ? Elle sera retirée de toutes les transactions.';
  }

  @override
  String failedToDeleteCategory(String error) {
    return 'Échec de la suppression de la catégorie : $error';
  }

  @override
  String failedToDeleteTag(String error) {
    return 'Échec de la suppression de l\'étiquette : $error';
  }

  @override
  String get categoryNameLabel => 'Nom de la catégorie';

  @override
  String get tagNameLabel => 'Nom de l\'étiquette';

  @override
  String get payeeNameLabel => 'Nom du bénéficiaire ou de la destination';

  @override
  String get notesOptional => 'Notes (facultatif)';

  @override
  String get descriptionOptional => 'Description (facultatif)';

  @override
  String get accountTypeLabel => 'Type de compte';

  @override
  String get accountTypeAsset => 'Compte d\'actif';

  @override
  String get accountTypeExpense => 'Compte de dépenses';

  @override
  String get accountTypeRevenue => 'Compte de recettes';

  @override
  String get accountTypeLiability => 'Compte de passif';

  @override
  String get currencyLabel => 'Devise';

  @override
  String get fireflyAssetRoleLabel => 'Rôle de l\'actif dans Firefly';

  @override
  String get liabilitySubtypeLabel => 'Sous-type de passif';

  @override
  String get creditCardSubtype => 'Carte de crédit';

  @override
  String get directionLabel => 'Sens';

  @override
  String get directionOwe => 'Je dois (crédit)';

  @override
  String get directionOwed => 'On me doit (débit)';

  @override
  String get customClassificationLabel => 'Classement personnalisé';

  @override
  String get customClassificationHelp =>
      'Détermine la section où ce compte apparaît';

  @override
  String get savingsAccountsGroup => 'Comptes d\'épargne';

  @override
  String get creditCardsGroup => 'Cartes de crédit';

  @override
  String get investmentAccountsGroup => 'Comptes d\'investissement';

  @override
  String get loansLiabilitiesGroup => 'Prêts (passifs)';

  @override
  String get openingBalanceLabel => 'Solde d\'ouverture';

  @override
  String get virtualBalanceLabel => 'Solde virtuel';

  @override
  String get virtualBalanceHelp =>
      'Solde personnalisé utilisé dans les calculs';

  @override
  String get accountNumberField => 'Numéro de compte';

  @override
  String get activeAccountTitle => 'Compte actif';

  @override
  String get includeInNetWorthTitle => 'Inclure dans le patrimoine net';

  @override
  String get interestRateLabel => 'Taux d\'intérêt (%)';

  @override
  String get interestPeriodLabel => 'Période d\'intérêt';

  @override
  String get accountOwnerLabel => 'Titulaire du compte';

  @override
  String get inactiveAccountsHelp =>
      'Les comptes inactifs sont masqués dans les vues par défaut';

  @override
  String get netWorthHelp => 'Inclure ce compte dans le patrimoine net total';

  @override
  String get bulkLinkConfirmTitle =>
      'Confirmer la liaison et l\'affectation groupées';

  @override
  String bulkLinkConfirmBody(
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  ) {
    return 'Vous allez affecter $targetType « $target » à $txCount transaction(s) correspondant à $sourceType « $source ».';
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
    return 'Vous allez affecter $targetType « $target » à $txCount transaction(s) et $recCount transaction(s) récurrente(s) correspondant à $sourceType « $source ».';
  }

  @override
  String get bulkLinkApplyAction => 'Appliquer la liaison groupée';

  @override
  String bulkLinkSuccess(int txCount) {
    return '$txCount transaction(s) liée(s) et mise(s) à jour !';
  }

  @override
  String bulkLinkSuccessRecurring(int recCount, int txCount) {
    return '$txCount transaction(s) et $recCount transaction(s) récurrente(s) liée(s) et mise(s) à jour !';
  }

  @override
  String get targetAttributeToAssign => 'Attribut cible à affecter';

  @override
  String get linkApplyAction => 'Appliquer le lien';

  @override
  String get linkApplyingAction => 'Application...';

  @override
  String linkSelectTarget(String type) {
    return 'Choisir la cible : $type';
  }

  @override
  String get linkChooseCategory => 'Choisir une catégorie...';

  @override
  String get linkChooseTag => 'Choisir une étiquette...';

  @override
  String get linkChooseBudget => 'Choisir un budget...';

  @override
  String failedToLoadCategories(String error) {
    return 'Échec du chargement des catégories : $error';
  }

  @override
  String failedToLoadTags(String error) {
    return 'Échec du chargement des étiquettes : $error';
  }

  @override
  String failedToLoadBudgets(String error) {
    return 'Échec du chargement des budgets : $error';
  }

  @override
  String get linkNotSelected => 'Non sélectionné';

  @override
  String get linkTargetToAssign => 'Cible à affecter :';

  @override
  String get linkImpactSummary => 'Résumé de l\'impact';

  @override
  String get linkMatchingTransactions => 'Transactions correspondantes :';

  @override
  String get linkMatchingRecurring =>
      'Transactions récurrentes correspondantes :';

  @override
  String get linkRecurringDisabled => '0 (désactivé)';

  @override
  String get linkApplyToRecurring =>
      'Appliquer aux transactions récurrentes et aux abonnements';

  @override
  String linkEntityTitle(String name, String type) {
    return 'Lier $type : « $name »';
  }

  @override
  String get linkAutoAssignTooltip => 'Lier ou affecter automatiquement...';

  @override
  String get personNameHint => 'ex. Alex, Sam, Léo';

  @override
  String customSplitTitle(String name) {
    return 'Répartition personnalisée : $name';
  }

  @override
  String get resetEqualSplit => 'Rétablir la répartition égale';

  @override
  String get saveSplit => 'Enregistrer la répartition';

  @override
  String filterChipAccountPayee(String value) {
    return 'Compte ou bénéficiaire : $value';
  }

  @override
  String filterChipSearch(String query) {
    return 'Recherche : « $query »';
  }

  @override
  String filterChipType(String type) {
    return 'Type : $type';
  }

  @override
  String get chartMarkerEndOfMonth => 'FdM';

  @override
  String get chartMarkerEndOfNextMonth => 'FdM+1';

  @override
  String get chartMarkerEnd => 'FIN';

  @override
  String get searchHintAccounts =>
      'Rechercher par nom de compte, type, rôle, IBAN ou numéro.';

  @override
  String get searchHintTransactions =>
      'Rechercher par description, compte, catégorie, étiquette ou note.';

  @override
  String get fileTypeBankExport => 'Export bancaire';

  @override
  String get fileTypeImages => 'Images';

  @override
  String historyDetailSubscriptionDeleted(String name) {
    return 'Abonnement supprimé « $name »';
  }

  @override
  String historyDetailSubscriptionCreated(String name) {
    return 'Abonnement créé « $name »';
  }

  @override
  String historyDetailSubscriptionUpdated(String name) {
    return 'Abonnement mis à jour « $name »';
  }

  @override
  String historyDetailRecurrenceDeleted(String name) {
    return 'Transaction récurrente supprimée « $name »';
  }

  @override
  String historyDetailRecurrenceCreated(String name) {
    return 'Transaction récurrente créée « $name »';
  }

  @override
  String historyDetailRecurrenceUpdated(String name) {
    return 'Transaction récurrente mise à jour « $name »';
  }

  @override
  String historyDetailAccountDeleted(String name) {
    return 'Compte supprimé « $name »';
  }

  @override
  String historyDetailAccountCreated(String name) {
    return 'Compte créé « $name »';
  }

  @override
  String historyDetailAccountRenamed(String from, String to) {
    return 'Nom du compte : $from -> $to';
  }

  @override
  String historyDetailBudgetDeleted(String name) {
    return 'Budget supprimé « $name »';
  }

  @override
  String historyDetailBudgetCreated(String name) {
    return 'Budget créé « $name »';
  }

  @override
  String historyDetailBudgetUpdated(String name) {
    return 'Budget mis à jour « $name »';
  }

  @override
  String historyDetailLiabilityDeleted(String name) {
    return 'Passif supprimé « $name »';
  }

  @override
  String historyDetailLiabilityCreated(String name) {
    return 'Passif créé « $name »';
  }

  @override
  String historyDetailPiggyBankCreated(String name) {
    return 'Tirelire créée « $name »';
  }

  @override
  String historyDetailPiggyBankUpdated(String name) {
    return 'Tirelire mise à jour « $name »';
  }

  @override
  String historyDetailPiggyBankDeleted(String name) {
    return 'Tirelire supprimée « $name »';
  }

  @override
  String historyDetailTransactionCreated(String description) {
    return 'Transaction créée « $description »';
  }

  @override
  String historyDetailTransactionUpdated(String description) {
    return 'Transaction mise à jour « $description »';
  }

  @override
  String historyDetailTransactionDeleted(String description) {
    return 'Transaction supprimée « $description »';
  }

  @override
  String historyDetailReconciled(String description) {
    return 'Rapprochée « $description »';
  }

  @override
  String historyDetailUnreconciled(String description) {
    return 'Non rapprochée « $description »';
  }

  @override
  String historyDetailProjectionMargin(String from, String to) {
    return 'Marge de projection : $from -> $to';
  }

  @override
  String historyDetailProjectionHorizon(String from, String to) {
    return 'Horizon de projection : $from -> $to';
  }

  @override
  String get historyDetailProjectionInclusion =>
      'Options d\'inclusion de la projection mises à jour';

  @override
  String historyDetailLanguage(String from, String to) {
    return 'Langue : $from -> $to';
  }

  @override
  String historyDetailFunMode(String from, String to) {
    return 'Mode amusant : $from -> $to';
  }

  @override
  String historyDetailTransactionPageSize(String from, String to) {
    return 'Taille de page des transactions : $from -> $to';
  }

  @override
  String historyDetailThemeMode(String from, String to) {
    return 'Mode du thème : $from -> $to';
  }

  @override
  String historyDetailThemePalette(String from, String to) {
    return 'Palette du thème : $from -> $to';
  }

  @override
  String historyDetailThemeAccent(String from, String to) {
    return 'Accent du thème : $from -> $to';
  }

  @override
  String historyRevertedText(String text) {
    return 'Annulé : $text';
  }

  @override
  String get searchHintBudgets =>
      'Rechercher par nom de budget ou de catégorie.';

  @override
  String get searchHintSubscriptions =>
      'Rechercher par nom d\'abonnement ou de catégorie.';

  @override
  String get searchHintPiggyBanks => 'Rechercher par nom de tirelire.';

  @override
  String get deletePayeeTitle => 'Supprimer le bénéficiaire';

  @override
  String get editPayeeTitle => 'Modifier le bénéficiaire';

  @override
  String get accountMismatchLiability =>
      'Ce compte est un passif dans Firefly III. Pour le classer comme compte d\'actif ou d\'investissement, modifiez son type.';

  @override
  String get accountMismatchAsset =>
      'Ce compte est un actif dans Firefly III. Pour le classer comme prêt (passif), modifiez son type.';

  @override
  String get accountTabBasic => 'De base';

  @override
  String get accountTabBanking => 'Bancaire';

  @override
  String get accountTabSettings => 'Paramètres';

  @override
  String get openingDateLabel => 'Date d\'ouverture';

  @override
  String get noPeopleConfiguredYet =>
      'Aucune personne configurée pour l\'instant. Ajoutez-les dans Paramètres → Personnes et propriété.';

  @override
  String failedToApplyLink(String error) {
    return 'Échec de l\'application du lien : $error';
  }

  @override
  String get activeFiltersLabel => 'Filtres actifs :';

  @override
  String filterChipReconciled(String value) {
    return 'Rapprochement : $value';
  }

  @override
  String get undoRepeatingMoreLines =>
      'Non annulé : cette transaction récurrente a plus de lignes que l\'entrée enregistrée, et l\'annuler les supprimerait.';

  @override
  String get undoAccountHoldsTransactions =>
      'Le compte contient des transactions, et le supprimer les supprimerait aussi. Supprimez-le depuis sa propre page si c\'est ce que vous voulez.';

  @override
  String undoCannotEmptyFields(String fields) {
    return 'Non annulé : Firefly III ne peut pas vider $fields via son API. Supprimez-le dans Firefly III lui-même.';
  }

  @override
  String get noPayeesCreateFirst =>
      'Aucun bénéficiaire trouvé. Créez votre premier bénéficiaire !';

  @override
  String noPayeesMatching(String query) {
    return 'Aucun bénéficiaire ne correspond à « $query ».';
  }

  @override
  String get newCategoryLabel => 'Nouvelle catégorie';

  @override
  String get newTagLabel => 'Nouvelle étiquette';

  @override
  String get noCategoriesCreateFirst =>
      'Aucune catégorie trouvée. Créez votre première catégorie !';

  @override
  String noCategoriesMatching(String query) {
    return 'Aucune catégorie ne correspond à « $query ».';
  }

  @override
  String get noTagsCreateFirst =>
      'Aucune étiquette trouvée. Créez votre première étiquette !';

  @override
  String noTagsMatching(String query) {
    return 'Aucune étiquette ne correspond à « $query ».';
  }

  @override
  String noPiggyBanksMatching(String query) {
    return 'Aucune tirelire ne correspond à « $query ».';
  }

  @override
  String failedToDeletePayee(String error) {
    return 'Échec de la suppression du bénéficiaire : $error';
  }

  @override
  String get confirmUnreconcileBody =>
      'Voulez-vous vraiment marquer cette transaction comme non rapprochée ?';

  @override
  String get confirmReconcileBody =>
      'Voulez-vous vraiment marquer cette transaction comme rapprochée ?';

  @override
  String loadMcpKeysFailed(String error) {
    return 'Échec du chargement des clés d\'agent MCP : $error';
  }

  @override
  String get inactiveShownStatus => 'Inactifs : affichés';

  @override
  String get inactiveHiddenStatus => 'Inactifs : masqués';

  @override
  String get ownerSharePercentHint =>
      'Définissez la part en pourcentage de chaque titulaire (le total doit être de 100 %) :';

  @override
  String writeAheadResultFailed(String created, String failed) {
    return 'Écriture anticipée : $created créées, $failed en échec';
  }

  @override
  String get passwordChangeEndsKeys =>
      'Le changer met aussi fin aux clés d\'agent créées avec l\'ancien mot de passe.';

  @override
  String get mcpKeyIssuedBodyServer =>
      'Envoyez cette clé au serveur comme jeton bearer. Elle est déjà remplie dans les détails ci-dessous. Vous pourrez la rouvrir plus tard depuis cette liste.';

  @override
  String get mcpServerHint =>
      'Ce serveur répond lui-même aux agents, y compris si vous utilisez un navigateur.';

  @override
  String undoPartlyRestored(int count, String error) {
    return 'Le compte est de retour, mais $count des lignes supprimées avec lui manquent encore. Annulez cette entrée dans l\'historique pour réessayer. Réponse de Firefly III : $error';
  }

  @override
  String undoFilesNotRestored(int count, String error) {
    return 'La transaction est de retour, mais $count de ses fichiers ont été refusés. Réponse de Firefly III : $error';
  }

  @override
  String nameAlreadyExists(String name) {
    return '« $name » existe déjà.';
  }

  @override
  String couldNotSave(String error) {
    return 'Enregistrement impossible : $error';
  }

  @override
  String get editCategory => 'Modifier la catégorie';

  @override
  String get editTag => 'Modifier l’étiquette';

  @override
  String get linkDialogHint =>
      'Attribue automatiquement un budget, une catégorie ou une étiquette aux transactions correspondantes.';

  @override
  String get sideMenuNewContainer => 'Nouveau conteneur';

  @override
  String get passwordNeededForLogin =>
      'Un mot de passe ne peut pas être supprimé tant que la connexion par mot de passe est exigée.';

  @override
  String get passwordNotSavedByServer =>
      'Le serveur n’a pas enregistré le nouveau mot de passe.';

  @override
  String get serverNotConnected => 'Non connecté au serveur FireRaccoon.';

  @override
  String get agentKeyNotYours =>
      'Seul son propriétaire ou un administrateur peut modifier cette clé.';

  @override
  String get agentKeySignInFirst =>
      'Connectez-vous pour créer une clé d’agent.';

  @override
  String get backupsUnavailable =>
      'Les sauvegardes nécessitent une connexion à Firefly III et un emplacement où les conserver.';

  @override
  String get backupNothingToRestore =>
      'Cette sauvegarde ne contient rien qui puisse être restauré.';

  @override
  String accountNotFound(String name) {
    return 'Le compte « $name » est introuvable.';
  }

  @override
  String get settingsPassphraseWrong =>
      'Phrase secrète incorrecte, ou fichier endommagé.';

  @override
  String get settingsFileNotReadable =>
      'ce n’est pas un fichier de paramètres que cette version de FireRaccoon peut lire.';

  @override
  String get undoLinesChanged =>
      'Non annulé : des lignes ont été ajoutées ou supprimées ici depuis, et cela les annulerait aussi.';

  @override
  String get serverSetupCode => 'Code d’installation';

  @override
  String get serverSetupCodeHint =>
      'Le serveur l’affiche dans son journal au démarrage (docker logs fireraccoon).';

  @override
  String get undoNotConnected => 'Pas de connexion à Firefly III.';

  @override
  String get undoOnlyTheAccount =>
      'Le compte est de retour, mais pas ses opérations : il y en avait trop pour les conserver.';

  @override
  String get deletionLosesTitle => 'Tout ne pourra pas être rétabli';

  @override
  String get credentialsNotSaved =>
      'Connecté, mais cet appareil a refusé d’enregistrer la connexion. Il faudra la saisir à nouveau la prochaine fois.';

  @override
  String get loginPasswordsUnread =>
      'Impossible de lire les mots de passe sur cet appareil. Déverrouillez son trousseau, puis réessayez.';

  @override
  String undoFilesNotKept(String names) {
    return 'Ces fichiers étaient trop volumineux pour être conservés et ne sont pas revenus : $names';
  }

  @override
  String deletionLosesFiles(String names) {
    return 'L’historique ne peut pas conserver ces fichiers, qui seront définitivement perdus : $names. Supprimer quand même ?';
  }

  @override
  String deletionLosesRows(int count) {
    return 'Ce compte contient trop de données pour être conservées. L’historique peut rétablir le compte, mais ses $count opérations seront définitivement perdues. Supprimer quand même ?';
  }

  @override
  String householdSplitOtherCurrency(int count) {
    return 'Non comptées, car dans une autre devise : $count';
  }

  @override
  String moreTransactions(int count) {
    return '…et $count de plus';
  }

  @override
  String get columnHeaderHint =>
      'Glissez pour déplacer. Au clavier, Gauche et Droite déplacent la colonne, et avec Maj elles changent sa largeur.';

  @override
  String get columnMoveLeft => 'Déplacer à gauche';

  @override
  String get columnMoveRight => 'Déplacer à droite';

  @override
  String get columnWiden => 'Élargir';

  @override
  String get columnNarrow => 'Rétrécir';

  @override
  String clipboardClearsSoon(int minutes) {
    return 'Effacé du presse-papiers dans $minutes minutes.';
  }

  @override
  String totalsLeaveOut(String currencies) {
    return 'Non compté dans les totaux : $currencies. Firefly III n’a pas de taux de change pour cet argent.';
  }
}
