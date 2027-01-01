// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'FireRaccoon';

  @override
  String get appTagline => '您预算中最聪明的伙伴。';

  @override
  String get appNameFire => 'Fire';

  @override
  String get appNameRaccoon => 'Raccoon';

  @override
  String get navDashboard => '仪表盘';

  @override
  String get navDashboardShort => '概览';

  @override
  String get navAccounts => '账户';

  @override
  String get navTransactions => '交易';

  @override
  String get navBudgets => '预算';

  @override
  String get navPayees => '收款方';

  @override
  String get navCategoriesTags => '分类和标签';

  @override
  String get navSubscriptions => '订阅与定期';

  @override
  String get navPiggyBanks => '存钱罐';

  @override
  String get navLiabilities => '负债';

  @override
  String get navProjection => '预测';

  @override
  String get navPrognosis => '预后';

  @override
  String get navSettings => '设置';

  @override
  String get netWorth => '净资产';

  @override
  String get search => '搜索...';

  @override
  String get loading => '加载中…';

  @override
  String get fireflyUser => 'Firefly 用户';

  @override
  String get fireflyConnected => 'Firefly III · 已连接';

  @override
  String get fireflyDisconnected => 'Firefly III · 未连接';

  @override
  String get fireflyConnectionChecking => 'Firefly III · 检查中…';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSubtitle => '按你的喜好设置，并让它一直运转';

  @override
  String get makeItYours => '个性化设置';

  @override
  String get languageAndFormats => '语言和格式';

  @override
  String get historySection => '历史记录';

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get language => '语言';

  @override
  String get selectLanguage => '选择语言';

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
  String get defaultCurrency => '默认货币';

  @override
  String get selectCurrency => '选择货币';

  @override
  String get primaryCurrencyChangeWarning =>
      '更改默认货币时，Firefly III 可能会重新计算已存储的金额。';

  @override
  String primaryCurrencyChanged(String code) {
    return '默认货币已设为 $code';
  }

  @override
  String failedToSetPrimaryCurrency(String error) {
    return '无法设置默认货币：$error';
  }

  @override
  String get primaryCurrencyCurrent => '当前';

  @override
  String get changePrimaryCurrencyTitle => '更改默认货币';

  @override
  String changePrimaryCurrencyMessage(String code, String warning) {
    return '将默认货币更改为 $code？$warning';
  }

  @override
  String get changePrimaryCurrencyConfirm => '更改';

  @override
  String get connectToFireflyToLoad => '连接 Firefly III 以加载';

  @override
  String get managedInFirefly => '在 Firefly III 中管理';

  @override
  String get appearance => '外观';

  @override
  String get raccoonMode => '浣熊模式';

  @override
  String get themeStyle => '主题样式';

  @override
  String get navGroupMoney => '你的钱';

  @override
  String get navGroupPlaces => '钱在哪里';

  @override
  String get navGroupTidy => '保持整洁';

  @override
  String get navTabHome => '首页';

  @override
  String get navTabActivity => '动态';

  @override
  String get navTabMore => '更多';

  @override
  String get moreNote => '其他内容都在这里。长按任意卡片，可将其固定到底部标签栏。';

  @override
  String moreStatusLowPoint(String amount) {
    return '最低点 $amount';
  }

  @override
  String moreStatusNet(String amount) {
    return '净值 $amount';
  }

  @override
  String moreStatusOwe(String amount) {
    return '欠款 $amount';
  }

  @override
  String moreStatusPutAside(String amount) {
    return '已存 $amount';
  }

  @override
  String moreStatusBudgets(String spent, String budgeted) {
    return '$spent / $budgeted';
  }

  @override
  String moreStatusSubscriptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个订阅',
      one: '1 个订阅',
    );
    return '$_temp0';
  }

  @override
  String moreStatusPayees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个收款方',
      one: '1 个收款方',
    );
    return '$_temp0';
  }

  @override
  String moreStatusCategories(int categories, int tags) {
    return '$categories 个分类，$tags 个标签';
  }

  @override
  String get moreStatusHistory => '撤销和重做';

  @override
  String get moreStatusSettings => '格式、服务器、备份';

  @override
  String get navTabAdd => '添加交易';

  @override
  String get greetingMorning => '早上好';

  @override
  String get greetingAfternoon => '下午好';

  @override
  String get greetingEvening => '晚上好';

  @override
  String get addButton => '添加';

  @override
  String get textSize => '文字大小';

  @override
  String get textSizeSubtitle => '所有文字变大，布局会自动调整。';

  @override
  String get textSizeStandard => '标准';

  @override
  String get textSizeLarge => '大';

  @override
  String get textSizeLarger => '更大';

  @override
  String get themeStyleSubtitle => '选择调色板、强调色和亮度。更改立即生效。';

  @override
  String get systemDefault => '系统默认';

  @override
  String get themeBrightness => '亮度';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themePalette => '调色板';

  @override
  String get paletteClassic => '经典';

  @override
  String get paletteSpectrum => '光谱';

  @override
  String get paletteRaccoon => '浣熊';

  @override
  String get themeAccentColor => '强调色';

  @override
  String get themePreview => '预览';

  @override
  String get done => '完成';

  @override
  String get accentGreen => '绿色';

  @override
  String get accentTeal => '青色';

  @override
  String get accentBlue => '蓝色';

  @override
  String get accentOrange => '橙色';

  @override
  String get accentRed => '红色';

  @override
  String get accentViolet => '紫色';

  @override
  String get accentLime => '青柠';

  @override
  String get accentSky => '天蓝';

  @override
  String get accentCharcoal => '炭灰';

  @override
  String get accentSilver => '银色';

  @override
  String get accentTan => '棕褐';

  @override
  String get accentAmber => '琥珀';

  @override
  String get accentSlate => '石板';

  @override
  String get accentMidnight => '午夜';

  @override
  String get accentSmoke => '烟灰';

  @override
  String get accentPearl => '珍珠';

  @override
  String get backendConnection => '后端连接（Firefly III）';

  @override
  String get serverUrl => '服务器 URL';

  @override
  String get notConnected => '未连接';

  @override
  String get oauth2Connection => 'OAuth2 连接';

  @override
  String get personalAccessToken => '个人访问令牌';

  @override
  String get notSet => '未设置';

  @override
  String get disconnect => '断开连接';

  @override
  String get fireflyConnectionTitle => 'Firefly III 连接';

  @override
  String get serverUrlLabel => '服务器 URL（例如 https://firefly.my-domain.com）';

  @override
  String get allowHttpConnections => '允许 HTTP 连接';

  @override
  String get authenticationMethod => '认证方式';

  @override
  String get oauth2 => 'OAuth2';

  @override
  String get oauthClientId => 'OAuth 客户端 ID';

  @override
  String get testConnection => '测试连接';

  @override
  String get connectionSuccessful => '连接成功！';

  @override
  String get connectionFailed => '连接失败。请检查 URL 和令牌。';

  @override
  String get loginViaBrowser => '通过浏览器登录';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String errorGeneric(String error) {
    return '错误：$error';
  }

  @override
  String errorLoadingData(String error) {
    return '加载数据出错：$error';
  }

  @override
  String get tabInsights => '洞察';

  @override
  String get tabAccounts => '账户';

  @override
  String get tabFocus => '焦点';

  @override
  String get totalBalance => '总余额';

  @override
  String incomeMonth(String month) {
    return '收入 · $month';
  }

  @override
  String spendingMonth(String month) {
    return '支出 · $month';
  }

  @override
  String savedMonth(String month) {
    return '储蓄 · $month';
  }

  @override
  String get stash => '藏匿';

  @override
  String get snatched => '截获';

  @override
  String get burnt => '燃烧';

  @override
  String get navDashboardRaccoon => '浣熊窝';

  @override
  String get navDashboardShortRaccoon => '窝';

  @override
  String get navAccountsRaccoon => '藏匿处';

  @override
  String get navTransactionsRaccoon => '打劫记录';

  @override
  String get navBudgetsRaccoon => '囤积计划';

  @override
  String get navSubscriptionsRaccoon => '定期突袭';

  @override
  String get navPiggyBanksRaccoon => '迷你藏匿处';

  @override
  String get navProjectionRaccoon => '水晶宝藏';

  @override
  String get navPrognosisRaccoon => '月末战利品';

  @override
  String get navSettingsRaccoon => '窝规';

  @override
  String get netWorthRaccoon => '总宝藏';

  @override
  String get searchRaccoon => '嗅一嗅…';

  @override
  String get accountsTitleRaccoon => '藏匿处';

  @override
  String get transactionsTitleRaccoon => '打劫记录';

  @override
  String get budgetsTitleRaccoon => '囤积计划';

  @override
  String get projectionTitleRaccoon => '水晶宝藏';

  @override
  String get settingsTitleRaccoon => '窝规';

  @override
  String get tabInsightsRaccoon => '赃物情报';

  @override
  String get tabAccountsRaccoon => '藏匿处';

  @override
  String get tabFocusRaccoon => '打劫总部';

  @override
  String get totalBalanceRaccoon => '满藏宝库';

  @override
  String incomeMonthRaccoon(String month) {
    return '截获 · $month';
  }

  @override
  String spendingMonthRaccoon(String month) {
    return '燃烧 · $month';
  }

  @override
  String savedMonthRaccoon(String month) {
    return '藏匿 · $month';
  }

  @override
  String get cashFlowRaccoon => '赃物流';

  @override
  String get whereMoneyGoesRaccoon => '赃物去向';

  @override
  String get recentActivityRaccoon => '近期打劫';

  @override
  String get yourAccountsRaccoon => '你的藏匿处';

  @override
  String get budgetsAtGlanceRaccoon => '囤积一览';

  @override
  String get viewAllAccountsRaccoon => '全部藏匿处';

  @override
  String get assetAccountsRaccoon => '宝藏藏匿处';

  @override
  String get liabilityAccountsRaccoon => '欠债 & IOU';

  @override
  String get stocksAndFundsAccountsRaccoon => '市场藏匿处';

  @override
  String get allAccountsRaccoon => '全部藏匿处';

  @override
  String get accountsRaccoon => '藏匿处';

  @override
  String get newTransactionRaccoon => '策划打劫';

  @override
  String get editTransactionRaccoon => '编辑打劫';

  @override
  String transactionsCountRaccoon(int count) {
    return '$count 次打劫';
  }

  @override
  String get oneTransactionRaccoon => '1 次打劫';

  @override
  String get transactionTypeDepositRaccoon => '截获';

  @override
  String get transactionTypeWithdrawalRaccoon => '燃烧';

  @override
  String get transactionTypeTransferRaccoon => '藏匿转移';

  @override
  String get expenseLabelRaccoon => '燃烧';

  @override
  String get spentRaccoon => '已燃烧';

  @override
  String get newBudgetRaccoon => '新囤积计划';

  @override
  String get projectedBalanceRaccoon => '未来宝藏';

  @override
  String get piggyBankRaccoon => '迷你藏匿处';

  @override
  String get transfersRaccoon => '藏匿转移';

  @override
  String get expensesFilterRaccoon => '燃烧';

  @override
  String get noTransactionsYetRaccoon => '还没有打劫';

  @override
  String get lookingAheadRaccoon => '窥探未来';

  @override
  String get openProjectionRaccoon => '展望未来';

  @override
  String get editAccountRaccoon => '编辑藏匿处';

  @override
  String get accountNameRaccoon => '藏匿处名称';

  @override
  String get filterAccountRaccoon => '筛选藏匿处';

  @override
  String get sourceAccountRaccoon => '来源藏匿处';

  @override
  String get destinationAccountRaccoon => '目标藏匿处';

  @override
  String get totalSpentPeriodRaccoon => '本期总燃烧';

  @override
  String get totalIncomePeriodRaccoon => '本期总截获';

  @override
  String get totalTransferredPeriodRaccoon => '本期总转移';

  @override
  String get newAccount => '新建账户';

  @override
  String get newLiability => '新建负债';

  @override
  String get newExpense => '新建支出';

  @override
  String get newAccountRaccoon => '新藏匿处';

  @override
  String get newLiabilityRaccoon => '新欠债';

  @override
  String get newExpenseRaccoon => '策划燃烧';

  @override
  String get income => '收入';

  @override
  String get spending => '支出';

  @override
  String get saved => '储蓄';

  @override
  String get cashFlow => '现金流';

  @override
  String get whereMoneyGoes => '资金流向';

  @override
  String get moneyFlowTitle => '钱从哪里来，到哪里去';

  @override
  String get pulseSafeToSpend => '可放心花';

  @override
  String get pulseIncomeSupports => '收入可支撑的金额';

  @override
  String pulseShortfall(String amount) {
    return '支出每月比收入多 $amount。';
  }

  @override
  String pulsePerDay(String amount) {
    return '每天 $amount';
  }

  @override
  String pulseUntil(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '还有 $days 天',
    );
    return '到 $date，$_temp0';
  }

  @override
  String get pulseEverydayAccount => '日常账户';

  @override
  String pulseSavedInJar(String amount) {
    return '储蓄罐里已存 $amount';
  }

  @override
  String pulseSafeHero(String amount, String date) {
    return '到 $date 为止，每天可放心花 $amount';
  }

  @override
  String pulseNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '未来 $days 天',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgets => '本月预算';

  @override
  String pulseBudgetsOnTrack(int within, int total) {
    return '$total 个中 $within 个正常';
  }

  @override
  String pulseBudgetsOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个超出限额',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgetsAllWithin => '全部在限额内';

  @override
  String get pulseLowestPoint => '未来最低点';

  @override
  String pulseLowestOn(String date) {
    return '$date';
  }

  @override
  String pulseBelowZeroOn(String date) {
    return '从 $date 起低于零';
  }

  @override
  String get moneyFlowCameIn => '收入';

  @override
  String get moneyFlowWentOut => '支出';

  @override
  String get moneyFlowKept => '存下';

  @override
  String get moneyFlowFromReserves => '动用存款';

  @override
  String get moneyFlowEverythingElse => '其他';

  @override
  String get moneyFlowCameInFrom => '收入来源';

  @override
  String get moneyFlowWentOutTo => '支出去向';

  @override
  String get moneyFlowEmpty => '这段时间没有收入或支出。';

  @override
  String moneyFlowSummary(String cameIn, String wentOut) {
    return '收入 $cameIn，支出 $wentOut。';
  }

  @override
  String get moneyFlowEverything => '全部';

  @override
  String moneyFlowShareIn(int percent) {
    return '占全部收入的$percent%';
  }

  @override
  String moneyFlowShareOut(int percent) {
    return '占全部支出的$percent%';
  }

  @override
  String moneyFlowShareKept(int percent) {
    return '收入中有$percent%留了下来';
  }

  @override
  String get moneyFlowLastSixMonths => '最近六个月';

  @override
  String get moneyFlowWhatIsInside => '明细';

  @override
  String moneyFlowSeeTransactions(int count) {
    return '查看$count笔交易';
  }

  @override
  String moneyFlowSortTransactions(int count) {
    return '整理$count笔交易';
  }

  @override
  String moneyFlowAverageNote(int count, String average) {
    return '$count笔，平均$average';
  }

  @override
  String get moneyFlowVsUsualSame => '与平时相当';

  @override
  String moneyFlowVsUsualUp(int percent) {
    return '比平时多$percent%';
  }

  @override
  String moneyFlowVsUsualDown(int percent) {
    return '比平时少$percent%';
  }

  @override
  String get moneyFlowVsPreviousSame => '与之前相当';

  @override
  String moneyFlowVsPreviousUp(int percent) {
    return '比之前多$percent%';
  }

  @override
  String moneyFlowVsPreviousDown(int percent) {
    return '比之前少$percent%';
  }

  @override
  String get noSpendingThisMonth => '本月尚无支出';

  @override
  String get recentActivity => '最近活动';

  @override
  String get viewAll => '查看全部';

  @override
  String get noTransactionsYet => '暂无交易';

  @override
  String get lookingAhead => '展望未来';

  @override
  String get spendingPaceWarning => '本月支出速度可能超过收入';

  @override
  String get openProjection => '打开预测';

  @override
  String get yourAccounts => '您的账户';

  @override
  String get budgetsAtGlance => '预算一览';

  @override
  String get viewAllAccounts => '查看所有账户';

  @override
  String get ninetyDayOutlook => '90天展望';

  @override
  String get whatIsComing => '即将发生';

  @override
  String get nothingScheduledAhead => '未来一个月没有安排';

  @override
  String get budgetsInANutshell => '预算概览';

  @override
  String get budgetsNoneSet => '尚未设置预算金额';

  @override
  String outlookDeltaFromToday(String amount) {
    return '较今日 $amount';
  }

  @override
  String outlookLowOn(String amount, String date) {
    return '最低 $amount（$date）';
  }

  @override
  String outlookNegativeFrom(String date) {
    return '自 $date 起为负';
  }

  @override
  String budgetsWithinCount(int within, int total) {
    return '$total 个预算中 $within 个未超支';
  }

  @override
  String budgetsAheadOfPace(String amount) {
    return '比月度进度多 $amount';
  }

  @override
  String budgetsWithinPace(String amount) {
    return '比月度进度少 $amount';
  }

  @override
  String get monthEndPrognosis => '月末预测';

  @override
  String get projectedEndOfMonth => '月末';

  @override
  String get includeCreditCardPayments => '包含信用卡还款';

  @override
  String prognosisDeltaPositive(String amount) {
    return '预计 +$amount';
  }

  @override
  String prognosisDeltaNegative(String amount) {
    return '预计 $amount';
  }

  @override
  String get prognosisLowBalanceWarning => '预计余额可能为负';

  @override
  String get prognosisDebtWarning => '预计负债可能增加';

  @override
  String get openPrognosis => '打开预后';

  @override
  String get prognosisMarginLabel => '安全边际';

  @override
  String prognosisMarginDetail(String percent) {
    return '金额不确定性 ±$percent%';
  }

  @override
  String get prognosisIncludeScheduled => '包含计划交易';

  @override
  String get prognosisIncludeRecurring => '包含定期交易';

  @override
  String get prognosisIncludeBills => '包含账单';

  @override
  String get prognosisIncludeIncome => '包含收入';

  @override
  String get prognosisIncludeExpenses => '包含支出';

  @override
  String get prognosisIncludeTransfers => '包含转账';

  @override
  String get prognosisIncludeCreditCards => '信用卡';

  @override
  String get prognosisEndOfNextMonth => '下月末';

  @override
  String get prognosisMinBalance => '最低余额';

  @override
  String get prognosisMaxBalance => '最高余额';

  @override
  String get prognosisExpectedBalance => '预期余额';

  @override
  String get prognosisSelectAccount => '选择账户';

  @override
  String get prognosisBandLegend => '余额区间';

  @override
  String get prognosisSummaryHint => '基于已记录交易和定期规则。';

  @override
  String get prognosisHorizonLabel => '时间范围';

  @override
  String get prognosisHorizonTwoWeeks => '2周';

  @override
  String get prognosisHorizonEndOfMonth => '本月末';

  @override
  String get prognosisHorizonMidNextMonth => '下月中旬';

  @override
  String get prognosisHorizonEndOfNextMonth => '下月末';

  @override
  String get prognosisHorizonTwoMonths => '两个月';

  @override
  String get prognosisHorizonThreeMonths => '三个月';

  @override
  String get prognosisHorizonSixMonths => '六个月';

  @override
  String get prognosisHorizonOneYear => '一年';

  @override
  String get prognosisHorizonThreeYears => '三年';

  @override
  String get prognosisHorizonFiveYears => '五年';

  @override
  String get prognosisHorizonTenYears => '十年';

  @override
  String get prognosisHorizonCustomDate => '选择日期';

  @override
  String prognosisHorizonUntil(String date) {
    return '至 $date';
  }

  @override
  String get prognosisMilestoneThreeMonths => '三个月里程碑';

  @override
  String get prognosisMilestoneSixMonths => '六个月里程碑';

  @override
  String get prognosisMilestoneOneYear => '一年里程碑';

  @override
  String get prognosisIncludeSources => '包含来源账户';

  @override
  String get prognosisIncludeLiabilities => '贷款和债务';

  @override
  String prognosisCountsLine(String items) {
    return '包含：$items。';
  }

  @override
  String prognosisLeavesOutLine(String items) {
    return '不包含：$items。';
  }

  @override
  String get prognosisChangeSources => '更改包含的项目';

  @override
  String prognosisNegativeOn(String date) {
    return '$date 转为负数';
  }

  @override
  String get prognosisCurrentBalance => '当前余额';

  @override
  String get aheadTitle => '未来展望';

  @override
  String get aheadCushionTitle => '你的缓冲金';

  @override
  String get aheadCushionHint => '你不希望余额低于的底线。';

  @override
  String get aheadCushionBelow => '会跌破你的缓冲金';

  @override
  String get aheadCushionAbove => '保持在缓冲金之上';

  @override
  String aheadCushionLine(String amount) {
    return '你的缓冲金,$amount';
  }

  @override
  String get aheadWhatIfTitle => '如果呢?';

  @override
  String get aheadWhatIfHint => '输入一个金额,看看曲线怎么变。不会保存。';

  @override
  String get aheadWhatIfAmount => '金额';

  @override
  String get aheadWhatIfSignHint => '支出请用负数。';

  @override
  String get aheadWhatIfOnce => '一次性';

  @override
  String get aheadWhatIfMonthly => '每月';

  @override
  String aheadWhatIfResult(String low, String base, String end) {
    return '最低点将是 $low,而不是 $base。最终余额为 $end。';
  }

  @override
  String get aheadWhatIfClear => '清除';

  @override
  String get aheadJarsTitle => '正在存的存钱罐';

  @override
  String aheadJarProgress(String saved, String target) {
    return '已存 $saved,目标 $target';
  }

  @override
  String aheadJarReadyBy(String date) {
    return '$date前存够';
  }

  @override
  String get aheadCushionField => '缓冲金';

  @override
  String get prognosisLowestPoint => '最低点';

  @override
  String get prognosisWhereItEnds => '期末余额';

  @override
  String get prognosisPredictedBalances => '预测余额';

  @override
  String get noChangeVsLastMonth => '与上月相比无变化';

  @override
  String get newActivityThisMonth => '本月新活动';

  @override
  String percentVsLastMonth(String arrow, String percent) {
    return '较上月 $arrow$percent%';
  }

  @override
  String projectedSavingsHeadline(String amount) {
    return '本月预计储蓄 $amount';
  }

  @override
  String onPaceDetail(String amount) {
    return '按当前速度，月底预计储蓄 $amount';
  }

  @override
  String spendingOutpacingDetail(String amount) {
    return '支出超出收入 $amount';
  }

  @override
  String get accountsTitle => '账户';

  @override
  String get assetAccounts => '资产账户';

  @override
  String get stocksAndFundsAccounts => '股票和基金账户';

  @override
  String get liabilityAccounts => '负债账户';

  @override
  String get noAccountsFound => '未找到账户。';

  @override
  String get allAccounts => '所有账户';

  @override
  String get assetsOnly => '仅资产';

  @override
  String get liabilitiesOnly => '仅负债';

  @override
  String get accountName => '账户名称';

  @override
  String get accountRoleDefault => '支票账户';

  @override
  String get accountRoleShared => '共享账户';

  @override
  String get accountRoleSaving => '储蓄账户';

  @override
  String get accountRoleCreditCard => '信用卡';

  @override
  String get holdingAccountFundLabel => '(基金)';

  @override
  String get holdingAccountStockLabel => '(股票)';

  @override
  String fireflyCannotEmpty(String fields) {
    return 'Firefly III 无法通过 API 清空以下内容：$fields。请恢复后再保存，或在 Firefly III 中删除。';
  }

  @override
  String failedToUpdate(String error) {
    return '更新失败：$error';
  }

  @override
  String get name => '名称';

  @override
  String get transactionsTitle => '交易';

  @override
  String get activityTitle => '动态';

  @override
  String comingUpCount(int count) {
    return '即将到来：$count';
  }

  @override
  String get needsCategoryChip => '需要分类';

  @override
  String get serverSetupTitle => '你好！我们来完成设置';

  @override
  String get serverSetupSubtitle => '三步之后 FireRaccoon 就可以使用了。';

  @override
  String get serverSetupStepFirefly => '1. Firefly III';

  @override
  String get serverSetupStepYou => '2. 你';

  @override
  String get serverSetupStepLock => '3. 加锁';

  @override
  String get serverSetupFireflyUrl => 'Firefly III 地址';

  @override
  String get serverSetupTokenLabel => 'Firefly 个人访问令牌';

  @override
  String get serverSetupTokenHint => '从 Firefly 的“选项”“个人资料”中粘贴';

  @override
  String get serverSetupAdminName => '管理员名称';

  @override
  String get serverSetupAdminPassword => '管理员密码';

  @override
  String get serverSetupAdminPasswordHint => '至少 10 个字符';

  @override
  String get serverSetupDataPassword => '数据密码';

  @override
  String get serverSetupDataPasswordHint => '用于加密此设备上的数据。请记下来，丢失后无法找回。';

  @override
  String get serverSetupSubmit => '创建管理员并连接';

  @override
  String get serverSetupInsecureTitle => '允许不安全的 HTTP';

  @override
  String get serverSetupInsecureHint => '仅适用于您自己网络中的服务器';

  @override
  String get serverShowPassword => '显示密码';

  @override
  String get serverHidePassword => '隐藏密码';

  @override
  String serverUnlockUnreachable(String error) {
    return '无法连接服务器：$error';
  }

  @override
  String get serverUnlockLockedTitle => '存储已锁定';

  @override
  String get serverUnlockLockedBody =>
      '在此服务器上发现了加密数据。请在 Docker Compose（或 secrets）中将 DATA_PASSWORD 设为存储密码，然后重启容器。之后用户只需用自己的账户密码登录。';

  @override
  String get serverUnlockShowEmergency => '紧急解锁（运维人员）';

  @override
  String get serverUnlockHideEmergency => '隐藏紧急解锁';

  @override
  String get serverUnlockEmergencyHint =>
      '仅解锁当前进程。建议使用 DATA_PASSWORD，这样下次重启时就不必再次操作。';

  @override
  String get serverUnlockStoragePassword => '存储密码';

  @override
  String get serverUnlockOnce => '仅解锁一次';

  @override
  String get serverUnlockCreateTitle => '创建加密存储';

  @override
  String get serverUnlockCreateBody =>
      '未发现加密数据。请设置一个存储密码，并在 Compose 中将 DATA_PASSWORD 设为相同的值，这样重启时会自动解锁。之后用户只需输入自己的账户密码。';

  @override
  String get serverUnlockNewPassword => '新的存储密码';

  @override
  String get serverUnlockNewPasswordHint => '至少 10 个字符';

  @override
  String get serverUnlockConfirm => '确认密码';

  @override
  String get serverUnlockCreate => '创建存储';

  @override
  String get serverUnlockFirstTime => '第一次使用？创建存储';

  @override
  String get serverUnlockHaveStorage => '我已有存储';

  @override
  String get serverUnlockCreateLinkBody =>
      '请选择存储密码。然后在 Compose 中把 DATA_PASSWORD 设为相同的值，这样重启后会自动解锁。之后用户只需输入账户密码。';

  @override
  String categoriesNeedCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 笔交易需要分类。',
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
      other: '有 $count 笔交易需要分类，其中 $inPeriod 笔在 $period。',
    );
    return '$_temp0';
  }

  @override
  String get categoriesSortIt => '去整理';

  @override
  String get raccoonNoteTagTidy => '整理一下';

  @override
  String get raccoonNoteTagPace => '留意节奏';

  @override
  String get raccoonNoteTagJar => '快到了';

  @override
  String get raccoonNoteTidyBody => '整理之后，这里的每个数字都会更准确。';

  @override
  String get raccoonNoteSortNow => '现在整理';

  @override
  String raccoonNoteJarTitle(int percent, String name) {
    return '$name已存到 $percent%';
  }

  @override
  String raccoonNoteJarBody(String amount) {
    return '距离目标还差 $amount。';
  }

  @override
  String get raccoonNoteJarCta => '看看存钱罐';

  @override
  String get raccoonNotePaceTitle => '支出快过本月进度';

  @override
  String raccoonNotePaceBody(String amount) {
    return '相比本月已过去的进度，多花了 $amount。';
  }

  @override
  String get raccoonNotePaceCta => '打开预算';

  @override
  String get raccoonNoteTagTopUp => '补款';

  @override
  String raccoonNoteTopUpTitle(String account, String amount, String date) {
    return '请在$date之前向$account转入$amount';
  }

  @override
  String raccoonNoteTopUpBody(String low, String date, String payments) {
    return '在$payments之后，$date将降至$low。';
  }

  @override
  String raccoonNoteTopUpIncome(String income, String date) {
    return '$income将于$date到账。';
  }

  @override
  String get raccoonNoteTopUpCta => '查看预测';

  @override
  String raccoonNoteCounter(int index, int total) {
    return '下一条便签，第 $index 条，共 $total 条';
  }

  @override
  String get categoriesMoneyOut => '支出';

  @override
  String get categoriesMoneyIn => '收入';

  @override
  String categoriesUsual(String amount) {
    return '通常 $amount';
  }

  @override
  String get categoryDetailThisMonth => '本月';

  @override
  String get categoryDetailUsualMonth => '通常月份';

  @override
  String get categoryDetailSixMonths => '最近六个月';

  @override
  String get categoryDetailWhere => '花在哪里';

  @override
  String get categoryDetailLatest => '最近';

  @override
  String categoryDetailTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
      one: '1 次',
    );
    return '$_temp0';
  }

  @override
  String categoryDetailSeeAll(int count) {
    return '查看全部（$count）';
  }

  @override
  String get categoryDetailEmpty => '这里还没有记录。';

  @override
  String categoriesBudgetMonthly(String amount) {
    return '预算 $amount/月';
  }

  @override
  String get filtersTooltip => '筛选';

  @override
  String filteredBy(String account) {
    return '筛选条件：$account';
  }

  @override
  String get balance => '余额：';

  @override
  String get balanceCheckMode => '核对余额';

  @override
  String get balanceCheckExpected => '预期余额';

  @override
  String get balanceCheckStatement => '您的余额';

  @override
  String get balanceCheckStatementHint => '输入账单上的余额';

  @override
  String get accountsBankCheckTitle => '与银行核对';

  @override
  String get accountsBankCheckHint =>
      '输入银行应用中显示的余额，FireRaccoon 会将其与已记录的金额进行比较。';

  @override
  String get balanceCheckMatch => '余额一致';

  @override
  String balanceCheckDifference(String amount) {
    return '差额：$amount';
  }

  @override
  String get balanceCheckEnterBalance => '输入余额以进行比较';

  @override
  String get balanceCheckInvalidAmount => '请输入有效金额';

  @override
  String get balanceCheckSelectedBalance => '所选交易余额';

  @override
  String get balanceCheckReconcile => '对账所选';

  @override
  String get balanceCheckReconciled => '所选交易已对账';

  @override
  String get balanceCheckNothingToReconcile => '没有需要对账的交易。请选择未对账的交易以将其包含在内。';

  @override
  String get balanceCheckPaymentAccount => '付款账户';

  @override
  String get balanceCheckPaybackDate => '还款日期';

  @override
  String get balanceCheckSelectPaymentAccount => '选择付款账户';

  @override
  String get balanceCheckNoPaymentAccounts => '没有可用的付款账户';

  @override
  String balanceCheckPaybackSummary(
    String amount,
    String account,
    String date,
  ) {
    return '还款：$amount，从 $account，日期 $date';
  }

  @override
  String get balanceCheckPaybackReconciled => '已对账消费并创建还款转账';

  @override
  String balanceCheckUnlinkedPaybacks(int count) {
    return '此卡上没有关联所结清消费的还款：$count';
  }

  @override
  String get balanceCheckNoEligiblePurchases => '请至少选择一笔信用卡消费';

  @override
  String get tooltipBalanceCheckMode => '将账单余额与 Firefly 进行比较';

  @override
  String get tooltipBalanceCheckIncludePending => '包含在余额核对中';

  @override
  String get tooltipBalanceCheckExcludeReconciled => '从余额核对中排除';

  @override
  String get transactionReconciled => '已对账';

  @override
  String get partiallyReconciled => '部分对账';

  @override
  String get tooltipTransactionReconciled => '已与银行账单核对';

  @override
  String get transactionReconciledUpdated => '对账状态已更新';

  @override
  String failedToUpdateReconciliation(String error) {
    return '更新对账状态失败：$error';
  }

  @override
  String get reconciledFilter => '对账';

  @override
  String get reconciledFilterAll => '全部交易';

  @override
  String get reconciledFilterReconciled => '仅已对账';

  @override
  String get reconciledFilterUnreconciled => '仅未对账';

  @override
  String get reconcile => '对账';

  @override
  String reconcileExpectedBalance(String amount) {
    return '预期余额：$amount';
  }

  @override
  String get reconcileClickHint => '点击对账';

  @override
  String get reconciliationTitle => '对账';

  @override
  String get reconciliationSubtitle => '将账单与 Firefly III 核对';

  @override
  String get reconciliationAccount => '账户';

  @override
  String get reconciliationStartDate => '开始日期';

  @override
  String get reconciliationEndDate => '结束日期';

  @override
  String get reconciliationStartBalance => '期初余额';

  @override
  String get reconciliationEndBalance => '期末余额';

  @override
  String get reconciliationStart => '开始对账';

  @override
  String get reconciliationRestart => '重新开始';

  @override
  String get reconciliationOptions => '对账选项';

  @override
  String get reconciliationGapZero => '已勾选交易与账单一致。';

  @override
  String reconciliationGapPositive(String amount) {
    return 'Firefly 比账单少 $amount。';
  }

  @override
  String reconciliationGapNegative(String amount) {
    return 'Firefly 比账单多 $amount。';
  }

  @override
  String get reconciliationStore => '保存对账';

  @override
  String get reconciliationStoreTitle => '保存对账？';

  @override
  String reconciliationStoreBody(int count) {
    return '将 $count 笔交易标记为已对账。';
  }

  @override
  String get reconciliationCreateCorrectionTitle => '创建调整交易？';

  @override
  String reconciliationCreateCorrectionBody(String amount) {
    return '仍有 $amount 差额。FireRaccoon 将创建一笔对账调整交易。';
  }

  @override
  String get reconciliationStored => '对账已保存';

  @override
  String reconciliationStoreFailed(String error) {
    return '保存对账失败：$error';
  }

  @override
  String get reconciliationSelectAccount => '请选择资产账户';

  @override
  String get reconciliationInvalidBalances => '请输入有效的期初和期末余额';

  @override
  String get reconciliationInvalidDateRange => '结束日期必须不早于开始日期';

  @override
  String get reconciliationSelectTransactions => '请至少勾选账单上的一笔交易';

  @override
  String get reconciliationNoTransactions => '该期间没有交易';

  @override
  String get reconciliationUnreconciled => '未对账';

  @override
  String get reconciliationFutureTransaction => '期间结束之后';

  @override
  String get futureTransactions => '未来交易';

  @override
  String get reconciliationOpenWizard => '对账';

  @override
  String get tooltipReconciliationWizard => '将交易与银行账单核对';

  @override
  String get reconciliationUseFireflyBalances => '使用 Firefly 余额';

  @override
  String get reconciliationLoadingBalances => '正在从 Firefly 加载余额…';

  @override
  String get reconciliationBalancesFilled => '已从 Firefly 填入余额';

  @override
  String reconciliationBalancesFailed(String error) {
    return '无法加载余额：$error';
  }

  @override
  String get notAvailable => '不可用';

  @override
  String get groupBy => '分组方式';

  @override
  String get groupByDate => '按日期分组';

  @override
  String get groupByAccount => '按账户分组';

  @override
  String get groupByPayee => '按收款方分组';

  @override
  String get groupByType => '按类型分组';

  @override
  String get groupByCategory => '按类别分组';

  @override
  String get filterAccount => '筛选账户';

  @override
  String get amount => '金额';

  @override
  String get accounts => '账户';

  @override
  String get description => '描述';

  @override
  String get sourceAccount => '来源账户';

  @override
  String get fromAccount => '来自';

  @override
  String get destinationAccount => '目标账户';

  @override
  String get toAccount => '转到';

  @override
  String get payee => '收款人';

  @override
  String get savingNotSupported => '只读模式下不支持保存。';

  @override
  String transactionDateCategory(String category, String date) {
    return '$category · $date';
  }

  @override
  String foreignAmount(String amount) {
    return '（$amount）';
  }

  @override
  String get budgetsTitle => '预算';

  @override
  String get subscriptionsTitle => '订阅与定期';

  @override
  String get newSubscription => '新建订阅';

  @override
  String get createSubscription => '创建订阅';

  @override
  String get editSubscription => '编辑订阅';

  @override
  String get subscriptionCreated => '订阅已创建。';

  @override
  String subscriptionDeleted(String name) {
    return '订阅「$name」已删除。';
  }

  @override
  String failedToCreateSubscription(String error) {
    return '创建订阅失败：$error';
  }

  @override
  String failedToUpdateSubscription(String error) {
    return '更新订阅失败：$error';
  }

  @override
  String failedToDeleteSubscription(String error) {
    return '删除订阅失败：$error';
  }

  @override
  String get deleteSubscription => '删除订阅';

  @override
  String deleteSubscriptionConfirmBody(String name) {
    return '确定要删除订阅「$name」吗？您可以从历史记录中撤销。';
  }

  @override
  String get noSubscriptionsFound => '未找到订阅。';

  @override
  String get subscriptionInactive => '未激活';

  @override
  String get subscriptionActive => '已激活';

  @override
  String get mandatoryFields => '必填信息';

  @override
  String get optionalFields => '选填信息';

  @override
  String get minimumAmount => '最低金额';

  @override
  String get maximumAmount => '最高金额';

  @override
  String get startDate => '开始日期';

  @override
  String get nextPayment => '下次付款';

  @override
  String get payeeSortLabel => '排序';

  @override
  String get payeeSortSpent => '花费最多';

  @override
  String get payeeSortRecent => '最近';

  @override
  String get payeeSortName => '按名称';

  @override
  String payeePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 笔付款',
    );
    return '$_temp0';
  }

  @override
  String payeeLastPaid(String date) {
    return '最近一次付款 $date';
  }

  @override
  String get payeeEachTime => '每次';

  @override
  String get payeeUsualCategory => '通常归入';

  @override
  String get payeeNeedsCategory => '需要分类';

  @override
  String get payeeRecent => '最近付款';

  @override
  String get payeeNoPayments => '还没有付款';

  @override
  String get payeeSeeTransactions => '查看交易';

  @override
  String get payeeMonthly => '按月统计';

  @override
  String get subscriptionsEveryMonth => '每月';

  @override
  String get subscriptionsEveryYear => '每年';

  @override
  String subscriptionsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个订阅',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsCalendarTitle(String month) {
    return '$month，逐日查看';
  }

  @override
  String get subscriptionsCalendarLegend => '支出';

  @override
  String get repeats => '重复';

  @override
  String get skip => '跳过';

  @override
  String get skipHelp => '使用跳过可创建双月（skip = 1）或其他自定义间隔。';

  @override
  String get endDate => '结束日期';

  @override
  String get endDateHelp => '选填。订阅预计在此日期结束。';

  @override
  String get extensionDate => '延期日期';

  @override
  String get extensionDateHelp => '选填。订阅须在此日期前延期（或取消）。';

  @override
  String get group => '分组';

  @override
  String get notesMarkdownHint => '此字段支持 Markdown。';

  @override
  String get repeatWeekly => '每周';

  @override
  String get repeatMonthly => '每月';

  @override
  String get repeatQuarterly => '每季度';

  @override
  String get repeatHalfYear => '每半年';

  @override
  String get repeatYearly => '每年';

  @override
  String subscriptionAmountRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get tabSubscriptions => '订阅';

  @override
  String get tabRecurringTransactions => '定期交易';

  @override
  String get badgeSubscription => '订阅';

  @override
  String get badgeRecurringTransaction => '定期交易';

  @override
  String get subscriptionsShowLabel => '显示';

  @override
  String get subscriptionsFilterSubscriptions => '订阅';

  @override
  String get subscriptionsFilterRepeating => '定期交易';

  @override
  String subscriptionsWriteAheadFootnote(int count) {
    return '定期交易会提前 $count 天写入账本。可在设置中更改。';
  }

  @override
  String get subscriptionsWriteAheadOffFootnote => '定期交易不会提前写入。可在设置中更改。';

  @override
  String get recurringTransactionPause => '暂停';

  @override
  String get recurringTransactionResume => '恢复';

  @override
  String get recurringTransactionPaused => '已暂停';

  @override
  String recurringTransactionPausedMessage(String name) {
    return '定期交易“$name”已暂停。';
  }

  @override
  String recurringTransactionResumedMessage(String name) {
    return '定期交易“$name”已恢复。';
  }

  @override
  String get addSubscription => '订阅';

  @override
  String get addRecurringTransaction => '定期';

  @override
  String get noSubscriptionsOrRecurrencesFound => '未找到订阅或定期交易。';

  @override
  String get newRecurringTransaction => '新建定期交易';

  @override
  String get createRecurringTransaction => '创建定期交易';

  @override
  String get editRecurringTransaction => '编辑定期交易';

  @override
  String get recurringTransactionCreated => '定期交易已创建。';

  @override
  String recurringTransactionDeleted(String name) {
    return '定期交易「$name」已删除。';
  }

  @override
  String failedToCreateRecurringTransaction(String error) {
    return '创建定期交易失败：$error';
  }

  @override
  String failedToUpdateRecurringTransaction(String error) {
    return '更新定期交易失败：$error';
  }

  @override
  String failedToDeleteRecurringTransaction(String error) {
    return '删除定期交易失败：$error';
  }

  @override
  String get deleteRecurringTransaction => '删除定期交易';

  @override
  String deleteRecurringTransactionConfirmBody(String name) {
    return '确定要删除定期交易「$name」吗？您可以从历史记录中撤销。';
  }

  @override
  String get noRecurringTransactionsFound => '未找到定期交易。';

  @override
  String get recurringTransactionInactive => '未激活';

  @override
  String get mandatoryRecurrenceFields => '必填定期信息';

  @override
  String get optionalRecurrenceFields => '选填定期信息';

  @override
  String get mandatoryTransactionFields => '必填交易信息';

  @override
  String get optionalTransactionFields => '选填交易信息';

  @override
  String get recurrenceTitle => '标题';

  @override
  String get firstDate => '首次日期';

  @override
  String get firstDateHelp => '填写首次预计重复日期，须为未来日期。';

  @override
  String get typeOfRepetition => '重复类型';

  @override
  String get typeOfRepetitionHelp => '更改首次日期以查看更多选项。';

  @override
  String get weekendHandling => '周末';

  @override
  String get weekendCreateAnyway => '照常创建交易';

  @override
  String get weekendSkip => '不创建交易';

  @override
  String get weekendPreviousFriday => '提前至上周五';

  @override
  String get weekendNextMonday => '推迟至下周一';

  @override
  String get weekendHelp => '当定期交易落在周六或周日时，Firefly III 应如何处理？';

  @override
  String get repetitionEnds => '重复结束';

  @override
  String get repeatForever => '永久重复';

  @override
  String get repeatUntilDate => '重复至指定日期';

  @override
  String get repeatCount => '重复固定次数';

  @override
  String get numberOfRepetitions => '重复次数';

  @override
  String get applyRules => '应用规则';

  @override
  String get applyRulesHelp => '是否在每次创建交易后触发规则。';

  @override
  String get recurrenceDescription => '定期交易描述';

  @override
  String get repeatDaily => '每天';

  @override
  String get repeatNdom => '每月第 N 个工作日';

  @override
  String recurrenceAmount(String amount) {
    return '$amount';
  }

  @override
  String get tooltipOpenSubscriptions => '打开周期订阅和账单。';

  @override
  String get subscriptionsTitleRaccoon => '定期突袭与计划';

  @override
  String get newSubscriptionRaccoon => '新建定期突袭';

  @override
  String get piggyBanksTitle => '存钱罐';

  @override
  String get newPiggyBank => '新建存钱罐';

  @override
  String get createPiggyBank => '创建存钱罐';

  @override
  String get editPiggyBank => '编辑存钱罐';

  @override
  String get piggyBankCreated => '存钱罐已创建。';

  @override
  String piggyBankDeleted(String name) {
    return '存钱罐「$name」已删除。';
  }

  @override
  String failedToCreatePiggyBank(String error) {
    return '创建存钱罐失败：$error';
  }

  @override
  String failedToUpdatePiggyBank(String error) {
    return '更新存钱罐失败：$error';
  }

  @override
  String failedToDeletePiggyBank(String error) {
    return '删除存钱罐失败：$error';
  }

  @override
  String get deletePiggyBank => '删除存钱罐';

  @override
  String deletePiggyBankConfirmBody(String name) {
    return '确定要删除存钱罐「$name」吗？您可以从历史记录中撤销。';
  }

  @override
  String get noPiggyBanksFound => '未找到存钱罐。';

  @override
  String get targetAmount => '目标金额';

  @override
  String get piggyBankCurrencyHelp => '存钱罐只能以单一货币储蓄。';

  @override
  String get saveOnAccounts => '存入账户';

  @override
  String get piggyBankAccountsHelp => '仅接受使用所选货币的账户。';

  @override
  String get targetDate => '目标日期';

  @override
  String get targetDateHelp => '您计划完成储蓄的日期。';

  @override
  String get accountGroupDefaultAssets => '默认资产账户';

  @override
  String get accountGroupSavings => '储蓄账户';

  @override
  String get accountGroupCash => '现金钱包';

  @override
  String get accountGroupLiabilities => '负债';

  @override
  String get selectAtLeastOneAccount => '请至少选择一个账户。';

  @override
  String piggyBankProgress(String current, String target) {
    return '$current / $target';
  }

  @override
  String jarsSummary(String saved, String target, int count) {
    return '已存 $saved,目标 $target,共 $count 个存钱罐';
  }

  @override
  String get jarFull => '已满';

  @override
  String get jarAddMoney => '存入';

  @override
  String get jarTakeOut => '取出一些';

  @override
  String get jarUpdated => '存钱罐已更新。';

  @override
  String jarUpdateFailed(String error) {
    return '无法更新存钱罐:$error';
  }

  @override
  String jarFilledIn(String month) {
    return '$month存满';
  }

  @override
  String get jarNoPace => '还没有存钱节奏';

  @override
  String get jarPace => '节奏';

  @override
  String get jarGoal => '目标';

  @override
  String get jarSavedSoFar => '已存';

  @override
  String get jarLeftToSave => '还需存';

  @override
  String jarMonthlyAmount(String amount) {
    return '每月$amount';
  }

  @override
  String get jarMovesTitle => '变动';

  @override
  String get jarNoMoves => '还没有变动。';

  @override
  String get jarMoveIn => '存入罐子';

  @override
  String get jarMoveOut => '取出';

  @override
  String get jarShowTransactions => '查看交易';

  @override
  String jarHistoryUnavailable(String error) {
    return '无法加载变动:$error';
  }

  @override
  String jarChartLabel(String name, String saved, String target) {
    return '$name:已存$saved,目标$target';
  }

  @override
  String get jarClosePanel => '关闭';

  @override
  String jarRaccoonNote(String name, int percent, int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months个月',
      one: '一个月',
    );
    return '$name已存到$percent%。再$_temp0,每月$amount,就存满了。';
  }

  @override
  String get piggyBanksTitleRaccoon => '迷你藏匿处';

  @override
  String get newPiggyBankRaccoon => '新建迷你藏匿处';

  @override
  String get newBudget => '新建预算';

  @override
  String get deleteBudget => '删除预算';

  @override
  String deleteBudgetMessage(String name) {
    return '确定要删除「$name」吗？';
  }

  @override
  String budgetDeleted(String name) {
    return '预算「$name」已删除。';
  }

  @override
  String get budgetSuggestionsTitle => '值得决定';

  @override
  String get budgetSuggestionsSubtitle => '小浣熊发现了这些规律。点一下即可处理，或者不管它。';

  @override
  String budgetSuggestionRaiseTitle(String months, String window) {
    return '最近$window个月中有$months个月超出上限';
  }

  @override
  String budgetSuggestionRaiseBody(String average, String limit) {
    return '你平均花费$average，上限是$limit。能守住的上限，比总是超出的上限更有用。';
  }

  @override
  String budgetSuggestionLowerTitle(String percent, String window) {
    return '最近$window个月从未超过上限的$percent';
  }

  @override
  String budgetSuggestionLowerBody(String peak, String limit, String freed) {
    return '花费最多的一个月是$peak，上限是$limit。把上限降低后，每月可释放$freed，风险不大。';
  }

  @override
  String budgetSuggestionAccept(String amount) {
    return '设为$amount';
  }

  @override
  String get budgetSuggestionLeave => '保持不变';

  @override
  String failedToDeleteBudget(String error) {
    return '删除预算失败：$error';
  }

  @override
  String get spent => '已花费';

  @override
  String ofAmount(String amount) {
    return '共 $amount';
  }

  @override
  String overBudget(String amount) {
    return '超出预算 $amount';
  }

  @override
  String leftInBudget(String amount) {
    return '剩余 $amount';
  }

  @override
  String get budgetPaceAhead => '超出进度';

  @override
  String budgetLandsNear(String amount) {
    return '预计约 $amount';
  }

  @override
  String budgetPerDayLeft(String amount) {
    return '每天还剩 $amount';
  }

  @override
  String get budgetTodayMark => '今天在这段时间中的位置';

  @override
  String get budgetYearTitle => '今年至今';

  @override
  String budgetYearSummary(int within, int total) {
    return '今年$total次中有$within次在限额内';
  }

  @override
  String get budgetYearLegendUnder => '低于90%';

  @override
  String get budgetYearLegendNear => '90至100%';

  @override
  String get budgetYearLegendOver => '超出限额';

  @override
  String get budgetYearBudgetColumn => '预算';

  @override
  String get budgetYearTotalColumn => '全年';

  @override
  String get budgetYearCurrentMonthNote => '带边框的月份尚未结束，因此不计入统计。';

  @override
  String budgetOverInMonths(int over, int total) {
    return '$total个月中有$over个月超支';
  }

  @override
  String get budgetNeverOverThisYear => '今年从未超支';

  @override
  String get budgetOverThisYear => '今年超支';

  @override
  String budgetMonthAverage(String amount) {
    return '月均 $amount';
  }

  @override
  String get budgetMonthPickHint => '选择一个月份以查看该月的交易。';

  @override
  String get budgetMonthBackToPeriod => '返回所选期间';

  @override
  String get budgetMonthBarsTitle => '今年每月与限额对比';

  @override
  String get budgetMonthBarsLimitNote => '每根柱子上的刻线是当月限额。';

  @override
  String budgetMonthBarTooltip(String month, String spent, String limit) {
    return '$month：$spent，限额$limit';
  }

  @override
  String budgetYearCellLabel(String name, String month, int percent) {
    return '$name，$month：已用$percent%';
  }

  @override
  String budgetSummaryTitle(String period) {
    return '截至目前已用，$period';
  }

  @override
  String budgetSummaryUsed(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String budgetSummaryPerDay(String amount) {
    return '所有预算合计，每天还能花 $amount';
  }

  @override
  String budgetPerPeriod(String amount, String period) {
    return '每$period $amount';
  }

  @override
  String budgetLimitForPeriod(String amount, String period) {
    return '$period $amount';
  }

  @override
  String get budgetCadenceDaily => '天';

  @override
  String get budgetCadenceWeekly => '周';

  @override
  String get budgetCadenceMonthly => '月';

  @override
  String get budgetCadenceQuarterly => '季度';

  @override
  String get budgetCadenceHalfYear => '半年';

  @override
  String get budgetCadenceYearly => '年';

  @override
  String get budgetAmount => '预算金额';

  @override
  String get editBudget => '编辑预算';

  @override
  String get createBudget => '创建预算';

  @override
  String get createPayee => '创建收款人';

  @override
  String get createCategory => '创建类别';

  @override
  String get budgetLimit => '预算限额';

  @override
  String get autoBudget => '自动预算金额';

  @override
  String get budgetAmountMode => '限额类型';

  @override
  String get budgetAmountModeAuto => '重复周期';

  @override
  String get budgetAmountModeDateRange => '固定日期范围';

  @override
  String get budgetAmountModeNone => '无金额';

  @override
  String get budgetRepeatPeriod => '重复周期';

  @override
  String get budgetAutoType => '自动预算行为';

  @override
  String get budgetAutoTypeReset => '每期重置';

  @override
  String get budgetAutoTypeRollover => '结转未用金额';

  @override
  String get budgetAutoTypeAdjusted => '按支出调整';

  @override
  String get budgetAutoTypeNone => '无';

  @override
  String get budgetActive => '启用';

  @override
  String get budgetPeriodDaily => '每天';

  @override
  String get budgetPeriodWeekly => '每周';

  @override
  String get budgetPeriodMonthly => '每月';

  @override
  String get budgetPeriodQuarterly => '每季度';

  @override
  String get budgetPeriodHalfYear => '每半年';

  @override
  String get budgetPeriodYearly => '每年';

  @override
  String get tooltipBudgetAmountMode => '重复自动预算、固定日期范围或不设限额';

  @override
  String get tooltipBudgetRepeatPeriod => '预算金额的适用频率（如每月）';

  @override
  String get tooltipBudgetAutoType => '每个预算周期开始时的行为';

  @override
  String get tooltipBudgetStartDate => '此预算限额的起始日';

  @override
  String get tooltipBudgetEndDate => '此预算限额的结束日';

  @override
  String get tooltipBudgetActive => 'Firefly 默认隐藏未启用的预算';

  @override
  String get tooltipBudgetNotes => '预算的可选备注';

  @override
  String get tooltipBudgetCurrency => '预算金额的货币';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get overview => '概览';

  @override
  String get allTypes => '所有类型';

  @override
  String get expensesFilter => '支出';

  @override
  String get transfers => '转账';

  @override
  String get expensePeriodAll => '全部';

  @override
  String get dashboardPeriodThisWeek => '本周';

  @override
  String get dashboardPeriodLastWeek => '上周';

  @override
  String get dashboardPeriodThisMonth => '本月';

  @override
  String get dashboardPeriodLastMonth => '上月';

  @override
  String get dashboardPeriodThisQuarter => '本季度';

  @override
  String get dashboardPeriodLastQuarter => '上季度';

  @override
  String get dashboardPeriodThisYear => '今年';

  @override
  String get dashboardPeriodLastYear => '去年';

  @override
  String get dashboardPeriodLast2Years => '过去 2 年';

  @override
  String get dashboardPeriodLast5Years => '过去 5 年';

  @override
  String get dashboardPeriodLast10Years => '过去 10 年';

  @override
  String get dashboardPeriodAll => '全部';

  @override
  String get periodPrevious => '上一时段';

  @override
  String get periodNext => '下一时段';

  @override
  String get periodChoose => '选择时段';

  @override
  String get periodLengthWeek => '周';

  @override
  String get periodLengthMonth => '月';

  @override
  String get periodLengthQuarter => '季度';

  @override
  String get periodLengthYear => '年';

  @override
  String periodWeekLabel(int week, int year) {
    return '$year年第$week周';
  }

  @override
  String get deltaComparisonPreviousWeek => '上周';

  @override
  String get deltaComparisonPreviousMonth => '上月';

  @override
  String get deltaComparisonPreviousQuarter => '上季度';

  @override
  String get deltaComparisonPreviousYear => '去年';

  @override
  String get deltaComparisonPrevious2Years => '前 2 年';

  @override
  String get deltaComparisonPrevious5Years => '前 5 年';

  @override
  String get deltaComparisonPrevious10Years => '前 10 年';

  @override
  String get deltaComparisonCustomPeriod => '上一时段';

  @override
  String noChangeVsComparisonPeriod(String period) {
    return '与$period相比无变化';
  }

  @override
  String newActivityVsComparisonPeriod(String period) {
    return '与$period相比为新活动';
  }

  @override
  String percentVsComparisonPeriod(
    String arrow,
    String percent,
    String period,
  ) {
    return '较$period $arrow$percent%';
  }

  @override
  String get dateRangeSeparator => '–';

  @override
  String get dateEllipsis => '…';

  @override
  String get projectionTitle => '预测';

  @override
  String get projectedBalance => '预计余额';

  @override
  String get visualization => '可视化';

  @override
  String get parameters => '参数';

  @override
  String predictedBalances(String period) {
    return '预计余额 · $period';
  }

  @override
  String get noAccountsLoaded => '未加载账户';

  @override
  String get scenarioSummary => '情景摘要';

  @override
  String nowAmount(String amount) {
    return '当前 $amount';
  }

  @override
  String get worstCase => '最坏情况';

  @override
  String get expected => '预期';

  @override
  String get bestCase => '最好情况';

  @override
  String get moveSliderToSeeImpact => '拖动滑块查看影响';

  @override
  String whatIfImpact(String amount, String period) {
    return '$period 内 +$amount';
  }

  @override
  String get projectionPeriod3Months => '3 个月';

  @override
  String get projectionPeriod6Months => '6 个月';

  @override
  String get projectionPeriod1Year => '1 年';

  @override
  String get projectionPeriod3Years => '3 年';

  @override
  String get projectionTypeSavings => '储蓄率';

  @override
  String get projectionTypeCompound => '复利增长';

  @override
  String get projectionTypePortfolio => '投资组合（波动）';

  @override
  String get projectionTypeCashflow => '现金流';

  @override
  String get projectionTypeSavingsDesc => '基于历史净储蓄的线性预测';

  @override
  String get projectionTypeCompoundDesc => '余额随复利和投入增长';

  @override
  String get projectionTypePortfolioDesc => '预期回报及基于波动性的最差/最好区间';

  @override
  String get projectionTypeCashflowDesc => '收入减去支出，含可自由支配调整';

  @override
  String get chartStyleFan => '扇形图';

  @override
  String get chartStyleLines => '三条线';

  @override
  String get chartStyleScenarios => '情景卡片';

  @override
  String get whatIfSpending => '假设支出';

  @override
  String get annualReturn => '年回报率';

  @override
  String get volatility => '波动性';

  @override
  String projectionAlertLiability(String name, String balance) {
    return '在最坏情况下，$name 可能早于预期达到 $balance。';
  }

  @override
  String get projectionAlertBelowZero => '最坏情况预测在所选时段内降至零以下。';

  @override
  String get projectionAlertActionLiability => '考虑从储蓄账户转移资金。';

  @override
  String get projectionAlertActionSpending => '审查可自由支配支出或增加储蓄。';

  @override
  String get confirmTypeWord => '输入 ';

  @override
  String get confirmToConfirm => ' 以确认：';

  @override
  String get confirmHint => '输入上方词语…';

  @override
  String currencyPair(String name, String symbol) {
    return '$name（$symbol）';
  }

  @override
  String budgetSpentFraction(String spent, String total) {
    return '$spent / $total';
  }

  @override
  String get editAccount => '编辑账户';

  @override
  String get editAction => '编辑';

  @override
  String get filterAllShort => '全部';

  @override
  String get filterAssetsShort => '资产';

  @override
  String get filterLiabilitiesShort => '负债';

  @override
  String get showInactiveAccounts => '显示已停用账户';

  @override
  String get showInactiveAccountsShort => '已停用';

  @override
  String get accountInactive => '已停用';

  @override
  String get unknown => '未知';

  @override
  String showingTransactionsOfTotal(int loaded, int total) {
    return '显示 $loaded / $total 笔交易';
  }

  @override
  String transactionsCount(int count) {
    return '$count 笔交易';
  }

  @override
  String get oneTransaction => '1 笔交易';

  @override
  String deleteBudgetConfirmBody(String name) {
    return '确定要删除预算「$name」吗？您可以从历史记录中撤销。';
  }

  @override
  String get scrollForMore => '向下滚动查看更多…';

  @override
  String get noTransactionsMatchFilters => '没有符合当前筛选条件的交易。';

  @override
  String get category => '类别';

  @override
  String get totalSpentPeriod => '本时段总支出';

  @override
  String get totalIncomePeriod => '本时段总收入';

  @override
  String get totalTransferredPeriod => '本时段总转账';

  @override
  String get totalPeriod => '本时段总计';

  @override
  String get volatilityUncertainty => '波动性 / 不确定性';

  @override
  String get editTransaction => '编辑交易';

  @override
  String get newDeposit => '新建存入';

  @override
  String get editDeposit => '编辑存入';

  @override
  String get newWithdrawal => '新建支出';

  @override
  String get editWithdrawal => '编辑支出';

  @override
  String get newTransfer => '新建转账';

  @override
  String get editTransfer => '编辑转账';

  @override
  String get revenueAccount => '收入账户';

  @override
  String get assetAccount => '资产账户';

  @override
  String get expenseAccount => '支出账户';

  @override
  String get expenseLabel => '支出';

  @override
  String get tallyIntoJars => '转入存钱罐';

  @override
  String tallyPaymentCount(int count) {
    return '$count 笔支出';
  }

  @override
  String tallyJarMoveCount(int count) {
    return '$count 次转入';
  }

  @override
  String get transactionTypeDeposit => '存款';

  @override
  String get transactionTypeWithdrawal => '取款';

  @override
  String get transactionTypeTransfer => '转账';

  @override
  String get dataAndLoading => '数据与加载';

  @override
  String get transactionPageSize => '每页交易数';

  @override
  String get transactionPageSizeDescription => '每次滚动加载的交易数量。适用于交易列表。';

  @override
  String transactionPageSizeValue(int count) {
    return '每页 $count 笔';
  }

  @override
  String get customDateRange => '自定义范围';

  @override
  String get pickDates => '选择日期';

  @override
  String get budgetStatusOnTrack => '正常';

  @override
  String get budgetStatusOver => '超出预算';

  @override
  String whatIfCutSpending(int percent) {
    return '如果我将可自由支配支出减少 $percent% 会怎样？';
  }

  @override
  String get usesAveragePatterns => '使用交易中的平均收入和支出模式。';

  @override
  String get historicalNetSavingsNote => '基于历史净储蓄。调整不确定性以扩大或缩小区间。';

  @override
  String get accountFilterLabel => '账户';

  @override
  String get noTransactionsForBudget => '此预算暂无交易。';

  @override
  String get noTransactionsForAccount => '此账户暂无交易。';

  @override
  String get deleteAccount => '删除账户';

  @override
  String deletePayeeConfirmBody(String name) {
    return '删除收款方“$name”？Firefly III 还会删除与该收款方有关的所有交易，以及使用该收款方的定期交易。您可以从历史记录中撤销。';
  }

  @override
  String deleteAccountConfirmBody(String name) {
    return '删除账户“$name”？Firefly III 还会删除与该账户有关的所有交易，以及使用该账户的定期交易。您可以从历史记录中撤销。';
  }

  @override
  String accountDeleted(String name) {
    return '账户“$name”已删除。';
  }

  @override
  String failedToDeleteAccount(String error) {
    return '删除账户失败：$error';
  }

  @override
  String get budgetNameHint => '预算名称';

  @override
  String budgetAmountWithSymbol(String symbol) {
    return '预算金额（$symbol）';
  }

  @override
  String get chartLegendActual => '实际';

  @override
  String get chartLegendWorst => '最差';

  @override
  String get chartLegendBest => '最好';

  @override
  String get chartLegendWorstBest => '最差 ↔ 最好';

  @override
  String get today => '今天';

  @override
  String get mcpServer => 'MCP 服务器';

  @override
  String mcpStatusFailed(String error) {
    return '失败：$error';
  }

  @override
  String mcpStatusRunning(int port) {
    return '运行于端口 $port';
  }

  @override
  String get mcpStatusStarting => '启动中…';

  @override
  String get mcpStatusNoKeys => '还没有代理密钥，服务器处于空闲';

  @override
  String get mcpAgentKeys => '代理密钥';

  @override
  String get mcpAgentKeysHint =>
      '代理使用 FireRaccoon 密钥进行身份验证，而不是您的 Firefly III 令牌。每个密钥都以创建者的身份行事。';

  @override
  String get mcpNoAgentKeys => '还没有代理密钥';

  @override
  String get mcpCreateKey => '创建密钥';

  @override
  String get mcpKeyLabel => '标签';

  @override
  String get mcpKeyLabelHint => 'Claude Desktop';

  @override
  String get mcpKeyIssuedTitle => '复制您的代理密钥';

  @override
  String get mcpForgetKey => '忘记此密钥';

  @override
  String get mcpPickKeyTitle => '使用哪个密钥？';

  @override
  String get mcpWithoutKey => '不使用密钥';

  @override
  String get mcpShowKey => '显示密钥';

  @override
  String get mcpKeyNotRecoverable => '此密钥创建于支持回读密钥之前。请撤销它并创建新密钥。';

  @override
  String get mcpKeyIssuedBody =>
      '将其粘贴到 MCP 客户端的 initialize.params.apiKey，或设置 FIRERACCOON_API_KEY。您之后可以在此列表中再次打开。';

  @override
  String get mcpCopyKey => '复制';

  @override
  String get mcpKeyCopied => '代理密钥已复制';

  @override
  String get mcpRevokeKey => '撤销';

  @override
  String get mcpRevokeKeyTitle => '撤销代理密钥？';

  @override
  String mcpRevokeKeyBody(String label) {
    return '$label 将立即失效，其已打开的连接会断开。';
  }

  @override
  String mcpKeyCreatedAt(String date) {
    return '创建于 $date';
  }

  @override
  String mcpKeyRevokedAt(String date) {
    return '撤销于 $date';
  }

  @override
  String get mcpServerCredentials => 'MCP 服务器凭据';

  @override
  String get mcpAddress => '地址';

  @override
  String get mcpNotRunning => '未运行';

  @override
  String get mcpAuthParameter => '认证参数';

  @override
  String get mcpTransportLabel => '传输方式';

  @override
  String get mcpTransportTcp => 'TCP（仅限本机）';

  @override
  String get mcpCopyConnection => '复制连接详情';

  @override
  String get mcpConnectionCopied => '连接详情已复制';

  @override
  String mcpKeyLastUsedAt(String date) {
    return '最后使用于 $date';
  }

  @override
  String get mcpKeyNeverUsed => '从未使用';

  @override
  String mcpKeyOwner(String name, String role) {
    return '以 $name（$role）的身份行事';
  }

  @override
  String get transactionDate => '日期';

  @override
  String get moreOptions => '更多';

  @override
  String get foreignAmountLabel => '外币金额';

  @override
  String get budgetLabel => '预算';

  @override
  String addedAt(String time) {
    return '添加于 $time';
  }

  @override
  String budgetLeftHelper(String budget, String amount) {
    return '$budget，剩余 $amount';
  }

  @override
  String budgetOverHelper(String budget, String amount) {
    return '$budget，超出 $amount';
  }

  @override
  String budgetLeftHint(String budget, String amount, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天',
      one: '1 天',
    );
    return '$budget 还剩 $amount，剩余 $_temp0，约每天 $perDay。';
  }

  @override
  String get piggyBank => '存钱罐';

  @override
  String get noPiggyBank => '（无存钱罐）';

  @override
  String get tags => '标签';

  @override
  String get addTag => '添加标签';

  @override
  String get subscription => '订阅';

  @override
  String get interestDate => '利息日期';

  @override
  String get attachments => '附件';

  @override
  String get notes => '备注';

  @override
  String get none => '（无）';

  @override
  String get attachmentsNotSupported => '此应用尚不支持附件。';

  @override
  String get deleteTransaction => '删除交易';

  @override
  String deleteTransactionConfirmBody(String description) {
    return '确定要删除「$description」吗？您可以从历史记录中撤销。';
  }

  @override
  String get transactionDeleted => '交易已删除。';

  @override
  String failedToDeleteTransaction(String error) {
    return '删除交易失败：$error';
  }

  @override
  String get transactionSaved => '交易已保存。';

  @override
  String savedButLeftUnreconciled(String error) {
    return '已保存，但未能重新标记为已对账：$error。勾选已对账并保存以完成。';
  }

  @override
  String failedToSaveTransaction(String error) {
    return '保存交易失败：$error';
  }

  @override
  String get transactionDuplicated => '交易已复制。';

  @override
  String failedToDuplicateTransaction(String error) {
    return '复制交易失败：$error';
  }

  @override
  String get duplicate => '复制';

  @override
  String get newTransaction => '新建交易';

  @override
  String get transactionCreated => '交易已创建。';

  @override
  String failedToCreateTransaction(String error) {
    return '创建交易失败：$error';
  }

  @override
  String get transactionFormIncomplete => '请填写描述、金额和两个账户。';

  @override
  String get transactionInformation => '交易信息';

  @override
  String get addAnotherSplit => '添加分拆';

  @override
  String splitLabel(int number) {
    return '拆分 $number';
  }

  @override
  String get removeSplit => '移除分拆';

  @override
  String splitCount(int count) {
    return '$count 个拆分';
  }

  @override
  String splitCategoriesCount(int count) {
    return '$count 个分类';
  }

  @override
  String get splitMainAmount => '总金额';

  @override
  String get tooltipSplitMainAmount => '交易总金额。保存前各分拆金额之和必须与此一致。';

  @override
  String splitTotalLabel(String amount) {
    return '拆分合计：$amount';
  }

  @override
  String splitRemainder(String amount) {
    return '剩余：$amount';
  }

  @override
  String splitsTotalMismatch(String expected) {
    return '分拆金额合计须为 $expected。';
  }

  @override
  String get splitOptionalFields => '选填字段';

  @override
  String get foreignCurrency => '外币';

  @override
  String get noSubscriptionsHint => '您还没有订阅。请在订阅页面创建以关联定期支出。';

  @override
  String get newTransferAction => '新建转账';

  @override
  String get liabilitiesTitle => '负债';

  @override
  String get newIncome => '新建收入';

  @override
  String get newIncomeRaccoon => '新建截获';

  @override
  String get create => '创建';

  @override
  String get accountCreated => '账户已创建。';

  @override
  String get liabilityCreated => '负债已创建。';

  @override
  String get budgetCreated => '预算已创建。';

  @override
  String failedToCreateAccount(String error) {
    return '创建账户失败：$error';
  }

  @override
  String failedToCreateBudget(String error) {
    return '创建预算失败：$error';
  }

  @override
  String get noLiabilitiesFound => '未找到负债。';

  @override
  String get liabilityOwe => '待还金额';

  @override
  String get liabilityPaidBack => '已还';

  @override
  String get liabilityLimit => '额度';

  @override
  String liabilityPaidInFullStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续$count个月全额还清',
    );
    return '$_temp0';
  }

  @override
  String liabilityPaidBackOf(String percent, String total) {
    return '$total中已还$percent%';
  }

  @override
  String liabilityInterestAbout(String rate) {
    return '利息约$rate';
  }

  @override
  String get liabilityExtraTitle => '每月多还一点';

  @override
  String liabilityBaselineNote(String amount) {
    return '按十年每月$amount估算';
  }

  @override
  String get liabilityPaidOff => '还清时间';

  @override
  String get liabilityInterestLeft => '还需支付的利息';

  @override
  String get liabilitySoonerBy => '提前';

  @override
  String get liabilityNeverPaidOff => '按此金额无法还清';

  @override
  String liabilityYears(int count) {
    return '$count年';
  }

  @override
  String liabilityMonths(int count) {
    return '$count个月';
  }

  @override
  String get liabilityYearByYear => '每年剩余金额';

  @override
  String get liabilityNoRate => '添加利率即可查看还款计划。';

  @override
  String get liabilityType => '负债类型';

  @override
  String get liabilityTypeDebt => '债务';

  @override
  String get liabilityTypeLoan => '贷款';

  @override
  String get liabilityTypeMortgage => '抵押';

  @override
  String get liabilityDirection => '负债方向';

  @override
  String get liabilityDirectionOwe => '我欠他人';

  @override
  String get liabilityDirectionOwed => '他人欠我';

  @override
  String get amountOwed => '欠款金额';

  @override
  String get debtStartDate => '债务开始日期';

  @override
  String get interestRate => '利率';

  @override
  String get interestPeriod => '计息周期';

  @override
  String get interestPeriodDaily => '每日';

  @override
  String get includeInNetWorth => '计入净资产';

  @override
  String get accountNumber => '账号';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get liabilityCurrencyHelp => '此负债账户的默认货币。';

  @override
  String get interestPeriodHelp => '仅作展示 — Firefly III 不会自动计算利息。';

  @override
  String failedToCreateLiability(String error) {
    return '创建负债失败：$error';
  }

  @override
  String get navLiabilitiesRaccoon => '欠债';

  @override
  String get newTransferActionRaccoon => '新建藏匿转移';

  @override
  String get liabilitiesTitleRaccoon => '所欠债务';

  @override
  String tooltipOpenSection(String section) {
    return '打开$section。';
  }

  @override
  String get tooltipOpenDashboard => '打开仪表盘与关键指标。';

  @override
  String get tooltipOpenAccounts => '打开您的账户和余额。';

  @override
  String get tooltipOpenTransactions => '打开全部交易和筛选条件。';

  @override
  String get tooltipOpenBudgets => '打开预算与支出进度。';

  @override
  String get tooltipOpenPiggyBanks => '打开储蓄目标和存钱罐。';

  @override
  String get tooltipOpenExpenses => '打开支出分析。';

  @override
  String get tooltipOpenIncome => '打开收入分析。';

  @override
  String get tooltipOpenTransfers => '打开转账历史与分析。';

  @override
  String get tooltipOpenLiabilities => '打开负债和债务概览。';

  @override
  String get tooltipOpenProjection => '打开预测场景和预估。';

  @override
  String get tooltipOpenPrognosis => '打开月末账户余额预测。';

  @override
  String get projectionTabLongTerm => '长期预测';

  @override
  String get tooltipOpenSettings => '打开应用设置和 Firefly 连接。';

  @override
  String get tooltipToggleSidebar => '展开或收起侧边栏。';

  @override
  String get tooltipSearchTransactions => '在当前页面按文本搜索。';

  @override
  String get tooltipToggleViewMode => '在列表视图和网格视图间切换。';

  @override
  String get refreshFromFirefly => '刷新';

  @override
  String get tooltipRefreshFromFirefly => '从 Firefly III 重新拉取数据';

  @override
  String get viewModeCards => '卡片';

  @override
  String get viewModeRows => '行';

  @override
  String get viewModeTightRows => '紧凑行';

  @override
  String get columnSelection => '选择列';

  @override
  String get columnDate => '日期';

  @override
  String get columnAccount => '账户';

  @override
  String get columnType => '类型';

  @override
  String get columnPayee => '收款人';

  @override
  String get columnDescription => '备注';

  @override
  String get columnCategory => '分类';

  @override
  String get columnBudget => '预算';

  @override
  String get columnAmount => '金额';

  @override
  String get columnReconciled => '已对账';

  @override
  String get columnBalance => '余额';

  @override
  String get tooltipTransactionType => '选择交易类型。';

  @override
  String get tooltipFieldDescription => '这笔交易发生了什么。';

  @override
  String get tooltipFieldSourceAccount => '资金来源账户。';

  @override
  String get tooltipFieldDestinationAccount => '资金去向账户。';

  @override
  String get tooltipSwapTransferAccounts => '交换两个账户。';

  @override
  String get tooltipTurnDirectionRound => '调转方向：钱款反向流动。';

  @override
  String get disconnectConfirmTitle => '断开 Firefly III 连接';

  @override
  String get connectionFailedNotFirefly =>
      '该地址有响应，但不是 Firefly III API。请检查服务器地址：界面地址或登录页面会对所有路径返回网页。';

  @override
  String get connectionFailedUnauthorized => '服务器有响应但拒绝了令牌。请检查个人访问令牌。';

  @override
  String get connectionFailedUnreachable => '无法连接该服务器。请检查地址以及它是否在运行。';

  @override
  String connectionFailedServer(String status) {
    return '服务器返回了错误（HTTP $status）。请查看服务器日志后重试。';
  }

  @override
  String get connectionFailedInsecure =>
      '这是明文 http:// 地址。如果确实需要，请开启“允许 HTTP 连接”。';

  @override
  String get disconnectConfirmMessage =>
      '这将从本设备的钥匙串中删除服务器地址和个人访问令牌。重新连接时需要再次输入。';

  @override
  String get tooltipFieldDate => '交易日期和时间。';

  @override
  String get tooltipFieldAmount => '所选货币下的主金额。';

  @override
  String get tooltipFieldForeignAmount => '可选的外币金额。';

  @override
  String get tooltipFieldForeignCurrency => '外币金额使用的货币。';

  @override
  String get tooltipFieldBudget => '将该分录关联到预算。';

  @override
  String get tooltipFieldCategory => '用于报表和筛选的分类。';

  @override
  String get tooltipFieldPiggyBank => '将该分录关联到存钱罐。';

  @override
  String get tooltipFieldTags => '用于快速筛选的标签。回车添加，叉号移除。';

  @override
  String get tooltipFieldSubscription => '将该分录关联到订阅。';

  @override
  String get tooltipFieldInterestDate => '可选的计息或入账日期。';

  @override
  String get tooltipFieldAttachments => '可显示附件，但暂不支持上传。';

  @override
  String get tooltipFieldNotes => '补充备注，便于后续查看。';

  @override
  String get tooltipAddSplit => '为该交易新增一个分录。';

  @override
  String get tooltipRemoveSplit => '移除此分录行。';

  @override
  String get tooltipCancelTransaction => '放弃更改并关闭。';

  @override
  String get tooltipSaveTransaction => '保存这笔交易。';

  @override
  String get tooltipCancel => '放弃更改并关闭，不保存。';

  @override
  String get tooltipSave => '保存您的更改。';

  @override
  String get tooltipCreate => '创建新项目。';

  @override
  String get tooltipConfirmDelete => '永久删除此项目。';

  @override
  String get tooltipConfirmChallenge => '输入挑战词以确认删除。';

  @override
  String get tooltipExpandDetails => '显示更多详情。';

  @override
  String get tooltipCollapseDetails => '隐藏额外详情。';

  @override
  String get tooltipClearDate => '移除所选日期。';

  @override
  String get tooltipAccountName => '在列表和报表中显示的名称。';

  @override
  String get tooltipAccountCurrentBalance => '截至今天的 Firefly 当前余额。';

  @override
  String get tooltipAccountEndOfMonthBalance => '所选日期的预计余额，包含计划交易、周期性交易和账单。';

  @override
  String get tooltipBalanceDatePick => '显示其他日期的余额';

  @override
  String get tooltipBalanceDateReset => '回到本月末';

  @override
  String get tooltipBalanceBeyondForecast => '预测未覆盖到这么远，因此这是最后一个预测数值。';

  @override
  String get tooltipRecordedBalance => '账簿截至该日期的余额，包含已提前记日期的交易。';

  @override
  String get tooltipBudgetName => '此支出预算的名称。';

  @override
  String get tooltipBudgetAmount => '此预算周期的限额金额。';

  @override
  String get tooltipSubscriptionName => '定期账单或订阅的名称。';

  @override
  String get tooltipSubscriptionCurrency => '预期金额使用的货币。';

  @override
  String get tooltipSubscriptionAmountMin => '每周期最低预期费用。';

  @override
  String get tooltipSubscriptionAmountMax => '每周期最高预期费用。';

  @override
  String get tooltipSubscriptionStartDate => '订阅开始或首次记录的日期。';

  @override
  String get tooltipSubscriptionRepeats => '此订阅重复的频率。';

  @override
  String get tooltipSubscriptionSkip => '在再次扣款前跳过接下来 N 次。';

  @override
  String get tooltipSubscriptionEndDate => '订阅结束的可选日期。';

  @override
  String get tooltipSubscriptionExtensionDate => '延长或暂停计费的可选日期。';

  @override
  String get tooltipSubscriptionGroup => '用于整理订阅的可选分组标签。';

  @override
  String get tooltipSubscriptionActive => '此订阅当前是否处于活动状态。';

  @override
  String get tooltipPiggyBankName => '此储蓄目标的名称。';

  @override
  String get tooltipPiggyBankTargetAmount => '您希望储蓄的总金额。';

  @override
  String get tooltipPiggyBankCurrency => '目标和跟踪储蓄使用的货币。';

  @override
  String get tooltipPiggyBankAccounts => '余额计入此目标的账户。';

  @override
  String tooltipPiggyBankAccount(String name) {
    return '将 $name 纳入此存钱罐。';
  }

  @override
  String get tooltipPiggyBankStartDate => '开始跟踪此目标的日期。';

  @override
  String get tooltipPiggyBankTargetDate => '达成目标的可选截止日期。';

  @override
  String get tooltipPiggyBankGroup => '用于整理存钱罐的可选分组标签。';

  @override
  String get tooltipThemeLight => '使用浅色配色方案。';

  @override
  String get tooltipThemeDark => '使用深色配色方案。';

  @override
  String get tooltipThemePaletteClassic => '受 Firefly 启发的经典调色板。';

  @override
  String get tooltipThemePaletteSpectrum => '鲜艳的多色分类调色板。';

  @override
  String get tooltipThemePaletteRaccoon => '有趣的浣熊主题调色板。';

  @override
  String get tooltipThemeAccent => '按钮、链接和高亮的强调色。';

  @override
  String tooltipThemeAccentOption(String name) {
    return '将 $name 设为强调色。';
  }

  @override
  String get tooltipThemeDone => '关闭并保留所选主题。';

  @override
  String get repeatIntervalLabel => '间隔';

  @override
  String get repeatIntervalHelp => '重复频率，例如每 3 个月一次。';

  @override
  String repeatEveryNDays(int count) {
    return '每 $count 天';
  }

  @override
  String repeatEveryNWeeks(int count) {
    return '每 $count 周';
  }

  @override
  String repeatEveryNMonths(int count) {
    return '每 $count 个月';
  }

  @override
  String repeatEveryNYears(int count) {
    return '每 $count 年';
  }

  @override
  String get writeAheadDays => '提前写入定期交易';

  @override
  String get writeAheadDaysDescription => '提前这么多天创建即将发生的定期交易。';

  @override
  String get writeAheadOff => '关闭';

  @override
  String writeAheadNDays(int count) {
    return '$count 天';
  }

  @override
  String get plannedLabel => '计划中';

  @override
  String get navHistory => '历史';

  @override
  String get navHistoryRaccoon => '行动回放';

  @override
  String get tooltipOpenHistory => '打开撤销/重做历史。';

  @override
  String get tooltipUndo => '撤销上一步操作。';

  @override
  String get tooltipRedo => '重做上一步撤销的操作。';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get clear => '清除';

  @override
  String get advanced => '高级';

  @override
  String get undoHistorySize => '撤销/重做历史大小';

  @override
  String undoHistoryStoredEntries(int count, int limit) {
    return '已存储条目：$count / $limit';
  }

  @override
  String get openHistoryScreen => '打开历史页面';

  @override
  String undoHistoryLimitRange(int min, int defaultValue, int max) {
    return '最小 $min  •  默认 $defaultValue  •  最大 $max';
  }

  @override
  String get searchHistory => '搜索历史';

  @override
  String get allActions => '全部操作';

  @override
  String get noHistoryEntriesMatchFilters => '没有符合筛选条件的历史条目。';

  @override
  String get historyEntryWhatChanged => '变更内容';

  @override
  String get historyEntryNothingRecorded => '此次变更没有记录。';

  @override
  String get historyEntryRevert => '撤销此变更';

  @override
  String get historyEntryReverted => '变更已撤销';

  @override
  String historyEntryRevertFailed(String error) {
    return '无法撤销此变更：$error';
  }

  @override
  String historyEntryCleared(String before) {
    return '$before（已清除）';
  }

  @override
  String historyExportedTo(String path) {
    return '历史已导出至 $path';
  }

  @override
  String get historyExportedAndShared => '历史已导出并打开分享面板';

  @override
  String get exportJson => '导出 JSON';

  @override
  String get jumpToCurrent => '跳转到当前项';

  @override
  String get historyExportSubject => '历史导出';

  @override
  String get historyExportText => 'FireRaccoon 历史导出';

  @override
  String get historySectionToday => '今天';

  @override
  String get historySectionYesterday => '昨天';

  @override
  String get historySectionOlder => '更早';

  @override
  String get historyStateUndone => '已撤销';

  @override
  String get historyStateLatest => '最新';

  @override
  String get historyYouAreHere => '当前位置';

  @override
  String historyEntriesCount(int count, int limit) {
    return '$count / $limit';
  }

  @override
  String get historyUndoExplainer => '改变主意了？撤销会逐步回退，即使重启后也有效。重做则会再次前进。';

  @override
  String historyKeepLimitTitle(int count) {
    return '保留最近 $count 项更改';
  }

  @override
  String historyKeepLimitStored(int count) {
    return '当前已存储 $count 项。可在设置中更改上限。';
  }

  @override
  String get historyOpenSettings => '打开设置';

  @override
  String get undoActionTypeThemeMode => '主题模式';

  @override
  String get undoActionTypeThemePalette => '主题调色板';

  @override
  String get undoActionTypeThemeAccent => '主题强调色';

  @override
  String get undoActionTypeThemeFunMode => '趣味模式';

  @override
  String get undoActionTypeLocale => '语言';

  @override
  String get undoActionTypeViewMode => '视图模式';

  @override
  String get undoActionTypeTransactionPageSize => '每页交易数';

  @override
  String get undoActionTypePrognosisHorizon => '预测时间范围';

  @override
  String get undoActionTypePrognosisInclusion => '预测包含项';

  @override
  String get undoActionTypePrognosisMarginPercent => '预测余量';

  @override
  String get undoActionTypeAccountCreate => '账户已创建';

  @override
  String get undoActionTypeAccountUpdate => '账户已更新';

  @override
  String get undoActionTypeAccountDelete => '账户已删除';

  @override
  String get undoActionTypeBudgetCreate => '预算已创建';

  @override
  String get undoActionTypeBudgetUpdate => '预算已更新';

  @override
  String get undoActionTypeBudgetDelete => '预算已删除';

  @override
  String get undoActionTypeTransactionCreate => '交易已创建';

  @override
  String get undoActionTypeTransactionUpdate => '交易已更新';

  @override
  String get undoActionTypeTransactionDelete => '交易已删除';

  @override
  String get undoActionTypeBillCreate => '订阅已创建';

  @override
  String get undoActionTypeBillUpdate => '订阅已更新';

  @override
  String get undoActionTypeBillDelete => '订阅已删除';

  @override
  String get undoActionTypeRecurrenceCreate => '周期交易已创建';

  @override
  String get undoActionTypeRecurrenceUpdate => '周期交易已更新';

  @override
  String get undoActionTypeRecurrenceDelete => '周期交易已删除';

  @override
  String get undoActionTypePiggyBankCreate => '存钱罐已创建';

  @override
  String get undoActionTypePiggyBankUpdate => '存钱罐已更新';

  @override
  String get undoActionTypePiggyBankDelete => '存钱罐已删除';

  @override
  String get undoActionTypeLiabilityCreate => '负债已创建';

  @override
  String get searchHintTitle => '输入以开始搜索';

  @override
  String get searchHintSubtitle => '按描述、账户、分类、标签、备注或金额搜索。';

  @override
  String get noSuggestions => '无匹配建议';

  @override
  String get invalidAmount => '金额必须是大于0的有效数字。';

  @override
  String get invalidForeignAmount => '外币金额必须是大于0的有效数字。';

  @override
  String get exportFireflyData => '备份 Firefly 数据';

  @override
  String get exportFireflyDataDescription =>
      '将您的 Firefly 数据快照保存为 JSON 文件：账户、包含每个拆分的交易、预算、分类、标签、账单、存钱罐、周期规则和货币。\n\n这不是完整备份。Firefly III 没有备份功能，通过其 API 通信的应用无法访问数据库或实例密钥。附件只列出名称，不包含文件内容。恢复可用的 Firefly 需要在服务器上制作的卷归档；请参阅部署指南。';

  @override
  String fireflyDataExportedTo(String path) {
    return 'Firefly 数据已导出到 $path';
  }

  @override
  String get missingInformation => '缺失信息';

  @override
  String get missingDescription => '请输入描述。';

  @override
  String get missingAmount => '请输入金额。';

  @override
  String get numberFormat => '数字格式';

  @override
  String get dateFormat => '日期格式';

  @override
  String get followsLanguage => '跟随语言';

  @override
  String get followsSystem => '跟随系统';

  @override
  String get formattingDescription => '金额和日期的书写方式，与应用所用的语言分开设置。';

  @override
  String get selectNumberFormat => '数字格式';

  @override
  String get selectDateFormat => '日期格式';

  @override
  String get recentProblems => '最近的问题';

  @override
  String get recentProblemsDescription =>
      '自应用启动以来出现的失败，最新的在最后。在您复制之前，这里的内容不会离开设备。';

  @override
  String get noRecentProblems => '自应用启动以来没有失败。';

  @override
  String get copyProblems => '复制';

  @override
  String get clearProblems => '清除';

  @override
  String problemsCopied(int count) {
    return '已复制 $count 行。';
  }

  @override
  String get missingForeignAmount => '请输入外币金额。';

  @override
  String get missingAccounts => '请同时选择来源账户和目标账户。';

  @override
  String get appUsers => '应用用户';

  @override
  String get enableAppUsers => '启用应用用户';

  @override
  String get enableAppUsersDescription =>
      '添加使用此应用并拥有账户份额的家庭成员。所有人仍共用同一份 Firefly III 数据。';

  @override
  String get createAdmin => '创建管理员账户';

  @override
  String get createAdminDescription => '第一个人将成为管理员。之后可以添加更多人。';

  @override
  String get addUser => '添加用户';

  @override
  String get editUser => '编辑用户';

  @override
  String get deleteUser => '删除用户';

  @override
  String get role => '角色';

  @override
  String get roleAdmin => '管理员';

  @override
  String get roleUser => '用户';

  @override
  String get roleViewer => '查看者';

  @override
  String get roleAdminDescription => '完全访问权限，包括 Firefly 设置和人员管理。';

  @override
  String get roleUserDescription => '可以添加和编辑财务数据。';

  @override
  String get roleViewerDescription => '仅可查看。';

  @override
  String get requireLogin => '每次启动都需要登录';

  @override
  String get requireLoginDescription =>
      '开启后，每次启动以及 15 分钟未使用后都需要密码（或生物识别）。开启前，每个人都必须已设置密码。';

  @override
  String get switchUser => '切换成员';

  @override
  String get selectUserSubtitle => '选择要使用的个人资料。设有密码的人需要先输入密码。';

  @override
  String enterPersonPassword(String name) {
    return '$name 的密码';
  }

  @override
  String get assignPerson => '关联的人';

  @override
  String get noPersonAssigned => '无';

  @override
  String get myAccount => '我的账户';

  @override
  String get changePassword => '修改密码';

  @override
  String get setPassword => '设置密码';

  @override
  String get clearPassword => '移除密码';

  @override
  String get passwordOptionalHint => '可选。留空则跳过。仅在启用密码登录时必填。';

  @override
  String get currentPassword => '当前密码';

  @override
  String get newPassword => '新密码';

  @override
  String get confirmNewPassword => '确认新密码';

  @override
  String get logout => '退出登录';

  @override
  String get login => '登录';

  @override
  String get username => '用户名';

  @override
  String get password => '密码';

  @override
  String get loginSubtitle => '登录以继续使用 FireRaccoon。';

  @override
  String get loginMissingFields => '请输入用户名和密码。';

  @override
  String get loginInvalidCredentials => '用户名或密码不正确。';

  @override
  String get signInWithPassword => '改用密码登录';

  @override
  String get backToProfiles => '返回用户列表';

  @override
  String get passwordTooWeak => '密码至少需要 10 个字符，并包含大写字母、小写字母、数字和特殊字符。';

  @override
  String get passwordRequirements => '至少 10 个字符，包含大写字母、小写字母、数字和特殊字符。';

  @override
  String passwordMissingRequirements(String requirements) {
    return '密码缺少：$requirements。';
  }

  @override
  String get passwordReqMinLength => '至少 10 个字符';

  @override
  String get passwordReqUpper => '大写字母';

  @override
  String get passwordReqLower => '小写字母';

  @override
  String get passwordReqDigit => '数字';

  @override
  String get passwordReqSpecial => '特殊字符';

  @override
  String get passwordPwned => '此密码曾出现在已知的数据泄露中，请换一个。';

  @override
  String get passwordsDoNotMatch => '两次输入的密码不一致。';

  @override
  String get usernameTaken => '该用户名已被使用。';

  @override
  String get currentPasswordIncorrect => '当前密码不正确。';

  @override
  String get userCreated => '用户已创建。';

  @override
  String get userUpdated => '用户已更新。';

  @override
  String get userDeleted => '用户已删除。';

  @override
  String get passwordChanged => '密码已更新。';

  @override
  String get passwordCleared => '密码已移除。';

  @override
  String get deleteUserConfirmTitle => '删除用户';

  @override
  String deleteUserConfirmMessage(String username) {
    return '这将移除 $username 及其账户份额。Firefly III 数据不受影响。';
  }

  @override
  String signedInAs(String username) {
    return '已登录：$username';
  }

  @override
  String get usernameRequired => '请输入用户名。';

  @override
  String get unlockWithBiometrics => '使用生物识别解锁';

  @override
  String get unlockWithBiometricsDescription => '在登录界面使用面容、指纹或设备 PIN。';

  @override
  String get biometricUnlockReason => '解锁 FireRaccoon';

  @override
  String get biometricEnableReason => '确认以启用生物识别解锁';

  @override
  String get biometricUnlockFailed => '生物识别解锁已取消或失败。';

  @override
  String get biometricTouchReader => '请触摸指纹识别器';

  @override
  String get peopleMissingPasswordsTitle => '需要密码';

  @override
  String peopleMissingPasswordsMessage(String names) {
    return '启用密码登录前，请为这些成员设置密码：$names。';
  }

  @override
  String get hasPassword => '已设置密码';

  @override
  String get noPasswordSet => '无密码';

  @override
  String get cropAvatarTitle => '调整照片';

  @override
  String get saveAvatar => '保存照片';

  @override
  String get chooseAvatar => '头像';

  @override
  String get uploadAvatar => '上传照片';

  @override
  String get avatarPresets => '浣熊预设';

  @override
  String get avatarTooSmall => '图片太小（最小 10 KB）。';

  @override
  String get avatarTooLarge => '图片太大（最大 5 MB）。';

  @override
  String get avatarInvalidFormat => '无法读取图片。请使用 JPG 或 PNG 文件。';

  @override
  String get personAppearance => '外观';

  @override
  String get personLanguage => '语言';

  @override
  String get allPeople => '所有成员';

  @override
  String get filterByPersonTooltip => '按成员筛选';

  @override
  String get peopleAndOwnership => '成员';

  @override
  String get peopleAndOwnershipSubtitle => '资料、角色、密码和账户归属';

  @override
  String get addPerson => '添加成员';

  @override
  String get editPerson => '编辑成员';

  @override
  String get deletePerson => '删除成员';

  @override
  String get cannotDeleteOnlyAdmin => '无法删除唯一的管理员。请先提升其他人。';

  @override
  String get cannotDemoteOnlyAdmin => '无法降级唯一的管理员。请先提升其他人。';

  @override
  String get personName => '成员姓名';

  @override
  String get selectOwners => '分配所有者';

  @override
  String get customSplit => '自定义比例分摊';

  @override
  String get accountAssignments => '账户分配与分摊比例';

  @override
  String get colorBadge => '颜色标记';

  @override
  String get settingsBackup => '备份与恢复';

  @override
  String get exportSettingsDisclosureTitle => '文件中包含什么？';

  @override
  String get exportSettingsDisclosure =>
      '包含：\n• 成员、其角色和账户分配\n• 账户分类、布局和偏好设置\n• 预测设置和 Firefly 网址\n\n不包含：\n• MCP 代理密钥。它们不会离开此设备，因此代理需要在其运行的地方签发密钥。\n• Firefly 数据本身：账户、交易、预算。这些保留在 Firefly III 中。\n• 自定义头像和生物识别解锁\n• Firefly API 令牌和密码哈希，除非您在下一屏设置备份口令，将它们加密封入文件';

  @override
  String get exportSettingsContinue => '导出';

  @override
  String get exportSettings => '导出设置';

  @override
  String get exportSettingsDescription =>
      '将成员及其角色、账户分配和分类、布局、偏好设置、预测设置和 Firefly 网址保存为 JSON 文件。\n\n不包含：MCP 代理密钥，它们不会离开此设备；Firefly 数据本身（账户、交易、预算），保留在 Firefly III 中；自定义头像；以及生物识别解锁。Firefly API 令牌和密码哈希仅在您设置备份口令（用于加密）时才会包含。';

  @override
  String get importSettings => '导入设置';

  @override
  String get importSettingsDescription =>
      '用之前导出的文件替换此设备上的内容：成员及其角色、账户分配和分类、布局、偏好设置、预测设置，以及文件中包含的 Firefly 连接。\n\n之后会删除所有者已不存在的 MCP 代理密钥。在设置成员之前创建的密钥属于“此设备”，因此导入成员会将其移除，使用它的代理将停止工作。\n\n不会恢复自定义头像和生物识别解锁。除非文件带有可移植的密码哈希且您输入其口令，否则密码登录保持关闭。';

  @override
  String get importConnectionTitle => '这是您的服务器吗？';

  @override
  String importConnectionMessage(String url) {
    return '此备份由旧版本创建，当时未保护所连接的地址。您的 Firefly III 令牌将发送到：\n\n$url\n\n仅当这是您的服务器时才继续。';
  }

  @override
  String get importSettingsConfirmTitle => '覆盖设置？';

  @override
  String get importSettingsConfirmMessage =>
      '此设备上将被替换：\n• 成员、其角色和账户分配\n• 账户分类\n• 布局：侧边菜单、列、视图模式、行密度\n• 主题、语言、仪表盘周期、页面大小、提前写入天数、撤销上限\n• 预测设置\n• Firefly 连接（如果文件中包含）\n\n将被删除：\n• 所有者已不存在的 MCP 代理密钥。在设置成员之前创建的密钥属于“此设备”，将被移除，使用它的代理将停止工作并需要新密钥。\n\n不会恢复：\n• 自定义头像和生物识别解锁\n• 密码登录，除非文件带有可移植的密码哈希且您输入其口令';

  @override
  String get backupPassphraseExportTitle => '保护备份';

  @override
  String get backupPassphraseExportMessage =>
      '选择一个口令，用于加密此文件中的 Firefly API 令牌和密码哈希。导入时需要相同的口令。';

  @override
  String get backupPassphraseImportTitle => '解锁备份';

  @override
  String get backupPassphraseImportMessage => '输入导出此设置文件时使用的口令。';

  @override
  String get backupPassphrase => '备份口令';

  @override
  String get backupPassphraseRequired => '请输入备份口令。';

  @override
  String get backupPassphraseShow => '显示口令';

  @override
  String get backupPassphraseHide => '隐藏口令';

  @override
  String settingsExportedTo(String path) {
    return '设置已导出到 $path';
  }

  @override
  String get settingsImported => '设置已导入。';

  @override
  String settingsImportFailed(String error) {
    return '无法导入设置：$error';
  }

  @override
  String get settingsExportSubject => 'FireRaccoon 设置';

  @override
  String get settingsExportText => 'FireRaccoon 设置备份';

  @override
  String get recordedBalance => '已记账';

  @override
  String get upcoming => '即将到来';

  @override
  String get fireflyBackups => 'Firefly 备份';

  @override
  String get fireflyBackupsHint =>
      '备份会带走 Firefly API 愿意给出的内容：账户、交易、预算、账单、存钱罐、周期规则和附件，另加 Firefly 自己的导出，那是规则与预算限额的唯一副本。它接触不到数据库和实例密钥，所以实例真的坏了仍然需要卷归档。';

  @override
  String get backupTakeNow => '创建备份';

  @override
  String backupReading(String stage) {
    return '正在读取 $stage…';
  }

  @override
  String get backupNone => '还没有备份';

  @override
  String get backupUnavailableHere => '此版本没有存放备份的地方，因此无法在这里创建。';

  @override
  String get backupKeptInBrowser => '备份保存在此浏览器中。清除网站数据会将其删除，请下载重要的备份。';

  @override
  String get backupIncomplete => '有部分缺失';

  @override
  String backupSize(int files, String kilobytes) {
    return '$files 个文件，$kilobytes kB';
  }

  @override
  String backupCountsSummary(int transactions, int accounts) {
    return '$transactions 笔交易，$accounts 个账户';
  }

  @override
  String get backupDeleteTitle => '删除这个备份？';

  @override
  String backupDeleteBody(String id) {
    return '$id 会连同其中的一切一起消失，别处没有副本。';
  }

  @override
  String get backupPrune => '删除旧备份';

  @override
  String get backupPruneTitle => '删除早于以下时间的备份';

  @override
  String backupPruneDays(int count) {
    return '$count天';
  }

  @override
  String get backupPruneYear => '1年';

  @override
  String get backupPruneCustom => '天数';

  @override
  String backupPrunePreview(int count, String kilobytes) {
    return '$count个备份，$kilobytes kB。最新的完整备份始终保留。';
  }

  @override
  String get backupPruneNothing => '除最新的完整备份外，没有这么旧的备份。';

  @override
  String backupSelected(int count) {
    return '已选择$count个';
  }

  @override
  String get backupSelectAll => '全选';

  @override
  String get backupDownloadSelected => '下载';

  @override
  String backupDeleteManyTitle(int count) {
    return '删除$count个备份？';
  }

  @override
  String backupDeleteManyBody(String kilobytes) {
    return '将删除$kilobytes kB，且别处没有副本。';
  }

  @override
  String backupsDeleted(int deleted, int failed) {
    return '已删除$deleted个，失败$failed个';
  }

  @override
  String backupTaken(String id) {
    return '已创建备份 $id';
  }

  @override
  String backupFailed(String error) {
    return '无法创建备份：$error';
  }

  @override
  String get backupSaveSnapshot => '保存快照';

  @override
  String backupSavedTo(String path) {
    return '快照已保存到 $path';
  }

  @override
  String get backupRestore => '恢复';

  @override
  String get backupRestoreTitle => '从这个备份恢复？';

  @override
  String get backupRestorePlanning => '正在计算会有哪些改动…';

  @override
  String get backupRestoreNothing => '没有需要放回的内容：账本已经与该备份一致。';

  @override
  String backupRestoreSummary(int creates, int updates, int deletes) {
    return '放回 $creates 条，覆盖 $updates 条，删除 $deletes 条。';
  }

  @override
  String get backupRestoreDeletes => '同时删除该备份之后新增的行';

  @override
  String get backupRestoreNote =>
      '放回的行会获得新的标识符，写入之前会先创建一份新备份。规则、预算限额和货币无法通过 API 写回。';

  @override
  String backupRestoreDone(int applied, int failed) {
    return '已恢复 $applied 条，$failed 条失败';
  }

  @override
  String backupRestoreFailed(String error) {
    return '无法恢复：$error';
  }

  @override
  String get backupRestoreWrongLedger => '该备份由另一个 Firefly 用户创建，无法在此恢复。';

  @override
  String backupRestoring(int done, int total) {
    return '正在恢复第 $done 条，共 $total 条';
  }

  @override
  String get backupTakeProtected => '创建受保护的备份';

  @override
  String get backupEncryptedBadge => '已用密码保护';

  @override
  String get backupPasswordNeeded => '该备份受密码保护。';

  @override
  String get backupPasswordWrong => '该密码无法打开这个备份。';

  @override
  String get backupVerify => '校验';

  @override
  String get backupVerifyIntact => '完好，且与账本一致';

  @override
  String backupVerifyDrifted(int creates, int updates, int deletes) {
    return '完好。账本已变动：缺少 $creates 条，改动 $updates 条，之后新增 $deletes 条。';
  }

  @override
  String backupVerifyBroken(int count, String first) {
    return '该备份有 $count 个问题：$first';
  }

  @override
  String get backupOpen => '打开';

  @override
  String get notConnectedTitle => '哎呀，还没有服务器';

  @override
  String get notConnectedBody =>
      'FireRaccoon 尚未连接到 Firefly III，因此没有内容可显示。连接你的服务器后，账户就会出现在这里。';

  @override
  String get notConnectedAction => '打开设置';

  @override
  String get notConnectedTitleRaccoon => '哎呀，垃圾桶是空的';

  @override
  String get notConnectedBodyRaccoon =>
      '还没有可翻找的东西。把 FireRaccoon 指向你的 Firefly III 服务器，好东西就会出现在这里。';

  @override
  String get credentialsLockedTitle => '正在等待你的钥匙串';

  @override
  String get credentialsLockedBody => '你的连接已保存，但系统钥匙串在解锁前不会交出它。解锁后再试一次。';

  @override
  String get credentialsLockedAction => '再试一次';

  @override
  String get credentialsLockedRetrying => '正在重试...';

  @override
  String get credentialsLockedTitleRaccoon => '藏宝处锁上了';

  @override
  String get credentialsLockedBodyRaccoon =>
      '这只浣熊知道东西在哪儿，可盖子打不开。解锁你的钥匙串，它会再试一次。';

  @override
  String get insecureConnectionBadge => '未加密';

  @override
  String get insecureConnectionWarning =>
      '你的令牌和所有响应都通过 http:// 明文传输。你与服务器之间网络上的任何人都能读取。除非你清楚风险，否则请使用 https://。';

  @override
  String get secureConnectionTooltip => '加密连接 (https)';

  @override
  String get cosmosSsoTitle => 'Cosmos SSO';

  @override
  String get cosmosSsoNotSignedIn => '未登录';

  @override
  String cosmosSsoSignedIn(String host) {
    return '已登录 $host';
  }

  @override
  String get cosmosSsoSignIn => '登录';

  @override
  String get cosmosSsoSignOut => '退出登录';

  @override
  String get cosmosSsoUnsupported => '此平台不支持登录 Cosmos';

  @override
  String get cosmosSsoWebNote => '你的浏览器已经携带 Cosmos 会话';

  @override
  String get cosmosSsoExplainer =>
      '当你的 Firefly III 服务器位于需要登录的 Cosmos Cloud 路由之后时登录。Firefly 本身仍使用 Firefly 令牌。';

  @override
  String get cosmosSsoCancelled => '登录在完成前被关闭';

  @override
  String get connectionFailedCosmos =>
      '该服务器位于 Cosmos Cloud 登录之后。请先登录 Cosmos，然后重新测试。';

  @override
  String get cosmosSsoSignInAction => '登录 Cosmos';

  @override
  String get mcpBasePortLabel => '起始端口';

  @override
  String mcpBasePortHelp(int count) {
    return '服务器从这里开始尝试 $count 个端口，使用第一个空闲的。如果该范围已被占用，请更改。';
  }

  @override
  String mcpBasePortInvalid(int min, int max) {
    return '请输入 $min 到 $max 之间的端口';
  }

  @override
  String get mcpBasePortReset => '恢复默认';

  @override
  String get scheduleRuleSection => '银行工作日规则';

  @override
  String get scheduleRuleEnable => '使用银行工作日规则';

  @override
  String get scheduleRuleHelp =>
      'FireRaccoon 的预测和提前写入的记录按此规则执行，而不是上面的日期编号。Firefly III 自己生成的记录仍使用那个编号，因此请让它尽量贴近规则。';

  @override
  String get scheduleAnchorKind => '落在';

  @override
  String get scheduleAnchorDayOfMonth => '每月某一天';

  @override
  String get scheduleAnchorWeekday => '每月某个星期几';

  @override
  String get scheduleAnchorDay => '每月日期';

  @override
  String get scheduleAnchorDayHelp => '31 表示当月最后一天，较短的月份会往前顺延。';

  @override
  String get scheduleAnchorWhich => '第几个';

  @override
  String get scheduleNthFirst => '第一个';

  @override
  String get scheduleNthSecond => '第二个';

  @override
  String get scheduleNthThird => '第三个';

  @override
  String get scheduleNthFourth => '第四个';

  @override
  String get scheduleNthFifth => '第五个';

  @override
  String get scheduleNthLast => '最后一个';

  @override
  String scheduleNthFromLast(int count) {
    return '倒数第 $count 个';
  }

  @override
  String get scheduleAnchorWeekdayName => '星期几';

  @override
  String get scheduleAdjustment => '然后移动到';

  @override
  String get scheduleAdjustNone => '保持原处';

  @override
  String get scheduleAdjustPreviousBanking => '前一个银行工作日';

  @override
  String get scheduleAdjustNextBanking => '后一个银行工作日';

  @override
  String get scheduleCalendar => '银行日历';

  @override
  String get scheduleCalendarWeekend => '仅周末';

  @override
  String get scheduleCalendarSweden => '瑞典';

  @override
  String get scheduleCalendarHelp => '哪些日子算作停业。瑞典把仲夏前夜、平安夜和除夕与公共假日一同计入。';

  @override
  String scheduleRuleNextDates(String dates) {
    return '接下来：$dates';
  }

  @override
  String get scheduleRuleNoDates => '此规则不会产生任何日期。';

  @override
  String get navStats => '统计';

  @override
  String get navStatsRaccoon => '战利品报告';

  @override
  String get statsTitle => '统计';

  @override
  String get statsTitleRaccoon => '战利品报告';

  @override
  String get filterTag => '标签';

  @override
  String get noTagsFound => '未找到标签。';

  @override
  String get filterBudget => '预算';

  @override
  String get noBudgetsFound => '未找到预算。';

  @override
  String get noCategoriesFound => '未找到类别。';

  @override
  String get filterWords => '关键词';

  @override
  String get filterWordsHint => '必须包含每个词';

  @override
  String get applyFilter => '应用';

  @override
  String get netFlow => '净额';

  @override
  String get prognosisLeaveOut => '排除';

  @override
  String get prognosisLeaveOutHelp => '属于这些类别或标签、或包含所有这些词的资金流不计入预测。';

  @override
  String filterSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get statsByCategory => '按类别';

  @override
  String get statsOverTime => '随时间';

  @override
  String get statsIntervalAuto => '自动';

  @override
  String get statsIntervalDay => '按天';

  @override
  String get statsIntervalWeek => '按周';

  @override
  String get statsIntervalMonth => '按月';

  @override
  String get statsIntervalQuarter => '按季度';

  @override
  String get statsIntervalYear => '按年';

  @override
  String get statsChartBars => '柱状图';

  @override
  String get statsChartLine => '折线图';

  @override
  String get statsTableTotal => '合计';

  @override
  String get statsTablePeriod => '期间';

  @override
  String statsQuarterLabel(int quarter, int year) {
    return '$year 年第 $quarter 季度';
  }

  @override
  String statsWeekOf(String date) {
    return '$date 当周';
  }

  @override
  String get statsByTag => '按标签';

  @override
  String get statsByBudget => '按预算';

  @override
  String get statsByAccount => '按账户';

  @override
  String get statsByPayee => '按收款方';

  @override
  String get statsStackedByCategory => '按类别堆叠';

  @override
  String get statsStackedByTag => '按标签堆叠';

  @override
  String get statsStackedByBudget => '按预算堆叠';

  @override
  String get statsChartDonut => '环形图';

  @override
  String get statsOtherSplit => '其他';

  @override
  String statsStackOrder(String types) {
    return '柱形从左到右：$types';
  }

  @override
  String get statsLevelTypes => '类型';

  @override
  String get statsLevelTypesHint => '支出、收入和转账的总额';

  @override
  String get statsLevelGroups => '明细';

  @override
  String get statsLevelGroupsHint => '每种类型的构成：类别、标签等';

  @override
  String get statsSeparated => '分开';

  @override
  String get statsMerged => '合并';

  @override
  String get sidebarMoveUp => '上移';

  @override
  String get sidebarMoveDown => '下移';

  @override
  String get sidebarHide => '隐藏';

  @override
  String get sidebarCustomize => '自定义侧边栏';

  @override
  String sidebarHidden(String name) {
    return '已隐藏$name';
  }

  @override
  String sidebarFoldSection(String name) {
    return '折叠$name';
  }

  @override
  String sidebarUnfoldSection(String name) {
    return '展开$name';
  }

  @override
  String get mainAccounts => '主账户';

  @override
  String get mainAccountsSubtitle => '概览、预测和统计默认使用的账户';

  @override
  String get mainAccountsDefaultHint => '尚未选择，因此使用默认账户';

  @override
  String mainAccountsCombined(int count) {
    return '主账户（$count个）';
  }

  @override
  String get mainAccountsNoneToPick => '暂无您可查看的资产账户';

  @override
  String get mainAccountsOtherPersonHint => '只有当前登录的人或管理员可以更改这些设置';

  @override
  String get debtFreeTitle => '所有债务的还清日期';

  @override
  String get debtFreeBudgetLabel => '每月还债预算';

  @override
  String debtFreeBudgetHint(String amount) {
    return '建议每月 $amount：最近 3 个月的常规还款额';
  }

  @override
  String get debtFreeBudgetReset => '使用建议值';

  @override
  String get debtFreeAvalanche => '利率最高优先';

  @override
  String get debtFreeSnowball => '余额最少优先';

  @override
  String get debtFreeAvalancheShort => '利率优先';

  @override
  String get debtFreeSnowballShort => '余额优先';

  @override
  String get debtFreeRecommended => '推荐';

  @override
  String get debtFreeBy => '还清时间';

  @override
  String get debtFreeInterest => '利息合计';

  @override
  String get debtFreeDebtsTitle => '债务';

  @override
  String get debtFreeAddRate => '添加利率';

  @override
  String get debtFreeInterestUnknown => '未知';

  @override
  String debtFreeNeedsRate(String debts) {
    return '请为$debts添加利率，以获得准确的日期和利息总额。';
  }

  @override
  String get debtFreeBelowMinimums => '此预算无法覆盖所有最低还款额，因此债务永远无法还清。';

  @override
  String liabilityFixedRateEnds(String date) {
    return '固定利率于$date结束';
  }

  @override
  String liabilityFixedRatePayment(
    String now,
    String rate,
    String after,
    String change,
  ) {
    return '目前每月$now。之后按$rate计算:每月$after($change)。';
  }

  @override
  String get liabilityFixedRateEndsLabel => '固定利率结束日';

  @override
  String get liabilityFixedRateAfterLabel => '之后的利率(%)';

  @override
  String get liabilityFixedRateNotSet => '未设置';

  @override
  String get liabilityFixedRateClear => '清除';

  @override
  String cardPaymentExpected(String amount, String date, String account) {
    return '$date从$account预计付款$amount';
  }

  @override
  String cardPaymentNothingYet(String account) {
    return '暂时无需从$account付款';
  }

  @override
  String get cardPaymentChoose => '选择为此卡付款的账户';

  @override
  String get cardPaymentChange => '更改';

  @override
  String get cardPaymentCount => '计入预测';

  @override
  String get cardPaymentPickTitle => '此卡的付款账户';

  @override
  String get cardPaymentMonthEnd => '未设置还款日，因此按月末计算';

  @override
  String cardPaymentUpcomingRow(String card) {
    return '预计向$card付款';
  }

  @override
  String get cardPaymentExpectedTag => '预计';

  @override
  String get cardPaymentExpectedNotCounted => '预计，未计入';

  @override
  String get recurrenceEndsOn => '结束于';

  @override
  String get aheadIncomeEndsMarker => '结束';

  @override
  String aheadIncomeEndsLine(String name, String date) {
    return '$name将于$date结束。';
  }

  @override
  String aheadIncomeEndsRunwayLine(String name, String date, String months) {
    return '$name将于$date结束。此后，按您通常的支出，储蓄可支撑$months个月。';
  }

  @override
  String get periodLengthPayCycle => '工资周期';

  @override
  String get paydayDay => '发薪日';

  @override
  String get paydayDayDescription =>
      '工资到账的日期。工资周期从发薪日开始，到下一个发薪日的前一天结束。发薪日若在周末，则周期从前一个周五开始。';

  @override
  String get jarGoalOnTrack => '进度正常';

  @override
  String get jarGoalBehind => '落后';

  @override
  String get jarGoalAhead => '领先';

  @override
  String get jarGoalPassed => '目标日期已过';

  @override
  String jarNeededPerMonth(String amount) {
    return '每月所需：$amount';
  }

  @override
  String jarPutInPerMonth(String amount) {
    return '每月存入：$amount';
  }

  @override
  String jarReachingAtPace(String month) {
    return '按此速度达成：$month';
  }

  @override
  String get fireTitle => 'FIRE 目标';

  @override
  String get fireHint => '靠投资收益生活所需的资产，依据最近 12 个完整月份的支出计算。';

  @override
  String get fireNumberLabel => '你的 FIRE 目标';

  @override
  String fireProgress(String percent) {
    return '已完成 $percent%';
  }

  @override
  String fireAssetsLine(String amount) {
    return '已投资和储蓄 $amount';
  }

  @override
  String get fireAssetsNote => '计入所有资产账户。账户没有按此分类，因此住房和养老金也包含在内。';

  @override
  String get fireNoSpending => '最近 12 个月没有支出记录，无法算出目标。';

  @override
  String fireYearsLine(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '还需约 $years 年',
    );
    return '$_temp0';
  }

  @override
  String get fireYearsReached => '你已达成';

  @override
  String get fireYearsOver => '按目前储蓄需要超过 60 年';

  @override
  String get fireYearsNever => '按目前储蓄无法达成';

  @override
  String fireYearsBasis(String rate) {
    return '按最近 12 个月的储蓄和 $rate% 的实际回报计算';
  }

  @override
  String get fireSavingsRateTitle => '储蓄率';

  @override
  String fireSavingsRateNow(String percent) {
    return '上月 $percent%';
  }

  @override
  String get fireSavingsRateNone => '上月没有收入';

  @override
  String get fireSavingsRateHint => '每月留存收入的比例，不含转账。';

  @override
  String get fireWithdrawalRateLabel => '提取率';

  @override
  String get fireRealReturnLabel => '实际回报';

  @override
  String get scenarioTabScenarios => '情景';

  @override
  String get scenarioTitle => '长期情景';

  @override
  String get scenarioHint => '在今天的基线上叠加变化，比较最多四条路径，时间从一年到十年。';

  @override
  String get scenarioYears => '展望年数';

  @override
  String scenarioYearsValue(int count) {
    return '$count年';
  }

  @override
  String get scenarioAdd => '添加情景';

  @override
  String get scenarioEmpty => '保存两到四个情景即可在此比较。每个情景都是在今天基线上的一组变化。';

  @override
  String get scenarioBaseline => '今天的基线';

  @override
  String get scenarioFull => '最多四个情景。删除一个后才能再添加。';

  @override
  String get scenarioNewTitle => '新情景';

  @override
  String get scenarioEditTitle => '编辑情景';

  @override
  String get scenarioChangesTitle => '变化';

  @override
  String get scenarioNoChanges => '还没有变化。目前与今天的基线相同。';

  @override
  String get scenarioAddChange => '添加变化';

  @override
  String get scenarioChangeTitle => '新变化';

  @override
  String get scenarioChangeKind => '类型';

  @override
  String get changeIncome => '收入变化';

  @override
  String get changeSpending => '支出变化';

  @override
  String get changeOneOff => '一次性金额';

  @override
  String get changeNewLoan => '新贷款';

  @override
  String get changeLoanRate => '贷款利率变化';

  @override
  String get changeMonthlyAmount => '每月金额';

  @override
  String get changeFromDate => '起始';

  @override
  String get changeStartDate => '开始日期';

  @override
  String get changeDate => '日期';

  @override
  String get changeMonths => '月数（留空则持续到最后）';

  @override
  String get changeIncomeHint => '减少请填负数，例如休假期间的薪资下降。';

  @override
  String get changeSpendingHint => '每月额外支出，请填正数。';

  @override
  String get changeOneOffHint => '支出请填负数，例如首付。';

  @override
  String get changePrincipal => '借款金额';

  @override
  String get changeRate => '年利率（%）';

  @override
  String get changeTerm => '期限（月）';

  @override
  String get changeLoan => '贷款';

  @override
  String get changeNewRate => '新年利率（%）';

  @override
  String get changeNoLoans => '没有可调整利率的欠款贷款。';

  @override
  String changeRecurringDetail(String amount, String from) {
    return '每月$amount，从$from起';
  }

  @override
  String changeRecurringDetailFor(String amount, String from, String months) {
    return '每月$amount，从$from起，持续$months个月';
  }

  @override
  String changeOneOffDetail(String amount, String date) {
    return '$date，$amount';
  }

  @override
  String changeNewLoanDetail(
    String amount,
    String rate,
    String months,
    String start,
  ) {
    return '$start起，$amount，年利率$rate%，$months个月还清';
  }

  @override
  String changeLoanRateDetail(String account, String rate, String from) {
    return '$account，从$from起改为年利率$rate%';
  }

  @override
  String get scenarioChartTitle => '各情景的净资产';

  @override
  String get scenarioColScenario => '情景';

  @override
  String get scenarioColEnd => '期末净资产';

  @override
  String get scenarioColLowest => '主要账户最低余额';

  @override
  String get scenarioColBelow => '低于缓冲的月数';

  @override
  String get scenarioCushionMissing => '在 Ahead 中设置缓冲，即可统计低于缓冲的月数。';

  @override
  String scenarioRowChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count项变化',
      zero: '无变化',
    );
    return '$_temp0';
  }

  @override
  String get scenarioNeedTwo => '再添加一个情景即可比较。';

  @override
  String get accessNow => '立即';

  @override
  String get accessWithinDays => '数日内';

  @override
  String get accessLocked => '锁定';

  @override
  String get accessNowHint => '活期、储蓄和现金';

  @override
  String get accessWithinDaysHint => '基金和投资';

  @override
  String get accessLockedHint => '养老金和房产';

  @override
  String get accessSpeedTitle => '资金多快可以动用';

  @override
  String get accessSpeedField => '动用速度';

  @override
  String get accessSpeedAuto => '自动';

  @override
  String get emergencyFundTitle => '应急资金';

  @override
  String emergencyFundProgress(String months, int target) {
    return '目标$target个月，已有$months个月';
  }

  @override
  String emergencyFundSaveAside(String amount, int target, String month) {
    return '每月存入$amount，可在$month前达到$target个月';
  }

  @override
  String emergencyFundReached(int target) {
    return '可覆盖$target个月的必要支出。';
  }

  @override
  String get emergencyFundSetUp => '在设置中标记必要类别，即可看到现有资金能支撑几个月。';

  @override
  String get emergencySettingsSubtitle => '必要类别和目标月数';

  @override
  String emergencyTargetMonths(int count) {
    return '目标：$count个月';
  }

  @override
  String get emergencyNoCategories => '暂无类别';

  @override
  String get emergencyEssentialCategory => '应急资金的必要类别';

  @override
  String get emergencyEssentialCategoryHint => '计入每月必要支出';

  @override
  String get navWealth => '财富';

  @override
  String get navWealthRaccoon => '宝藏清点';

  @override
  String get wealthChartTitle => '净资产变化';

  @override
  String get wealthMoveTitle => '是什么改变了你的净资产';

  @override
  String get wealthMoveIntro => '每个月的变化，分为支出后从收入中留下的钱和投资的价格变动。选择一个月份查看其数字。';

  @override
  String wealthChangeOverPeriod(String amount) {
    return '期间内 $amount';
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
    return '$month：净资产 $change，从 $start 到 $end。收入结余：$saved。市场：$market。';
  }

  @override
  String get wealthLegendCash => '现金';

  @override
  String get wealthLegendInvestments => '投资';

  @override
  String get wealthLegendHome => '住房';

  @override
  String get wealthLegendPension => '养老金';

  @override
  String get wealthLegendDebts => '债务';

  @override
  String get wealthMoveKept => '收入结余';

  @override
  String get wealthMoveMarket => '市场';

  @override
  String get wealthNoHistory => '这一时期的余额历史还不够。';

  @override
  String get wealthNoMonthMove => '需要前一个月的数据才能拆分变化。';

  @override
  String get investmentValues => '投资价值';

  @override
  String investmentPaidIn(String amount) {
    return '已投入 $amount';
  }

  @override
  String get investmentHoldingColumn => '持仓';

  @override
  String get investmentValueColumn => '价值';

  @override
  String get investmentReturnColumn => '相对投入';

  @override
  String get investmentImportAvanza => '导入 Avanza 导出文件';

  @override
  String get investmentUpdateValue => '更新价值';

  @override
  String get investmentImportTitle => '导入持仓';

  @override
  String investmentImportMessage(String count, String value, String delta) {
    return '$count 项持仓，价值 $value。将记录 $delta 的变动，使余额与之相符。';
  }

  @override
  String get investmentPostChange => '记录变动';

  @override
  String investmentImportFailed(String reason) {
    return '此文件不是 Avanza 持仓导出文件：$reason';
  }

  @override
  String get investmentNoHoldings => '尚未导入持仓。请导入 Avanza 导出文件或更新价值。';

  @override
  String get investmentValueUpdated => '价值已更新';

  @override
  String get investmentAlreadyAtValue => '账户已是该价值';

  @override
  String get investmentNewValue => '新价值';

  @override
  String get homeEquity => '房产净值';

  @override
  String get homeTrack => '作为房产跟踪';

  @override
  String get homeStopTracking => '停止跟踪';

  @override
  String get homeSettings => '房产设置';

  @override
  String get homeMortgage => '房贷';

  @override
  String get homeNoMortgage => '未关联房贷';

  @override
  String get homeAssociationDebt => '业主协会债务份额';

  @override
  String homeEquityAmount(String amount) {
    return '净值 $amount';
  }

  @override
  String get homeLoanPart => '贷款';

  @override
  String get homeAssociationPart => '协会';

  @override
  String get homeYourPart => '您的份额';

  @override
  String get currencyEffectTitle => '汇率影响';

  @override
  String currencyEffectSpent(String amount) {
    return '支出 $amount';
  }

  @override
  String currencyEffectReceived(String amount) {
    return '收入 $amount';
  }

  @override
  String currencyEffectRate(String amount) {
    return '汇率 $amount';
  }

  @override
  String currencyEffectFell(String currency, String percent, String primary) {
    return '本期$currency对$primary下跌了$percent%。';
  }

  @override
  String currencyEffectRose(String currency, String percent, String primary) {
    return '本期$currency对$primary上涨了$percent%。';
  }

  @override
  String currencyEffectSteady(String currency, String primary) {
    return '本期$currency对$primary基本持平。';
  }

  @override
  String get currencyEffectUnavailable => '本期没有汇率数据，因此隐藏汇率影响。';

  @override
  String get navReview => '回顾';

  @override
  String get reviewBankTitle => '账户与银行一致';

  @override
  String get reviewBankClear => '所有账户一致';

  @override
  String reviewBankPending(int count) {
    return '还有 $count 个待核对';
  }

  @override
  String reviewBankAttention(int count) {
    return '$count 个与银行不符';
  }

  @override
  String get reviewUncategorisedTitle => '没有分类的交易';

  @override
  String get reviewUncategorisedClear => '所有交易都有分类';

  @override
  String reviewUncategorisedCount(int count) {
    return '$count 个待分类';
  }

  @override
  String get reviewShowTransactions => '查看交易';

  @override
  String get reviewUnusualTitle => '异常支出';

  @override
  String get reviewUnusualClear => '没有异常';

  @override
  String reviewUnusualCount(int count) {
    return '$count 笔远高于平时';
  }

  @override
  String reviewUnusualLine(String amount, String payee, String usual) {
    return '$payee花了$amount，通常为$usual';
  }

  @override
  String get reviewBudgetsTitle => '预算的结果';

  @override
  String reviewBudgetsSummary(int onTrack, int counted) {
    return '$counted 个中有 $onTrack 个在轨道内';
  }

  @override
  String get reviewBudgetsNone => '没有设置上限的预算';

  @override
  String get reviewLoading => '正在加载…';

  @override
  String get reviewNetWorthTitle => '净资产';

  @override
  String reviewNetWorthChange(String change) {
    return '本月变化 $change';
  }

  @override
  String get reviewCloseMonth => '结算本月';

  @override
  String reviewClosedOn(String month, String date) {
    return '$month已于$date结算';
  }

  @override
  String get reviewReopen => '重新打开';

  @override
  String get reviewRecapTitle => '与平时相比';

  @override
  String get recapShowAll => '显示全部';

  @override
  String get recapShowFewer => '收起';

  @override
  String get moreStatusReview => '核对本月';

  @override
  String recapKept(String month, String amount) {
    return '$month已结束。你存下了$amount。';
  }

  @override
  String recapKeptBest(String month, String amount, String since) {
    return '$month已结束。你存下了$amount，是$since以来最好的一个月！';
  }

  @override
  String recapSpentMore(String month, String amount) {
    return '$month已结束。你的支出比收入多了$amount。';
  }

  @override
  String get recapAboutUsual => '与平时相当';

  @override
  String get recapBestThisYear => '今年最高';

  @override
  String get recapNewThisMonth => '本月新出现';

  @override
  String recapMoreThanUsual(int percent) {
    return '比平时多$percent%';
  }

  @override
  String recapLessThanUsual(int percent) {
    return '比平时少$percent%';
  }

  @override
  String get recapEarlierMonth => '上一个月';

  @override
  String get recapLaterMonth => '下一个月';

  @override
  String get recapSwipeHint => '左右滑动查看之前的月份';

  @override
  String ruleSuggestionPrompt(String payee, String category) {
    return '你已两次把 $payee 归入 $category。每次都这样做吗？';
  }

  @override
  String get ruleSuggestionMake => '设为规则';

  @override
  String get ruleSuggestionNotNow => '暂不';

  @override
  String get ruleSuggestionStemLabel => '名称包含';

  @override
  String ruleSuggestionCreated(String payee, String category) {
    return '规则已创建：$payee 今后将归入 $category。';
  }

  @override
  String ruleSuggestionFailed(String error) {
    return '无法创建规则：$error';
  }

  @override
  String get householdSplitTitle => '家庭分摊';

  @override
  String get householdSplitSubtitle => '共同支出、谁付款以及尚欠金额';

  @override
  String get householdSplitSettings => '分摊设置';

  @override
  String get householdSplitTagLabel => '共享标签';

  @override
  String householdSplitRatioLabel(String name) {
    return '$name的份额';
  }

  @override
  String get householdSplitRatioHint => '相对权重：60 和 40 即按 60/40 分摊。';

  @override
  String get householdSplitMonthPrevious => '上个月';

  @override
  String get householdSplitMonthNext => '下个月';

  @override
  String householdSplitTotals(String paid, String share) {
    return '已付 $paid · 应付 $share';
  }

  @override
  String get householdSplitEmptyMonth => '本月没有共享支出。';

  @override
  String householdSplitPaidBy(String name) {
    return '由$name支付';
  }

  @override
  String get householdSplitNoPayer => '无付款人：该账户没有所有者';

  @override
  String householdSplitOwesYou(String name, String amount) {
    return '$name欠你 $amount';
  }

  @override
  String householdSplitYouOwe(String name, String amount) {
    return '你欠$name $amount';
  }

  @override
  String get householdSplitSettled => '已结清，没有欠款。';

  @override
  String get householdSplitSettleUp => '结算';

  @override
  String householdSplitSettleConfirmTitle(String name) {
    return '与$name结算？';
  }

  @override
  String householdSplitSettleConfirmBody(
    String amount,
    String from,
    String to,
  ) {
    return '将$amount从$from转到$to，标记为 settlement。';
  }

  @override
  String householdSplitSettledSnack(String amount) {
    return '已结算 $amount。';
  }

  @override
  String get householdSplitNoSettleAccount => '双方都没有可用于结算的资产账户。';

  @override
  String get householdSplitSettleFailed => '无法记录结算。';

  @override
  String get householdSplitNeedsTwo => '添加第二个人即可分摊费用。';

  @override
  String get importStatement => '导入对账单';

  @override
  String get importStatementChooseFile => '选择银行导出文件';

  @override
  String get importStatementAccount => '账户';

  @override
  String get importStatementNotRecognised =>
      'FireRaccoon 无法识别此文件。支持 Handelsbanken、Revolut、Bank Norwegian 和 Avanza 的导出文件。';

  @override
  String get importStatementAlreadyInFirefly => 'Firefly 中已有';

  @override
  String get importStatementNew => '新增';

  @override
  String importStatementLikePayee(String payee) {
    return '与 $payee 相似';
  }

  @override
  String get importStatementNoSuggestion => '没有相似的付款，使用银行的文字。';

  @override
  String importStatementCounts(int existing, int fresh) {
    return '$existing 笔已在 Firefly 中，$fresh 笔新增';
  }

  @override
  String importStatementSkipped(int count) {
    return '已略过 $count 行：待处理、其他币种或无法读取';
  }

  @override
  String importStatementAddNew(int count) {
    return '添加 $count 笔';
  }

  @override
  String importStatementAdded(int count) {
    return '已添加 $count 笔交易。';
  }

  @override
  String importStatementStopped(int added, String error) {
    return '在 $added 笔之后停止：$error';
  }

  @override
  String get importStatementNothingNew => '此对账单的每一行都已在 Firefly 中。';

  @override
  String get accountDetails => '账户详情';

  @override
  String get categoriesTagsTitle => '分类和标签';

  @override
  String get categoriesTagsSubtitle => '按类别和自定义标签整理你的支出。';

  @override
  String get categoriesTabLabel => '类别';

  @override
  String get sideMenuAddContainer => '新建容器';

  @override
  String get sideMenuEditContainer => '编辑容器';

  @override
  String get sideMenuContainerName => '容器名称';

  @override
  String get sideMenuContainerNameHint => '例如：报表、个人、工具';

  @override
  String get sideMenuContainerIcon => '容器图标';

  @override
  String get sideMenuCollapsibleContainer => '可折叠容器';

  @override
  String get sideMenuCollapsibleHelp => '通过箭头图标折叠和展开项目';

  @override
  String get sideMenuReset => '重置';

  @override
  String get sideMenuResetTitle => '重置侧边菜单布局';

  @override
  String get sideMenuResetMessage => '确定要将侧边菜单布局恢复为默认设置吗？';

  @override
  String get sideMenuLayoutTitle => '侧边菜单布局';

  @override
  String get sideMenuLayoutSubtitle => '长按或拖动菜单项，直接将其移入或移出容器以重新排列';

  @override
  String get sideMenuAddContainerAction => '添加容器';

  @override
  String get sideMenuDeleteContainer => '删除容器';

  @override
  String get sideMenuMoveOutOfContainer => '移出容器';

  @override
  String get sideMenuMoveIntoContainer => '移入容器';

  @override
  String get sideMenuBadgeCollapsible => '可折叠';

  @override
  String get sideMenuBadgeStatic => '固定分组';

  @override
  String get sideMenuIconFolder => '文件夹';

  @override
  String get sideMenuIconDashboard => '仪表盘';

  @override
  String get sideMenuIconWallet => '钱包';

  @override
  String get sideMenuIconScale => '天平';

  @override
  String get sideMenuIconArrows => '箭头';

  @override
  String get sideMenuIconTarget => '目标';

  @override
  String get sideMenuIconPiggyBank => '存钱罐';

  @override
  String get sideMenuIconRepeat => '重复';

  @override
  String get sideMenuIconPieChart => '饼图';

  @override
  String get sideMenuIconIncome => '收入';

  @override
  String get sideMenuIconStore => '商店';

  @override
  String get sideMenuIconSparkles => '闪光';

  @override
  String get sideMenuIconHistory => '历史';

  @override
  String get sideMenuIconLayers => '图层';

  @override
  String get sideMenuIconList => '列表';

  @override
  String get sideMenuIconBookmark => '书签';

  @override
  String get sideMenuIconStar => '星标';

  @override
  String get sideMenuIconBox => '盒子';

  @override
  String get sideMenuIconBriefcase => '公文包';

  @override
  String get sideMenuIconBank => '银行';

  @override
  String get sideMenuIconCoins => '硬币';

  @override
  String get sideMenuIconGrid => '网格';

  @override
  String get undoTitleLiabilityDeleted => '负债已删除';

  @override
  String get navPayeesSubtitle => '您的钱流向的商店、个人和公司';

  @override
  String get newPayeeLabel => '新建收款方';

  @override
  String get deleteCategoryTitle => '删除类别';

  @override
  String deleteCategoryMessage(String name) {
    return '确定要删除类别“$name”吗？它将从所有交易中移除。';
  }

  @override
  String get deleteTagTitle => '删除标签';

  @override
  String deleteTagMessage(String name) {
    return '确定要删除标签“$name”吗？它将从所有交易中移除。';
  }

  @override
  String failedToDeleteCategory(String error) {
    return '删除类别失败：$error';
  }

  @override
  String failedToDeleteTag(String error) {
    return '删除标签失败：$error';
  }

  @override
  String get categoryNameLabel => '类别名称';

  @override
  String get tagNameLabel => '标签名称';

  @override
  String get payeeNameLabel => '收款方/目标名称';

  @override
  String get notesOptional => '备注（可选）';

  @override
  String get descriptionOptional => '描述（可选）';

  @override
  String get accountTypeLabel => '账户类型';

  @override
  String get accountTypeAsset => '资产账户';

  @override
  String get accountTypeExpense => '支出账户';

  @override
  String get accountTypeRevenue => '收入账户';

  @override
  String get accountTypeLiability => '负债账户';

  @override
  String get currencyLabel => '货币';

  @override
  String get fireflyAssetRoleLabel => 'Firefly 资产角色';

  @override
  String get liabilitySubtypeLabel => '负债子类型';

  @override
  String get creditCardSubtype => '信用卡';

  @override
  String get directionLabel => '方向';

  @override
  String get directionOwe => '我欠款（贷方）';

  @override
  String get directionOwed => '欠我的钱（借方）';

  @override
  String get customClassificationLabel => '自定义分类';

  @override
  String get customClassificationHelp => '决定此账户显示在哪个分区';

  @override
  String get savingsAccountsGroup => '储蓄账户';

  @override
  String get creditCardsGroup => '信用卡';

  @override
  String get investmentAccountsGroup => '投资账户';

  @override
  String get loansLiabilitiesGroup => '贷款（负债）';

  @override
  String get openingBalanceLabel => '期初余额';

  @override
  String get virtualBalanceLabel => '虚拟余额';

  @override
  String get virtualBalanceHelp => '计算中使用的自定义余额';

  @override
  String get accountNumberField => '账号';

  @override
  String get activeAccountTitle => '活跃账户';

  @override
  String get includeInNetWorthTitle => '计入净资产';

  @override
  String get interestRateLabel => '利率（%）';

  @override
  String get interestPeriodLabel => '计息周期';

  @override
  String get accountOwnerLabel => '账户所有者';

  @override
  String get inactiveAccountsHelp => '停用的账户会在默认视图中隐藏';

  @override
  String get netWorthHelp => '将此账户计入总净资产';

  @override
  String get bulkLinkConfirmTitle => '确认批量关联与分配';

  @override
  String bulkLinkConfirmBody(
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  ) {
    return '即将把$targetType“$target”分配给与$sourceType“$source”匹配的 $txCount 笔交易。';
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
    return '即将把$targetType“$target”分配给与$sourceType“$source”匹配的 $txCount 笔交易和 $recCount 笔定期交易。';
  }

  @override
  String get bulkLinkApplyAction => '应用批量关联';

  @override
  String bulkLinkSuccess(int txCount) {
    return '已成功关联并更新 $txCount 笔交易！';
  }

  @override
  String bulkLinkSuccessRecurring(int recCount, int txCount) {
    return '已成功关联并更新 $txCount 笔交易和 $recCount 笔定期交易！';
  }

  @override
  String get targetAttributeToAssign => '要分配的目标属性';

  @override
  String get linkApplyAction => '应用关联';

  @override
  String get linkApplyingAction => '应用中...';

  @override
  String linkSelectTarget(String type) {
    return '选择目标$type';
  }

  @override
  String get linkChooseCategory => '选择类别...';

  @override
  String get linkChooseTag => '选择标签...';

  @override
  String get linkChooseBudget => '选择预算...';

  @override
  String failedToLoadCategories(String error) {
    return '加载类别失败：$error';
  }

  @override
  String failedToLoadTags(String error) {
    return '加载标签失败：$error';
  }

  @override
  String failedToLoadBudgets(String error) {
    return '加载预算失败：$error';
  }

  @override
  String get linkNotSelected => '未选择';

  @override
  String get linkTargetToAssign => '要分配的目标：';

  @override
  String get linkImpactSummary => '影响摘要';

  @override
  String get linkMatchingTransactions => '匹配的交易：';

  @override
  String get linkMatchingRecurring => '匹配的定期交易：';

  @override
  String get linkRecurringDisabled => '0（已禁用）';

  @override
  String get linkApplyToRecurring => '应用于定期交易和订阅';

  @override
  String linkEntityTitle(String name, String type) {
    return '关联$type：“$name”';
  }

  @override
  String get linkAutoAssignTooltip => '关联 / 自动分配...';

  @override
  String get personNameHint => '例如：Alex、Sam、Leo';

  @override
  String customSplitTitle(String name) {
    return '自定义分摊：$name';
  }

  @override
  String get resetEqualSplit => '重置为均分';

  @override
  String get saveSplit => '保存分摊';

  @override
  String filterChipAccountPayee(String value) {
    return '账户/收款方：$value';
  }

  @override
  String filterChipSearch(String query) {
    return '搜索：“$query”';
  }

  @override
  String filterChipType(String type) {
    return '类型：$type';
  }

  @override
  String get chartMarkerEndOfMonth => '月末';

  @override
  String get chartMarkerEndOfNextMonth => '次月末';

  @override
  String get chartMarkerEnd => '结束';

  @override
  String get searchHintAccounts => '按账户名称、类型、角色、IBAN 或账号搜索。';

  @override
  String get searchHintTransactions => '按描述、账户、类别、标签或备注搜索。';

  @override
  String get fileTypeBankExport => '银行导出文件';

  @override
  String get fileTypeImages => '图片';

  @override
  String historyDetailSubscriptionDeleted(String name) {
    return '已删除订阅“$name”';
  }

  @override
  String historyDetailSubscriptionCreated(String name) {
    return '已创建订阅“$name”';
  }

  @override
  String historyDetailSubscriptionUpdated(String name) {
    return '已更新订阅“$name”';
  }

  @override
  String historyDetailRecurrenceDeleted(String name) {
    return '已删除定期交易“$name”';
  }

  @override
  String historyDetailRecurrenceCreated(String name) {
    return '已创建定期交易“$name”';
  }

  @override
  String historyDetailRecurrenceUpdated(String name) {
    return '已更新定期交易“$name”';
  }

  @override
  String historyDetailAccountDeleted(String name) {
    return '已删除账户“$name”';
  }

  @override
  String historyDetailAccountCreated(String name) {
    return '已创建账户“$name”';
  }

  @override
  String historyDetailAccountRenamed(String from, String to) {
    return '账户名称：$from -> $to';
  }

  @override
  String historyDetailBudgetDeleted(String name) {
    return '已删除预算“$name”';
  }

  @override
  String historyDetailBudgetCreated(String name) {
    return '已创建预算“$name”';
  }

  @override
  String historyDetailBudgetUpdated(String name) {
    return '已更新预算“$name”';
  }

  @override
  String historyDetailLiabilityDeleted(String name) {
    return '已删除负债“$name”';
  }

  @override
  String historyDetailLiabilityCreated(String name) {
    return '已创建负债“$name”';
  }

  @override
  String historyDetailPiggyBankCreated(String name) {
    return '已创建存钱罐“$name”';
  }

  @override
  String historyDetailPiggyBankUpdated(String name) {
    return '已更新存钱罐“$name”';
  }

  @override
  String historyDetailPiggyBankDeleted(String name) {
    return '已删除存钱罐“$name”';
  }

  @override
  String historyDetailTransactionCreated(String description) {
    return '已创建交易“$description”';
  }

  @override
  String historyDetailTransactionUpdated(String description) {
    return '已更新交易“$description”';
  }

  @override
  String historyDetailTransactionDeleted(String description) {
    return '已删除交易“$description”';
  }

  @override
  String historyDetailReconciled(String description) {
    return '已核对“$description”';
  }

  @override
  String historyDetailUnreconciled(String description) {
    return '已取消核对“$description”';
  }

  @override
  String historyDetailProjectionMargin(String from, String to) {
    return '预测余量：$from -> $to';
  }

  @override
  String historyDetailProjectionHorizon(String from, String to) {
    return '预测期限：$from -> $to';
  }

  @override
  String get historyDetailProjectionInclusion => '预测包含选项已更新';

  @override
  String historyDetailLanguage(String from, String to) {
    return '语言：$from -> $to';
  }

  @override
  String historyDetailFunMode(String from, String to) {
    return '趣味模式：$from -> $to';
  }

  @override
  String historyDetailTransactionPageSize(String from, String to) {
    return '每页交易数：$from -> $to';
  }

  @override
  String historyDetailThemeMode(String from, String to) {
    return '主题模式：$from -> $to';
  }

  @override
  String historyDetailThemePalette(String from, String to) {
    return '主题配色：$from -> $to';
  }

  @override
  String historyDetailThemeAccent(String from, String to) {
    return '主题强调色：$from -> $to';
  }

  @override
  String historyRevertedText(String text) {
    return '已撤销：$text';
  }

  @override
  String get searchHintBudgets => '按预算名称或类别搜索。';

  @override
  String get searchHintSubscriptions => '按订阅名称或类别搜索。';

  @override
  String get searchHintPiggyBanks => '按存钱罐名称搜索。';

  @override
  String get deletePayeeTitle => '删除收款方';

  @override
  String get editPayeeTitle => '编辑收款方';

  @override
  String get accountMismatchLiability =>
      '此账户在 Firefly III 中是负债。要将其归类为资产或投资账户，请更改账户类型。';

  @override
  String get accountMismatchAsset =>
      '此账户在 Firefly III 中是资产。要将其归类为贷款（负债），请更改账户类型。';

  @override
  String get accountTabBasic => '基本';

  @override
  String get accountTabBanking => '银行';

  @override
  String get accountTabSettings => '设置';

  @override
  String get openingDateLabel => '开户日期';

  @override
  String get noPeopleConfiguredYet => '尚未设置任何人。请在 设置 → 人员与归属 中添加。';

  @override
  String failedToApplyLink(String error) {
    return '应用关联失败：$error';
  }

  @override
  String get activeFiltersLabel => '当前筛选：';

  @override
  String filterChipReconciled(String value) {
    return '核对：$value';
  }

  @override
  String get undoRepeatingMoreLines => '未撤销：此定期交易的行数多于历史记录中保存的行数，撤销会将它们删除。';

  @override
  String get undoAccountHoldsTransactions =>
      '该账户包含交易，删除账户也会删除这些交易。如果确实要删除，请在账户自己的页面中操作。';

  @override
  String undoCannotEmptyFields(String fields) {
    return '未撤销：Firefly III 无法通过其 API 清空 $fields。请在 Firefly III 本身中移除。';
  }

  @override
  String get noPayeesCreateFirst => '未找到收款方。创建你的第一个收款方吧！';

  @override
  String noPayeesMatching(String query) {
    return '没有与“$query”匹配的收款方。';
  }

  @override
  String get newCategoryLabel => '新建类别';

  @override
  String get newTagLabel => '新建标签';

  @override
  String get noCategoriesCreateFirst => '未找到类别。创建你的第一个类别吧！';

  @override
  String noCategoriesMatching(String query) {
    return '没有与“$query”匹配的类别。';
  }

  @override
  String get noTagsCreateFirst => '未找到标签。创建你的第一个标签吧！';

  @override
  String noTagsMatching(String query) {
    return '没有与“$query”匹配的标签。';
  }

  @override
  String noPiggyBanksMatching(String query) {
    return '没有与“$query”匹配的存钱罐。';
  }

  @override
  String failedToDeletePayee(String error) {
    return '删除收款方失败：$error';
  }

  @override
  String get confirmUnreconcileBody => '确定要将此交易标记为未核对吗？';

  @override
  String get confirmReconcileBody => '确定要将此交易标记为已核对吗？';

  @override
  String loadMcpKeysFailed(String error) {
    return '加载 MCP 代理密钥失败：$error';
  }

  @override
  String get inactiveShownStatus => '停用账户：已显示';

  @override
  String get inactiveHiddenStatus => '停用账户：已隐藏';

  @override
  String get ownerSharePercentHint => '设置每位所有者的百分比份额（总计必须为 100%）：';

  @override
  String writeAheadResultFailed(String created, String failed) {
    return '提前写入：已创建 $created，失败 $failed';
  }

  @override
  String get passwordChangeEndsKeys => '更改密码后，使用旧密码期间创建的代理密钥也会失效。';

  @override
  String get mcpKeyIssuedBodyServer =>
      '将此密钥作为 Bearer 令牌发送给服务器。下方的连接信息中已填好。之后可从此列表再次查看。';

  @override
  String get mcpServerHint => '此服务器会直接响应代理，因此在浏览器中也能使用。';

  @override
  String undoPartlyRestored(int count, String error) {
    return '账户已恢复，但随之删除的条目中仍有 $count 条未恢复。请在历史记录中还原此条目以重试。Firefly III 的回复：$error';
  }

  @override
  String undoFilesNotRestored(int count, String error) {
    return '交易已恢复，但其中 $count 个附件被拒绝。Firefly III 的回复：$error';
  }

  @override
  String nameAlreadyExists(String name) {
    return '“$name”已存在。';
  }

  @override
  String couldNotSave(String error) {
    return '无法保存：$error';
  }

  @override
  String get editCategory => '编辑分类';

  @override
  String get editTag => '编辑标签';

  @override
  String get linkDialogHint => '为匹配的交易自动分配预算、分类或标签。';

  @override
  String get sideMenuNewContainer => '新建容器';

  @override
  String get passwordNeededForLogin => '要求使用密码登录时，无法移除密码。';

  @override
  String get passwordNotSavedByServer => '服务器未保存新密码。';

  @override
  String get serverNotConnected => '未连接到 FireRaccoon 服务器。';

  @override
  String get agentKeyNotYours => '只有所有者或管理员才能更改此密钥。';

  @override
  String get agentKeySignInFirst => '请先登录再创建代理密钥。';

  @override
  String get backupsUnavailable => '备份需要连接到 Firefly III，并需要存放位置。';

  @override
  String get backupNothingToRestore => '此备份中没有可恢复的内容。';

  @override
  String accountNotFound(String name) {
    return '未找到账户“$name”。';
  }

  @override
  String get settingsPassphraseWrong => '密码短语错误，或文件已损坏。';

  @override
  String get settingsFileNotReadable => '这不是此版本 FireRaccoon 能读取的设置文件。';

  @override
  String get undoLinesChanged => '未还原：此处之后添加或删除过行，还原会一并撤销这些更改。';

  @override
  String get serverSetupCode => '设置代码';

  @override
  String get serverSetupCodeHint => '服务器启动时会将其写入日志（docker logs fireraccoon）。';

  @override
  String get undoNotConnected => '未连接到 Firefly III。';

  @override
  String get undoOnlyTheAccount => '账户已恢复，但其交易数量过多无法保留，因此未恢复。';

  @override
  String get deletionLosesTitle => '并非全部都能恢复';

  @override
  String get credentialsNotSaved => '已连接，但此设备拒绝保存连接信息。下次需要重新输入。';

  @override
  String get loginPasswordsUnread => '无法从此设备读取密码。请解锁钥匙串后重试。';

  @override
  String undoFilesNotKept(String names) {
    return '以下文件过大无法保留，未恢复：$names';
  }

  @override
  String deletionLosesFiles(String names) {
    return '历史记录无法保留这些文件，它们将永久丢失：$names。仍要删除吗？';
  }

  @override
  String deletionLosesRows(int count) {
    return '此账户内容过多，无法全部保留。历史记录可以恢复账户，但其 $count 笔交易将永久丢失。仍要删除吗？';
  }

  @override
  String householdSplitOtherCurrency(int count) {
    return '因使用其他货币而未计入：$count';
  }

  @override
  String moreTransactions(int count) {
    return '…还有 $count 笔';
  }

  @override
  String get columnHeaderHint => '拖动可移动。使用键盘时，左右键移动此列，按住 Shift 则调整宽度。';

  @override
  String get columnMoveLeft => '左移';

  @override
  String get columnMoveRight => '右移';

  @override
  String get columnWiden => '加宽';

  @override
  String get columnNarrow => '变窄';

  @override
  String clipboardClearsSoon(int minutes) {
    return '$minutes 分钟后从剪贴板清除。';
  }

  @override
  String totalsLeaveOut(String currencies) {
    return '未计入总额：$currencies。Firefly III 没有该货币的汇率。';
  }
}
