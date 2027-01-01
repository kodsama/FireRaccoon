// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'FireRaccoon';

  @override
  String get appTagline => 'O bandido mais brilhante para o seu orçamento.';

  @override
  String get appNameFire => 'Fire';

  @override
  String get appNameRaccoon => 'Raccoon';

  @override
  String get navDashboard => 'Painel';

  @override
  String get navDashboardShort => 'Painel';

  @override
  String get navAccounts => 'Contas';

  @override
  String get navTransactions => 'Transações';

  @override
  String get navBudgets => 'Orçamentos';

  @override
  String get navPayees => 'Beneficiários';

  @override
  String get navCategoriesTags => 'Categorias e etiquetas';

  @override
  String get navSubscriptions => 'Subscrições e recorrências';

  @override
  String get navPiggyBanks => 'Mealheiros';

  @override
  String get navLiabilities => 'Passivos';

  @override
  String get navProjection => 'Projeção';

  @override
  String get navPrognosis => 'Previsão';

  @override
  String get navSettings => 'Definições';

  @override
  String get netWorth => 'Património líquido';

  @override
  String get search => 'Pesquisar...';

  @override
  String get loading => 'A carregar…';

  @override
  String get fireflyUser => 'Utilizador Firefly';

  @override
  String get fireflyConnected => 'Firefly III · ligado';

  @override
  String get fireflyDisconnected => 'Firefly III · desligado';

  @override
  String get fireflyConnectionChecking => 'Firefly III · a verificar…';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get settingsSubtitle =>
      'Deixe do seu jeito e mantenha tudo funcionando';

  @override
  String get makeItYours => 'Deixe do seu jeito';

  @override
  String get languageAndFormats => 'Idioma e formatos';

  @override
  String get historySection => 'Histórico';

  @override
  String appVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get language => 'Idioma';

  @override
  String get selectLanguage => 'Selecionar idioma';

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
  String get defaultCurrency => 'Moeda predefinida';

  @override
  String get selectCurrency => 'Selecionar moeda';

  @override
  String get primaryCurrencyChangeWarning =>
      'O Firefly III pode recalcular valores armazenados quando a moeda predefinida muda.';

  @override
  String primaryCurrencyChanged(String code) {
    return 'Moeda predefinida definida como $code';
  }

  @override
  String failedToSetPrimaryCurrency(String error) {
    return 'Falha ao definir a moeda predefinida: $error';
  }

  @override
  String get primaryCurrencyCurrent => 'Atual';

  @override
  String get changePrimaryCurrencyTitle => 'Alterar moeda predefinida';

  @override
  String changePrimaryCurrencyMessage(String code, String warning) {
    return 'Alterar a moeda predefinida para $code? $warning';
  }

  @override
  String get changePrimaryCurrencyConfirm => 'Alterar';

  @override
  String get connectToFireflyToLoad => 'Ligue o Firefly III para carregar';

  @override
  String get managedInFirefly => 'Gerido no Firefly III';

  @override
  String get appearance => 'Aparência';

  @override
  String get raccoonMode => 'Modo Raccoon';

  @override
  String get themeStyle => 'Estilo do tema';

  @override
  String get navGroupMoney => 'O seu dinheiro';

  @override
  String get navGroupPlaces => 'Onde está';

  @override
  String get navGroupTidy => 'Manter em ordem';

  @override
  String get navTabHome => 'Início';

  @override
  String get navTabActivity => 'Atividade';

  @override
  String get navTabMore => 'Mais';

  @override
  String get moreNote =>
      'O resto fica aqui. Segure qualquer bloco para fixá-lo na barra de abas.';

  @override
  String moreStatusLowPoint(String amount) {
    return 'Ponto baixo $amount';
  }

  @override
  String moreStatusNet(String amount) {
    return 'Líquido $amount';
  }

  @override
  String moreStatusOwe(String amount) {
    return 'Deve $amount';
  }

  @override
  String moreStatusPutAside(String amount) {
    return '$amount guardados';
  }

  @override
  String moreStatusBudgets(String spent, String budgeted) {
    return '$spent de $budgeted';
  }

  @override
  String moreStatusSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assinaturas',
      one: '1 assinatura',
    );
    return '$_temp0';
  }

  @override
  String moreStatusPayees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count beneficiários',
      one: '1 beneficiário',
    );
    return '$_temp0';
  }

  @override
  String moreStatusCategories(int categories, int tags) {
    return '$categories categorias, $tags etiquetas';
  }

  @override
  String get moreStatusHistory => 'Desfazer e refazer';

  @override
  String get moreStatusSettings => 'Formatos, servidor, backups';

  @override
  String get navTabAdd => 'Adicionar uma transação';

  @override
  String get greetingMorning => 'Bom dia';

  @override
  String get greetingAfternoon => 'Boa tarde';

  @override
  String get greetingEvening => 'Boa noite';

  @override
  String get addButton => 'Adicionar';

  @override
  String get textSize => 'Tamanho do texto';

  @override
  String get textSizeSubtitle =>
      'Texto maior em todo o lado. O layout ajusta-se.';

  @override
  String get textSizeStandard => 'Padrão';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeLarger => 'Maior';

  @override
  String get themeStyleSubtitle =>
      'Escolha uma paleta, cor de destaque e brilho. As alterações aplicam-se de imediato.';

  @override
  String get systemDefault => 'Predefinição do sistema';

  @override
  String get themeBrightness => 'Brilho';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themePalette => 'Paleta';

  @override
  String get paletteClassic => 'Clássica';

  @override
  String get paletteSpectrum => 'Espectro';

  @override
  String get paletteRaccoon => 'Guaxinim';

  @override
  String get themeAccentColor => 'Cor de destaque';

  @override
  String get themePreview => 'Pré-visualização';

  @override
  String get done => 'Concluído';

  @override
  String get accentGreen => 'Verde';

  @override
  String get accentTeal => 'Azul-petróleo';

  @override
  String get accentBlue => 'Azul';

  @override
  String get accentOrange => 'Laranja';

  @override
  String get accentRed => 'Vermelho';

  @override
  String get accentViolet => 'Violeta';

  @override
  String get accentLime => 'Lima';

  @override
  String get accentSky => 'Céu';

  @override
  String get accentCharcoal => 'Carvão';

  @override
  String get accentSilver => 'Prata';

  @override
  String get accentTan => 'Bege';

  @override
  String get accentAmber => 'Âmbar';

  @override
  String get accentSlate => 'Ardósia';

  @override
  String get accentMidnight => 'Meia-noite';

  @override
  String get accentSmoke => 'Fumaça';

  @override
  String get accentPearl => 'Pérola';

  @override
  String get backendConnection => 'Ligação ao backend (Firefly III)';

  @override
  String get serverUrl => 'URL do servidor';

  @override
  String get notConnected => 'Não ligado';

  @override
  String get oauth2Connection => 'Ligação OAuth2';

  @override
  String get personalAccessToken => 'Token de acesso pessoal';

  @override
  String get notSet => 'Não definido';

  @override
  String get disconnect => 'Desligar';

  @override
  String get fireflyConnectionTitle => 'Ligação Firefly III';

  @override
  String get serverUrlLabel =>
      'URL do servidor (ex. https://firefly.o-meu-dominio.com)';

  @override
  String get allowHttpConnections => 'Permitir ligações HTTP';

  @override
  String get authenticationMethod => 'Método de autenticação';

  @override
  String get oauth2 => 'OAuth2';

  @override
  String get oauthClientId => 'ID do cliente OAuth';

  @override
  String get testConnection => 'Testar ligação';

  @override
  String get connectionSuccessful => 'Ligação bem-sucedida!';

  @override
  String get connectionFailed => 'Falha na ligação. Verifique o URL e o token.';

  @override
  String get loginViaBrowser => 'Iniciar sessão no navegador';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String errorGeneric(String error) {
    return 'Erro: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'Erro ao carregar dados: $error';
  }

  @override
  String get tabInsights => 'Resumo';

  @override
  String get tabAccounts => 'Contas';

  @override
  String get tabFocus => 'Foco';

  @override
  String get totalBalance => 'Saldo total';

  @override
  String incomeMonth(String month) {
    return 'Receitas · $month';
  }

  @override
  String spendingMonth(String month) {
    return 'Despesas · $month';
  }

  @override
  String savedMonth(String month) {
    return 'Poupado · $month';
  }

  @override
  String get stash => 'Esconderijo';

  @override
  String get snatched => 'Apanhado';

  @override
  String get burnt => 'Queimado';

  @override
  String get navDashboardRaccoon => 'O Esconderijo';

  @override
  String get navDashboardShortRaccoon => 'Ninho';

  @override
  String get navAccountsRaccoon => 'Esconderijos';

  @override
  String get navTransactionsRaccoon => 'Diário de golpes';

  @override
  String get navBudgetsRaccoon => 'Planos de tesouro';

  @override
  String get navSubscriptionsRaccoon => 'Assaltos recorrentes';

  @override
  String get navPiggyBanksRaccoon => 'Mini esconderijos';

  @override
  String get navProjectionRaccoon => 'Tesouro de cristal';

  @override
  String get navPrognosisRaccoon => 'Saque do fim do mês';

  @override
  String get navSettingsRaccoon => 'Regras do ninho';

  @override
  String get netWorthRaccoon => 'Tesouro total';

  @override
  String get searchRaccoon => 'Farejar…';

  @override
  String get accountsTitleRaccoon => 'Esconderijos';

  @override
  String get transactionsTitleRaccoon => 'Diário de golpes';

  @override
  String get budgetsTitleRaccoon => 'Planos de tesouro';

  @override
  String get projectionTitleRaccoon => 'Tesouro de cristal';

  @override
  String get settingsTitleRaccoon => 'Regras do ninho';

  @override
  String get tabInsightsRaccoon => 'Intel de saque';

  @override
  String get tabAccountsRaccoon => 'Esconderijos';

  @override
  String get tabFocusRaccoon => 'QG dos golpes';

  @override
  String get totalBalanceRaccoon => 'Esconderijo cheio';

  @override
  String incomeMonthRaccoon(String month) {
    return 'Apanhado · $month';
  }

  @override
  String spendingMonthRaccoon(String month) {
    return 'Queimado · $month';
  }

  @override
  String savedMonthRaccoon(String month) {
    return 'Guardado · $month';
  }

  @override
  String get cashFlowRaccoon => 'Fluxo de saque';

  @override
  String get whereMoneyGoesRaccoon => 'Para onde vai o saque';

  @override
  String get recentActivityRaccoon => 'Golpes recentes';

  @override
  String get yourAccountsRaccoon => 'Os teus esconderijos';

  @override
  String get budgetsAtGlanceRaccoon => 'Tesouro num relance';

  @override
  String get viewAllAccountsRaccoon => 'Todos os esconderijos';

  @override
  String get assetAccountsRaccoon => 'Esconderijos de tesouro';

  @override
  String get liabilityAccountsRaccoon => 'Dívidas & IOU';

  @override
  String get stocksAndFundsAccountsRaccoon => 'Esconderijos de mercado';

  @override
  String get allAccountsRaccoon => 'Todos os esconderijos';

  @override
  String get accountsRaccoon => 'Esconderijos';

  @override
  String get newTransactionRaccoon => 'Planear um golpe';

  @override
  String get editTransactionRaccoon => 'Editar golpe';

  @override
  String transactionsCountRaccoon(int count) {
    return '$count golpes';
  }

  @override
  String get oneTransactionRaccoon => '1 golpe';

  @override
  String get transactionTypeDepositRaccoon => 'Saque';

  @override
  String get transactionTypeWithdrawalRaccoon => 'Queima';

  @override
  String get transactionTypeTransferRaccoon => 'Troca de esconderijo';

  @override
  String get expenseLabelRaccoon => 'Queima';

  @override
  String get spentRaccoon => 'Queimado';

  @override
  String get newBudgetRaccoon => 'Novo plano de tesouro';

  @override
  String get projectedBalanceRaccoon => 'Tesouro futuro';

  @override
  String get piggyBankRaccoon => 'Mini-esconderijo';

  @override
  String get transfersRaccoon => 'Trocas de esconderijo';

  @override
  String get expensesFilterRaccoon => 'Queimas';

  @override
  String get noTransactionsYetRaccoon => 'Nenhum golpe ainda';

  @override
  String get lookingAheadRaccoon => 'Espiar o futuro';

  @override
  String get openProjectionRaccoon => 'Ver o futuro';

  @override
  String get editAccountRaccoon => 'Editar esconderijo';

  @override
  String get accountNameRaccoon => 'Nome do esconderijo';

  @override
  String get filterAccountRaccoon => 'Filtrar esconderijo';

  @override
  String get sourceAccountRaccoon => 'Do esconderijo';

  @override
  String get destinationAccountRaccoon => 'Para o esconderijo';

  @override
  String get totalSpentPeriodRaccoon => 'Total queimado no período';

  @override
  String get totalIncomePeriodRaccoon => 'Total apanhado no período';

  @override
  String get totalTransferredPeriodRaccoon => 'Total movido neste período';

  @override
  String get newAccount => 'Nova conta';

  @override
  String get newLiability => 'Novo passivo';

  @override
  String get newExpense => 'Nova despesa';

  @override
  String get newAccountRaccoon => 'Novo esconderijo';

  @override
  String get newLiabilityRaccoon => 'Nova dívida';

  @override
  String get newExpenseRaccoon => 'Planear uma queima';

  @override
  String get income => 'Receitas';

  @override
  String get spending => 'Despesas';

  @override
  String get saved => 'Poupado';

  @override
  String get cashFlow => 'Fluxo de caixa';

  @override
  String get whereMoneyGoes => 'Para onde vai o dinheiro';

  @override
  String get moneyFlowTitle => 'De onde veio, para onde foi';

  @override
  String get pulseSafeToSpend => 'Pode gastar';

  @override
  String get pulseIncomeSupports => 'O que os seus rendimentos permitem';

  @override
  String pulseShortfall(String amount) {
    return 'As despesas ultrapassam os rendimentos em $amount por mês.';
  }

  @override
  String pulsePerDay(String amount) {
    return '$amount por dia';
  }

  @override
  String pulseUntil(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'daqui a $days dias',
      one: 'daqui a 1 dia',
    );
    return 'até $date, $_temp0';
  }

  @override
  String get pulseEverydayAccount => 'Conta do dia a dia';

  @override
  String pulseSavedInJar(String amount) {
    return '$amount guardados no pote';
  }

  @override
  String pulseSafeHero(String amount, String date) {
    return '$amount por dia pode gastar até $date';
  }

  @override
  String pulseNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'para os próximos $days dias',
      one: 'para o próximo dia',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgets => 'Orçamentos este mês';

  @override
  String pulseBudgetsOnTrack(int within, int total) {
    return '$within de $total no ritmo';
  }

  @override
  String pulseBudgetsOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaram o limite',
      one: '1 passou o limite',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgetsAllWithin => 'todos dentro do limite';

  @override
  String get pulseLowestPoint => 'Ponto mais baixo à frente';

  @override
  String pulseLowestOn(String date) {
    return 'a $date';
  }

  @override
  String pulseBelowZeroOn(String date) {
    return 'abaixo de zero a partir de $date';
  }

  @override
  String get moneyFlowCameIn => 'Entrou';

  @override
  String get moneyFlowWentOut => 'Saiu';

  @override
  String get moneyFlowKept => 'Guardado';

  @override
  String get moneyFlowFromReserves => 'Das poupanças';

  @override
  String get moneyFlowEverythingElse => 'Tudo o resto';

  @override
  String get moneyFlowCameInFrom => 'Entrou de';

  @override
  String get moneyFlowWentOutTo => 'Saiu para';

  @override
  String get moneyFlowEmpty => 'Nada entrou nem saiu neste período.';

  @override
  String moneyFlowSummary(String cameIn, String wentOut) {
    return 'Entraram $cameIn e saíram $wentOut.';
  }

  @override
  String get moneyFlowEverything => 'Tudo';

  @override
  String moneyFlowShareIn(int percent) {
    return '$percent% de tudo que entrou';
  }

  @override
  String moneyFlowShareOut(int percent) {
    return '$percent% de tudo que saiu';
  }

  @override
  String moneyFlowShareKept(int percent) {
    return '$percent% do que entrou ficou com você';
  }

  @override
  String get moneyFlowLastSixMonths => 'Últimos seis meses';

  @override
  String get moneyFlowWhatIsInside => 'O que está incluído';

  @override
  String moneyFlowSeeTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count transações',
      one: 'Ver 1 transação',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowSortTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Organizar $count transações',
      one: 'Organizar 1 transação',
    );
    return '$_temp0';
  }

  @override
  String moneyFlowAverageNote(int count, String average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações, $average em média',
      one: '1 transação, $average em média',
    );
    return '$_temp0';
  }

  @override
  String get moneyFlowVsUsualSame => 'Como de costume';

  @override
  String moneyFlowVsUsualUp(int percent) {
    return '$percent% a mais que o habitual';
  }

  @override
  String moneyFlowVsUsualDown(int percent) {
    return '$percent% a menos que o habitual';
  }

  @override
  String get moneyFlowVsPreviousSame => 'Quase igual ao anterior';

  @override
  String moneyFlowVsPreviousUp(int percent) {
    return '$percent% a mais que antes';
  }

  @override
  String moneyFlowVsPreviousDown(int percent) {
    return '$percent% a menos que antes';
  }

  @override
  String get noSpendingThisMonth => 'Ainda sem despesas este mês';

  @override
  String get recentActivity => 'Atividade recente';

  @override
  String get viewAll => 'Ver tudo';

  @override
  String get noTransactionsYet => 'Ainda sem transações';

  @override
  String get lookingAhead => 'Perspetiva';

  @override
  String get spendingPaceWarning =>
      'O ritmo de despesas pode exceder as receitas este mês';

  @override
  String get openProjection => 'Abrir projeção';

  @override
  String get yourAccounts => 'As suas contas';

  @override
  String get budgetsAtGlance => 'Orçamentos em resumo';

  @override
  String get viewAllAccounts => 'Ver todas as contas';

  @override
  String get ninetyDayOutlook => 'Perspetiva a 90 dias';

  @override
  String get whatIsComing => 'O que aí vem';

  @override
  String get nothingScheduledAhead => 'Nada agendado para o próximo mês';

  @override
  String get budgetsInANutshell => 'Orçamentos em resumo';

  @override
  String get budgetsNoneSet => 'Nenhum valor de orçamento definido';

  @override
  String outlookDeltaFromToday(String amount) {
    return '$amount em relação a hoje';
  }

  @override
  String outlookLowOn(String amount, String date) {
    return 'Mínimo de $amount em $date';
  }

  @override
  String outlookNegativeFrom(String date) {
    return 'Abaixo de zero a partir de $date';
  }

  @override
  String budgetsWithinCount(int within, int total) {
    return '$within de $total dentro do orçamento';
  }

  @override
  String budgetsAheadOfPace(String amount) {
    return '$amount acima do ritmo do mês';
  }

  @override
  String budgetsWithinPace(String amount) {
    return '$amount de folga para o mês';
  }

  @override
  String get monthEndPrognosis => 'Prognóstico de fim de mês';

  @override
  String get projectedEndOfMonth => 'Fim do mês';

  @override
  String get includeCreditCardPayments =>
      'Incluir pagamentos de cartão de crédito';

  @override
  String prognosisDeltaPositive(String amount) {
    return '+$amount previsto';
  }

  @override
  String prognosisDeltaNegative(String amount) {
    return '$amount previsto';
  }

  @override
  String get prognosisLowBalanceWarning =>
      'O saldo previsto pode ficar negativo';

  @override
  String get prognosisDebtWarning => 'A dívida prevista pode aumentar';

  @override
  String get openPrognosis => 'Abrir previsão';

  @override
  String get prognosisMarginLabel => 'Margem de erro';

  @override
  String prognosisMarginDetail(String percent) {
    return '±$percent% de incerteza nos valores';
  }

  @override
  String get prognosisIncludeScheduled => 'Transações agendadas';

  @override
  String get prognosisIncludeRecurring => 'Transações recorrentes';

  @override
  String get prognosisIncludeBills => 'Subscrições';

  @override
  String get prognosisIncludeIncome => 'Rendimentos';

  @override
  String get prognosisIncludeExpenses => 'Despesas';

  @override
  String get prognosisIncludeTransfers => 'Transferências';

  @override
  String get prognosisIncludeCreditCards => 'Cartões de crédito';

  @override
  String get prognosisEndOfNextMonth => 'Fim do próximo mês';

  @override
  String get prognosisMinBalance => 'Previsão mín.';

  @override
  String get prognosisMaxBalance => 'Previsão máx.';

  @override
  String get prognosisExpectedBalance => 'Esperado';

  @override
  String get prognosisSelectAccount => 'Conta';

  @override
  String get prognosisBandLegend =>
      'A faixa sombreada mostra o intervalo mín.–máx.; a linha é o esperado';

  @override
  String get prognosisSummaryHint =>
      'Saldos de fim de mês a partir dos saldos atuais, transações agendadas, itens recorrentes e faturas';

  @override
  String get prognosisHorizonLabel => 'Horizonte';

  @override
  String get prognosisHorizonTwoWeeks => '2 semanas';

  @override
  String get prognosisHorizonEndOfMonth => 'Fim do mês';

  @override
  String get prognosisHorizonMidNextMonth => 'Meio do próximo mês';

  @override
  String get prognosisHorizonEndOfNextMonth => 'Próximo mês';

  @override
  String get prognosisHorizonTwoMonths => '2 meses';

  @override
  String get prognosisHorizonThreeMonths => '3 meses';

  @override
  String get prognosisHorizonSixMonths => '6 meses';

  @override
  String get prognosisHorizonOneYear => '1 ano';

  @override
  String get prognosisHorizonThreeYears => '3 anos';

  @override
  String get prognosisHorizonFiveYears => '5 anos';

  @override
  String get prognosisHorizonTenYears => '10 anos';

  @override
  String get prognosisHorizonCustomDate => 'Escolher uma data';

  @override
  String prognosisHorizonUntil(String date) {
    return 'Até $date';
  }

  @override
  String get prognosisMilestoneThreeMonths => 'Ao fim de 3 meses';

  @override
  String get prognosisMilestoneSixMonths => 'Ao fim de 6 meses';

  @override
  String get prognosisMilestoneOneYear => 'Ao fim de 1 ano';

  @override
  String get prognosisIncludeSources => 'Incluir na previsão';

  @override
  String get prognosisIncludeLiabilities => 'Empréstimos e dívidas';

  @override
  String prognosisCountsLine(String items) {
    return 'Conta com: $items.';
  }

  @override
  String prognosisLeavesOutLine(String items) {
    return 'Deixa de fora: $items.';
  }

  @override
  String get prognosisChangeSources => 'Mudar o que conta';

  @override
  String prognosisNegativeOn(String date) {
    return 'Negativo em $date';
  }

  @override
  String get prognosisCurrentBalance => 'Saldo atual';

  @override
  String get aheadTitle => 'Adiante';

  @override
  String get aheadCushionTitle => 'A sua almofada';

  @override
  String get aheadCushionHint => 'O saldo abaixo do qual nunca quer ficar.';

  @override
  String get aheadCushionBelow => 'Fica abaixo da sua almofada';

  @override
  String get aheadCushionAbove => 'Fica acima da sua almofada';

  @override
  String aheadCushionLine(String amount) {
    return 'A sua almofada, $amount';
  }

  @override
  String get aheadWhatIfTitle => 'E se?';

  @override
  String get aheadWhatIfHint =>
      'Junte um valor para ver como a linha muda. Nada é guardado.';

  @override
  String get aheadWhatIfAmount => 'Valor';

  @override
  String get aheadWhatIfSignHint => 'Use um menos para dinheiro que sai.';

  @override
  String get aheadWhatIfOnce => 'Uma vez';

  @override
  String get aheadWhatIfMonthly => 'Todos os meses';

  @override
  String aheadWhatIfResult(String low, String base, String end) {
    return 'O ponto mais baixo seria $low, em vez de $base. Terminaria em $end.';
  }

  @override
  String get aheadWhatIfClear => 'Limpar';

  @override
  String get aheadJarsTitle => 'Mealheiros que está a encher';

  @override
  String aheadJarProgress(String saved, String target) {
    return '$saved de $target';
  }

  @override
  String aheadJarReadyBy(String date) {
    return 'Pronto até $date';
  }

  @override
  String get aheadCushionField => 'Almofada';

  @override
  String get prognosisLowestPoint => 'Ponto mais baixo';

  @override
  String get prognosisWhereItEnds => 'Saldo final';

  @override
  String get prognosisPredictedBalances => 'Saldos previstos';

  @override
  String get noChangeVsLastMonth => 'Sem alteração face ao mês passado';

  @override
  String get newActivityThisMonth => 'Nova atividade este mês';

  @override
  String percentVsLastMonth(String arrow, String percent) {
    return '$arrow$percent% face ao mês passado';
  }

  @override
  String projectedSavingsHeadline(String amount) {
    return '$amount de poupança projetada este mês';
  }

  @override
  String onPaceDetail(String amount) {
    return 'No ritmo para $amount poupados no fim do mês';
  }

  @override
  String spendingOutpacingDetail(String amount) {
    return 'As despesas excedem as receitas em $amount';
  }

  @override
  String get accountsTitle => 'Contas';

  @override
  String get assetAccounts => 'Contas de ativos';

  @override
  String get stocksAndFundsAccounts => 'Contas de ações e fundos';

  @override
  String get liabilityAccounts => 'Contas de passivos';

  @override
  String get noAccountsFound => 'Nenhuma conta encontrada.';

  @override
  String get allAccounts => 'Todas as contas';

  @override
  String get assetsOnly => 'Apenas ativos';

  @override
  String get liabilitiesOnly => 'Apenas passivos';

  @override
  String get accountName => 'Nome da conta';

  @override
  String get accountRoleDefault => 'Conta corrente';

  @override
  String get accountRoleShared => 'Conta partilhada';

  @override
  String get accountRoleSaving => 'Conta poupança';

  @override
  String get accountRoleCreditCard => 'Cartão de crédito';

  @override
  String get holdingAccountFundLabel => '(Fundo)';

  @override
  String get holdingAccountStockLabel => '(Ação)';

  @override
  String fireflyCannotEmpty(String fields) {
    return 'O Firefly III não consegue esvaziar isto pela API: $fields. Reponha para guardar, ou remova no Firefly III.';
  }

  @override
  String failedToUpdate(String error) {
    return 'Falha ao atualizar: $error';
  }

  @override
  String get name => 'Nome';

  @override
  String get transactionsTitle => 'Transações';

  @override
  String get activityTitle => 'Atividade';

  @override
  String comingUpCount(int count) {
    return 'Próximas: $count';
  }

  @override
  String get needsCategoryChip => 'Precisa de categoria';

  @override
  String get serverSetupTitle => 'Olá! Vamos configurar tudo';

  @override
  String get serverSetupSubtitle => 'Três passos e o FireRaccoon está pronto.';

  @override
  String get serverSetupStepFirefly => '1. Firefly III';

  @override
  String get serverSetupStepYou => '2. Você';

  @override
  String get serverSetupStepLock => '3. Proteger';

  @override
  String get serverSetupFireflyUrl => 'URL do Firefly III';

  @override
  String get serverSetupTokenLabel => 'Token de acesso pessoal do Firefly';

  @override
  String get serverSetupTokenHint => 'Cole a partir do Firefly, Opções, Perfil';

  @override
  String get serverSetupAdminName => 'Nome do administrador';

  @override
  String get serverSetupAdminPassword => 'Senha do administrador';

  @override
  String get serverSetupAdminPasswordHint => 'Mínimo de 10 caracteres';

  @override
  String get serverSetupDataPassword => 'Senha dos dados';

  @override
  String get serverSetupDataPasswordHint =>
      'Protege seus dados neste dispositivo. Anote, ele não pode ser recuperado.';

  @override
  String get serverSetupSubmit => 'Criar administrador e conectar';

  @override
  String get serverSetupInsecureTitle => 'Permitir HTTP inseguro';

  @override
  String get serverSetupInsecureHint =>
      'Apenas para um servidor na sua própria rede';

  @override
  String get serverShowPassword => 'Mostrar senha';

  @override
  String get serverHidePassword => 'Ocultar senha';

  @override
  String serverUnlockUnreachable(String error) {
    return 'Não foi possível alcançar o servidor: $error';
  }

  @override
  String get serverUnlockLockedTitle => 'Armazenamento bloqueado';

  @override
  String get serverUnlockLockedBody =>
      'Foram encontrados dados criptografados neste servidor. Defina DATA_PASSWORD no seu Docker Compose (ou nos secrets) com a senha do armazenamento e reinicie o contêiner. Depois disso, os usuários entram apenas com a senha da própria conta.';

  @override
  String get serverUnlockShowEmergency =>
      'Desbloqueio de emergência (operador)';

  @override
  String get serverUnlockHideEmergency => 'Ocultar desbloqueio de emergência';

  @override
  String get serverUnlockEmergencyHint =>
      'Desbloqueia apenas este processo. Prefira DATA_PASSWORD para não precisar repetir na próxima reinicialização.';

  @override
  String get serverUnlockStoragePassword => 'Senha do armazenamento';

  @override
  String get serverUnlockOnce => 'Desbloquear uma vez';

  @override
  String get serverUnlockCreateTitle => 'Criar armazenamento criptografado';

  @override
  String get serverUnlockCreateBody =>
      'Nenhum dado criptografado foi encontrado. Escolha uma senha de armazenamento e defina o mesmo valor em DATA_PASSWORD no Compose, para que as reinicializações desbloqueiem sozinhas. Depois disso, os usuários informam apenas a senha da própria conta.';

  @override
  String get serverUnlockNewPassword => 'Nova senha do armazenamento';

  @override
  String get serverUnlockNewPasswordHint => 'Pelo menos 10 caracteres';

  @override
  String get serverUnlockConfirm => 'Confirmar senha';

  @override
  String get serverUnlockCreate => 'Criar armazenamento';

  @override
  String get serverUnlockFirstTime => 'Primeira vez aqui? Criar armazenamento';

  @override
  String get serverUnlockHaveStorage => 'Já tenho armazenamento';

  @override
  String get serverUnlockCreateLinkBody =>
      'Escolha uma senha de armazenamento. Depois, defina o mesmo valor como DATA_PASSWORD no Compose para que as reinicializações desbloqueiem automaticamente. Depois disso, os usuários digitarão apenas a senha da conta.';

  @override
  String categoriesNeedCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transações precisam de categoria.',
      one: '1 transação precisa de categoria.',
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
      other: '$count transações precisam de categoria',
      one: '1 transação precisa de categoria',
    );
    return '$_temp0, $inPeriod em $period.';
  }

  @override
  String get categoriesSortIt => 'Resolver';

  @override
  String get raccoonNoteTagTidy => 'Arrumação';

  @override
  String get raccoonNoteTagPace => 'Atenção ao ritmo';

  @override
  String get raccoonNoteTagJar => 'Quase lá';

  @override
  String get raccoonNoteTidyBody =>
      'Resolvê-las deixa todos os números daqui mais precisos.';

  @override
  String get raccoonNoteSortNow => 'Resolver agora';

  @override
  String raccoonNoteJarTitle(int percent, String name) {
    return '$percent% de $name guardados';
  }

  @override
  String raccoonNoteJarBody(String amount) {
    return 'Faltam $amount para atingir a meta.';
  }

  @override
  String get raccoonNoteJarCta => 'Ver dentro do pote';

  @override
  String get raccoonNotePaceTitle => 'Os gastos estão à frente do mês';

  @override
  String raccoonNotePaceBody(String amount) {
    return 'Gastou-se $amount a mais do que o mês permitiu até agora.';
  }

  @override
  String get raccoonNotePaceCta => 'Abrir orçamentos';

  @override
  String get raccoonNoteTagTopUp => 'Reforçar';

  @override
  String raccoonNoteTopUpTitle(String account, String amount, String date) {
    return 'Reforce $account com $amount antes de $date';
  }

  @override
  String raccoonNoteTopUpBody(String low, String date, String payments) {
    return 'Chega a $low em $date, depois de $payments.';
  }

  @override
  String raccoonNoteTopUpIncome(String income, String date) {
    return '$income entra em $date.';
  }

  @override
  String get raccoonNoteTopUpCta => 'Ver a previsão';

  @override
  String raccoonNoteCounter(int index, int total) {
    return 'Próximo recado, $index de $total';
  }

  @override
  String get categoriesMoneyOut => 'Dinheiro que saiu';

  @override
  String get categoriesMoneyIn => 'Dinheiro que entrou';

  @override
  String categoriesUsual(String amount) {
    return 'habitual $amount';
  }

  @override
  String get categoryDetailThisMonth => 'Este mês';

  @override
  String get categoryDetailUsualMonth => 'Mês habitual';

  @override
  String get categoryDetailSixMonths => 'Últimos seis meses';

  @override
  String get categoryDetailWhere => 'Para onde foi';

  @override
  String get categoryDetailLatest => 'Mais recentes';

  @override
  String categoryDetailTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visitas',
      one: '1 visita',
    );
    return '$_temp0';
  }

  @override
  String categoryDetailSeeAll(int count) {
    return 'Ver todas ($count)';
  }

  @override
  String get categoryDetailEmpty => 'Ainda nada registado aqui.';

  @override
  String categoriesBudgetMonthly(String amount) {
    return 'Orçamento $amount por mês';
  }

  @override
  String get filtersTooltip => 'Filtros';

  @override
  String filteredBy(String account) {
    return 'Filtrado por: $account';
  }

  @override
  String get balance => 'Saldo:';

  @override
  String get balanceCheckMode => 'Verificar saldo';

  @override
  String get balanceCheckExpected => 'Saldo esperado';

  @override
  String get balanceCheckStatement => 'O seu saldo';

  @override
  String get balanceCheckStatementHint => 'Introduza o saldo do extrato';

  @override
  String get accountsBankCheckTitle => 'Verificar com o seu banco';

  @override
  String get accountsBankCheckHint =>
      'Introduza o que a app do seu banco mostra. A FireRaccoon compara com o que tem registado.';

  @override
  String get balanceCheckMatch => 'Os saldos coincidem';

  @override
  String balanceCheckDifference(String amount) {
    return 'Diferença: $amount';
  }

  @override
  String get balanceCheckEnterBalance => 'Introduza um saldo para comparar';

  @override
  String get balanceCheckInvalidAmount => 'Introduza um montante válido';

  @override
  String get balanceCheckSelectedBalance => 'Saldo das transações selecionadas';

  @override
  String get balanceCheckReconcile => 'Reconciliar selecionadas';

  @override
  String get balanceCheckReconciled => 'Transações selecionadas reconciliadas';

  @override
  String get balanceCheckNothingToReconcile =>
      'Nada a reconciliar. Selecione transações não reconciliadas para as incluir.';

  @override
  String get balanceCheckPaymentAccount => 'Conta de pagamento';

  @override
  String get balanceCheckPaybackDate => 'Data de reembolso';

  @override
  String get balanceCheckSelectPaymentAccount =>
      'Selecionar conta de pagamento';

  @override
  String get balanceCheckNoPaymentAccounts =>
      'Nenhuma conta de pagamento elegível';

  @override
  String balanceCheckPaybackSummary(
    String amount,
    String account,
    String date,
  ) {
    return 'Reembolso: $amount de $account em $date';
  }

  @override
  String get balanceCheckPaybackReconciled =>
      'Compras reconciliadas e transferência de reembolso criada';

  @override
  String balanceCheckUnlinkedPaybacks(int count) {
    return 'Pagamentos deste cartão sem ligação ao que liquidaram: $count';
  }

  @override
  String get balanceCheckNoEligiblePurchases =>
      'Selecione pelo menos uma compra no cartão';

  @override
  String get tooltipBalanceCheckMode =>
      'Compare o saldo do extrato com o Firefly';

  @override
  String get tooltipBalanceCheckIncludePending =>
      'Incluir na verificação de saldo';

  @override
  String get tooltipBalanceCheckExcludeReconciled =>
      'Excluir da verificação de saldo';

  @override
  String get transactionReconciled => 'Reconciliada';

  @override
  String get partiallyReconciled => 'Parcialmente reconciliada';

  @override
  String get tooltipTransactionReconciled =>
      'Verificada com o extrato bancário';

  @override
  String get transactionReconciledUpdated => 'Reconciliação atualizada';

  @override
  String failedToUpdateReconciliation(String error) {
    return 'Falha ao atualizar reconciliação: $error';
  }

  @override
  String get reconciledFilter => 'Reconciliação';

  @override
  String get reconciledFilterAll => 'Todas as transações';

  @override
  String get reconciledFilterReconciled => 'Apenas reconciliadas';

  @override
  String get reconciledFilterUnreconciled => 'Apenas não reconciliadas';

  @override
  String get reconcile => 'Reconciliar';

  @override
  String reconcileExpectedBalance(String amount) {
    return 'Saldo esperado: $amount';
  }

  @override
  String get reconcileClickHint => 'Clique para reconciliar';

  @override
  String get reconciliationTitle => 'Reconciliar conta';

  @override
  String get reconciliationSubtitle => 'Compare o extrato com o Firefly III';

  @override
  String get reconciliationAccount => 'Conta';

  @override
  String get reconciliationStartDate => 'Data inicial';

  @override
  String get reconciliationEndDate => 'Data final';

  @override
  String get reconciliationStartBalance => 'Saldo inicial';

  @override
  String get reconciliationEndBalance => 'Saldo final';

  @override
  String get reconciliationStart => 'Iniciar reconciliação';

  @override
  String get reconciliationRestart => 'Reiniciar';

  @override
  String get reconciliationOptions => 'Opções de reconciliação';

  @override
  String get reconciliationGapZero =>
      'As transações assinaladas coincidem com o extrato.';

  @override
  String reconciliationGapPositive(String amount) {
    return 'O Firefly tem $amount a menos que o extrato.';
  }

  @override
  String reconciliationGapNegative(String amount) {
    return 'O Firefly tem $amount a mais que o extrato.';
  }

  @override
  String get reconciliationStore => 'Guardar reconciliação';

  @override
  String get reconciliationStoreTitle => 'Guardar reconciliação?';

  @override
  String reconciliationStoreBody(int count) {
    return 'Marcar $count transações como reconciliadas.';
  }

  @override
  String get reconciliationCreateCorrectionTitle =>
      'Criar transação de correção?';

  @override
  String reconciliationCreateCorrectionBody(String amount) {
    return 'Resta uma diferença de $amount. O FireRaccoon criará uma transação de reconciliação.';
  }

  @override
  String get reconciliationStored => 'Reconciliação guardada';

  @override
  String reconciliationStoreFailed(String error) {
    return 'Falha ao guardar reconciliação: $error';
  }

  @override
  String get reconciliationSelectAccount => 'Selecione uma conta de ativo';

  @override
  String get reconciliationInvalidBalances =>
      'Introduza saldos inicial e final válidos';

  @override
  String get reconciliationInvalidDateRange =>
      'A data final deve ser igual ou posterior à inicial';

  @override
  String get reconciliationSelectTransactions =>
      'Assinale pelo menos uma transação do extrato';

  @override
  String get reconciliationNoTransactions =>
      'Nenhuma transação encontrada para este período';

  @override
  String get reconciliationUnreconciled => 'Não reconciliada';

  @override
  String get reconciliationFutureTransaction => 'Após o fim do período';

  @override
  String get futureTransactions => 'Transações futuras';

  @override
  String get reconciliationOpenWizard => 'Reconciliar conta';

  @override
  String get tooltipReconciliationWizard =>
      'Comparar transações com o extrato bancário';

  @override
  String get reconciliationUseFireflyBalances => 'Usar saldos do Firefly';

  @override
  String get reconciliationLoadingBalances => 'A carregar saldos do Firefly…';

  @override
  String get reconciliationBalancesFilled =>
      'Saldos preenchidos a partir do Firefly';

  @override
  String reconciliationBalancesFailed(String error) {
    return 'Não foi possível carregar os saldos: $error';
  }

  @override
  String get notAvailable => 'N/D';

  @override
  String get groupBy => 'Agrupar por';

  @override
  String get groupByDate => 'Agrupar por data';

  @override
  String get groupByAccount => 'Agrupar por conta';

  @override
  String get groupByPayee => 'Agrupar por beneficiário';

  @override
  String get groupByType => 'Agrupar por tipo';

  @override
  String get groupByCategory => 'Agrupar por categoria';

  @override
  String get filterAccount => 'Filtrar conta';

  @override
  String get amount => 'Montante';

  @override
  String get accounts => 'Contas';

  @override
  String get description => 'Descrição';

  @override
  String get sourceAccount => 'Conta de origem';

  @override
  String get fromAccount => 'De';

  @override
  String get destinationAccount => 'Conta de destino';

  @override
  String get toAccount => 'Para';

  @override
  String get payee => 'Entidade';

  @override
  String get savingNotSupported =>
      'Guardar não é suportado em modo só de leitura.';

  @override
  String transactionDateCategory(String category, String date) {
    return '$category · $date';
  }

  @override
  String foreignAmount(String amount) {
    return '($amount)';
  }

  @override
  String get budgetsTitle => 'Orçamentos';

  @override
  String get subscriptionsTitle => 'Subscrições e recorrências';

  @override
  String get newSubscription => 'Nova subscrição';

  @override
  String get createSubscription => 'Criar subscrição';

  @override
  String get editSubscription => 'Editar subscrição';

  @override
  String get subscriptionCreated => 'Subscrição criada.';

  @override
  String subscriptionDeleted(String name) {
    return 'Subscrição \"$name\" eliminada.';
  }

  @override
  String failedToCreateSubscription(String error) {
    return 'Falha ao criar a subscrição: $error';
  }

  @override
  String failedToUpdateSubscription(String error) {
    return 'Falha ao atualizar a subscrição: $error';
  }

  @override
  String failedToDeleteSubscription(String error) {
    return 'Falha ao eliminar a subscrição: $error';
  }

  @override
  String get deleteSubscription => 'Eliminar subscrição';

  @override
  String deleteSubscriptionConfirmBody(String name) {
    return 'Eliminar a subscrição \"$name\"? Pode anular isto no histórico.';
  }

  @override
  String get noSubscriptionsFound => 'Nenhuma subscrição encontrada.';

  @override
  String get subscriptionInactive => 'Inativa';

  @override
  String get subscriptionActive => 'Ativa';

  @override
  String get mandatoryFields => 'Campos obrigatórios';

  @override
  String get optionalFields => 'Campos opcionais';

  @override
  String get minimumAmount => 'Valor mínimo';

  @override
  String get maximumAmount => 'Valor máximo';

  @override
  String get startDate => 'Data de início';

  @override
  String get nextPayment => 'Próximo pagamento';

  @override
  String get payeeSortLabel => 'Ordenar';

  @override
  String get payeeSortSpent => 'Mais gasto';

  @override
  String get payeeSortRecent => 'Recente';

  @override
  String get payeeSortName => 'A a Z';

  @override
  String payeePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagamentos',
      one: '1 pagamento',
    );
    return '$_temp0';
  }

  @override
  String payeeLastPaid(String date) {
    return 'Último pagamento em $date';
  }

  @override
  String get payeeEachTime => 'Cada vez';

  @override
  String get payeeUsualCategory => 'Normalmente em';

  @override
  String get payeeNeedsCategory => 'Precisa de categoria';

  @override
  String get payeeRecent => 'Pagamentos recentes';

  @override
  String get payeeNoPayments => 'Ainda sem pagamentos';

  @override
  String get payeeSeeTransactions => 'Ver transações';

  @override
  String get payeeMonthly => 'Mês a mês';

  @override
  String get subscriptionsEveryMonth => 'Todos os meses';

  @override
  String get subscriptionsEveryYear => 'Todos os anos';

  @override
  String subscriptionsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assinaturas',
      one: '1 assinatura',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsCalendarTitle(String month) {
    return '$month, dia a dia';
  }

  @override
  String get subscriptionsCalendarLegend => 'Dinheiro que sai';

  @override
  String get repeats => 'Repetição';

  @override
  String get skip => 'Saltar';

  @override
  String get skipHelp =>
      'Salte períodos para criar um ritmo bimestral (saltar = 1) ou outro intervalo.';

  @override
  String get endDate => 'Data de fim';

  @override
  String get endDateHelp =>
      'Opcional. A subscrição deverá terminar nesta data.';

  @override
  String get extensionDate => 'Data de renovação';

  @override
  String get extensionDateHelp =>
      'Opcional. A subscrição tem de ser renovada (ou cancelada) até esta data.';

  @override
  String get group => 'Grupo';

  @override
  String get notesMarkdownHint => 'Este campo aceita Markdown.';

  @override
  String get repeatWeekly => 'Semanal';

  @override
  String get repeatMonthly => 'Mensal';

  @override
  String get repeatQuarterly => 'Trimestral';

  @override
  String get repeatHalfYear => 'Semestral';

  @override
  String get repeatYearly => 'Anual';

  @override
  String subscriptionAmountRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get tabSubscriptions => 'Subscrições';

  @override
  String get tabRecurringTransactions => 'Transações recorrentes';

  @override
  String get badgeSubscription => 'Subscrição';

  @override
  String get badgeRecurringTransaction => 'Transação recorrente';

  @override
  String get subscriptionsShowLabel => 'Mostrar';

  @override
  String get subscriptionsFilterSubscriptions => 'Assinaturas';

  @override
  String get subscriptionsFilterRepeating => 'Transações recorrentes';

  @override
  String subscriptionsWriteAheadFootnote(int count) {
    return 'As transações recorrentes são escritas no livro $count dias antes. Altere isso nas Configurações.';
  }

  @override
  String get subscriptionsWriteAheadOffFootnote =>
      'As transações recorrentes não são escritas antecipadamente. Altere isso nas Configurações.';

  @override
  String get recurringTransactionPause => 'Pausar';

  @override
  String get recurringTransactionResume => 'Retomar';

  @override
  String get recurringTransactionPaused => 'Pausada';

  @override
  String recurringTransactionPausedMessage(String name) {
    return 'Transação recorrente \"$name\" pausada.';
  }

  @override
  String recurringTransactionResumedMessage(String name) {
    return 'Transação recorrente \"$name\" retomada.';
  }

  @override
  String get addSubscription => 'Subscrição';

  @override
  String get addRecurringTransaction => 'Recorrente';

  @override
  String get noSubscriptionsOrRecurrencesFound =>
      'Nenhuma subscrição ou transação recorrente encontrada.';

  @override
  String get newRecurringTransaction => 'Nova transação recorrente';

  @override
  String get createRecurringTransaction => 'Criar transação recorrente';

  @override
  String get editRecurringTransaction => 'Editar transação recorrente';

  @override
  String get recurringTransactionCreated => 'Transação recorrente criada.';

  @override
  String recurringTransactionDeleted(String name) {
    return 'Transação recorrente \"$name\" eliminada.';
  }

  @override
  String failedToCreateRecurringTransaction(String error) {
    return 'Falha ao criar a transação recorrente: $error';
  }

  @override
  String failedToUpdateRecurringTransaction(String error) {
    return 'Falha ao atualizar a transação recorrente: $error';
  }

  @override
  String failedToDeleteRecurringTransaction(String error) {
    return 'Falha ao eliminar a transação recorrente: $error';
  }

  @override
  String get deleteRecurringTransaction => 'Eliminar transação recorrente';

  @override
  String deleteRecurringTransactionConfirmBody(String name) {
    return 'Eliminar a transação recorrente \"$name\"? Pode anular isto no histórico.';
  }

  @override
  String get noRecurringTransactionsFound =>
      'Nenhuma transação recorrente encontrada.';

  @override
  String get recurringTransactionInactive => 'Inativa';

  @override
  String get mandatoryRecurrenceFields =>
      'Informação obrigatória da recorrência';

  @override
  String get optionalRecurrenceFields => 'Informação opcional da recorrência';

  @override
  String get mandatoryTransactionFields =>
      'Informação obrigatória da transação';

  @override
  String get optionalTransactionFields => 'Informação opcional da transação';

  @override
  String get recurrenceTitle => 'Título';

  @override
  String get firstDate => 'Primeira data';

  @override
  String get firstDateHelp =>
      'Indique a primeira recorrência esperada. Tem de ser no futuro.';

  @override
  String get typeOfRepetition => 'Tipo de repetição';

  @override
  String get typeOfRepetitionHelp =>
      'Altere a primeira data para ver mais opções.';

  @override
  String get weekendHandling => 'Fim de semana';

  @override
  String get weekendCreateAnyway => 'Criar a transação na mesma';

  @override
  String get weekendSkip => 'Não criar a transação';

  @override
  String get weekendPreviousFriday => 'Passar para a sexta-feira anterior';

  @override
  String get weekendNextMonday => 'Passar para a segunda-feira seguinte';

  @override
  String get weekendHelp =>
      'O que deve o Firefly III fazer quando a transação recorrente calha a um sábado ou domingo?';

  @override
  String get repetitionEnds => 'Fim da repetição';

  @override
  String get repeatForever => 'Repetir para sempre';

  @override
  String get repeatUntilDate => 'Repetir até uma data';

  @override
  String get repeatCount => 'Repetir um número fixo de vezes';

  @override
  String get numberOfRepetitions => 'Número de repetições';

  @override
  String get applyRules => 'Aplicar regras';

  @override
  String get applyRulesHelp =>
      'Executar as regras depois de criar cada transação.';

  @override
  String get recurrenceDescription => 'Descrição da transação recorrente';

  @override
  String get repeatDaily => 'Diária';

  @override
  String get repeatNdom => 'Mensal, no enésimo dia da semana';

  @override
  String recurrenceAmount(String amount) {
    return '$amount';
  }

  @override
  String get tooltipOpenSubscriptions =>
      'Abrir subscrições e faturas recorrentes.';

  @override
  String get subscriptionsTitleRaccoon => 'Assaltos recorrentes e agenda';

  @override
  String get newSubscriptionRaccoon => 'Novo assalto recorrente';

  @override
  String get piggyBanksTitle => 'Mealheiros';

  @override
  String get newPiggyBank => 'Novo mealheiro';

  @override
  String get createPiggyBank => 'Criar mealheiro';

  @override
  String get editPiggyBank => 'Editar mealheiro';

  @override
  String get piggyBankCreated => 'Mealheiro criado.';

  @override
  String piggyBankDeleted(String name) {
    return 'Mealheiro \"$name\" eliminado.';
  }

  @override
  String failedToCreatePiggyBank(String error) {
    return 'Falha ao criar o mealheiro: $error';
  }

  @override
  String failedToUpdatePiggyBank(String error) {
    return 'Falha ao atualizar o mealheiro: $error';
  }

  @override
  String failedToDeletePiggyBank(String error) {
    return 'Falha ao eliminar o mealheiro: $error';
  }

  @override
  String get deletePiggyBank => 'Eliminar mealheiro';

  @override
  String deletePiggyBankConfirmBody(String name) {
    return 'Eliminar o mealheiro \"$name\"? Pode anular isto no histórico.';
  }

  @override
  String get noPiggyBanksFound => 'Nenhum mealheiro encontrado.';

  @override
  String get targetAmount => 'Valor pretendido';

  @override
  String get piggyBankCurrencyHelp =>
      'Um mealheiro só pode poupar numa única moeda.';

  @override
  String get saveOnAccounts => 'Poupar na(s) conta(s)';

  @override
  String get piggyBankAccountsHelp =>
      'Só são aceites contas na moeda escolhida acima.';

  @override
  String get targetDate => 'Data pretendida';

  @override
  String get targetDateHelp => 'A data em que pretende terminar de poupar.';

  @override
  String get accountGroupDefaultAssets => 'Contas de ativos predefinidas';

  @override
  String get accountGroupSavings => 'Contas poupança';

  @override
  String get accountGroupCash => 'Carteiras de dinheiro';

  @override
  String get accountGroupLiabilities => 'Passivos';

  @override
  String get selectAtLeastOneAccount => 'Selecione pelo menos uma conta.';

  @override
  String piggyBankProgress(String current, String target) {
    return '$current / $target';
  }

  @override
  String jarsSummary(String saved, String target, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mealheiros',
      one: '1 mealheiro',
    );
    return '$saved guardados de $target, em $_temp0';
  }

  @override
  String get jarFull => 'Cheio';

  @override
  String get jarAddMoney => 'Adicionar dinheiro';

  @override
  String get jarTakeOut => 'Tirar um pouco';

  @override
  String get jarUpdated => 'Mealheiro atualizado.';

  @override
  String jarUpdateFailed(String error) {
    return 'Não foi possível atualizar o mealheiro: $error';
  }

  @override
  String jarFilledIn(String month) {
    return 'Cheio em $month';
  }

  @override
  String get jarNoPace => 'Ainda sem ritmo de poupança';

  @override
  String get jarPace => 'Ritmo';

  @override
  String get jarGoal => 'Meta';

  @override
  String get jarSavedSoFar => 'Guardado';

  @override
  String get jarLeftToSave => 'Falta guardar';

  @override
  String jarMonthlyAmount(String amount) {
    return '$amount por mês';
  }

  @override
  String get jarMovesTitle => 'Movimentos';

  @override
  String get jarNoMoves => 'Ainda sem movimentos.';

  @override
  String get jarMoveIn => 'Para o mealheiro';

  @override
  String get jarMoveOut => 'Retirado';

  @override
  String get jarShowTransactions => 'Ver transações';

  @override
  String jarHistoryUnavailable(String error) {
    return 'Não foi possível carregar os movimentos: $error';
  }

  @override
  String jarChartLabel(String name, String saved, String target) {
    return '$name: $saved guardados de $target';
  }

  @override
  String get jarClosePanel => 'Fechar';

  @override
  String jarRaccoonNote(String name, int percent, int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Mais $months meses',
      one: 'Mais um mês',
    );
    return '$name está $percent% cheio. $_temp0 de $amount e fica pronto.';
  }

  @override
  String get piggyBanksTitleRaccoon => 'Mini esconderijos';

  @override
  String get newPiggyBankRaccoon => 'Novo mini esconderijo';

  @override
  String get newBudget => 'Novo orçamento';

  @override
  String get deleteBudget => 'Eliminar orçamento';

  @override
  String deleteBudgetMessage(String name) {
    return 'Tem a certeza de que quer eliminar \"$name\"?';
  }

  @override
  String budgetDeleted(String name) {
    return 'Orçamento \"$name\" eliminado.';
  }

  @override
  String get budgetSuggestionsTitle => 'Vale uma decisão';

  @override
  String get budgetSuggestionsSubtitle =>
      'O guaxinim notou estes padrões. Um toque para agir, ou deixe como está.';

  @override
  String budgetSuggestionRaiseTitle(String months, String window) {
    return 'Acima do limite em $months dos últimos $window meses';
  }

  @override
  String budgetSuggestionRaiseBody(String average, String limit) {
    return 'Você gasta em média $average com um limite de $limit. Um limite que você consegue cumprir é mais útil do que um que você sempre ultrapassa.';
  }

  @override
  String budgetSuggestionLowerTitle(String percent, String window) {
    return 'Nunca passou de $percent do limite nos últimos $window meses';
  }

  @override
  String budgetSuggestionLowerBody(String peak, String limit, String freed) {
    return 'O pior mês foi $peak com um limite de $limit. Um limite menor libera $freed por mês sem muito risco.';
  }

  @override
  String budgetSuggestionAccept(String amount) {
    return 'Definir em $amount';
  }

  @override
  String get budgetSuggestionLeave => 'Deixar como está';

  @override
  String failedToDeleteBudget(String error) {
    return 'Falha ao eliminar orçamento: $error';
  }

  @override
  String get spent => 'Gasto';

  @override
  String ofAmount(String amount) {
    return 'de $amount';
  }

  @override
  String overBudget(String amount) {
    return '$amount acima do orçamento';
  }

  @override
  String leftInBudget(String amount) {
    return '$amount restantes';
  }

  @override
  String get budgetPaceAhead => 'Acima do ritmo';

  @override
  String budgetLandsNear(String amount) {
    return 'Deve ficar perto de $amount';
  }

  @override
  String budgetPerDayLeft(String amount) {
    return '$amount por dia restantes';
  }

  @override
  String get budgetTodayMark => 'Onde fica hoje no período';

  @override
  String get budgetYearTitle => 'O ano até agora';

  @override
  String budgetYearSummary(int within, int total) {
    return 'Dentro do limite $within vezes em $total este ano';
  }

  @override
  String get budgetYearLegendUnder => 'Abaixo de 90%';

  @override
  String get budgetYearLegendNear => '90 a 100%';

  @override
  String get budgetYearLegendOver => 'Acima do limite';

  @override
  String get budgetYearBudgetColumn => 'Orçamento';

  @override
  String get budgetYearTotalColumn => 'Ano';

  @override
  String get budgetYearCurrentMonthNote =>
      'O mês com contorno ainda não terminou, por isso não é contado.';

  @override
  String budgetOverInMonths(int over, int total) {
    return 'Acima em $over de $total meses';
  }

  @override
  String get budgetNeverOverThisYear => 'Nunca acima este ano';

  @override
  String get budgetOverThisYear => 'Acima este ano';

  @override
  String budgetMonthAverage(String amount) {
    return 'Média de $amount por mês';
  }

  @override
  String get budgetMonthPickHint =>
      'Escolha um mês para ver as suas transações.';

  @override
  String get budgetMonthBackToPeriod => 'Voltar ao período';

  @override
  String get budgetMonthBarsTitle => 'Cada mês do ano, em relação ao limite';

  @override
  String get budgetMonthBarsLimitNote =>
      'A marca em cada barra é o limite daquele mês.';

  @override
  String budgetMonthBarTooltip(String month, String spent, String limit) {
    return '$month: $spent de $limit';
  }

  @override
  String budgetYearCellLabel(String name, String month, int percent) {
    return '$name, $month: $percent% usado';
  }

  @override
  String budgetSummaryTitle(String period) {
    return 'Usado até agora, $period';
  }

  @override
  String budgetSummaryUsed(String spent, String limit) {
    return '$spent de $limit';
  }

  @override
  String budgetSummaryPerDay(String amount) {
    return 'Ainda pode gastar $amount por dia em todos os orçamentos';
  }

  @override
  String budgetPerPeriod(String amount, String period) {
    return '$amount por $period';
  }

  @override
  String budgetLimitForPeriod(String amount, String period) {
    return '$amount para $period';
  }

  @override
  String get budgetCadenceDaily => 'dia';

  @override
  String get budgetCadenceWeekly => 'semana';

  @override
  String get budgetCadenceMonthly => 'mês';

  @override
  String get budgetCadenceQuarterly => 'trimestre';

  @override
  String get budgetCadenceHalfYear => 'semestre';

  @override
  String get budgetCadenceYearly => 'ano';

  @override
  String get budgetAmount => 'Montante do orçamento';

  @override
  String get editBudget => 'Editar orçamento';

  @override
  String get createBudget => 'Criar orçamento';

  @override
  String get createPayee => 'Criar entidade';

  @override
  String get createCategory => 'Criar categoria';

  @override
  String get budgetLimit => 'Limite do orçamento';

  @override
  String get autoBudget => 'Montante de auto-orçamento';

  @override
  String get budgetAmountMode => 'Tipo de limite';

  @override
  String get budgetAmountModeAuto => 'Período recorrente';

  @override
  String get budgetAmountModeDateRange => 'Intervalo de datas fixo';

  @override
  String get budgetAmountModeNone => 'Sem montante';

  @override
  String get budgetRepeatPeriod => 'Repete a cada';

  @override
  String get budgetAutoType => 'Comportamento do auto-orçamento';

  @override
  String get budgetAutoTypeReset => 'Repor a cada período';

  @override
  String get budgetAutoTypeRollover => 'Transferir o não usado';

  @override
  String get budgetAutoTypeAdjusted => 'Ajustar às despesas';

  @override
  String get budgetAutoTypeNone => 'Nenhum';

  @override
  String get budgetActive => 'Ativo';

  @override
  String get budgetPeriodDaily => 'Diário';

  @override
  String get budgetPeriodWeekly => 'Semanal';

  @override
  String get budgetPeriodMonthly => 'Mensal';

  @override
  String get budgetPeriodQuarterly => 'Trimestral';

  @override
  String get budgetPeriodHalfYear => 'Semestral';

  @override
  String get budgetPeriodYearly => 'Anual';

  @override
  String get tooltipBudgetAmountMode =>
      'Auto-orçamento recorrente, intervalo fixo ou sem limite';

  @override
  String get tooltipBudgetRepeatPeriod =>
      'Frequência do orçamento (ex. mensal)';

  @override
  String get tooltipBudgetAutoType =>
      'O que acontece no início de cada período';

  @override
  String get tooltipBudgetStartDate => 'Primeiro dia da limite';

  @override
  String get tooltipBudgetEndDate => 'Último dia da limite';

  @override
  String get tooltipBudgetActive =>
      'Orçamentos inativos ficam ocultos por defeito no Firefly';

  @override
  String get tooltipBudgetNotes => 'Notas opcionais do orçamento';

  @override
  String get tooltipBudgetCurrency => 'Moeda do montante do orçamento';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get overview => 'Resumo';

  @override
  String get allTypes => 'Todos os tipos';

  @override
  String get expensesFilter => 'Despesas';

  @override
  String get transfers => 'Transferências';

  @override
  String get expensePeriodAll => 'Todo o período';

  @override
  String get dashboardPeriodThisWeek => 'Esta semana';

  @override
  String get dashboardPeriodLastWeek => 'Semana passada';

  @override
  String get dashboardPeriodThisMonth => 'Este mês';

  @override
  String get dashboardPeriodLastMonth => 'Mês passado';

  @override
  String get dashboardPeriodThisQuarter => 'Este trimestre';

  @override
  String get dashboardPeriodLastQuarter => 'Trimestre passado';

  @override
  String get dashboardPeriodThisYear => 'Este ano';

  @override
  String get dashboardPeriodLastYear => 'Ano passado';

  @override
  String get dashboardPeriodLast2Years => 'Últimos 2 anos';

  @override
  String get dashboardPeriodLast5Years => 'Últimos 5 anos';

  @override
  String get dashboardPeriodLast10Years => 'Últimos 10 anos';

  @override
  String get dashboardPeriodAll => 'Tudo';

  @override
  String get periodPrevious => 'Período anterior';

  @override
  String get periodNext => 'Próximo período';

  @override
  String get periodChoose => 'Escolher período';

  @override
  String get periodLengthWeek => 'Semana';

  @override
  String get periodLengthMonth => 'Mês';

  @override
  String get periodLengthQuarter => 'Trimestre';

  @override
  String get periodLengthYear => 'Ano';

  @override
  String periodWeekLabel(int week, int year) {
    return 'Semana $week, $year';
  }

  @override
  String get deltaComparisonPreviousWeek => 'semana anterior';

  @override
  String get deltaComparisonPreviousMonth => 'mês anterior';

  @override
  String get deltaComparisonPreviousQuarter => 'trimestre anterior';

  @override
  String get deltaComparisonPreviousYear => 'ano anterior';

  @override
  String get deltaComparisonPrevious2Years => '2 anos anteriores';

  @override
  String get deltaComparisonPrevious5Years => '5 anos anteriores';

  @override
  String get deltaComparisonPrevious10Years => '10 anos anteriores';

  @override
  String get deltaComparisonCustomPeriod => 'período anterior';

  @override
  String noChangeVsComparisonPeriod(String period) {
    return 'Sem alteração vs $period';
  }

  @override
  String newActivityVsComparisonPeriod(String period) {
    return 'Nova atividade vs $period';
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
  String get projectionTitle => 'Projeção';

  @override
  String get projectedBalance => 'Saldo projetado';

  @override
  String get visualization => 'Visualização';

  @override
  String get parameters => 'Parâmetros';

  @override
  String predictedBalances(String period) {
    return 'Saldos previstos · $period';
  }

  @override
  String get noAccountsLoaded => 'Nenhuma conta carregada';

  @override
  String get scenarioSummary => 'Resumo do cenário';

  @override
  String nowAmount(String amount) {
    return 'agora $amount';
  }

  @override
  String get worstCase => 'Pior caso';

  @override
  String get expected => 'Esperado';

  @override
  String get bestCase => 'Melhor caso';

  @override
  String get moveSliderToSeeImpact => 'Mova o cursor para ver o impacto';

  @override
  String whatIfImpact(String amount, String period) {
    return '+$amount em $period';
  }

  @override
  String get projectionPeriod3Months => '3 meses';

  @override
  String get projectionPeriod6Months => '6 meses';

  @override
  String get projectionPeriod1Year => '1 ano';

  @override
  String get projectionPeriod3Years => '3 anos';

  @override
  String get projectionTypeSavings => 'Taxa de poupança';

  @override
  String get projectionTypeCompound => 'Crescimento composto';

  @override
  String get projectionTypePortfolio => 'Carteira (volátil)';

  @override
  String get projectionTypeCashflow => 'Fluxo de caixa';

  @override
  String get projectionTypeSavingsDesc =>
      'Projeção linear com base na sua poupança líquida histórica';

  @override
  String get projectionTypeCompoundDesc =>
      'O saldo cresce com juros compostos mais contribuições';

  @override
  String get projectionTypePortfolioDesc =>
      'Retorno esperado com bandas pior/melhor conforme a volatilidade';

  @override
  String get projectionTypeCashflowDesc =>
      'Receitas menos despesas com ajustes discricionários';

  @override
  String get chartStyleFan => 'Gráfico em leque';

  @override
  String get chartStyleLines => 'Três linhas';

  @override
  String get chartStyleScenarios => 'Cartões de cenário';

  @override
  String get whatIfSpending => 'Despesas hipotéticas';

  @override
  String get annualReturn => 'Retorno anual';

  @override
  String get volatility => 'Volatilidade';

  @override
  String projectionAlertLiability(String name, String balance) {
    return 'No pior caso, $name pode atingir $balance mais cedo do que o esperado.';
  }

  @override
  String get projectionAlertBelowZero =>
      'A projeção pessimista desce abaixo de zero no período selecionado.';

  @override
  String get projectionAlertActionLiability =>
      'Considere transferir fundos de uma conta poupança.';

  @override
  String get projectionAlertActionSpending =>
      'Reveja despesas discricionárias ou aumente a poupança.';

  @override
  String get confirmTypeWord => 'Escreva ';

  @override
  String get confirmToConfirm => ' para confirmar:';

  @override
  String get confirmHint => 'Escreva a palavra acima…';

  @override
  String currencyPair(String name, String symbol) {
    return '$name ($symbol)';
  }

  @override
  String budgetSpentFraction(String spent, String total) {
    return '$spent / $total';
  }

  @override
  String get editAccount => 'Editar conta';

  @override
  String get editAction => 'Editar';

  @override
  String get filterAllShort => 'Todas';

  @override
  String get filterAssetsShort => 'Ativos';

  @override
  String get filterLiabilitiesShort => 'Passivos';

  @override
  String get showInactiveAccounts => 'Mostrar contas inativas';

  @override
  String get showInactiveAccountsShort => 'Inativas';

  @override
  String get accountInactive => 'Inativa';

  @override
  String get unknown => 'Desconhecido';

  @override
  String showingTransactionsOfTotal(int loaded, int total) {
    return 'A mostrar $loaded de $total transações';
  }

  @override
  String transactionsCount(int count) {
    return '$count transações';
  }

  @override
  String get oneTransaction => '1 transação';

  @override
  String deleteBudgetConfirmBody(String name) {
    return 'Tem a certeza de que quer eliminar o orçamento \"$name\"? Pode anular isto no histórico.';
  }

  @override
  String get scrollForMore => 'Deslize para ver mais…';

  @override
  String get noTransactionsMatchFilters =>
      'Nenhuma transação corresponde aos filtros atuais.';

  @override
  String get category => 'Categoria';

  @override
  String get totalSpentPeriod => 'Total gasto neste período';

  @override
  String get totalIncomePeriod => 'Total de rendimentos neste período';

  @override
  String get totalTransferredPeriod => 'Total transferido neste período';

  @override
  String get totalPeriod => 'Total neste período';

  @override
  String get volatilityUncertainty => 'Volatilidade / incerteza';

  @override
  String get editTransaction => 'Editar transação';

  @override
  String get newDeposit => 'Criar novo depósito';

  @override
  String get editDeposit => 'Editar depósito';

  @override
  String get newWithdrawal => 'Criar novo levantamento';

  @override
  String get editWithdrawal => 'Editar levantamento';

  @override
  String get newTransfer => 'Criar nova transferência';

  @override
  String get editTransfer => 'Editar transferência';

  @override
  String get revenueAccount => 'Conta de receitas';

  @override
  String get assetAccount => 'Conta de ativos';

  @override
  String get expenseAccount => 'Conta de despesas';

  @override
  String get expenseLabel => 'Despesa';

  @override
  String get tallyIntoJars => 'Para os mealheiros';

  @override
  String tallyPaymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagamentos',
      one: '1 pagamento',
    );
    return '$_temp0';
  }

  @override
  String tallyJarMoveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movimentos',
      one: '1 movimento',
    );
    return '$_temp0';
  }

  @override
  String get transactionTypeDeposit => 'Depósito';

  @override
  String get transactionTypeWithdrawal => 'Levantamento';

  @override
  String get transactionTypeTransfer => 'Transferência';

  @override
  String get dataAndLoading => 'Dados e carregamento';

  @override
  String get transactionPageSize => 'Transações por página';

  @override
  String get transactionPageSizeDescription =>
      'Quantas transações carregar em cada scroll. Aplica-se à lista de transações.';

  @override
  String transactionPageSizeValue(int count) {
    return '$count por página';
  }

  @override
  String get customDateRange => 'Intervalo personalizado';

  @override
  String get pickDates => 'Escolher datas';

  @override
  String get budgetStatusOnTrack => 'Dentro do orçamento';

  @override
  String get budgetStatusOver => 'Acima do orçamento';

  @override
  String whatIfCutSpending(int percent) {
    return 'E se reduzisse as despesas discricionárias em $percent%?';
  }

  @override
  String get usesAveragePatterns =>
      'Usa os seus padrões médios de rendimentos e despesas das transações.';

  @override
  String get historicalNetSavingsNote =>
      'Com base na poupança líquida histórica. Ajuste a incerteza para alargar ou estreitar a faixa.';

  @override
  String get accountFilterLabel => 'Conta';

  @override
  String get noTransactionsForBudget => 'Sem transações para este orçamento.';

  @override
  String get noTransactionsForAccount => 'Sem transações para esta conta.';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String deletePayeeConfirmBody(String name) {
    return 'Eliminar o beneficiário \"$name\"? O Firefly III elimina também todas as transações com este beneficiário e as transações recorrentes que o usam. Pode anular isto no histórico.';
  }

  @override
  String deleteAccountConfirmBody(String name) {
    return 'Eliminar a conta \"$name\"? O Firefly III elimina também todas as transações de ou para esta conta e as transações recorrentes que a usam. Pode anular isto no histórico.';
  }

  @override
  String accountDeleted(String name) {
    return 'Conta \"$name\" eliminada.';
  }

  @override
  String failedToDeleteAccount(String error) {
    return 'Falha ao eliminar conta: $error';
  }

  @override
  String get budgetNameHint => 'Nome do orçamento';

  @override
  String budgetAmountWithSymbol(String symbol) {
    return 'Valor do orçamento ($symbol)';
  }

  @override
  String get chartLegendActual => 'Real';

  @override
  String get chartLegendWorst => 'Pior';

  @override
  String get chartLegendBest => 'Melhor';

  @override
  String get chartLegendWorstBest => 'Pior ↔ Melhor';

  @override
  String get today => 'hoje';

  @override
  String get mcpServer => 'Servidor MCP';

  @override
  String mcpStatusFailed(String error) {
    return 'Falhou: $error';
  }

  @override
  String mcpStatusRunning(int port) {
    return 'A correr na porta $port';
  }

  @override
  String get mcpStatusStarting => 'A iniciar…';

  @override
  String get mcpStatusNoKeys =>
      'Ainda sem chaves de agente, por isso o servidor está inativo';

  @override
  String get mcpAgentKeys => 'Chaves de agente';

  @override
  String get mcpAgentKeysHint =>
      'Os agentes autenticam-se com uma chave do FireRaccoon, não com o seu token do Firefly III. Cada chave age como a pessoa que a criou.';

  @override
  String get mcpNoAgentKeys => 'Ainda sem chaves de agente';

  @override
  String get mcpCreateKey => 'Criar chave';

  @override
  String get mcpKeyLabel => 'Etiqueta';

  @override
  String get mcpKeyLabelHint => 'Claude Desktop';

  @override
  String get mcpKeyIssuedTitle => 'Copie a sua chave de agente';

  @override
  String get mcpForgetKey => 'Esquecer esta chave';

  @override
  String get mcpPickKeyTitle => 'Que chave deve usar?';

  @override
  String get mcpWithoutKey => 'Sem chave';

  @override
  String get mcpShowKey => 'Mostrar chave';

  @override
  String get mcpKeyNotRecoverable =>
      'Esta chave foi criada antes de ser possível lê-la de novo. Revogue-a e crie uma nova.';

  @override
  String get mcpKeyIssuedBody =>
      'Cole isto no seu cliente MCP como initialize.params.apiKey, ou defina FIRERACCOON_API_KEY. Pode reabri-la mais tarde a partir desta lista.';

  @override
  String get mcpCopyKey => 'Copiar';

  @override
  String get mcpKeyCopied => 'Chave de agente copiada';

  @override
  String get mcpRevokeKey => 'Revogar';

  @override
  String get mcpRevokeKeyTitle => 'Revogar chave de agente?';

  @override
  String mcpRevokeKeyBody(String label) {
    return '$label deixa de funcionar de imediato e as suas ligações abertas são cortadas.';
  }

  @override
  String mcpKeyCreatedAt(String date) {
    return 'Criada em $date';
  }

  @override
  String mcpKeyRevokedAt(String date) {
    return 'Revogada em $date';
  }

  @override
  String get mcpServerCredentials => 'Credenciais do servidor MCP';

  @override
  String get mcpAddress => 'Endereço';

  @override
  String get mcpNotRunning => 'Parado';

  @override
  String get mcpAuthParameter => 'Parâmetro de autenticação';

  @override
  String get mcpTransportLabel => 'Transporte';

  @override
  String get mcpTransportTcp => 'TCP (apenas localhost)';

  @override
  String get mcpCopyConnection => 'Copiar dados de ligação';

  @override
  String get mcpConnectionCopied => 'Dados de ligação copiados';

  @override
  String mcpKeyLastUsedAt(String date) {
    return 'Usada em $date';
  }

  @override
  String get mcpKeyNeverUsed => 'Nunca usada';

  @override
  String mcpKeyOwner(String name, String role) {
    return 'Age como $name ($role)';
  }

  @override
  String get transactionDate => 'Data';

  @override
  String get moreOptions => 'Mais';

  @override
  String get foreignAmountLabel => 'Valor em moeda estrangeira';

  @override
  String get budgetLabel => 'Orçamento';

  @override
  String addedAt(String time) {
    return 'Adicionado $time';
  }

  @override
  String budgetLeftHelper(String budget, String amount) {
    return '$budget, restam $amount';
  }

  @override
  String budgetOverHelper(String budget, String amount) {
    return '$budget, $amount acima';
  }

  @override
  String budgetLeftHint(String budget, String amount, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return '$budget tem $amount restantes para $_temp0. Isso dá cerca de $perDay por dia.';
  }

  @override
  String get piggyBank => 'Mealheiro';

  @override
  String get noPiggyBank => '(nenhum mealheiro)';

  @override
  String get tags => 'Etiquetas';

  @override
  String get addTag => 'Adicionar uma etiqueta';

  @override
  String get subscription => 'Subscrição';

  @override
  String get interestDate => 'Data de juros';

  @override
  String get attachments => 'Anexos';

  @override
  String get notes => 'Notas';

  @override
  String get none => '(nenhum)';

  @override
  String get attachmentsNotSupported =>
      'A aplicação ainda não permite adicionar anexos.';

  @override
  String get deleteTransaction => 'Eliminar transação';

  @override
  String deleteTransactionConfirmBody(String description) {
    return 'Eliminar \"$description\"? Pode anular isto no histórico.';
  }

  @override
  String get transactionDeleted => 'Transação eliminada.';

  @override
  String failedToDeleteTransaction(String error) {
    return 'Falha ao eliminar a transação: $error';
  }

  @override
  String get transactionSaved => 'Transação guardada.';

  @override
  String savedButLeftUnreconciled(String error) {
    return 'Guardada, mas não foi possível marcá-la de novo como reconciliada: $error. Marque reconciliada e guarde para terminar.';
  }

  @override
  String failedToSaveTransaction(String error) {
    return 'Falha ao guardar a transação: $error';
  }

  @override
  String get transactionDuplicated => 'Transação duplicada.';

  @override
  String failedToDuplicateTransaction(String error) {
    return 'Falha ao duplicar a transação: $error';
  }

  @override
  String get duplicate => 'Duplicar';

  @override
  String get newTransaction => 'Nova transação';

  @override
  String get transactionCreated => 'Transação criada.';

  @override
  String failedToCreateTransaction(String error) {
    return 'Falha ao criar a transação: $error';
  }

  @override
  String get transactionFormIncomplete =>
      'Preencha a descrição, o valor e as duas contas.';

  @override
  String get transactionInformation => 'Informação da transação';

  @override
  String get addAnotherSplit => 'Adicionar outra divisão';

  @override
  String splitLabel(int number) {
    return 'Divisão $number';
  }

  @override
  String get removeSplit => 'Remover divisão';

  @override
  String splitCount(int count) {
    return '$count divisões';
  }

  @override
  String splitCategoriesCount(int count) {
    return '$count categorias';
  }

  @override
  String get splitMainAmount => 'Valor total';

  @override
  String get tooltipSplitMainAmount =>
      'Total da transação. Os valores das linhas devem somar este montante antes de guardar.';

  @override
  String splitTotalLabel(String amount) {
    return 'Total dividido: $amount';
  }

  @override
  String splitRemainder(String amount) {
    return 'Restante: $amount';
  }

  @override
  String splitsTotalMismatch(String expected) {
    return 'As divisões têm de somar $expected.';
  }

  @override
  String get splitOptionalFields => 'Campos opcionais';

  @override
  String get foreignCurrency => 'Moeda estrangeira';

  @override
  String get noSubscriptionsHint =>
      'Ainda não tem subscrições. Crie algumas na página Subscrições para associar despesas recorrentes.';

  @override
  String get newTransferAction => 'Nova transferência';

  @override
  String get liabilitiesTitle => 'Passivos';

  @override
  String get newIncome => 'Novo rendimento';

  @override
  String get newIncomeRaccoon => 'Novo furto';

  @override
  String get create => 'Criar';

  @override
  String get accountCreated => 'Conta criada.';

  @override
  String get liabilityCreated => 'Passivo criado.';

  @override
  String get budgetCreated => 'Orçamento criado.';

  @override
  String failedToCreateAccount(String error) {
    return 'Falha ao criar a conta: $error';
  }

  @override
  String failedToCreateBudget(String error) {
    return 'Falha ao criar o orçamento: $error';
  }

  @override
  String get noLiabilitiesFound => 'Nenhum passivo encontrado.';

  @override
  String get liabilityOwe => 'Você deve';

  @override
  String get liabilityPaidBack => 'Já pago';

  @override
  String get liabilityLimit => 'Limite';

  @override
  String liabilityPaidInFullStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quitado integralmente $count meses seguidos',
      one: 'Quitado integralmente 1 mês seguido',
    );
    return '$_temp0';
  }

  @override
  String liabilityPaidBackOf(String percent, String total) {
    return '$percent% de $total pago';
  }

  @override
  String liabilityInterestAbout(String rate) {
    return 'Cerca de $rate de juros';
  }

  @override
  String get liabilityExtraTitle => 'Pague um pouco a mais por mês';

  @override
  String liabilityBaselineNote(String amount) {
    return 'Calculado como $amount por mês em dez anos';
  }

  @override
  String get liabilityPaidOff => 'Quitado em';

  @override
  String get liabilityInterestLeft => 'Juros ainda a pagar';

  @override
  String get liabilitySoonerBy => 'Mais cedo em';

  @override
  String get liabilityNeverPaidOff => 'Não quita com esse valor';

  @override
  String liabilityYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String liabilityMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String get liabilityYearByYear => 'O que resta, ano a ano';

  @override
  String get liabilityNoRate =>
      'Informe uma taxa de juros para ver o plano de quitação.';

  @override
  String get liabilityType => 'Tipo de passivo';

  @override
  String get liabilityTypeDebt => 'Dívida';

  @override
  String get liabilityTypeLoan => 'Empréstimo';

  @override
  String get liabilityTypeMortgage => 'Crédito à habitação';

  @override
  String get liabilityDirection => 'Direção do passivo';

  @override
  String get liabilityDirectionOwe => 'Devo esta dívida a outra pessoa';

  @override
  String get liabilityDirectionOwed => 'Alguém me deve esta dívida';

  @override
  String get amountOwed => 'Valor em dívida';

  @override
  String get debtStartDate => 'Data de início da dívida';

  @override
  String get interestRate => 'Juros';

  @override
  String get interestPeriod => 'Período de juros';

  @override
  String get interestPeriodDaily => 'Por dia';

  @override
  String get includeInNetWorth => 'Incluir no património líquido';

  @override
  String get accountNumber => 'Número de conta';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get liabilityCurrencyHelp =>
      'Moeda predefinida desta conta de passivo.';

  @override
  String get interestPeriodHelp =>
      'Apenas informativo: o Firefly III não calcula juros automaticamente.';

  @override
  String failedToCreateLiability(String error) {
    return 'Falha ao criar o passivo: $error';
  }

  @override
  String get navLiabilitiesRaccoon => 'Dívidas';

  @override
  String get newTransferActionRaccoon => 'Nova mudança de esconderijo';

  @override
  String get liabilitiesTitleRaccoon => 'Dívidas a pagar';

  @override
  String tooltipOpenSection(String section) {
    return 'Abrir $section.';
  }

  @override
  String get tooltipOpenDashboard =>
      'Abrir o painel com os principais indicadores.';

  @override
  String get tooltipOpenAccounts => 'Abrir as suas contas e saldos.';

  @override
  String get tooltipOpenTransactions => 'Abrir todas as transações e filtros.';

  @override
  String get tooltipOpenBudgets => 'Abrir os orçamentos e progresso de gastos.';

  @override
  String get tooltipOpenPiggyBanks =>
      'Abrir objetivos de poupança e mealheiros.';

  @override
  String get tooltipOpenExpenses => 'Abrir análises de despesas.';

  @override
  String get tooltipOpenIncome => 'Abrir análises de receitas.';

  @override
  String get tooltipOpenTransfers =>
      'Abrir histórico e análises de transferências.';

  @override
  String get tooltipOpenLiabilities => 'Abrir visão de passivos e dívidas.';

  @override
  String get tooltipOpenProjection => 'Abrir cenários e previsões.';

  @override
  String get tooltipOpenPrognosis =>
      'Abrir o prognóstico de saldo no fim do mês.';

  @override
  String get projectionTabLongTerm => 'Previsão a longo prazo';

  @override
  String get tooltipOpenSettings => 'Abrir definições e ligação ao Firefly.';

  @override
  String get tooltipToggleSidebar => 'Expandir ou recolher a barra lateral.';

  @override
  String get tooltipSearchTransactions => 'Pesquisar texto na página atual.';

  @override
  String get tooltipToggleViewMode => 'Alternar entre vista de lista e grelha.';

  @override
  String get refreshFromFirefly => 'Atualizar';

  @override
  String get tooltipRefreshFromFirefly => 'Recarregar dados do Firefly III';

  @override
  String get viewModeCards => 'Cartões';

  @override
  String get viewModeRows => 'Linhas';

  @override
  String get viewModeTightRows => 'Linhas compactas';

  @override
  String get columnSelection => 'Selecionar colunas';

  @override
  String get columnDate => 'Data';

  @override
  String get columnAccount => 'Conta';

  @override
  String get columnType => 'Modo';

  @override
  String get columnPayee => 'Entidade';

  @override
  String get columnDescription => 'Comentário';

  @override
  String get columnCategory => 'Categoria';

  @override
  String get columnBudget => 'Orçamento';

  @override
  String get columnAmount => 'Montante';

  @override
  String get columnReconciled => 'Reconciliado';

  @override
  String get columnBalance => 'Saldo';

  @override
  String get tooltipTransactionType => 'Escolher o tipo de transação.';

  @override
  String get tooltipFieldDescription => 'O que aconteceu nesta transação.';

  @override
  String get tooltipFieldSourceAccount => 'Conta de onde sai o dinheiro.';

  @override
  String get tooltipFieldDestinationAccount =>
      'Conta para onde vai o dinheiro.';

  @override
  String get tooltipSwapTransferAccounts => 'Trocar as duas contas.';

  @override
  String get tooltipTurnDirectionRound =>
      'Inverter o sentido: o dinheiro passa a ir ao contrário.';

  @override
  String get disconnectConfirmTitle => 'Desconectar o Firefly III';

  @override
  String get connectionFailedNotFirefly =>
      'Esse endereço respondeu, mas não com a API do Firefly III. Verifique o URL do servidor: um endereço de interface, ou um atrás de uma página de início de sessão, responde a todos os caminhos com uma página web.';

  @override
  String get connectionFailedUnauthorized =>
      'O servidor respondeu e recusou o token. Verifique o token de acesso pessoal.';

  @override
  String get connectionFailedUnreachable =>
      'Não foi possível alcançar esse servidor. Verifique o endereço e se está a funcionar.';

  @override
  String connectionFailedServer(String status) {
    return 'O servidor respondeu com um erro (HTTP $status). Verifique os registos dele e tente novamente.';
  }

  @override
  String get connectionFailedInsecure =>
      'Esse é um endereço http:// simples. Ative Permitir ligações HTTP se for intencional.';

  @override
  String get disconnectConfirmMessage =>
      'Isto apaga o URL do servidor e o token de acesso pessoal do porta-chaves deste dispositivo. Terá de os introduzir novamente para reconectar.';

  @override
  String get tooltipFieldDate => 'Data e hora da transação.';

  @override
  String get tooltipFieldAmount => 'Montante principal na moeda selecionada.';

  @override
  String get tooltipFieldForeignAmount => 'Montante opcional noutra moeda.';

  @override
  String get tooltipFieldForeignCurrency =>
      'Moeda usada no montante estrangeiro.';

  @override
  String get tooltipFieldBudget => 'Associar esta linha a um orçamento.';

  @override
  String get tooltipFieldCategory => 'Categoria para relatórios e filtros.';

  @override
  String get tooltipFieldPiggyBank => 'Associar esta linha a um mealheiro.';

  @override
  String get tooltipFieldTags =>
      'Etiquetas para filtrar rápido. Enter adiciona uma, o X retira-a.';

  @override
  String get tooltipFieldSubscription =>
      'Associar esta linha a uma subscrição.';

  @override
  String get tooltipFieldInterestDate => 'Data opcional de juro ou lançamento.';

  @override
  String get tooltipFieldAttachments =>
      'Anexos visíveis, mas envio ainda não suportado.';

  @override
  String get tooltipFieldNotes => 'Detalhes extra para referência futura.';

  @override
  String get tooltipAddSplit => 'Adicionar outra divisão a esta transação.';

  @override
  String get tooltipRemoveSplit => 'Remover esta linha de divisão.';

  @override
  String get tooltipCancelTransaction => 'Descartar alterações e fechar.';

  @override
  String get tooltipSaveTransaction => 'Guardar esta transação.';

  @override
  String get tooltipCancel => 'Descartar alterações e fechar sem guardar.';

  @override
  String get tooltipSave => 'Guardar as suas alterações.';

  @override
  String get tooltipCreate => 'Criar o novo item.';

  @override
  String get tooltipConfirmDelete => 'Eliminar permanentemente este item.';

  @override
  String get tooltipConfirmChallenge =>
      'Escreva a palavra pedida para confirmar a eliminação.';

  @override
  String get tooltipExpandDetails => 'Mostrar mais detalhes.';

  @override
  String get tooltipCollapseDetails => 'Ocultar detalhes extra.';

  @override
  String get tooltipClearDate => 'Remover a data selecionada.';

  @override
  String get tooltipAccountName => 'Nome mostrado em listas e relatórios.';

  @override
  String get tooltipAccountCurrentBalance => 'Saldo atual no Firefly até hoje.';

  @override
  String get tooltipAccountEndOfMonthBalance =>
      'Saldo previsto na data selecionada, incluindo transações agendadas, recorrências e faturas.';

  @override
  String get tooltipBalanceDatePick => 'Mostrar saldos noutra data';

  @override
  String get tooltipBalanceDateReset => 'Voltar ao fim deste mês';

  @override
  String get tooltipBalanceBeyondForecast =>
      'A previsão não vai tão longe, por isso este é o último valor projetado.';

  @override
  String get tooltipRecordedBalance =>
      'Saldo registado no livro até esta data, incluindo transações já datadas à frente.';

  @override
  String get tooltipBudgetName => 'Nome deste orçamento de despesas.';

  @override
  String get tooltipBudgetAmount =>
      'Valor limite para este período de orçamento.';

  @override
  String get tooltipSubscriptionName =>
      'Nome da fatura ou subscrição recorrente.';

  @override
  String get tooltipSubscriptionCurrency =>
      'Moeda usada para os montantes previstos.';

  @override
  String get tooltipSubscriptionAmountMin =>
      'Cobrança mínima prevista por período.';

  @override
  String get tooltipSubscriptionAmountMax =>
      'Cobrança máxima prevista por período.';

  @override
  String get tooltipSubscriptionStartDate =>
      'Data em que a subscrição começa ou foi registada.';

  @override
  String get tooltipSubscriptionRepeats =>
      'Com que frequência esta subscrição se repete.';

  @override
  String get tooltipSubscriptionSkip =>
      'Ignorar as próximas N ocorrências antes de cobrar.';

  @override
  String get tooltipSubscriptionEndDate =>
      'Data opcional em que a subscrição termina.';

  @override
  String get tooltipSubscriptionExtensionDate =>
      'Data opcional para prolongar ou pausar a cobrança.';

  @override
  String get tooltipSubscriptionGroup =>
      'Etiqueta de grupo opcional para organizar subscrições.';

  @override
  String get tooltipSubscriptionActive =>
      'Se esta subscrição está atualmente ativa.';

  @override
  String get tooltipPiggyBankName => 'Nome deste objetivo de poupança.';

  @override
  String get tooltipPiggyBankTargetAmount =>
      'Montante total que pretende poupar.';

  @override
  String get tooltipPiggyBankCurrency =>
      'Moeda do objetivo e da poupança acompanhada.';

  @override
  String get tooltipPiggyBankAccounts =>
      'Contas cujos saldos contam para este objetivo.';

  @override
  String tooltipPiggyBankAccount(String name) {
    return 'Incluir $name neste mealheiro.';
  }

  @override
  String get tooltipPiggyBankStartDate =>
      'Quando começou a acompanhar este objetivo.';

  @override
  String get tooltipPiggyBankTargetDate =>
      'Prazo opcional para atingir o objetivo.';

  @override
  String get tooltipPiggyBankGroup =>
      'Etiqueta de grupo opcional para organizar mealheiros.';

  @override
  String get tooltipThemeLight => 'Usar o esquema de cores claro.';

  @override
  String get tooltipThemeDark => 'Usar o esquema de cores escuro.';

  @override
  String get tooltipThemePaletteClassic =>
      'Paleta clássica inspirada no Firefly.';

  @override
  String get tooltipThemePaletteSpectrum =>
      'Paleta multicolorida vívida para categorias.';

  @override
  String get tooltipThemePaletteRaccoon =>
      'Paleta divertida com tema guaxinim.';

  @override
  String get tooltipThemeAccent =>
      'Cor de destaque para botões, ligações e realces.';

  @override
  String tooltipThemeAccentOption(String name) {
    return 'Usar $name como cor de destaque.';
  }

  @override
  String get tooltipThemeDone => 'Fechar e manter o tema selecionado.';

  @override
  String get repeatIntervalLabel => 'Intervalo';

  @override
  String get repeatIntervalHelp =>
      'Com que frequência se repete, p. ex. a cada 3 meses.';

  @override
  String repeatEveryNDays(int count) {
    return 'A cada $count dias';
  }

  @override
  String repeatEveryNWeeks(int count) {
    return 'A cada $count semanas';
  }

  @override
  String repeatEveryNMonths(int count) {
    return 'A cada $count meses';
  }

  @override
  String repeatEveryNYears(int count) {
    return 'A cada $count anos';
  }

  @override
  String get writeAheadDays =>
      'Escrever transações recorrentes com antecedência';

  @override
  String get writeAheadDaysDescription =>
      'Criar as próximas transações recorrentes com esta antecedência.';

  @override
  String get writeAheadOff => 'Desligado';

  @override
  String writeAheadNDays(int count) {
    return '$count dias';
  }

  @override
  String get plannedLabel => 'Planeado';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navHistoryRaccoon => 'Replay de assaltos';

  @override
  String get tooltipOpenHistory => 'Abrir o histórico de anular/refazer.';

  @override
  String get tooltipUndo => 'Anular a última ação.';

  @override
  String get tooltipRedo => 'Refazer a última ação anulada.';

  @override
  String get undo => 'Anular';

  @override
  String get redo => 'Refazer';

  @override
  String get clear => 'Limpar';

  @override
  String get advanced => 'Avançado';

  @override
  String get undoHistorySize => 'Tamanho do histórico Anular/Refazer';

  @override
  String undoHistoryStoredEntries(int count, int limit) {
    return 'Entradas guardadas: $count / $limit';
  }

  @override
  String get openHistoryScreen => 'Abrir ecrã de histórico';

  @override
  String undoHistoryLimitRange(int min, int defaultValue, int max) {
    return 'Mín $min  •  Predef. $defaultValue  •  Máx $max';
  }

  @override
  String get searchHistory => 'Pesquisar no histórico';

  @override
  String get allActions => 'Todas as ações';

  @override
  String get noHistoryEntriesMatchFilters =>
      'Nenhuma entrada corresponde aos filtros.';

  @override
  String get historyEntryWhatChanged => 'O que mudou';

  @override
  String get historyEntryNothingRecorded =>
      'Nada foi registado para esta alteração.';

  @override
  String get historyEntryRevert => 'Reverter esta alteração';

  @override
  String get historyEntryReverted => 'Alteração revertida';

  @override
  String historyEntryRevertFailed(String error) {
    return 'Não foi possível reverter esta alteração: $error';
  }

  @override
  String historyEntryCleared(String before) {
    return '$before (limpo)';
  }

  @override
  String historyExportedTo(String path) {
    return 'Histórico exportado para $path';
  }

  @override
  String get historyExportedAndShared =>
      'Histórico exportado e folha de partilha aberta';

  @override
  String get exportJson => 'Exportar JSON';

  @override
  String get jumpToCurrent => 'Ir para a entrada atual';

  @override
  String get historyExportSubject => 'Exportação do histórico';

  @override
  String get historyExportText => 'Exportação de histórico FireRaccoon';

  @override
  String get historySectionToday => 'Hoje';

  @override
  String get historySectionYesterday => 'Ontem';

  @override
  String get historySectionOlder => 'Mais antigo';

  @override
  String get historyStateUndone => 'Desfeito';

  @override
  String get historyStateLatest => 'Mais recente';

  @override
  String get historyYouAreHere => 'Você está aqui';

  @override
  String historyEntriesCount(int count, int limit) {
    return '$count / $limit';
  }

  @override
  String get historyUndoExplainer =>
      'Mudou de ideia? Desfazer volta um passo de cada vez, mesmo depois de reiniciar. Refazer avança de novo.';

  @override
  String historyKeepLimitTitle(int count) {
    return 'Mantendo as últimas $count alterações';
  }

  @override
  String historyKeepLimitStored(int count) {
    return '$count guardadas agora. Altere o limite em Definições.';
  }

  @override
  String get historyOpenSettings => 'Abrir Definições';

  @override
  String get undoActionTypeThemeMode => 'Modo do tema';

  @override
  String get undoActionTypeThemePalette => 'Paleta do tema';

  @override
  String get undoActionTypeThemeAccent => 'Cor de destaque';

  @override
  String get undoActionTypeThemeFunMode => 'Modo Raccoon';

  @override
  String get undoActionTypeLocale => 'Idioma';

  @override
  String get undoActionTypeViewMode => 'Modo de visualização';

  @override
  String get undoActionTypeTransactionPageSize => 'Transações por página';

  @override
  String get undoActionTypePrognosisHorizon => 'Horizonte da projeção';

  @override
  String get undoActionTypePrognosisInclusion => 'Inclusões da projeção';

  @override
  String get undoActionTypePrognosisMarginPercent => 'Margem da projeção';

  @override
  String get undoActionTypeAccountCreate => 'Conta criada';

  @override
  String get undoActionTypeAccountUpdate => 'Conta atualizada';

  @override
  String get undoActionTypeAccountDelete => 'Conta eliminada';

  @override
  String get undoActionTypeBudgetCreate => 'Orçamento criado';

  @override
  String get undoActionTypeBudgetUpdate => 'Orçamento atualizado';

  @override
  String get undoActionTypeBudgetDelete => 'Orçamento eliminado';

  @override
  String get undoActionTypeTransactionCreate => 'Transação criada';

  @override
  String get undoActionTypeTransactionUpdate => 'Transação atualizada';

  @override
  String get undoActionTypeTransactionDelete => 'Transação eliminada';

  @override
  String get undoActionTypeBillCreate => 'Subscrição criada';

  @override
  String get undoActionTypeBillUpdate => 'Subscrição atualizada';

  @override
  String get undoActionTypeBillDelete => 'Subscrição eliminada';

  @override
  String get undoActionTypeRecurrenceCreate => 'Transação recorrente criada';

  @override
  String get undoActionTypeRecurrenceUpdate =>
      'Transação recorrente atualizada';

  @override
  String get undoActionTypeRecurrenceDelete => 'Transação recorrente eliminada';

  @override
  String get undoActionTypePiggyBankCreate => 'Mealheiro criado';

  @override
  String get undoActionTypePiggyBankUpdate => 'Mealheiro atualizado';

  @override
  String get undoActionTypePiggyBankDelete => 'Mealheiro eliminado';

  @override
  String get undoActionTypeLiabilityCreate => 'Passivo criado';

  @override
  String get searchHintTitle => 'Comece a digitar para pesquisar';

  @override
  String get searchHintSubtitle =>
      'Pesquise por descrição, conta, categoria, tag, nota ou valor.';

  @override
  String get noSuggestions => 'Nenhuma sugestão encontrada';

  @override
  String get invalidAmount =>
      'O montante deve ser um número válido superior a 0.';

  @override
  String get invalidForeignAmount =>
      'O montante em moeda estrangeira deve ser um número válido superior a 0.';

  @override
  String get exportFireflyData => 'Copiar dados do Firefly';

  @override
  String get exportFireflyDataDescription =>
      'Guarda um instantâneo dos seus dados do Firefly num ficheiro JSON: contas, transações com cada divisão, orçamentos, categorias, etiquetas, faturas, mealheiros, regras recorrentes e moedas.\n\nNão é uma cópia de segurança completa. O Firefly III não tem função de cópia de segurança, e uma aplicação que usa a sua API não consegue alcançar a base de dados nem a chave da instância. Os anexos são listados, sem o conteúdo. Restaurar um Firefly funcional exige um arquivo de volumes feito no servidor; consulte o guia de implantação.';

  @override
  String fireflyDataExportedTo(String path) {
    return 'Dados do Firefly exportados para $path';
  }

  @override
  String get missingInformation => 'Informação em falta';

  @override
  String get missingDescription => 'Por favor insira uma descrição.';

  @override
  String get missingAmount => 'Por favor insira um montante.';

  @override
  String get numberFormat => 'Formato de números';

  @override
  String get dateFormat => 'Formato de datas';

  @override
  String get followsLanguage => 'Segue o idioma';

  @override
  String get followsSystem => 'Segue o sistema';

  @override
  String get formattingDescription =>
      'Como os montantes e as datas são escritos, uma escolha separada do idioma da aplicação.';

  @override
  String get selectNumberFormat => 'Formato de números';

  @override
  String get selectDateFormat => 'Formato de datas';

  @override
  String get recentProblems => 'Problemas recentes';

  @override
  String get recentProblemsDescription =>
      'O que falhou desde que esta aplicação arrancou, o mais recente no fim. Nada aqui sai do dispositivo até o copiar.';

  @override
  String get noRecentProblems =>
      'Nada falhou desde que esta aplicação arrancou.';

  @override
  String get copyProblems => 'Copiar';

  @override
  String get clearProblems => 'Limpar';

  @override
  String problemsCopied(int count) {
    return '$count linhas copiadas.';
  }

  @override
  String get missingForeignAmount => 'Indique o montante em moeda estrangeira.';

  @override
  String get missingAccounts =>
      'Por favor selecione a conta de origem e destino.';

  @override
  String get appUsers => 'Usuários do aplicativo';

  @override
  String get enableAppUsers => 'Ativar usuários do aplicativo';

  @override
  String get enableAppUsersDescription =>
      'Adicione os membros da casa que usam esta aplicação e têm partes das contas. Todos partilham os mesmos dados do Firefly III.';

  @override
  String get createAdmin => 'Criar conta de administrador';

  @override
  String get createAdminDescription =>
      'A primeira pessoa torna-se administradora. Pode adicionar mais pessoas depois.';

  @override
  String get addUser => 'Adicionar usuário';

  @override
  String get editUser => 'Editar usuário';

  @override
  String get deleteUser => 'Excluir usuário';

  @override
  String get role => 'Função';

  @override
  String get roleAdmin => 'Administrador';

  @override
  String get roleUser => 'Usuário';

  @override
  String get roleViewer => 'Visualizador';

  @override
  String get roleAdminDescription =>
      'Acesso total, incluindo as definições do Firefly e a gestão de pessoas.';

  @override
  String get roleUserDescription =>
      'Pode adicionar e editar dados financeiros.';

  @override
  String get roleViewerDescription => 'Acesso apenas de leitura.';

  @override
  String get requireLogin => 'Exigir login a cada inicialização';

  @override
  String get requireLoginDescription =>
      'Quando ativo, cada inicialização pede uma senha (ou biometria), tal como 15 minutos sem uso. Todas as pessoas precisam de uma senha antes de ativar.';

  @override
  String get switchUser => 'Trocar de pessoa';

  @override
  String get selectUserSubtitle =>
      'Escolha o perfil a usar. Pessoas com senha precisam digitá-la para continuar.';

  @override
  String enterPersonPassword(String name) {
    return 'Senha de $name';
  }

  @override
  String get assignPerson => 'Pessoa vinculada';

  @override
  String get noPersonAssigned => 'Nenhuma';

  @override
  String get myAccount => 'Minha conta';

  @override
  String get changePassword => 'Alterar senha';

  @override
  String get setPassword => 'Definir senha';

  @override
  String get clearPassword => 'Remover senha';

  @override
  String get passwordOptionalHint =>
      'Opcional. Deixe em branco para ignorar. Obrigatória apenas se o início de sessão com senha estiver ativo.';

  @override
  String get currentPassword => 'Senha atual';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get confirmNewPassword => 'Confirmar nova senha';

  @override
  String get logout => 'Sair';

  @override
  String get login => 'Entrar';

  @override
  String get username => 'Nome de usuário';

  @override
  String get password => 'Senha';

  @override
  String get loginSubtitle => 'Entre para continuar no FireRaccoon.';

  @override
  String get loginMissingFields => 'Informe seu nome de usuário e senha.';

  @override
  String get loginInvalidCredentials => 'Nome de usuário ou senha incorretos.';

  @override
  String get signInWithPassword => 'Entrar com uma senha';

  @override
  String get backToProfiles => 'Voltar aos perfis';

  @override
  String get passwordTooWeak =>
      'A senha tem de ter pelo menos 10 caracteres e incluir uma maiúscula, uma minúscula, um algarismo e um carácter especial.';

  @override
  String get passwordRequirements =>
      'Pelo menos 10 caracteres, com maiúscula, minúscula, algarismo e carácter especial.';

  @override
  String passwordMissingRequirements(String requirements) {
    return 'Falta à senha: $requirements.';
  }

  @override
  String get passwordReqMinLength => 'pelo menos 10 caracteres';

  @override
  String get passwordReqUpper => 'uma maiúscula';

  @override
  String get passwordReqLower => 'uma minúscula';

  @override
  String get passwordReqDigit => 'um algarismo';

  @override
  String get passwordReqSpecial => 'um carácter especial';

  @override
  String get passwordPwned =>
      'Esta senha apareceu numa fuga de dados conhecida. Escolha outra.';

  @override
  String get passwordsDoNotMatch => 'As senhas não coincidem.';

  @override
  String get usernameTaken => 'Esse nome de usuário já está em uso.';

  @override
  String get currentPasswordIncorrect => 'A senha atual está incorreta.';

  @override
  String get userCreated => 'Usuário criado.';

  @override
  String get userUpdated => 'Usuário atualizado.';

  @override
  String get userDeleted => 'Usuário excluído.';

  @override
  String get passwordChanged => 'Senha atualizada.';

  @override
  String get passwordCleared => 'Senha removida.';

  @override
  String get deleteUserConfirmTitle => 'Excluir usuário';

  @override
  String deleteUserConfirmMessage(String username) {
    return 'Remove $username e as suas partes das contas. Os dados do Firefly III não são afetados.';
  }

  @override
  String signedInAs(String username) {
    return 'Conectado como $username';
  }

  @override
  String get usernameRequired => 'Informe um nome de usuário.';

  @override
  String get unlockWithBiometrics => 'Desbloquear com biometria';

  @override
  String get unlockWithBiometricsDescription =>
      'Use Face ID, Touch ID, impressão digital ou o PIN do dispositivo no ecrã de login.';

  @override
  String get biometricUnlockReason => 'Desbloquear o FireRaccoon';

  @override
  String get biometricEnableReason =>
      'Confirme para ativar o desbloqueio biométrico';

  @override
  String get biometricUnlockFailed =>
      'O desbloqueio biométrico foi cancelado ou falhou.';

  @override
  String get biometricTouchReader => 'Toque no leitor de impressões digitais';

  @override
  String get peopleMissingPasswordsTitle => 'Senhas em falta';

  @override
  String peopleMissingPasswordsMessage(String names) {
    return 'Defina uma senha para estas pessoas antes de ativar o início de sessão com senha: $names.';
  }

  @override
  String get hasPassword => 'Senha definida';

  @override
  String get noPasswordSet => 'Sem senha';

  @override
  String get cropAvatarTitle => 'Ajustar foto';

  @override
  String get saveAvatar => 'Guardar foto';

  @override
  String get chooseAvatar => 'Foto de perfil';

  @override
  String get uploadAvatar => 'Carregar foto';

  @override
  String get avatarPresets => 'Guaxinins predefinidos';

  @override
  String get avatarTooSmall => 'A imagem é demasiado pequena (mínimo 10 KB).';

  @override
  String get avatarTooLarge => 'A imagem é demasiado grande (máximo 5 MB).';

  @override
  String get avatarInvalidFormat =>
      'Não foi possível ler a imagem. Use um ficheiro JPG ou PNG.';

  @override
  String get personAppearance => 'Aparência';

  @override
  String get personLanguage => 'Idioma';

  @override
  String get allPeople => 'Todas as pessoas';

  @override
  String get filterByPersonTooltip => 'Filtrar por pessoa';

  @override
  String get peopleAndOwnership => 'Pessoas';

  @override
  String get peopleAndOwnershipSubtitle =>
      'Perfis, funções, senhas e propriedade das contas';

  @override
  String get addPerson => 'Adicionar pessoa';

  @override
  String get editPerson => 'Editar pessoa';

  @override
  String get deletePerson => 'Eliminar pessoa';

  @override
  String get cannotDeleteOnlyAdmin =>
      'Não pode eliminar o único administrador. Promova primeiro outra pessoa.';

  @override
  String get cannotDemoteOnlyAdmin =>
      'Não pode despromover o único administrador. Promova primeiro outra pessoa.';

  @override
  String get personName => 'Nome da pessoa';

  @override
  String get selectOwners => 'Atribuir proprietários';

  @override
  String get customSplit => 'Divisão percentual personalizada';

  @override
  String get accountAssignments =>
      'Atribuição de contas e proporções de divisão';

  @override
  String get colorBadge => 'Cor do distintivo';

  @override
  String get settingsBackup => 'Cópia de segurança e restauro';

  @override
  String get exportSettingsDisclosureTitle => 'O que vai para o ficheiro?';

  @override
  String get exportSettingsDisclosure =>
      'INCLUÍDO:\n• Pessoas, as suas funções e atribuições de contas\n• Classificações de contas, disposição e preferências\n• Definições de prognóstico e o URL do Firefly\n\nNÃO INCLUÍDO:\n• Chaves de agente MCP. Nunca saem deste dispositivo, por isso um agente precisa de uma chave emitida onde vai correr.\n• Os seus dados do Firefly: contas, transações, orçamentos. Ficam no Firefly III.\n• Fotos de perfil personalizadas e desbloqueio biométrico\n• O token da API do Firefly e os hashes das senhas, a menos que defina uma frase-passe de cópia no ecrã seguinte, que os sela no ficheiro';

  @override
  String get exportSettingsContinue => 'Exportar';

  @override
  String get exportSettings => 'Exportar definições';

  @override
  String get exportSettingsDescription =>
      'Guarda as pessoas e as suas funções, atribuições e classificações de contas, disposição, preferências, definições de prognóstico e o URL do Firefly num ficheiro JSON.\n\nFicam de fora: as chaves de agente MCP, que nunca saem deste dispositivo; os seus dados do Firefly (contas, transações, orçamentos), que ficam no Firefly III; as fotos de perfil personalizadas; e o desbloqueio biométrico. O token da API do Firefly e os hashes das senhas só são incluídos se definir uma frase-passe de cópia, que os cifra.';

  @override
  String get importSettings => 'Importar definições';

  @override
  String get importSettingsDescription =>
      'Substitui o que está neste dispositivo por um ficheiro exportado anteriormente: pessoas e as suas funções, atribuições e classificações de contas, disposição, preferências, definições de prognóstico e a ligação ao Firefly, se o ficheiro tiver uma.\n\nDepois, elimina as chaves de agente MCP cujo dono já não exista. Uma chave criada antes de as Pessoas serem configuradas pertence a \"este dispositivo\", por isso importar pessoas remove-a e qualquer agente que a use deixa de funcionar.\n\nNão restaura fotos de perfil personalizadas nem o desbloqueio biométrico. O início de sessão com senha fica desativado, a menos que o ficheiro traga hashes de senha portáteis e introduza a respetiva frase-passe.';

  @override
  String get importConnectionTitle => 'Este é o seu servidor?';

  @override
  String importConnectionMessage(String url) {
    return 'Esta cópia foi feita por uma versão mais antiga, que não protegia o endereço a que se liga. O seu token do Firefly III será enviado para:\n\n$url\n\nContinue apenas se for o seu servidor.';
  }

  @override
  String get importSettingsConfirmTitle => 'Substituir definições?';

  @override
  String get importSettingsConfirmMessage =>
      'SUBSTITUÍDO neste dispositivo:\n• Pessoas, as suas funções e atribuições de contas\n• Classificações de contas\n• Disposição: menu lateral, colunas, modo de vista, densidade das linhas\n• Tema, idioma, período do painel, tamanho da página, dias de escrita antecipada, limite de anulações\n• Definições de prognóstico\n• A ligação ao Firefly, se o ficheiro tiver uma\n\nELIMINADO:\n• Chaves de agente MCP cujo dono já não exista depois. Uma chave criada antes de as Pessoas serem configuradas pertence a \"este dispositivo\" e será removida, por isso qualquer agente que a use deixa de funcionar e precisa de uma chave nova.\n\nNÃO RESTAURADO:\n• Fotos de perfil personalizadas e desbloqueio biométrico\n• Início de sessão com senha, a menos que o ficheiro traga hashes de senha portáteis e introduza a respetiva frase-passe';

  @override
  String get backupPassphraseExportTitle => 'Proteger cópia';

  @override
  String get backupPassphraseExportMessage =>
      'Escolha uma frase-passe para cifrar o token da API do Firefly e os hashes das senhas neste ficheiro. Vai precisar da mesma frase-passe para importar.';

  @override
  String get backupPassphraseImportTitle => 'Desbloquear cópia';

  @override
  String get backupPassphraseImportMessage =>
      'Introduza a frase-passe usada ao exportar este ficheiro de definições.';

  @override
  String get backupPassphrase => 'Frase-passe da cópia';

  @override
  String get backupPassphraseRequired => 'Introduza a frase-passe da cópia.';

  @override
  String get backupPassphraseShow => 'Mostrar frase-passe';

  @override
  String get backupPassphraseHide => 'Ocultar frase-passe';

  @override
  String settingsExportedTo(String path) {
    return 'Definições exportadas para $path';
  }

  @override
  String get settingsImported => 'Definições importadas.';

  @override
  String settingsImportFailed(String error) {
    return 'Não foi possível importar as definições: $error';
  }

  @override
  String get settingsExportSubject => 'Definições do FireRaccoon';

  @override
  String get settingsExportText =>
      'Cópia de segurança das definições do FireRaccoon';

  @override
  String get recordedBalance => 'Registado';

  @override
  String get upcoming => 'Próximas';

  @override
  String get fireflyBackups => 'Cópias de segurança do Firefly';

  @override
  String get fireflyBackupsHint =>
      'Uma cópia de segurança leva o que a API do Firefly entrega: contas, transações, orçamentos, faturas, mealheiros, recorrências e anexos, mais a exportação do próprio Firefly, que é a única cópia das regras e dos limites de orçamento. Não chega à base de dados nem à chave da instância, por isso uma instância destruída continua a precisar do arquivo do volume.';

  @override
  String get backupTakeNow => 'Criar cópia de segurança';

  @override
  String backupReading(String stage) {
    return 'A ler $stage…';
  }

  @override
  String get backupNone => 'Ainda sem cópias de segurança';

  @override
  String get backupUnavailableHere =>
      'Esta versão não tem onde guardar uma cópia de segurança, por isso não é possível criar nenhuma aqui.';

  @override
  String get backupKeptInBrowser =>
      'As cópias de segurança ficam neste navegador. Limpar os dados do site apaga-as, por isso descarregue as que interessam.';

  @override
  String get backupIncomplete => 'Faltam partes';

  @override
  String backupSize(int files, String kilobytes) {
    return '$files ficheiros, $kilobytes kB';
  }

  @override
  String backupCountsSummary(int transactions, int accounts) {
    return '$transactions transações, $accounts contas';
  }

  @override
  String get backupDeleteTitle => 'Eliminar esta cópia de segurança?';

  @override
  String backupDeleteBody(String id) {
    return '$id desaparece com tudo o que tem dentro, e mais nada guarda uma cópia.';
  }

  @override
  String get backupPrune => 'Eliminar cópias antigas';

  @override
  String get backupPruneTitle => 'Eliminar cópias com mais de';

  @override
  String backupPruneDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get backupPruneYear => '1 ano';

  @override
  String get backupPruneCustom => 'Dias';

  @override
  String backupPrunePreview(int count, String kilobytes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cópias',
      one: '1 cópia',
    );
    return '$_temp0, $kilobytes kB. A cópia completa mais recente é sempre mantida.';
  }

  @override
  String get backupPruneNothing =>
      'Nenhuma cópia é tão antiga, além da completa mais recente.';

  @override
  String backupSelected(int count) {
    return '$count selecionada(s)';
  }

  @override
  String get backupSelectAll => 'Selecionar tudo';

  @override
  String get backupDownloadSelected => 'Transferir';

  @override
  String backupDeleteManyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminar $count cópias?',
      one: 'Eliminar 1 cópia?',
    );
    return '$_temp0';
  }

  @override
  String backupDeleteManyBody(String kilobytes) {
    return '$kilobytes kB desaparecem e não há cópia noutro lado.';
  }

  @override
  String backupsDeleted(int deleted, int failed) {
    return '$deleted eliminada(s), $failed falharam';
  }

  @override
  String backupTaken(String id) {
    return 'Cópia de segurança $id criada';
  }

  @override
  String backupFailed(String error) {
    return 'Não foi possível criar a cópia de segurança: $error';
  }

  @override
  String get backupSaveSnapshot => 'Guardar instantâneo';

  @override
  String backupSavedTo(String path) {
    return 'Instantâneo guardado em $path';
  }

  @override
  String get backupRestore => 'Restaurar';

  @override
  String get backupRestoreTitle =>
      'Restaurar a partir desta cópia de segurança?';

  @override
  String get backupRestorePlanning => 'A calcular o que mudaria…';

  @override
  String get backupRestoreNothing =>
      'Nada para repor: o registo já corresponde a esta cópia de segurança.';

  @override
  String backupRestoreSummary(int creates, int updates, int deletes) {
    return '$creates para repor, $updates para reescrever, $deletes para remover.';
  }

  @override
  String get backupRestoreDeletes =>
      'Remover também linhas acrescentadas desde esta cópia';

  @override
  String get backupRestoreNote =>
      'As linhas repostas voltam com identificadores novos, e é criada uma cópia de segurança antes de qualquer escrita. Regras, limites de orçamento e moedas não podem ser reescritos pela API.';

  @override
  String backupRestoreDone(int applied, int failed) {
    return '$applied linhas restauradas, $failed falharam';
  }

  @override
  String backupRestoreFailed(String error) {
    return 'Não foi possível restaurar: $error';
  }

  @override
  String get backupRestoreWrongLedger =>
      'Esta cópia de segurança foi criada por outro utilizador do Firefly, por isso não pode ser restaurada aqui.';

  @override
  String backupRestoring(int done, int total) {
    return 'A restaurar $done de $total';
  }

  @override
  String get backupTakeProtected => 'Criar cópia protegida';

  @override
  String get backupEncryptedBadge => 'Protegida por palavra-passe';

  @override
  String get backupPasswordNeeded =>
      'Esta cópia de segurança está protegida por palavra-passe.';

  @override
  String get backupPasswordWrong =>
      'Essa palavra-passe não abre esta cópia de segurança.';

  @override
  String get backupVerify => 'Verificar';

  @override
  String get backupVerifyIntact => 'Intacta, e corresponde ao registo';

  @override
  String backupVerifyDrifted(int creates, int updates, int deletes) {
    return 'Intacta. O registo mudou: faltam $creates, $updates alteradas, $deletes acrescentadas desde então.';
  }

  @override
  String backupVerifyBroken(int count, String first) {
    return '$count problemas com esta cópia: $first';
  }

  @override
  String get backupOpen => 'Abrir';

  @override
  String get notConnectedTitle => 'Ups, ainda sem servidor';

  @override
  String get notConnectedBody =>
      'O FireRaccoon não está ligado ao Firefly III, por isso não há nada para mostrar. Ligue o seu servidor e as suas contas aparecem aqui.';

  @override
  String get notConnectedAction => 'Abrir definições';

  @override
  String get notConnectedTitleRaccoon => 'Ups, os caixotes estão vazios';

  @override
  String get notConnectedBodyRaccoon =>
      'Ainda não há nada para remexer. Aponte o FireRaccoon ao seu servidor Firefly III e as coisas boas aparecem aqui.';

  @override
  String get credentialsLockedTitle => 'À espera do seu porta-chaves';

  @override
  String get credentialsLockedBody =>
      'A sua ligação está guardada, mas o porta-chaves do sistema não a devolve enquanto estiver bloqueado. Desbloqueie-o e tente novamente.';

  @override
  String get credentialsLockedAction => 'Tentar novamente';

  @override
  String get credentialsLockedRetrying => 'A tentar novamente...';

  @override
  String get credentialsLockedTitleRaccoon => 'O esconderijo está trancado';

  @override
  String get credentialsLockedBodyRaccoon =>
      'Este guaxinim sabe onde está tudo, mas a tampa não cede. Desbloqueie o porta-chaves e ele tenta outra vez.';

  @override
  String get insecureConnectionBadge => 'Sem encriptação';

  @override
  String get insecureConnectionWarning =>
      'O seu token e todas as respostas viajam sem encriptação por http://. Qualquer pessoa na rede entre si e o servidor pode lê-los. Use https:// a menos que compreenda o risco.';

  @override
  String get secureConnectionTooltip => 'Ligação encriptada (https)';

  @override
  String get cosmosSsoTitle => 'SSO Cosmos';

  @override
  String get cosmosSsoNotSignedIn => 'Sem sessão iniciada';

  @override
  String cosmosSsoSignedIn(String host) {
    return 'Sessão iniciada em $host';
  }

  @override
  String get cosmosSsoSignIn => 'Iniciar sessão';

  @override
  String get cosmosSsoSignOut => 'Terminar sessão';

  @override
  String get cosmosSsoUnsupported =>
      'Iniciar sessão no Cosmos não está disponível nesta plataforma';

  @override
  String get cosmosSsoWebNote =>
      'O seu navegador já transporta a sessão Cosmos';

  @override
  String get cosmosSsoExplainer =>
      'Inicie sessão quando o seu servidor Firefly III estiver atrás de uma rota Cosmos Cloud que exige autenticação. O token do Firefly continua a ser usado para o próprio Firefly.';

  @override
  String get cosmosSsoCancelled =>
      'O início de sessão foi fechado antes de terminar';

  @override
  String get connectionFailedCosmos =>
      'Esse servidor está atrás de uma autenticação do Cosmos Cloud. Inicie sessão no Cosmos e teste novamente.';

  @override
  String get cosmosSsoSignInAction => 'Iniciar sessão no Cosmos';

  @override
  String get mcpBasePortLabel => 'Porta inicial';

  @override
  String mcpBasePortHelp(int count) {
    return 'O servidor usa a primeira porta livre a partir daqui, tentando $count. Altere-a se algo já ocupar este intervalo.';
  }

  @override
  String mcpBasePortInvalid(int min, int max) {
    return 'Introduza uma porta entre $min e $max';
  }

  @override
  String get mcpBasePortReset => 'Repor predefinição';

  @override
  String get scheduleRuleSection => 'Regra de dia útil bancário';

  @override
  String get scheduleRuleEnable => 'Usar uma regra de dia útil bancário';

  @override
  String get scheduleRuleHelp =>
      'A previsão do FireRaccoon e as linhas que ele escreve com antecedência seguem esta regra em vez do número do dia acima. O Firefly III mantém esse número para o que gera sozinho, por isso deixe-o o mais próximo possível da regra.';

  @override
  String get scheduleAnchorKind => 'Cai em';

  @override
  String get scheduleAnchorDayOfMonth => 'Um dia do mês';

  @override
  String get scheduleAnchorWeekday => 'Um dia da semana do mês';

  @override
  String get scheduleAnchorDay => 'Dia do mês';

  @override
  String get scheduleAnchorDayHelp =>
      '31 significa o último dia, recuando num mês mais curto.';

  @override
  String get scheduleAnchorWhich => 'Qual';

  @override
  String get scheduleNthFirst => 'Primeiro';

  @override
  String get scheduleNthSecond => 'Segundo';

  @override
  String get scheduleNthThird => 'Terceiro';

  @override
  String get scheduleNthFourth => 'Quarto';

  @override
  String get scheduleNthFifth => 'Quinto';

  @override
  String get scheduleNthLast => 'Último';

  @override
  String scheduleNthFromLast(int count) {
    return '$count antes do último';
  }

  @override
  String get scheduleAnchorWeekdayName => 'Dia da semana';

  @override
  String get scheduleAdjustment => 'Depois mover para';

  @override
  String get scheduleAdjustNone => 'Deixar onde cai';

  @override
  String get scheduleAdjustPreviousBanking => 'O dia útil bancário anterior';

  @override
  String get scheduleAdjustNextBanking => 'O dia útil bancário seguinte';

  @override
  String get scheduleCalendar => 'Calendário bancário';

  @override
  String get scheduleCalendarWeekend => 'Apenas fins de semana';

  @override
  String get scheduleCalendarSweden => 'Suécia';

  @override
  String get scheduleCalendarHelp =>
      'Que dias contam como fechados. A Suécia conta a véspera de São João, a véspera de Natal e a véspera de Ano Novo a par dos feriados.';

  @override
  String scheduleRuleNextDates(String dates) {
    return 'Próximas: $dates';
  }

  @override
  String get scheduleRuleNoDates => 'Esta regra não produz datas.';

  @override
  String get navStats => 'Estatísticas';

  @override
  String get navStatsRaccoon => 'Relatório do saque';

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String get statsTitleRaccoon => 'Relatório do saque';

  @override
  String get filterTag => 'Etiqueta';

  @override
  String get noTagsFound => 'Nenhuma etiqueta encontrada.';

  @override
  String get filterBudget => 'Orçamento';

  @override
  String get noBudgetsFound => 'Nenhum orçamento encontrado.';

  @override
  String get noCategoriesFound => 'Nenhuma categoria encontrada.';

  @override
  String get filterWords => 'Palavras';

  @override
  String get filterWordsHint => 'Todas as palavras têm de aparecer';

  @override
  String get applyFilter => 'Aplicar';

  @override
  String get netFlow => 'Líquido';

  @override
  String get prognosisLeaveOut => 'Deixar de fora';

  @override
  String get prognosisLeaveOutHelp =>
      'Os fluxos destas categorias ou etiquetas, ou que tenham todas estas palavras, ficam fora da previsão.';

  @override
  String filterSelectedCount(int count) {
    return '$count selecionado(s)';
  }

  @override
  String get statsByCategory => 'Por categoria';

  @override
  String get statsOverTime => 'Ao longo do tempo';

  @override
  String get statsIntervalAuto => 'Automático';

  @override
  String get statsIntervalDay => 'Dia a dia';

  @override
  String get statsIntervalWeek => 'Semana a semana';

  @override
  String get statsIntervalMonth => 'Mês a mês';

  @override
  String get statsIntervalQuarter => 'Trimestre a trimestre';

  @override
  String get statsIntervalYear => 'Ano a ano';

  @override
  String get statsChartBars => 'Barras';

  @override
  String get statsChartLine => 'Linhas';

  @override
  String get statsTableTotal => 'Total';

  @override
  String get statsTablePeriod => 'Período';

  @override
  String statsQuarterLabel(int quarter, int year) {
    return 'T$quarter $year';
  }

  @override
  String statsWeekOf(String date) {
    return 'Semana de $date';
  }

  @override
  String get statsByTag => 'Por etiqueta';

  @override
  String get statsByBudget => 'Por orçamento';

  @override
  String get statsByAccount => 'Por conta';

  @override
  String get statsByPayee => 'Por beneficiário';

  @override
  String get statsStackedByCategory => 'Empilhado por categoria';

  @override
  String get statsStackedByTag => 'Empilhado por etiqueta';

  @override
  String get statsStackedByBudget => 'Empilhado por orçamento';

  @override
  String get statsChartDonut => 'Rosca';

  @override
  String get statsOtherSplit => 'Outros';

  @override
  String statsStackOrder(String types) {
    return 'Barras, da esquerda para a direita: $types';
  }

  @override
  String get statsLevelTypes => 'Tipos';

  @override
  String get statsLevelTypesHint =>
      'Despesas, receitas e transferências no total';

  @override
  String get statsLevelGroups => 'Em detalhe';

  @override
  String get statsLevelGroupsHint =>
      'Do que cada tipo é feito: categorias, etiquetas, etc.';

  @override
  String get statsSeparated => 'Separados';

  @override
  String get statsMerged => 'Juntos';

  @override
  String get sidebarMoveUp => 'Mover para cima';

  @override
  String get sidebarMoveDown => 'Mover para baixo';

  @override
  String get sidebarHide => 'Ocultar';

  @override
  String get sidebarCustomize => 'Personalizar barra lateral';

  @override
  String sidebarHidden(String name) {
    return '$name oculto';
  }

  @override
  String sidebarFoldSection(String name) {
    return 'Recolher $name';
  }

  @override
  String sidebarUnfoldSection(String name) {
    return 'Expandir $name';
  }

  @override
  String get mainAccounts => 'Contas principais';

  @override
  String get mainAccountsSubtitle =>
      'As contas com que começam a visão geral, a Previsão e as Estatísticas';

  @override
  String get mainAccountsDefaultHint =>
      'Nenhuma escolhida ainda, por isso usa-se a conta padrão';

  @override
  String mainAccountsCombined(int count) {
    return 'Contas principais ($count)';
  }

  @override
  String get mainAccountsNoneToPick => 'Ainda não há contas de ativos visíveis';

  @override
  String get mainAccountsOtherPersonHint =>
      'Só a pessoa com sessão iniciada ou um administrador pode alterar isto';

  @override
  String get debtFreeTitle => 'Data de quitação de todas as dívidas';

  @override
  String get debtFreeBudgetLabel => 'Orçamento mensal para dívidas';

  @override
  String debtFreeBudgetHint(String amount) {
    return 'Sugerido: $amount por mês, os pagamentos habituais dos últimos 3 meses';
  }

  @override
  String get debtFreeBudgetReset => 'Usar o sugerido';

  @override
  String get debtFreeAvalanche => 'Maior juro primeiro';

  @override
  String get debtFreeSnowball => 'Menor saldo primeiro';

  @override
  String get debtFreeAvalancheShort => 'Juro primeiro';

  @override
  String get debtFreeSnowballShort => 'Saldo primeiro';

  @override
  String get debtFreeRecommended => 'Recomendado';

  @override
  String get debtFreeBy => 'Quitada em';

  @override
  String get debtFreeInterest => 'Juros totais';

  @override
  String get debtFreeDebtsTitle => 'Dívidas';

  @override
  String get debtFreeAddRate => 'Informe uma taxa de juros';

  @override
  String get debtFreeInterestUnknown => 'Desconhecido';

  @override
  String debtFreeNeedsRate(String debts) {
    return 'Informe uma taxa de juros para $debts para obter uma data real e o total de juros.';
  }

  @override
  String get debtFreeBelowMinimums =>
      'Este orçamento não cobre todos os pagamentos mínimos, então as dívidas nunca serão quitadas.';

  @override
  String liabilityFixedRateEnds(String date) {
    return 'Taxa fixa termina em $date';
  }

  @override
  String liabilityFixedRatePayment(
    String now,
    String rate,
    String after,
    String change,
  ) {
    return 'Agora $now por mês. A $rate depois disso: $after ($change por mês).';
  }

  @override
  String get liabilityFixedRateEndsLabel => 'Fim da taxa fixa';

  @override
  String get liabilityFixedRateAfterLabel => 'Taxa depois (%)';

  @override
  String get liabilityFixedRateNotSet => 'Não definido';

  @override
  String get liabilityFixedRateClear => 'Limpar';

  @override
  String cardPaymentExpected(String amount, String date, String account) {
    return 'Pagamento previsto de $amount em $date de $account';
  }

  @override
  String cardPaymentNothingYet(String account) {
    return 'Nada a pagar ainda de $account';
  }

  @override
  String get cardPaymentChoose => 'Escolha a conta que paga este cartão';

  @override
  String get cardPaymentChange => 'Alterar';

  @override
  String get cardPaymentCount => 'Contar na previsão';

  @override
  String get cardPaymentPickTitle => 'Este cartão é pago de';

  @override
  String get cardPaymentMonthEnd =>
      'Não há dia de pagamento definido, por isso cai no fim do mês';

  @override
  String cardPaymentUpcomingRow(String card) {
    return 'Pagamento previsto para $card';
  }

  @override
  String get cardPaymentExpectedTag => 'Previsto';

  @override
  String get cardPaymentExpectedNotCounted => 'Previsto, não contado';

  @override
  String get recurrenceEndsOn => 'Termina em';

  @override
  String get aheadIncomeEndsMarker => 'Fim';

  @override
  String aheadIncomeEndsLine(String name, String date) {
    return '$name termina em $date.';
  }

  @override
  String aheadIncomeEndsRunwayLine(String name, String date, String months) {
    return '$name termina em $date. Depois disso, as suas poupanças cobrem $months meses ao seu ritmo habitual de gastos.';
  }

  @override
  String get periodLengthPayCycle => 'Ciclo de salário';

  @override
  String get paydayDay => 'Dia de pagamento';

  @override
  String get paydayDayDescription =>
      'O dia em que o salário entra. Um ciclo vai do dia de pagamento até à véspera do seguinte. Se o dia cair num fim de semana, o ciclo começa na sexta-feira anterior.';

  @override
  String get jarGoalOnTrack => 'No caminho';

  @override
  String get jarGoalBehind => 'Atrasado';

  @override
  String get jarGoalAhead => 'Adiantado';

  @override
  String get jarGoalPassed => 'Data-alvo ultrapassada';

  @override
  String jarNeededPerMonth(String amount) {
    return 'Necessário: $amount por mês';
  }

  @override
  String jarPutInPerMonth(String amount) {
    return 'Você deposita: $amount por mês';
  }

  @override
  String jarReachingAtPace(String month) {
    return 'Atingido neste ritmo: $month';
  }

  @override
  String get fireTitle => 'Número FIRE';

  @override
  String get fireHint =>
      'O valor que precisa de ter investido para viver dos rendimentos, com base nas suas despesas dos últimos 12 meses completos.';

  @override
  String get fireNumberLabel => 'O seu número FIRE';

  @override
  String fireProgress(String percent) {
    return '$percent% do caminho';
  }

  @override
  String fireAssetsLine(String amount) {
    return '$amount investidos e poupados';
  }

  @override
  String get fireAssetsNote =>
      'Conta todas as contas de ativos. Casa e reforma estão incluídas, porque as contas não são classificadas assim.';

  @override
  String get fireNoSpending =>
      'Sem despesas registadas nos últimos 12 meses, por isso não há número a atingir.';

  @override
  String fireYearsLine(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'Cerca de $years anos em falta',
      one: 'Cerca de 1 ano em falta',
    );
    return '$_temp0';
  }

  @override
  String get fireYearsReached => 'Já chegou lá';

  @override
  String get fireYearsOver => 'Mais de 60 anos com a poupança atual';

  @override
  String get fireYearsNever => 'Fora de alcance com a poupança atual';

  @override
  String fireYearsBasis(String rate) {
    return 'Com a sua poupança dos últimos 12 meses e um retorno real de $rate%';
  }

  @override
  String get fireSavingsRateTitle => 'Taxa de poupança';

  @override
  String fireSavingsRateNow(String percent) {
    return '$percent% no mês passado';
  }

  @override
  String get fireSavingsRateNone => 'Sem rendimento no mês passado';

  @override
  String get fireSavingsRateHint =>
      'Parte do rendimento que fica de cada mês, sem transferências.';

  @override
  String get fireWithdrawalRateLabel => 'Taxa de levantamento';

  @override
  String get fireRealReturnLabel => 'Retorno real';

  @override
  String get scenarioTabScenarios => 'Cenários';

  @override
  String get scenarioTitle => 'Cenários de longo prazo';

  @override
  String get scenarioHint =>
      'Aplique alterações à situação atual e compare até quatro caminhos, de um a dez anos.';

  @override
  String get scenarioYears => 'Anos à frente';

  @override
  String scenarioYearsValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String get scenarioAdd => 'Adicionar cenário';

  @override
  String get scenarioEmpty =>
      'Guarde dois a quatro cenários para os comparar aqui. Cada um é um conjunto de alterações sobre a situação atual.';

  @override
  String get scenarioBaseline => 'Situação atual';

  @override
  String get scenarioFull =>
      'No máximo quatro cenários. Apague um para adicionar outro.';

  @override
  String get scenarioNewTitle => 'Novo cenário';

  @override
  String get scenarioEditTitle => 'Editar cenário';

  @override
  String get scenarioChangesTitle => 'Alterações';

  @override
  String get scenarioNoChanges =>
      'Ainda sem alterações. Por agora, é igual à situação atual.';

  @override
  String get scenarioAddChange => 'Adicionar alteração';

  @override
  String get scenarioChangeTitle => 'Nova alteração';

  @override
  String get scenarioChangeKind => 'Tipo';

  @override
  String get changeIncome => 'Alteração de rendimento';

  @override
  String get changeSpending => 'Alteração de despesas';

  @override
  String get changeOneOff => 'Montante único';

  @override
  String get changeNewLoan => 'Novo empréstimo';

  @override
  String get changeLoanRate => 'Alteração da taxa de um empréstimo';

  @override
  String get changeMonthlyAmount => 'Montante por mês';

  @override
  String get changeFromDate => 'A partir de';

  @override
  String get changeStartDate => 'Início';

  @override
  String get changeDate => 'Data';

  @override
  String get changeMonths => 'Meses (vazio até ao fim)';

  @override
  String get changeIncomeHint =>
      'Negativo para um corte, como um salário mais baixo durante a licença.';

  @override
  String get changeSpendingHint =>
      'Despesa extra por mês. Introduza um montante positivo.';

  @override
  String get changeOneOffHint =>
      'Negativo para dinheiro que sai, como uma entrada para casa.';

  @override
  String get changePrincipal => 'Montante emprestado';

  @override
  String get changeRate => 'Taxa anual (%)';

  @override
  String get changeTerm => 'Prazo (meses)';

  @override
  String get changeLoan => 'Empréstimo';

  @override
  String get changeNewRate => 'Nova taxa anual (%)';

  @override
  String get changeNoLoans => 'Não há empréstimos com dívida para reajustar.';

  @override
  String changeRecurringDetail(String amount, String from) {
    return '$amount por mês a partir de $from';
  }

  @override
  String changeRecurringDetailFor(String amount, String from, String months) {
    return '$amount por mês a partir de $from durante $months meses';
  }

  @override
  String changeOneOffDetail(String amount, String date) {
    return '$amount em $date';
  }

  @override
  String changeNewLoanDetail(
    String amount,
    String rate,
    String months,
    String start,
  ) {
    return '$amount a $rate % em $months meses a partir de $start';
  }

  @override
  String changeLoanRateDetail(String account, String rate, String from) {
    return '$account para $rate % a partir de $from';
  }

  @override
  String get scenarioChartTitle => 'Património líquido por cenário';

  @override
  String get scenarioColScenario => 'Cenário';

  @override
  String get scenarioColEnd => 'Património líquido no fim';

  @override
  String get scenarioColLowest => 'Saldo mais baixo das contas principais';

  @override
  String get scenarioColBelow => 'Meses abaixo da almofada';

  @override
  String get scenarioCushionMissing =>
      'Defina uma almofada em Ahead para contar os meses abaixo dela.';

  @override
  String scenarioRowChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações',
      one: '1 alteração',
      zero: 'Sem alterações',
    );
    return '$_temp0';
  }

  @override
  String get scenarioNeedTwo => 'Adicione um segundo cenário para comparar.';

  @override
  String get accessNow => 'Agora';

  @override
  String get accessWithinDays => 'Em poucos dias';

  @override
  String get accessLocked => 'Bloqueado';

  @override
  String get accessNowHint => 'Conta à ordem, poupança e dinheiro';

  @override
  String get accessWithinDaysHint => 'Fundos e investimentos';

  @override
  String get accessLockedHint => 'Reforma e imóveis';

  @override
  String get accessSpeedTitle => 'Com que rapidez o dinheiro está acessível';

  @override
  String get accessSpeedField => 'Rapidez de acesso';

  @override
  String get accessSpeedAuto => 'Automático';

  @override
  String get emergencyFundTitle => 'Fundo de emergência';

  @override
  String emergencyFundProgress(String months, int target) {
    return '$months de $target meses';
  }

  @override
  String emergencyFundSaveAside(String amount, int target, String month) {
    return 'Reserve $amount por mês para chegar a $target meses até $month';
  }

  @override
  String emergencyFundReached(int target) {
    return 'Cobre $target meses de despesas essenciais.';
  }

  @override
  String get emergencyFundSetUp =>
      'Marque categorias essenciais nas Definições para ver quantos meses o seu dinheiro cobre.';

  @override
  String get emergencySettingsSubtitle =>
      'Categorias essenciais e meses a atingir';

  @override
  String emergencyTargetMonths(int count) {
    return 'Meta: $count meses';
  }

  @override
  String get emergencyNoCategories => 'Ainda sem categorias';

  @override
  String get emergencyEssentialCategory =>
      'Essencial para o fundo de emergência';

  @override
  String get emergencyEssentialCategoryHint =>
      'Conta para as despesas essenciais mensais';

  @override
  String get navWealth => 'Patrimônio';

  @override
  String get navWealthRaccoon => 'Contagem do tesouro';

  @override
  String get wealthChartTitle => 'Patrimônio líquido ao longo do tempo';

  @override
  String get wealthMoveTitle => 'O que mexeu no seu património';

  @override
  String get wealthMoveIntro =>
      'A variação de cada mês, dividida entre o dinheiro poupado dos rendimentos depois das despesas e as variações de preço dos investimentos. Escolha um mês para ver os valores.';

  @override
  String wealthChangeOverPeriod(String amount) {
    return '$amount no período';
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
    return '$month: património $change, de $start para $end. Poupado dos rendimentos: $saved. Mercado: $market.';
  }

  @override
  String get wealthLegendCash => 'Dinheiro';

  @override
  String get wealthLegendInvestments => 'Investimentos';

  @override
  String get wealthLegendHome => 'Imóvel';

  @override
  String get wealthLegendPension => 'Previdência';

  @override
  String get wealthLegendDebts => 'Dívidas';

  @override
  String get wealthMoveKept => 'Poupado dos rendimentos';

  @override
  String get wealthMoveMarket => 'Mercado';

  @override
  String get wealthNoHistory =>
      'Ainda não há histórico de saldos suficiente para este período.';

  @override
  String get wealthNoMonthMove =>
      'É preciso o mês anterior para dividir a variação.';

  @override
  String get investmentValues => 'Valores do investimento';

  @override
  String investmentPaidIn(String amount) {
    return 'Investido $amount';
  }

  @override
  String get investmentHoldingColumn => 'Ativo';

  @override
  String get investmentValueColumn => 'Valor';

  @override
  String get investmentReturnColumn => 'Face ao investido';

  @override
  String get investmentImportAvanza => 'Importar exportação da Avanza';

  @override
  String get investmentUpdateValue => 'Atualizar valor';

  @override
  String get investmentImportTitle => 'Importar ativos';

  @override
  String investmentImportMessage(String count, String value, String delta) {
    return '$count ativos no valor de $value. Será lançada uma variação de $delta para o saldo corresponder.';
  }

  @override
  String get investmentPostChange => 'Lançar variação';

  @override
  String investmentImportFailed(String reason) {
    return 'Este ficheiro não é uma exportação de ativos da Avanza: $reason';
  }

  @override
  String get investmentNoHoldings =>
      'Ainda não há ativos importados. Importe uma exportação da Avanza ou atualize o valor.';

  @override
  String get investmentValueUpdated => 'Valor atualizado';

  @override
  String get investmentAlreadyAtValue => 'A conta já tem esse valor';

  @override
  String get investmentNewValue => 'Novo valor';

  @override
  String get homeEquity => 'Património da casa';

  @override
  String get homeTrack => 'Acompanhar como casa';

  @override
  String get homeStopTracking => 'Deixar de acompanhar';

  @override
  String get homeSettings => 'Definições da casa';

  @override
  String get homeMortgage => 'Crédito habitação';

  @override
  String get homeNoMortgage => 'Sem crédito associado';

  @override
  String get homeAssociationDebt => 'Parte da dívida da associação';

  @override
  String homeEquityAmount(String amount) {
    return 'Património $amount';
  }

  @override
  String get homeLoanPart => 'Crédito';

  @override
  String get homeAssociationPart => 'Associação';

  @override
  String get homeYourPart => 'Sua parte';

  @override
  String get currencyEffectTitle => 'Efeito cambial';

  @override
  String currencyEffectSpent(String amount) {
    return 'Gasto $amount';
  }

  @override
  String currencyEffectReceived(String amount) {
    return 'Recebido $amount';
  }

  @override
  String currencyEffectRate(String amount) {
    return 'Taxa de câmbio $amount';
  }

  @override
  String currencyEffectFell(String currency, String percent, String primary) {
    return 'O $currency caiu $percent% em relação ao $primary neste período.';
  }

  @override
  String currencyEffectRose(String currency, String percent, String primary) {
    return 'O $currency subiu $percent% em relação ao $primary neste período.';
  }

  @override
  String currencyEffectSteady(String currency, String primary) {
    return 'O $currency ficou estável em relação ao $primary neste período.';
  }

  @override
  String get currencyEffectUnavailable =>
      'Sem taxas de câmbio para este período, por isso o efeito cambial está oculto.';

  @override
  String get navReview => 'Revisão';

  @override
  String get reviewBankTitle => 'As contas batem com o banco';

  @override
  String get reviewBankClear => 'Todas as contas batem';

  @override
  String reviewBankPending(int count) {
    return '$count por verificar';
  }

  @override
  String reviewBankAttention(int count) {
    return '$count diferem do banco';
  }

  @override
  String get reviewUncategorisedTitle => 'Transações sem categoria';

  @override
  String get reviewUncategorisedClear => 'Tudo tem uma categoria';

  @override
  String reviewUncategorisedCount(int count) {
    return '$count a categorizar';
  }

  @override
  String get reviewShowTransactions => 'Ver transações';

  @override
  String get reviewUnusualTitle => 'Gastos incomuns';

  @override
  String get reviewUnusualClear => 'Nada incomum';

  @override
  String reviewUnusualCount(int count) {
    return '$count bem acima do habitual';
  }

  @override
  String reviewUnusualLine(String amount, String payee, String usual) {
    return '$amount em $payee, normalmente $usual';
  }

  @override
  String get reviewBudgetsTitle => 'Como terminaram os orçamentos';

  @override
  String reviewBudgetsSummary(int onTrack, int counted) {
    return '$onTrack de $counted dentro do previsto';
  }

  @override
  String get reviewBudgetsNone => 'Nenhum orçamento tinha limite';

  @override
  String get reviewLoading => 'A carregar…';

  @override
  String get reviewNetWorthTitle => 'Património líquido';

  @override
  String reviewNetWorthChange(String change) {
    return '$change no mês';
  }

  @override
  String get reviewCloseMonth => 'Fechar o mês';

  @override
  String reviewClosedOn(String month, String date) {
    return '$month fechado em $date';
  }

  @override
  String get reviewReopen => 'Reabrir';

  @override
  String get reviewRecapTitle => 'Comparado com o habitual';

  @override
  String get recapShowAll => 'Mostrar tudo';

  @override
  String get recapShowFewer => 'Mostrar menos';

  @override
  String get moreStatusReview => 'Rever o mês';

  @override
  String recapKept(String month, String amount) {
    return '$month está fechado. Você guardou $amount.';
  }

  @override
  String recapKeptBest(String month, String amount, String since) {
    return '$month está fechado. Você guardou $amount, seu melhor mês desde $since!';
  }

  @override
  String recapSpentMore(String month, String amount) {
    return '$month está fechado. Você gastou $amount a mais do que entrou.';
  }

  @override
  String get recapAboutUsual => 'Dentro do normal';

  @override
  String get recapBestThisYear => 'Melhor do ano';

  @override
  String get recapNewThisMonth => 'Novo este mês';

  @override
  String recapMoreThanUsual(int percent) {
    return '$percent% acima do normal';
  }

  @override
  String recapLessThanUsual(int percent) {
    return '$percent% abaixo do normal';
  }

  @override
  String get recapEarlierMonth => 'Mês anterior';

  @override
  String get recapLaterMonth => 'Próximo mês';

  @override
  String get recapSwipeHint => 'Deslize para os meses anteriores';

  @override
  String ruleSuggestionPrompt(String payee, String category) {
    return 'Você colocou $payee em $category duas vezes. Fazer isso sempre?';
  }

  @override
  String get ruleSuggestionMake => 'Criar uma regra';

  @override
  String get ruleSuggestionNotNow => 'Agora não';

  @override
  String get ruleSuggestionStemLabel => 'O nome contém';

  @override
  String ruleSuggestionCreated(String payee, String category) {
    return 'Regra criada: $payee agora vai para $category.';
  }

  @override
  String ruleSuggestionFailed(String error) {
    return 'Não foi possível criar a regra: $error';
  }

  @override
  String get householdSplitTitle => 'Divisão do lar';

  @override
  String get householdSplitSubtitle =>
      'Despesas partilhadas, quem pagou e o que ainda falta acertar';

  @override
  String get householdSplitSettings => 'Configurações da divisão';

  @override
  String get householdSplitTagLabel => 'Etiqueta partilhada';

  @override
  String householdSplitRatioLabel(String name) {
    return 'Parte de $name';
  }

  @override
  String get householdSplitRatioHint =>
      'Pesos relativos: 60 e 40 dividem 60/40.';

  @override
  String get householdSplitMonthPrevious => 'Mês anterior';

  @override
  String get householdSplitMonthNext => 'Próximo mês';

  @override
  String householdSplitTotals(String paid, String share) {
    return 'Pago $paid · parte justa $share';
  }

  @override
  String get householdSplitEmptyMonth =>
      'Nenhuma despesa partilhada neste mês.';

  @override
  String householdSplitPaidBy(String name) {
    return 'Pago por $name';
  }

  @override
  String get householdSplitNoPayer => 'Sem pagador: a conta não tem titular';

  @override
  String householdSplitOwesYou(String name, String amount) {
    return '$name deve-lhe $amount';
  }

  @override
  String householdSplitYouOwe(String name, String amount) {
    return 'Deve $amount a $name';
  }

  @override
  String get householdSplitSettled => 'Tudo certo. Nada a pagar.';

  @override
  String get householdSplitSettleUp => 'Acertar contas';

  @override
  String householdSplitSettleConfirmTitle(String name) {
    return 'Acertar contas com $name?';
  }

  @override
  String householdSplitSettleConfirmBody(
    String amount,
    String from,
    String to,
  ) {
    return 'Transfere $amount de $from para $to, com a etiqueta settlement.';
  }

  @override
  String householdSplitSettledSnack(String amount) {
    return '$amount acertado.';
  }

  @override
  String get householdSplitNoSettleAccount =>
      'Nenhum dos dois tem uma conta de ativos para acertar.';

  @override
  String get householdSplitSettleFailed =>
      'Não foi possível registar o acerto.';

  @override
  String get householdSplitNeedsTwo =>
      'Adicione uma segunda pessoa para dividir custos.';

  @override
  String get importStatement => 'Importar extrato';

  @override
  String get importStatementChooseFile => 'Escolher exportação do banco';

  @override
  String get importStatementAccount => 'Conta';

  @override
  String get importStatementNotRecognised =>
      'O FireRaccoon não reconhece este arquivo. Ele lê exportações da Handelsbanken, Revolut, Bank Norwegian e Avanza.';

  @override
  String get importStatementAlreadyInFirefly => 'Já no Firefly';

  @override
  String get importStatementNew => 'Novo';

  @override
  String importStatementLikePayee(String payee) {
    return 'Como $payee';
  }

  @override
  String get importStatementNoSuggestion =>
      'Nenhum pagamento parecido. Usa o texto do banco.';

  @override
  String importStatementCounts(int existing, int fresh) {
    return '$existing já no Firefly, $fresh novas';
  }

  @override
  String importStatementSkipped(int count) {
    return '$count linhas deixadas de fora: pendentes, outra moeda ou ilegíveis';
  }

  @override
  String importStatementAddNew(int count) {
    return 'Adicionar $count novas';
  }

  @override
  String importStatementAdded(int count) {
    return '$count transações adicionadas.';
  }

  @override
  String importStatementStopped(int added, String error) {
    return 'Interrompido após $added transações: $error';
  }

  @override
  String get importStatementNothingNew =>
      'Todas as linhas deste extrato já estão no Firefly.';

  @override
  String get accountDetails => 'Detalhes da conta';

  @override
  String get categoriesTagsTitle => 'Categorias e etiquetas';

  @override
  String get categoriesTagsSubtitle =>
      'Organize as despesas por categoria e por etiquetas personalizadas.';

  @override
  String get categoriesTabLabel => 'Categorias';

  @override
  String get sideMenuAddContainer => 'Novo contentor';

  @override
  String get sideMenuEditContainer => 'Editar contentor';

  @override
  String get sideMenuContainerName => 'Nome do contentor';

  @override
  String get sideMenuContainerNameHint =>
      'ex. Relatórios, Pessoal, Ferramentas';

  @override
  String get sideMenuContainerIcon => 'Ícone do contentor';

  @override
  String get sideMenuCollapsibleContainer => 'Contentor recolhível';

  @override
  String get sideMenuCollapsibleHelp =>
      'Permite recolher e expandir itens com uma seta';

  @override
  String get sideMenuReset => 'Repor';

  @override
  String get sideMenuResetTitle => 'Repor a disposição do menu lateral';

  @override
  String get sideMenuResetMessage =>
      'Tem a certeza de que quer repor a disposição do menu lateral para o padrão?';

  @override
  String get sideMenuLayoutTitle => 'Disposição do menu lateral';

  @override
  String get sideMenuLayoutSubtitle =>
      'Reorganize os itens mantendo premido ou arrastando as linhas para dentro ou para fora dos contentores';

  @override
  String get sideMenuAddContainerAction => 'Adicionar contentor';

  @override
  String get sideMenuDeleteContainer => 'Eliminar contentor';

  @override
  String get sideMenuMoveOutOfContainer => 'Mover para fora do contentor';

  @override
  String get sideMenuMoveIntoContainer => 'Mover para um contentor';

  @override
  String get sideMenuBadgeCollapsible => 'Recolhível';

  @override
  String get sideMenuBadgeStatic => 'Secção fixa';

  @override
  String get sideMenuIconFolder => 'Pasta';

  @override
  String get sideMenuIconDashboard => 'Painel';

  @override
  String get sideMenuIconWallet => 'Carteira';

  @override
  String get sideMenuIconScale => 'Balança';

  @override
  String get sideMenuIconArrows => 'Setas';

  @override
  String get sideMenuIconTarget => 'Alvo';

  @override
  String get sideMenuIconPiggyBank => 'Mealheiro';

  @override
  String get sideMenuIconRepeat => 'Repetir';

  @override
  String get sideMenuIconPieChart => 'Gráfico circular';

  @override
  String get sideMenuIconIncome => 'Rendimento';

  @override
  String get sideMenuIconStore => 'Loja';

  @override
  String get sideMenuIconSparkles => 'Brilhos';

  @override
  String get sideMenuIconHistory => 'Histórico';

  @override
  String get sideMenuIconLayers => 'Camadas';

  @override
  String get sideMenuIconList => 'Lista';

  @override
  String get sideMenuIconBookmark => 'Marcador';

  @override
  String get sideMenuIconStar => 'Estrela';

  @override
  String get sideMenuIconBox => 'Caixa';

  @override
  String get sideMenuIconBriefcase => 'Pasta de trabalho';

  @override
  String get sideMenuIconBank => 'Banco';

  @override
  String get sideMenuIconCoins => 'Moedas';

  @override
  String get sideMenuIconGrid => 'Grelha';

  @override
  String get undoTitleLiabilityDeleted => 'Passivo eliminado';

  @override
  String get navPayeesSubtitle =>
      'Lojas, pessoas e empresas para onde vai o seu dinheiro';

  @override
  String get newPayeeLabel => 'Novo beneficiário';

  @override
  String get deleteCategoryTitle => 'Eliminar categoria';

  @override
  String deleteCategoryMessage(String name) {
    return 'Tem a certeza de que quer eliminar a categoria \"$name\"? Será removida de todas as transações.';
  }

  @override
  String get deleteTagTitle => 'Eliminar etiqueta';

  @override
  String deleteTagMessage(String name) {
    return 'Tem a certeza de que quer eliminar a etiqueta \"$name\"? Será removida de todas as transações.';
  }

  @override
  String failedToDeleteCategory(String error) {
    return 'Falha ao eliminar a categoria: $error';
  }

  @override
  String failedToDeleteTag(String error) {
    return 'Falha ao eliminar a etiqueta: $error';
  }

  @override
  String get categoryNameLabel => 'Nome da categoria';

  @override
  String get tagNameLabel => 'Nome da etiqueta';

  @override
  String get payeeNameLabel => 'Nome do beneficiário ou destino';

  @override
  String get notesOptional => 'Notas (opcional)';

  @override
  String get descriptionOptional => 'Descrição (opcional)';

  @override
  String get accountTypeLabel => 'Tipo de conta';

  @override
  String get accountTypeAsset => 'Conta de ativos';

  @override
  String get accountTypeExpense => 'Conta de despesas';

  @override
  String get accountTypeRevenue => 'Conta de receitas';

  @override
  String get accountTypeLiability => 'Conta de passivo';

  @override
  String get currencyLabel => 'Moeda';

  @override
  String get fireflyAssetRoleLabel => 'Função do ativo no Firefly';

  @override
  String get liabilitySubtypeLabel => 'Subtipo de passivo';

  @override
  String get creditCardSubtype => 'Cartão de crédito';

  @override
  String get directionLabel => 'Sentido';

  @override
  String get directionOwe => 'Devo (crédito)';

  @override
  String get directionOwed => 'Devem-me (débito)';

  @override
  String get customClassificationLabel => 'Classificação personalizada';

  @override
  String get customClassificationHelp =>
      'Determina em que secção esta conta aparece';

  @override
  String get savingsAccountsGroup => 'Contas poupança';

  @override
  String get creditCardsGroup => 'Cartões de crédito';

  @override
  String get investmentAccountsGroup => 'Contas de investimento';

  @override
  String get loansLiabilitiesGroup => 'Empréstimos (passivos)';

  @override
  String get openingBalanceLabel => 'Saldo inicial';

  @override
  String get virtualBalanceLabel => 'Saldo virtual';

  @override
  String get virtualBalanceHelp => 'Saldo personalizado usado nos cálculos';

  @override
  String get accountNumberField => 'Número de conta';

  @override
  String get activeAccountTitle => 'Conta ativa';

  @override
  String get includeInNetWorthTitle => 'Incluir no património líquido';

  @override
  String get interestRateLabel => 'Taxa de juro (%)';

  @override
  String get interestPeriodLabel => 'Período de juro';

  @override
  String get accountOwnerLabel => 'Titular da conta';

  @override
  String get inactiveAccountsHelp =>
      'As contas inativas ficam ocultas nas vistas predefinidas';

  @override
  String get netWorthHelp => 'Calcular esta conta no património líquido total';

  @override
  String get bulkLinkConfirmTitle =>
      'Confirmar associação e atribuição em massa';

  @override
  String bulkLinkConfirmBody(
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  ) {
    return 'Está prestes a atribuir $targetType \"$target\" a $txCount transação(ões) correspondente(s) a $sourceType \"$source\".';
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
    return 'Está prestes a atribuir $targetType \"$target\" a $txCount transação(ões) e $recCount transação(ões) recorrente(s) correspondente(s) a $sourceType \"$source\".';
  }

  @override
  String get bulkLinkApplyAction => 'Aplicar associação em massa';

  @override
  String bulkLinkSuccess(int txCount) {
    return '$txCount transação(ões) associada(s) e atualizada(s)!';
  }

  @override
  String bulkLinkSuccessRecurring(int recCount, int txCount) {
    return '$txCount transação(ões) e $recCount transação(ões) recorrente(s) associada(s) e atualizada(s)!';
  }

  @override
  String get targetAttributeToAssign => 'Atributo de destino a atribuir';

  @override
  String get linkApplyAction => 'Aplicar associação';

  @override
  String get linkApplyingAction => 'A aplicar...';

  @override
  String linkSelectTarget(String type) {
    return 'Selecionar destino: $type';
  }

  @override
  String get linkChooseCategory => 'Escolher categoria...';

  @override
  String get linkChooseTag => 'Escolher etiqueta...';

  @override
  String get linkChooseBudget => 'Escolher orçamento...';

  @override
  String failedToLoadCategories(String error) {
    return 'Falha ao carregar categorias: $error';
  }

  @override
  String failedToLoadTags(String error) {
    return 'Falha ao carregar etiquetas: $error';
  }

  @override
  String failedToLoadBudgets(String error) {
    return 'Falha ao carregar orçamentos: $error';
  }

  @override
  String get linkNotSelected => 'Não selecionado';

  @override
  String get linkTargetToAssign => 'Destino a atribuir:';

  @override
  String get linkImpactSummary => 'Resumo do impacto';

  @override
  String get linkMatchingTransactions => 'Transações correspondentes:';

  @override
  String get linkMatchingRecurring => 'Transações recorrentes correspondentes:';

  @override
  String get linkRecurringDisabled => '0 (desativado)';

  @override
  String get linkApplyToRecurring =>
      'Aplicar a transações recorrentes e subscrições';

  @override
  String linkEntityTitle(String name, String type) {
    return 'Associar $type: \"$name\"';
  }

  @override
  String get linkAutoAssignTooltip => 'Associar / atribuir automaticamente...';

  @override
  String get personNameHint => 'ex. Alex, Sam, Leo';

  @override
  String customSplitTitle(String name) {
    return 'Divisão personalizada: $name';
  }

  @override
  String get resetEqualSplit => 'Repor divisão igual';

  @override
  String get saveSplit => 'Guardar divisão';

  @override
  String filterChipAccountPayee(String value) {
    return 'Conta/beneficiário: $value';
  }

  @override
  String filterChipSearch(String query) {
    return 'Pesquisa: \"$query\"';
  }

  @override
  String filterChipType(String type) {
    return 'Tipo: $type';
  }

  @override
  String get chartMarkerEndOfMonth => 'FdM';

  @override
  String get chartMarkerEndOfNextMonth => 'FdM+1';

  @override
  String get chartMarkerEnd => 'FIM';

  @override
  String get searchHintAccounts =>
      'Pesquisar por nome da conta, tipo, função, IBAN ou número.';

  @override
  String get searchHintTransactions =>
      'Pesquisar por descrição, conta, categoria, etiqueta ou nota.';

  @override
  String get fileTypeBankExport => 'Extrato bancário';

  @override
  String get fileTypeImages => 'Imagens';

  @override
  String historyDetailSubscriptionDeleted(String name) {
    return 'Subscrição \"$name\" eliminada';
  }

  @override
  String historyDetailSubscriptionCreated(String name) {
    return 'Subscrição \"$name\" criada';
  }

  @override
  String historyDetailSubscriptionUpdated(String name) {
    return 'Subscrição \"$name\" atualizada';
  }

  @override
  String historyDetailRecurrenceDeleted(String name) {
    return 'Transação recorrente \"$name\" eliminada';
  }

  @override
  String historyDetailRecurrenceCreated(String name) {
    return 'Transação recorrente \"$name\" criada';
  }

  @override
  String historyDetailRecurrenceUpdated(String name) {
    return 'Transação recorrente \"$name\" atualizada';
  }

  @override
  String historyDetailAccountDeleted(String name) {
    return 'Conta \"$name\" eliminada';
  }

  @override
  String historyDetailAccountCreated(String name) {
    return 'Conta \"$name\" criada';
  }

  @override
  String historyDetailAccountRenamed(String from, String to) {
    return 'Nome da conta: $from -> $to';
  }

  @override
  String historyDetailBudgetDeleted(String name) {
    return 'Orçamento \"$name\" eliminado';
  }

  @override
  String historyDetailBudgetCreated(String name) {
    return 'Orçamento \"$name\" criado';
  }

  @override
  String historyDetailBudgetUpdated(String name) {
    return 'Orçamento \"$name\" atualizado';
  }

  @override
  String historyDetailLiabilityDeleted(String name) {
    return 'Passivo \"$name\" eliminado';
  }

  @override
  String historyDetailLiabilityCreated(String name) {
    return 'Passivo \"$name\" criado';
  }

  @override
  String historyDetailPiggyBankCreated(String name) {
    return 'Mealheiro \"$name\" criado';
  }

  @override
  String historyDetailPiggyBankUpdated(String name) {
    return 'Mealheiro \"$name\" atualizado';
  }

  @override
  String historyDetailPiggyBankDeleted(String name) {
    return 'Mealheiro \"$name\" eliminado';
  }

  @override
  String historyDetailTransactionCreated(String description) {
    return 'Transação \"$description\" criada';
  }

  @override
  String historyDetailTransactionUpdated(String description) {
    return 'Transação \"$description\" atualizada';
  }

  @override
  String historyDetailTransactionDeleted(String description) {
    return 'Transação \"$description\" eliminada';
  }

  @override
  String historyDetailReconciled(String description) {
    return '\"$description\" conciliada';
  }

  @override
  String historyDetailUnreconciled(String description) {
    return '\"$description\" por conciliar';
  }

  @override
  String historyDetailProjectionMargin(String from, String to) {
    return 'Margem de projeção: $from -> $to';
  }

  @override
  String historyDetailProjectionHorizon(String from, String to) {
    return 'Horizonte de projeção: $from -> $to';
  }

  @override
  String get historyDetailProjectionInclusion =>
      'Opções de inclusão da projeção atualizadas';

  @override
  String historyDetailLanguage(String from, String to) {
    return 'Idioma: $from -> $to';
  }

  @override
  String historyDetailFunMode(String from, String to) {
    return 'Modo divertido: $from -> $to';
  }

  @override
  String historyDetailTransactionPageSize(String from, String to) {
    return 'Tamanho da página de transações: $from -> $to';
  }

  @override
  String historyDetailThemeMode(String from, String to) {
    return 'Modo do tema: $from -> $to';
  }

  @override
  String historyDetailThemePalette(String from, String to) {
    return 'Paleta do tema: $from -> $to';
  }

  @override
  String historyDetailThemeAccent(String from, String to) {
    return 'Destaque do tema: $from -> $to';
  }

  @override
  String historyRevertedText(String text) {
    return 'Revertido: $text';
  }

  @override
  String get searchHintBudgets =>
      'Pesquisar por nome do orçamento ou categoria.';

  @override
  String get searchHintSubscriptions =>
      'Pesquisar por nome da subscrição ou categoria.';

  @override
  String get searchHintPiggyBanks => 'Pesquisar por nome do mealheiro.';

  @override
  String get deletePayeeTitle => 'Eliminar beneficiário';

  @override
  String get editPayeeTitle => 'Editar beneficiário';

  @override
  String get accountMismatchLiability =>
      'Esta conta é um passivo no Firefly III. Para a classificar como conta de ativos ou de investimento, altere o tipo de conta.';

  @override
  String get accountMismatchAsset =>
      'Esta conta é um ativo no Firefly III. Para a classificar como empréstimo (passivo), altere o tipo de conta.';

  @override
  String get accountTabBasic => 'Básico';

  @override
  String get accountTabBanking => 'Bancário';

  @override
  String get accountTabSettings => 'Definições';

  @override
  String get openingDateLabel => 'Data de abertura';

  @override
  String get noPeopleConfiguredYet =>
      'Ainda não há pessoas configuradas. Adicione-as em Definições → Pessoas e propriedade.';

  @override
  String failedToApplyLink(String error) {
    return 'Falha ao aplicar a associação: $error';
  }

  @override
  String get activeFiltersLabel => 'Filtros ativos:';

  @override
  String filterChipReconciled(String value) {
    return 'Conciliação: $value';
  }

  @override
  String get undoRepeatingMoreLines =>
      'Não anulado: esta transação recorrente tem mais linhas do que as guardadas, e anulá-la eliminaria-as.';

  @override
  String get undoAccountHoldsTransactions =>
      'A conta tem transações, e eliminá-la eliminaria também essas transações. Elimine-a a partir da sua própria página se for isso que pretende.';

  @override
  String undoCannotEmptyFields(String fields) {
    return 'Não anulado: o Firefly III não consegue esvaziar $fields através da sua API. Remova-o no próprio Firefly III.';
  }

  @override
  String get noPayeesCreateFirst =>
      'Não foram encontrados beneficiários. Crie o seu primeiro beneficiário!';

  @override
  String noPayeesMatching(String query) {
    return 'Nenhum beneficiário corresponde a \"$query\".';
  }

  @override
  String get newCategoryLabel => 'Nova categoria';

  @override
  String get newTagLabel => 'Nova etiqueta';

  @override
  String get noCategoriesCreateFirst =>
      'Não foram encontradas categorias. Crie a sua primeira categoria!';

  @override
  String noCategoriesMatching(String query) {
    return 'Nenhuma categoria corresponde a \"$query\".';
  }

  @override
  String get noTagsCreateFirst =>
      'Não foram encontradas etiquetas. Crie a sua primeira etiqueta!';

  @override
  String noTagsMatching(String query) {
    return 'Nenhuma etiqueta corresponde a \"$query\".';
  }

  @override
  String noPiggyBanksMatching(String query) {
    return 'Nenhum mealheiro corresponde a \"$query\".';
  }

  @override
  String failedToDeletePayee(String error) {
    return 'Falha ao eliminar o beneficiário: $error';
  }

  @override
  String get confirmUnreconcileBody =>
      'Tem a certeza de que quer marcar esta transação como não conciliada?';

  @override
  String get confirmReconcileBody =>
      'Tem a certeza de que quer marcar esta transação como conciliada?';

  @override
  String loadMcpKeysFailed(String error) {
    return 'Falha ao carregar as chaves de agente MCP: $error';
  }

  @override
  String get inactiveShownStatus => 'Inativas: mostradas';

  @override
  String get inactiveHiddenStatus => 'Inativas: ocultas';

  @override
  String get ownerSharePercentHint =>
      'Defina a percentagem de cada titular (o total tem de ser 100%):';

  @override
  String writeAheadResultFailed(String created, String failed) {
    return 'Escrita antecipada criou $created, falhou $failed';
  }

  @override
  String get passwordChangeEndsKeys =>
      'Alterá-la também encerra as chaves de agente criadas com a senha antiga.';

  @override
  String get mcpKeyIssuedBodyServer =>
      'Envie esta chave ao servidor como token bearer. Os detalhes abaixo já a incluem. Você pode reabri-la depois nesta lista.';

  @override
  String get mcpServerHint =>
      'Este servidor responde aos agentes por conta própria, inclusive quando você usa um navegador.';

  @override
  String undoPartlyRestored(int count, String error) {
    return 'A conta voltou, mas faltam $count das linhas eliminadas com ela. Reverta esta entrada no histórico para tentar de novo. Resposta do Firefly III: $error';
  }

  @override
  String undoFilesNotRestored(int count, String error) {
    return 'A transação voltou, mas $count dos seus ficheiros foram recusados. Resposta do Firefly III: $error';
  }

  @override
  String nameAlreadyExists(String name) {
    return '\"$name\" já existe.';
  }

  @override
  String couldNotSave(String error) {
    return 'Não foi possível guardar: $error';
  }

  @override
  String get editCategory => 'Editar categoria';

  @override
  String get editTag => 'Editar etiqueta';

  @override
  String get linkDialogHint =>
      'Atribui automaticamente um orçamento, uma categoria ou uma etiqueta às transações correspondentes.';

  @override
  String get sideMenuNewContainer => 'Novo contentor';

  @override
  String get passwordNeededForLogin =>
      'Não é possível remover uma palavra-passe enquanto o início de sessão com palavra-passe for obrigatório.';

  @override
  String get passwordNotSavedByServer =>
      'O servidor não guardou a nova palavra-passe.';

  @override
  String get serverNotConnected => 'Sem ligação ao servidor FireRaccoon.';

  @override
  String get agentKeyNotYours =>
      'Só o proprietário ou um administrador pode alterar esta chave.';

  @override
  String get agentKeySignInFirst =>
      'Inicie sessão para criar uma chave de agente.';

  @override
  String get backupsUnavailable =>
      'As cópias de segurança precisam de uma ligação ao Firefly III e de um local onde as guardar.';

  @override
  String get backupNothingToRestore =>
      'Esta cópia de segurança não contém nada que possa ser restaurado.';

  @override
  String accountNotFound(String name) {
    return 'A conta \"$name\" não foi encontrada.';
  }

  @override
  String get settingsPassphraseWrong =>
      'Frase-passe errada ou ficheiro danificado.';

  @override
  String get settingsFileNotReadable =>
      'este não é um ficheiro de definições que esta versão do FireRaccoon consiga ler.';

  @override
  String get undoLinesChanged =>
      'Não revertido: desde então foram adicionadas ou removidas linhas aqui, e isto também as reverteria.';

  @override
  String get serverSetupCode => 'Código de configuração';

  @override
  String get serverSetupCodeHint =>
      'O servidor mostra-o no registo ao arrancar (docker logs fireraccoon).';

  @override
  String get undoNotConnected => 'Sem ligação ao Firefly III.';

  @override
  String get undoOnlyTheAccount =>
      'A conta voltou, mas não as suas transações: eram demasiadas para guardar.';

  @override
  String get deletionLosesTitle => 'Nem tudo pode voltar';

  @override
  String get credentialsNotSaved =>
      'Ligado, mas este dispositivo recusou guardar a ligação. Terá de a introduzir de novo da próxima vez.';

  @override
  String get loginPasswordsUnread =>
      'Não foi possível ler as palavras-passe neste dispositivo. Desbloqueie o porta-chaves e tente de novo.';

  @override
  String undoFilesNotKept(String names) {
    return 'Estes ficheiros eram demasiado grandes para guardar e não voltaram: $names';
  }

  @override
  String deletionLosesFiles(String names) {
    return 'O histórico não consegue guardar estes ficheiros, que se perderão de vez: $names. Eliminar mesmo assim?';
  }

  @override
  String deletionLosesRows(int count) {
    return 'Esta conta tem demasiado para guardar. O histórico pode repor a conta, mas as suas $count transações perder-se-ão de vez. Eliminar mesmo assim?';
  }

  @override
  String householdSplitOtherCurrency(int count) {
    return 'Não contadas, por estarem noutra moeda: $count';
  }

  @override
  String moreTransactions(int count) {
    return '…e mais $count';
  }

  @override
  String get columnHeaderHint =>
      'Arraste para mover. No teclado, Esquerda e Direita movem a coluna e, com Shift, mudam a largura.';

  @override
  String get columnMoveLeft => 'Mover para a esquerda';

  @override
  String get columnMoveRight => 'Mover para a direita';

  @override
  String get columnWiden => 'Alargar';

  @override
  String get columnNarrow => 'Estreitar';

  @override
  String clipboardClearsSoon(int minutes) {
    return 'Apagado da área de transferência dentro de $minutes minutos.';
  }

  @override
  String totalsLeaveOut(String currencies) {
    return 'Não contado nos totais: $currencies. O Firefly III não tem taxa de câmbio para esse dinheiro.';
  }
}
