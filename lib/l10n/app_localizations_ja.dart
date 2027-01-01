// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'FireRaccoon';

  @override
  String get appTagline => '予算を守る、いちばん賢い仲間。';

  @override
  String get appNameFire => 'Fire';

  @override
  String get appNameRaccoon => 'Raccoon';

  @override
  String get navDashboard => 'ダッシュボード';

  @override
  String get navDashboardShort => '概要';

  @override
  String get navAccounts => '口座';

  @override
  String get navTransactions => '取引';

  @override
  String get navBudgets => '予算';

  @override
  String get navPayees => '支払先';

  @override
  String get navCategoriesTags => 'カテゴリとタグ';

  @override
  String get navSubscriptions => 'サブスクリプションと定期取引';

  @override
  String get navPiggyBanks => '貯金箱';

  @override
  String get navLiabilities => '負債';

  @override
  String get navProjection => '予測';

  @override
  String get navPrognosis => '見通し';

  @override
  String get navSettings => '設定';

  @override
  String get netWorth => '純資産';

  @override
  String get search => '検索...';

  @override
  String get loading => '読み込み中…';

  @override
  String get fireflyUser => 'Firefly ユーザー';

  @override
  String get fireflyConnected => 'Firefly III · 接続済み';

  @override
  String get fireflyDisconnected => 'Firefly III · 未接続';

  @override
  String get fireflyConnectionChecking => 'Firefly III · 確認中…';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSubtitle => '自分好みに整えて、快適に使い続けましょう';

  @override
  String get makeItYours => '自分好みにする';

  @override
  String get languageAndFormats => '言語と表示形式';

  @override
  String get historySection => '履歴';

  @override
  String appVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get language => '言語';

  @override
  String get selectLanguage => '言語を選択';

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
  String get defaultCurrency => 'デフォルト通貨';

  @override
  String get selectCurrency => '通貨を選択';

  @override
  String get primaryCurrencyChangeWarning =>
      'デフォルト通貨を変更すると、Firefly III が保存済みの金額を再計算する場合があります。';

  @override
  String primaryCurrencyChanged(String code) {
    return 'デフォルト通貨を $code に設定しました';
  }

  @override
  String failedToSetPrimaryCurrency(String error) {
    return 'デフォルト通貨の設定に失敗しました: $error';
  }

  @override
  String get primaryCurrencyCurrent => '現在';

  @override
  String get changePrimaryCurrencyTitle => 'デフォルト通貨を変更';

  @override
  String changePrimaryCurrencyMessage(String code, String warning) {
    return 'デフォルト通貨を $code に変更しますか？$warning';
  }

  @override
  String get changePrimaryCurrencyConfirm => '変更';

  @override
  String get connectToFireflyToLoad => 'Firefly III に接続して読み込み';

  @override
  String get managedInFirefly => 'Firefly III で管理';

  @override
  String get appearance => '外観';

  @override
  String get raccoonMode => 'アライグマモード';

  @override
  String get themeStyle => 'テーマスタイル';

  @override
  String get navGroupMoney => 'あなたのお金';

  @override
  String get navGroupPlaces => 'お金の置き場所';

  @override
  String get navGroupTidy => '整理整頓';

  @override
  String get navTabHome => 'ホーム';

  @override
  String get navTabActivity => 'アクティビティ';

  @override
  String get navTabMore => 'その他';

  @override
  String get moreNote => 'そのほかはここにあります。タイルを長押しすると、タブバーに固定できます。';

  @override
  String moreStatusLowPoint(String amount) {
    return '最低残高 $amount';
  }

  @override
  String moreStatusNet(String amount) {
    return '純資産 $amount';
  }

  @override
  String moreStatusOwe(String amount) {
    return '残債 $amount';
  }

  @override
  String moreStatusPutAside(String amount) {
    return '$amount を積立中';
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
      other: '$count件のサブスクリプション',
      one: '1件のサブスクリプション',
    );
    return '$_temp0';
  }

  @override
  String moreStatusPayees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の支払先',
      one: '1件の支払先',
    );
    return '$_temp0';
  }

  @override
  String moreStatusCategories(int categories, int tags) {
    return 'カテゴリ$categories件、タグ$tags件';
  }

  @override
  String get moreStatusHistory => '元に戻す・やり直し';

  @override
  String get moreStatusSettings => '形式、サーバー、バックアップ';

  @override
  String get navTabAdd => '取引を追加';

  @override
  String get greetingMorning => 'おはようございます';

  @override
  String get greetingAfternoon => 'こんにちは';

  @override
  String get greetingEvening => 'こんばんは';

  @override
  String get addButton => '追加';

  @override
  String get textSize => '文字サイズ';

  @override
  String get textSizeSubtitle => 'すべての文字を大きくします。レイアウトは自動で調整されます。';

  @override
  String get textSizeStandard => '標準';

  @override
  String get textSizeLarge => '大';

  @override
  String get textSizeLarger => '特大';

  @override
  String get themeStyleSubtitle => 'パレット、アクセントカラー、明るさを選択します。変更はすぐに反映されます。';

  @override
  String get systemDefault => 'システムのデフォルト';

  @override
  String get themeBrightness => '明るさ';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themePalette => 'パレット';

  @override
  String get paletteClassic => 'クラシック';

  @override
  String get paletteSpectrum => 'スペクトラム';

  @override
  String get paletteRaccoon => 'アライグマ';

  @override
  String get themeAccentColor => 'アクセントカラー';

  @override
  String get themePreview => 'プレビュー';

  @override
  String get done => '完了';

  @override
  String get accentGreen => 'グリーン';

  @override
  String get accentTeal => 'ティール';

  @override
  String get accentBlue => 'ブルー';

  @override
  String get accentOrange => 'オレンジ';

  @override
  String get accentRed => 'レッド';

  @override
  String get accentViolet => 'バイオレット';

  @override
  String get accentLime => 'ライム';

  @override
  String get accentSky => 'スカイ';

  @override
  String get accentCharcoal => 'チャコール';

  @override
  String get accentSilver => 'シルバー';

  @override
  String get accentTan => 'タン';

  @override
  String get accentAmber => 'アンバー';

  @override
  String get accentSlate => 'スレート';

  @override
  String get accentMidnight => 'ミッドナイト';

  @override
  String get accentSmoke => 'スモーク';

  @override
  String get accentPearl => 'パール';

  @override
  String get backendConnection => 'バックエンド接続（Firefly III）';

  @override
  String get serverUrl => 'サーバー URL';

  @override
  String get notConnected => '未接続';

  @override
  String get oauth2Connection => 'OAuth2 接続';

  @override
  String get personalAccessToken => 'パーソナルアクセストークン';

  @override
  String get notSet => '未設定';

  @override
  String get disconnect => '切断';

  @override
  String get fireflyConnectionTitle => 'Firefly III 接続';

  @override
  String get serverUrlLabel => 'サーバー URL（例: https://firefly.my-domain.com）';

  @override
  String get allowHttpConnections => 'HTTP 接続を許可';

  @override
  String get authenticationMethod => '認証方法';

  @override
  String get oauth2 => 'OAuth2';

  @override
  String get oauthClientId => 'OAuth クライアント ID';

  @override
  String get testConnection => '接続をテスト';

  @override
  String get connectionSuccessful => '接続に成功しました！';

  @override
  String get connectionFailed => '接続に失敗しました。URL とトークンを確認してください。';

  @override
  String get loginViaBrowser => 'ブラウザでログイン';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String errorGeneric(String error) {
    return 'エラー: $error';
  }

  @override
  String errorLoadingData(String error) {
    return 'データの読み込みエラー: $error';
  }

  @override
  String get tabInsights => 'インサイト';

  @override
  String get tabAccounts => '口座';

  @override
  String get tabFocus => 'フォーカス';

  @override
  String get totalBalance => '合計残高';

  @override
  String incomeMonth(String month) {
    return '収入 · $month';
  }

  @override
  String spendingMonth(String month) {
    return '支出 · $month';
  }

  @override
  String savedMonth(String month) {
    return '貯蓄 · $month';
  }

  @override
  String get stash => '隠し場所';

  @override
  String get snatched => 'ゲット';

  @override
  String get burnt => '消費';

  @override
  String get navDashboardRaccoon => 'アジト';

  @override
  String get navDashboardShortRaccoon => 'アジト';

  @override
  String get navAccountsRaccoon => '隠し場所';

  @override
  String get navTransactionsRaccoon => '作戦ログ';

  @override
  String get navBudgetsRaccoon => '宝物計画';

  @override
  String get navSubscriptionsRaccoon => '定期レイド';

  @override
  String get navPiggyBanksRaccoon => 'ミニ隠し場所';

  @override
  String get navProjectionRaccoon => '水晶の宝物庫';

  @override
  String get navPrognosisRaccoon => '月末の戦利品';

  @override
  String get navSettingsRaccoon => 'アジトのルール';

  @override
  String get netWorthRaccoon => '総宝物';

  @override
  String get searchRaccoon => '嗅ぎ回る…';

  @override
  String get accountsTitleRaccoon => '隠し場所';

  @override
  String get transactionsTitleRaccoon => '作戦ログ';

  @override
  String get budgetsTitleRaccoon => '宝物計画';

  @override
  String get projectionTitleRaccoon => '水晶の宝物庫';

  @override
  String get settingsTitleRaccoon => 'アジトのルール';

  @override
  String get tabInsightsRaccoon => '戦利品情報';

  @override
  String get tabAccountsRaccoon => '隠し場所';

  @override
  String get tabFocusRaccoon => '作戦本部';

  @override
  String get totalBalanceRaccoon => '全隠し場所';

  @override
  String incomeMonthRaccoon(String month) {
    return 'ゲット · $month';
  }

  @override
  String spendingMonthRaccoon(String month) {
    return '消費 · $month';
  }

  @override
  String savedMonthRaccoon(String month) {
    return '隠匿 · $month';
  }

  @override
  String get cashFlowRaccoon => '戦利品の流れ';

  @override
  String get whereMoneyGoesRaccoon => '戦利品の行き先';

  @override
  String get recentActivityRaccoon => '最近のレイド';

  @override
  String get yourAccountsRaccoon => 'あなたの隠し場所';

  @override
  String get budgetsAtGlanceRaccoon => '宝物の概要';

  @override
  String get viewAllAccountsRaccoon => 'すべての隠し場所';

  @override
  String get assetAccountsRaccoon => '宝物の隠し場所';

  @override
  String get liabilityAccountsRaccoon => '借金と未払い';

  @override
  String get stocksAndFundsAccountsRaccoon => '市場の隠し場所';

  @override
  String get allAccountsRaccoon => 'すべての隠し場所';

  @override
  String get accountsRaccoon => '隠し場所';

  @override
  String get newTransactionRaccoon => '作戦を計画';

  @override
  String get editTransactionRaccoon => '作戦を編集';

  @override
  String transactionsCountRaccoon(int count) {
    return '$count 件の作戦';
  }

  @override
  String get oneTransactionRaccoon => '1 件の作戦';

  @override
  String get transactionTypeDepositRaccoon => 'ゲット';

  @override
  String get transactionTypeWithdrawalRaccoon => '消費';

  @override
  String get transactionTypeTransferRaccoon => '隠し場所の移動';

  @override
  String get expenseLabelRaccoon => '消費';

  @override
  String get spentRaccoon => '消費済み';

  @override
  String get newBudgetRaccoon => '新しい宝物計画';

  @override
  String get projectedBalanceRaccoon => '未来の宝物';

  @override
  String get piggyBankRaccoon => 'ミニ隠し場所';

  @override
  String get transfersRaccoon => '隠し場所の移動';

  @override
  String get expensesFilterRaccoon => '消費';

  @override
  String get noTransactionsYetRaccoon => 'まだ作戦はありません';

  @override
  String get lookingAheadRaccoon => '先をのぞく';

  @override
  String get openProjectionRaccoon => '未来をのぞく';

  @override
  String get editAccountRaccoon => '隠し場所を編集';

  @override
  String get accountNameRaccoon => '隠し場所の名前';

  @override
  String get filterAccountRaccoon => '隠し場所で絞り込み';

  @override
  String get sourceAccountRaccoon => '送り元の隠し場所';

  @override
  String get destinationAccountRaccoon => '送り先の隠し場所';

  @override
  String get totalSpentPeriodRaccoon => 'この期間の消費合計';

  @override
  String get totalIncomePeriodRaccoon => 'この期間のゲット合計';

  @override
  String get totalTransferredPeriodRaccoon => 'この期間の移動合計';

  @override
  String get newAccount => '新しい口座';

  @override
  String get newLiability => '新しい負債';

  @override
  String get newExpense => '新しい支出';

  @override
  String get newAccountRaccoon => '新しい隠し場所';

  @override
  String get newLiabilityRaccoon => '新しい借金';

  @override
  String get newExpenseRaccoon => '消費を計画';

  @override
  String get income => '収入';

  @override
  String get spending => '支出';

  @override
  String get saved => '貯蓄';

  @override
  String get cashFlow => 'キャッシュフロー';

  @override
  String get whereMoneyGoes => 'お金の行き先';

  @override
  String get moneyFlowTitle => 'お金の出どころと行き先';

  @override
  String get pulseSafeToSpend => '使える金額';

  @override
  String get pulseIncomeSupports => '収入で賄える金額';

  @override
  String pulseShortfall(String amount) {
    return '支出は月に $amount 収入を上回っています。';
  }

  @override
  String pulsePerDay(String amount) {
    return '1日 $amount';
  }

  @override
  String pulseUntil(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'あと $days 日',
    );
    return '$date まで、$_temp0';
  }

  @override
  String get pulseEverydayAccount => '普段使いの口座';

  @override
  String pulseSavedInJar(String amount) {
    return '貯金箱に $amount 貯まっています';
  }

  @override
  String pulseSafeHero(String amount, String date) {
    return '$date まで 1日 $amount 使えます';
  }

  @override
  String pulseNextDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '今後 $days 日間',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgets => '今月の予算';

  @override
  String pulseBudgetsOnTrack(int within, int total) {
    return '$total 件中 $within 件が順調';
  }

  @override
  String pulseBudgetsOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件が上限超え',
    );
    return '$_temp0';
  }

  @override
  String get pulseBudgetsAllWithin => 'すべて上限内';

  @override
  String get pulseLowestPoint => '今後の最低残高';

  @override
  String pulseLowestOn(String date) {
    return '$date';
  }

  @override
  String pulseBelowZeroOn(String date) {
    return '$date からマイナス';
  }

  @override
  String get moneyFlowCameIn => '入ったお金';

  @override
  String get moneyFlowWentOut => '出たお金';

  @override
  String get moneyFlowKept => '残したお金';

  @override
  String get moneyFlowFromReserves => '貯金から';

  @override
  String get moneyFlowEverythingElse => 'その他';

  @override
  String get moneyFlowCameInFrom => '入ってきた先';

  @override
  String get moneyFlowWentOutTo => '出ていった先';

  @override
  String get moneyFlowEmpty => 'この期間の入出金はありません。';

  @override
  String moneyFlowSummary(String cameIn, String wentOut) {
    return '$cameIn が入り、$wentOut が出ました。';
  }

  @override
  String get moneyFlowEverything => 'すべて';

  @override
  String moneyFlowShareIn(int percent) {
    return '入ってきたお金の$percent%';
  }

  @override
  String moneyFlowShareOut(int percent) {
    return '使ったお金の$percent%';
  }

  @override
  String moneyFlowShareKept(int percent) {
    return '入ってきたお金のうち$percent%が手元に残りました';
  }

  @override
  String get moneyFlowLastSixMonths => '直近6か月';

  @override
  String get moneyFlowWhatIsInside => '内訳';

  @override
  String moneyFlowSeeTransactions(int count) {
    return '$count件の取引を見る';
  }

  @override
  String moneyFlowSortTransactions(int count) {
    return '$count件の取引を分類する';
  }

  @override
  String moneyFlowAverageNote(int count, String average) {
    return '$count件・平均$average';
  }

  @override
  String get moneyFlowVsUsualSame => 'いつも通り';

  @override
  String moneyFlowVsUsualUp(int percent) {
    return 'いつもより$percent%多い';
  }

  @override
  String moneyFlowVsUsualDown(int percent) {
    return 'いつもより$percent%少ない';
  }

  @override
  String get moneyFlowVsPreviousSame => '前と同じくらい';

  @override
  String moneyFlowVsPreviousUp(int percent) {
    return '前より$percent%多い';
  }

  @override
  String moneyFlowVsPreviousDown(int percent) {
    return '前より$percent%少ない';
  }

  @override
  String get noSpendingThisMonth => '今月はまだ支出がありません';

  @override
  String get recentActivity => '最近のアクティビティ';

  @override
  String get viewAll => 'すべて表示';

  @override
  String get noTransactionsYet => 'まだ取引がありません';

  @override
  String get lookingAhead => '先を見る';

  @override
  String get spendingPaceWarning => '今月は支出のペースが収入を上回る可能性があります';

  @override
  String get openProjection => '予測を開く';

  @override
  String get yourAccounts => 'あなたの口座';

  @override
  String get budgetsAtGlance => '予算の概要';

  @override
  String get viewAllAccounts => 'すべての口座を表示';

  @override
  String get ninetyDayOutlook => '90日間の見通し';

  @override
  String get whatIsComing => 'これからの予定';

  @override
  String get nothingScheduledAhead => '今後1か月の予定はありません';

  @override
  String get budgetsInANutshell => '予算のあらまし';

  @override
  String get budgetsNoneSet => '予算額が未設定です';

  @override
  String outlookDeltaFromToday(String amount) {
    return '本日から$amount';
  }

  @override
  String outlookLowOn(String amount, String date) {
    return '最低 $amount（$date）';
  }

  @override
  String outlookNegativeFrom(String date) {
    return '$date以降はマイナス';
  }

  @override
  String budgetsWithinCount(int within, int total) {
    return '$total件中$within件が予算内';
  }

  @override
  String budgetsAheadOfPace(String amount) {
    return '月の進みより$amount多い';
  }

  @override
  String budgetsWithinPace(String amount) {
    return '月の進みより$amount余裕あり';
  }

  @override
  String get monthEndPrognosis => '月末の見通し';

  @override
  String get projectedEndOfMonth => '月末';

  @override
  String get includeCreditCardPayments => 'クレジットカードの支払いを含める';

  @override
  String prognosisDeltaPositive(String amount) {
    return '+$amount 見込み';
  }

  @override
  String prognosisDeltaNegative(String amount) {
    return '$amount 見込み';
  }

  @override
  String get prognosisLowBalanceWarning => '予測残高がマイナスになる可能性があります';

  @override
  String get prognosisDebtWarning => '予測負債が増加する可能性があります';

  @override
  String get openPrognosis => '見通しを開く';

  @override
  String get prognosisMarginLabel => '誤差の範囲';

  @override
  String prognosisMarginDetail(String percent) {
    return '金額の不確実性 ±$percent%';
  }

  @override
  String get prognosisIncludeScheduled => '予定取引';

  @override
  String get prognosisIncludeRecurring => '定期取引';

  @override
  String get prognosisIncludeBills => 'サブスクリプション';

  @override
  String get prognosisIncludeIncome => '収入';

  @override
  String get prognosisIncludeExpenses => '支出';

  @override
  String get prognosisIncludeTransfers => '振替';

  @override
  String get prognosisIncludeCreditCards => 'クレジットカード';

  @override
  String get prognosisEndOfNextMonth => '翌月末';

  @override
  String get prognosisMinBalance => '最小見通し';

  @override
  String get prognosisMaxBalance => '最大見通し';

  @override
  String get prognosisExpectedBalance => '予想';

  @override
  String get prognosisSelectAccount => '口座';

  @override
  String get prognosisBandLegend => '影付きの帯は最小〜最大の範囲、線は予想値を示します';

  @override
  String get prognosisSummaryHint => '現在残高、予定取引、定期項目、請求から算出した月末残高';

  @override
  String get prognosisHorizonLabel => '期間';

  @override
  String get prognosisHorizonTwoWeeks => '2週間';

  @override
  String get prognosisHorizonEndOfMonth => '月末';

  @override
  String get prognosisHorizonMidNextMonth => '翌月中旬';

  @override
  String get prognosisHorizonEndOfNextMonth => '翌月';

  @override
  String get prognosisHorizonTwoMonths => '2 か月';

  @override
  String get prognosisHorizonThreeMonths => '3 か月';

  @override
  String get prognosisHorizonSixMonths => '6 か月';

  @override
  String get prognosisHorizonOneYear => '1 年';

  @override
  String get prognosisHorizonThreeYears => '3 年';

  @override
  String get prognosisHorizonFiveYears => '5 年';

  @override
  String get prognosisHorizonTenYears => '10 年';

  @override
  String get prognosisHorizonCustomDate => '日付を選ぶ';

  @override
  String prognosisHorizonUntil(String date) {
    return '$dateまで';
  }

  @override
  String get prognosisMilestoneThreeMonths => '3 か月後';

  @override
  String get prognosisMilestoneSixMonths => '6 か月後';

  @override
  String get prognosisMilestoneOneYear => '1 年後';

  @override
  String get prognosisIncludeSources => '予測に含める';

  @override
  String get prognosisIncludeLiabilities => 'ローンと借入';

  @override
  String prognosisCountsLine(String items) {
    return '含むもの：$items。';
  }

  @override
  String prognosisLeavesOutLine(String items) {
    return '除外するもの：$items。';
  }

  @override
  String get prognosisChangeSources => '含める項目を変更';

  @override
  String prognosisNegativeOn(String date) {
    return '$date にマイナス';
  }

  @override
  String get prognosisCurrentBalance => '現在残高';

  @override
  String get aheadTitle => '今後の見通し';

  @override
  String get aheadCushionTitle => 'クッション';

  @override
  String get aheadCushionHint => 'これ以下にしたくない残高です。';

  @override
  String get aheadCushionBelow => 'クッションを下回ります';

  @override
  String get aheadCushionAbove => 'クッションを上回ったままです';

  @override
  String aheadCushionLine(String amount) {
    return 'クッション、$amount';
  }

  @override
  String get aheadWhatIfTitle => 'もしも?';

  @override
  String get aheadWhatIfHint => '金額を入れると線がどう変わるか見られます。保存はされません。';

  @override
  String get aheadWhatIfAmount => '金額';

  @override
  String get aheadWhatIfSignHint => '出ていくお金はマイナスで入力します。';

  @override
  String get aheadWhatIfOnce => '1回だけ';

  @override
  String get aheadWhatIfMonthly => '毎月';

  @override
  String aheadWhatIfResult(String low, String base, String end) {
    return '最低点は$baseではなく$lowになります。最終残高は$endです。';
  }

  @override
  String get aheadWhatIfClear => 'クリア';

  @override
  String get aheadJarsTitle => 'いま貯めている貯金箱';

  @override
  String aheadJarProgress(String saved, String target) {
    return '$targetのうち$saved';
  }

  @override
  String aheadJarReadyBy(String date) {
    return '$dateまでに完了';
  }

  @override
  String get aheadCushionField => 'クッション';

  @override
  String get prognosisLowestPoint => '最低残高';

  @override
  String get prognosisWhereItEnds => '期末の残高';

  @override
  String get prognosisPredictedBalances => '予測残高';

  @override
  String get noChangeVsLastMonth => '先月と変化なし';

  @override
  String get newActivityThisMonth => '今月の新しいアクティビティ';

  @override
  String percentVsLastMonth(String arrow, String percent) {
    return '$arrow$percent% 先月比';
  }

  @override
  String projectedSavingsHeadline(String amount) {
    return '今月の予測貯蓄 $amount';
  }

  @override
  String onPaceDetail(String amount) {
    return '月末までに $amount 貯蓄のペース';
  }

  @override
  String spendingOutpacingDetail(String amount) {
    return '支出が収入を $amount 上回っています';
  }

  @override
  String get accountsTitle => '口座';

  @override
  String get assetAccounts => '資産口座';

  @override
  String get stocksAndFundsAccounts => '株式・投信口座';

  @override
  String get liabilityAccounts => '負債口座';

  @override
  String get noAccountsFound => '口座が見つかりません。';

  @override
  String get allAccounts => 'すべての口座';

  @override
  String get assetsOnly => '資産のみ';

  @override
  String get liabilitiesOnly => '負債のみ';

  @override
  String get accountName => '口座名';

  @override
  String get accountRoleDefault => '当座預金';

  @override
  String get accountRoleShared => '共有口座';

  @override
  String get accountRoleSaving => '普通預金';

  @override
  String get accountRoleCreditCard => 'クレジットカード';

  @override
  String get holdingAccountFundLabel => '(投信)';

  @override
  String get holdingAccountStockLabel => '(株式)';

  @override
  String fireflyCannotEmpty(String fields) {
    return 'Firefly III の API では次の項目を空にできません: $fields。元に戻して保存するか、Firefly III で削除してください。';
  }

  @override
  String failedToUpdate(String error) {
    return '更新に失敗しました: $error';
  }

  @override
  String get name => '名前';

  @override
  String get transactionsTitle => '取引';

  @override
  String get activityTitle => 'アクティビティ';

  @override
  String comingUpCount(int count) {
    return '今後: $count';
  }

  @override
  String get needsCategoryChip => 'カテゴリーが未設定';

  @override
  String get serverSetupTitle => 'こんにちは！セットアップを始めましょう';

  @override
  String get serverSetupSubtitle => '3つの手順で FireRaccoon が使えるようになります。';

  @override
  String get serverSetupStepFirefly => '1. Firefly III';

  @override
  String get serverSetupStepYou => '2. あなた';

  @override
  String get serverSetupStepLock => '3. ロック';

  @override
  String get serverSetupFireflyUrl => 'Firefly III の URL';

  @override
  String get serverSetupTokenLabel => 'Firefly のパーソナルアクセストークン';

  @override
  String get serverSetupTokenHint => 'Firefly の「オプション」「プロフィール」から貼り付けます';

  @override
  String get serverSetupAdminName => '管理者名';

  @override
  String get serverSetupAdminPassword => '管理者パスワード';

  @override
  String get serverSetupAdminPasswordHint => '10文字以上';

  @override
  String get serverSetupDataPassword => 'データパスワード';

  @override
  String get serverSetupDataPasswordHint =>
      'この端末上のデータを保護します。控えておいてください。復元はできません。';

  @override
  String get serverSetupSubmit => '管理者を作成して接続';

  @override
  String get serverSetupInsecureTitle => '安全でない HTTP を許可';

  @override
  String get serverSetupInsecureHint => '自分のネットワーク上のサーバーにのみ使用してください';

  @override
  String get serverShowPassword => 'パスワードを表示';

  @override
  String get serverHidePassword => 'パスワードを隠す';

  @override
  String serverUnlockUnreachable(String error) {
    return 'サーバーに接続できませんでした: $error';
  }

  @override
  String get serverUnlockLockedTitle => 'ストレージはロックされています';

  @override
  String get serverUnlockLockedBody =>
      'このサーバーで暗号化されたデータが見つかりました。Docker Compose（またはシークレット）の DATA_PASSWORD にストレージパスワードを設定し、コンテナを再起動してください。その後は、各ユーザーは自分のアカウントのパスワードだけでサインインできます。';

  @override
  String get serverUnlockShowEmergency => '緊急アンロック（管理者用）';

  @override
  String get serverUnlockHideEmergency => '緊急アンロックを隠す';

  @override
  String get serverUnlockEmergencyHint =>
      'このプロセスだけをアンロックします。次回の再起動で再び必要にならないよう、DATA_PASSWORD の設定をおすすめします。';

  @override
  String get serverUnlockStoragePassword => 'ストレージパスワード';

  @override
  String get serverUnlockOnce => '一度だけアンロック';

  @override
  String get serverUnlockCreateTitle => '暗号化ストレージを作成';

  @override
  String get serverUnlockCreateBody =>
      '暗号化されたデータは見つかりませんでした。ストレージパスワードを決め、Compose の DATA_PASSWORD に同じ値を設定すると、再起動時に自動でアンロックされます。以降、ユーザーが入力するのはアカウントのパスワードだけです。';

  @override
  String get serverUnlockNewPassword => '新しいストレージパスワード';

  @override
  String get serverUnlockNewPasswordHint => '10文字以上';

  @override
  String get serverUnlockConfirm => 'パスワードを確認';

  @override
  String get serverUnlockCreate => 'ストレージを作成';

  @override
  String get serverUnlockFirstTime => '初めてですか？ストレージを作成';

  @override
  String get serverUnlockHaveStorage => 'ストレージは既にあります';

  @override
  String get serverUnlockCreateLinkBody =>
      'ストレージのパスワードを選んでください。次に Compose で同じ値を DATA_PASSWORD に設定すると、再起動時に自動でロックが解除されます。その後、ユーザーはアカウントのパスワードだけを入力します。';

  @override
  String categoriesNeedCategory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'カテゴリーが必要な取引が$count件あります。',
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
      other: 'カテゴリーが必要な取引が$count件あります。うち$period分は$inPeriod件です。',
    );
    return '$_temp0';
  }

  @override
  String get categoriesSortIt => '整理する';

  @override
  String get raccoonNoteTagTidy => '整理しよう';

  @override
  String get raccoonNoteTagPace => 'ペースに注意';

  @override
  String get raccoonNoteTagJar => 'もう少し';

  @override
  String get raccoonNoteTidyBody => '整理すると、ここのすべての数字がより正確になります。';

  @override
  String get raccoonNoteSortNow => '今すぐ整理';

  @override
  String raccoonNoteJarTitle(int percent, String name) {
    return '$nameの$percent%が貯まりました';
  }

  @override
  String raccoonNoteJarBody(String amount) {
    return '目標まであと$amountです。';
  }

  @override
  String get raccoonNoteJarCta => '貯金箱を見る';

  @override
  String get raccoonNotePaceTitle => '支出が月のペースを超えています';

  @override
  String raccoonNotePaceBody(String amount) {
    return 'これまでの月の進み具合より$amount多く使っています。';
  }

  @override
  String get raccoonNotePaceCta => '予算を開く';

  @override
  String get raccoonNoteTagTopUp => '入金';

  @override
  String raccoonNoteTopUpTitle(String account, String amount, String date) {
    return '$dateまでに$accountへ$amountを入金してください';
  }

  @override
  String raccoonNoteTopUpBody(String low, String date, String payments) {
    return '$paymentsの後、$dateに$lowまで下がります。';
  }

  @override
  String raccoonNoteTopUpIncome(String income, String date) {
    return '$incomeは$dateに入金予定です。';
  }

  @override
  String get raccoonNoteTopUpCta => '予測を見る';

  @override
  String raccoonNoteCounter(int index, int total) {
    return '次のメモ、$index件目（全$total件）';
  }

  @override
  String get categoriesMoneyOut => '出ていくお金';

  @override
  String get categoriesMoneyIn => '入ってくるお金';

  @override
  String categoriesUsual(String amount) {
    return 'いつもは$amount';
  }

  @override
  String get categoryDetailThisMonth => '今月';

  @override
  String get categoryDetailUsualMonth => 'いつもの月';

  @override
  String get categoryDetailSixMonths => '直近6か月';

  @override
  String get categoryDetailWhere => '使い道';

  @override
  String get categoryDetailLatest => '最近';

  @override
  String categoryDetailTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回',
      one: '1回',
    );
    return '$_temp0';
  }

  @override
  String categoryDetailSeeAll(int count) {
    return 'すべて見る（$count）';
  }

  @override
  String get categoryDetailEmpty => 'ここにはまだ何もありません。';

  @override
  String categoriesBudgetMonthly(String amount) {
    return '予算 $amount/月';
  }

  @override
  String get filtersTooltip => 'フィルター';

  @override
  String filteredBy(String account) {
    return '絞り込み: $account';
  }

  @override
  String get balance => '残高:';

  @override
  String get balanceCheckMode => '残高を確認';

  @override
  String get balanceCheckExpected => '想定残高';

  @override
  String get balanceCheckStatement => 'あなたの残高';

  @override
  String get balanceCheckStatementHint => '明細書の残高を入力';

  @override
  String get accountsBankCheckTitle => '銀行の残高と照合';

  @override
  String get accountsBankCheckHint =>
      '銀行アプリに表示されている残高を入力してください。FireRaccoon が記録と比較します。';

  @override
  String get balanceCheckMatch => '残高が一致しました';

  @override
  String balanceCheckDifference(String amount) {
    return '差額: $amount';
  }

  @override
  String get balanceCheckEnterBalance => '比較する残高を入力してください';

  @override
  String get balanceCheckInvalidAmount => '有効な金額を入力してください';

  @override
  String get balanceCheckSelectedBalance => '選択した残高';

  @override
  String get balanceCheckReconcile => '選択項目を照合';

  @override
  String get balanceCheckReconciled => '選択した取引を照合済みにしました';

  @override
  String get balanceCheckNothingToReconcile =>
      '照合する取引がありません。未照合の取引を選択して含めてください。';

  @override
  String get balanceCheckPaymentAccount => '支払口座';

  @override
  String get balanceCheckPaybackDate => '返済日';

  @override
  String get balanceCheckSelectPaymentAccount => '支払口座を選択';

  @override
  String get balanceCheckNoPaymentAccounts => '利用できる支払口座がありません';

  @override
  String balanceCheckPaybackSummary(
    String amount,
    String account,
    String date,
  ) {
    return '返済: $amount（$account から $date）';
  }

  @override
  String get balanceCheckPaybackReconciled => '購入を照合し、返済振替を作成しました';

  @override
  String balanceCheckUnlinkedPaybacks(int count) {
    return '済した購入へのリンクがないこのカードの返済: $count';
  }

  @override
  String get balanceCheckNoEligiblePurchases => 'クレジットカードの購入を1件以上選択してください';

  @override
  String get tooltipBalanceCheckMode => '明細書の残高と Firefly を比較';

  @override
  String get tooltipBalanceCheckIncludePending => '残高比較に含める';

  @override
  String get tooltipBalanceCheckExcludeReconciled => '残高比較から除外する';

  @override
  String get transactionReconciled => '照合済み';

  @override
  String get partiallyReconciled => '一部照合済み';

  @override
  String get tooltipTransactionReconciled => '銀行明細と照合済み';

  @override
  String get transactionReconciledUpdated => '照合状態を更新しました';

  @override
  String failedToUpdateReconciliation(String error) {
    return '照合の更新に失敗しました: $error';
  }

  @override
  String get reconciledFilter => '照合';

  @override
  String get reconciledFilterAll => 'すべての取引';

  @override
  String get reconciledFilterReconciled => '照合済みのみ';

  @override
  String get reconciledFilterUnreconciled => '未照合のみ';

  @override
  String get reconcile => '照合';

  @override
  String reconcileExpectedBalance(String amount) {
    return '想定残高: $amount';
  }

  @override
  String get reconcileClickHint => 'クリックして照合';

  @override
  String get reconciliationTitle => '口座を照合';

  @override
  String get reconciliationSubtitle => '明細書と Firefly III を照合';

  @override
  String get reconciliationAccount => '口座';

  @override
  String get reconciliationStartDate => '開始日';

  @override
  String get reconciliationEndDate => '終了日';

  @override
  String get reconciliationStartBalance => '期首残高';

  @override
  String get reconciliationEndBalance => '期末残高';

  @override
  String get reconciliationStart => '照合を開始';

  @override
  String get reconciliationRestart => 'やり直す';

  @override
  String get reconciliationOptions => '照合オプション';

  @override
  String get reconciliationGapZero => 'チェックした取引は明細書と一致しています。この照合を保存できます。';

  @override
  String reconciliationGapPositive(String amount) {
    return 'Firefly は明細書より $amount 少ないです。保存時に修正取引を作成できます。';
  }

  @override
  String reconciliationGapNegative(String amount) {
    return 'Firefly は明細書より $amount 多いです。保存時に修正取引を作成できます。';
  }

  @override
  String get reconciliationStore => '照合を保存';

  @override
  String get reconciliationStoreTitle => '照合を保存しますか？';

  @override
  String reconciliationStoreBody(int count) {
    return '$count 件の取引を照合済みにします。';
  }

  @override
  String get reconciliationCreateCorrectionTitle => '修正取引を作成しますか？';

  @override
  String reconciliationCreateCorrectionBody(String amount) {
    return '残りの差額は $amount です。FireRaccoon が修正取引を作成します。';
  }

  @override
  String get reconciliationStored => '照合を保存しました';

  @override
  String reconciliationStoreFailed(String error) {
    return '照合の保存に失敗しました: $error';
  }

  @override
  String get reconciliationSelectAccount => '照合する資産口座を選択';

  @override
  String get reconciliationInvalidBalances => '有効な期首・期末残高を入力してください';

  @override
  String get reconciliationInvalidDateRange => '終了日は開始日以降である必要があります';

  @override
  String get reconciliationSelectTransactions => '明細書から少なくとも 1 件の取引をチェックしてください';

  @override
  String get reconciliationNoTransactions => 'この期間の取引はありません';

  @override
  String get reconciliationUnreconciled => '未照合';

  @override
  String get reconciliationFutureTransaction => '期間終了後';

  @override
  String get futureTransactions => '将来の取引';

  @override
  String get reconciliationOpenWizard => '口座を照合';

  @override
  String get tooltipReconciliationWizard => '銀行明細と取引を照合';

  @override
  String get reconciliationUseFireflyBalances => 'Firefly の残高を使用';

  @override
  String get reconciliationLoadingBalances => 'Firefly から残高を読み込み中…';

  @override
  String get reconciliationBalancesFilled => 'Firefly から残高を入力しました';

  @override
  String reconciliationBalancesFailed(String error) {
    return '残高を読み込めませんでした: $error';
  }

  @override
  String get notAvailable => 'N/A';

  @override
  String get groupBy => 'グループ化';

  @override
  String get groupByDate => '日付でグループ化';

  @override
  String get groupByAccount => '口座でグループ化';

  @override
  String get groupByPayee => '支払先でグループ化';

  @override
  String get groupByType => '種類でグループ化';

  @override
  String get groupByCategory => 'カテゴリでグループ化';

  @override
  String get filterAccount => '口座で絞り込み';

  @override
  String get amount => '金額';

  @override
  String get accounts => '口座';

  @override
  String get description => '説明';

  @override
  String get sourceAccount => '送金元口座';

  @override
  String get fromAccount => '出金元';

  @override
  String get destinationAccount => '送金先口座';

  @override
  String get toAccount => '入金先';

  @override
  String get payee => '支払先';

  @override
  String get savingNotSupported => '読み取り専用モードでは保存できません。';

  @override
  String transactionDateCategory(String category, String date) {
    return '$category · $date';
  }

  @override
  String foreignAmount(String amount) {
    return '($amount)';
  }

  @override
  String get budgetsTitle => '予算';

  @override
  String get subscriptionsTitle => 'サブスクリプションと定期取引';

  @override
  String get newSubscription => '新しいサブスクリプション';

  @override
  String get createSubscription => 'サブスクリプションを作成';

  @override
  String get editSubscription => 'サブスクリプションを編集';

  @override
  String get subscriptionCreated => 'サブスクリプションを作成しました。';

  @override
  String subscriptionDeleted(String name) {
    return 'サブスクリプション「$name」を削除しました。';
  }

  @override
  String failedToCreateSubscription(String error) {
    return 'サブスクリプションの作成に失敗しました: $error';
  }

  @override
  String failedToUpdateSubscription(String error) {
    return 'サブスクリプションの更新に失敗しました: $error';
  }

  @override
  String failedToDeleteSubscription(String error) {
    return 'サブスクリプションの削除に失敗しました: $error';
  }

  @override
  String get deleteSubscription => 'サブスクリプションを削除';

  @override
  String deleteSubscriptionConfirmBody(String name) {
    return 'サブスクリプション「$name」を削除してもよろしいですか？履歴から元に戻せます。';
  }

  @override
  String get noSubscriptionsFound => 'サブスクリプションが見つかりません。';

  @override
  String get subscriptionInactive => '無効';

  @override
  String get subscriptionActive => '有効';

  @override
  String get mandatoryFields => '必須項目';

  @override
  String get optionalFields => '任意項目';

  @override
  String get minimumAmount => '最小金額';

  @override
  String get maximumAmount => '最大金額';

  @override
  String get startDate => '開始日';

  @override
  String get nextPayment => '次の支払い';

  @override
  String get payeeSortLabel => '並べ替え';

  @override
  String get payeeSortSpent => '支出が多い順';

  @override
  String get payeeSortRecent => '新しい順';

  @override
  String get payeeSortName => '五十音順';

  @override
  String payeePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の支払い',
    );
    return '$_temp0';
  }

  @override
  String payeeLastPaid(String date) {
    return '最後の支払い $date';
  }

  @override
  String get payeeEachTime => '1回あたり';

  @override
  String get payeeUsualCategory => 'よく使う分類';

  @override
  String get payeeNeedsCategory => '分類が必要です';

  @override
  String get payeeRecent => '最近の支払い';

  @override
  String get payeeNoPayments => 'まだ支払いはありません';

  @override
  String get payeeSeeTransactions => '取引を見る';

  @override
  String get payeeMonthly => '月ごとの支出';

  @override
  String get subscriptionsEveryMonth => '毎月';

  @override
  String get subscriptionsEveryYear => '毎年';

  @override
  String subscriptionsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のサブスクリプション',
    );
    return '$_temp0';
  }

  @override
  String subscriptionsCalendarTitle(String month) {
    return '$month、日ごと';
  }

  @override
  String get subscriptionsCalendarLegend => '支出';

  @override
  String get repeats => '繰り返し';

  @override
  String get skip => 'スキップ';

  @override
  String get skipHelp => 'スキップを使って隔月（スキップ = 1）などの間隔を設定できます。';

  @override
  String get endDate => '終了日';

  @override
  String get endDateHelp => '任意。この日付でサブスクリプションが終了する予定です。';

  @override
  String get extensionDate => '延長日';

  @override
  String get extensionDateHelp => '任意。この日付までに延長（または解約）が必要です。';

  @override
  String get group => 'グループ';

  @override
  String get notesMarkdownHint => 'このフィールドは Markdown に対応しています。';

  @override
  String get repeatWeekly => '毎週';

  @override
  String get repeatMonthly => '毎月';

  @override
  String get repeatQuarterly => '四半期ごと';

  @override
  String get repeatHalfYear => '半年ごと';

  @override
  String get repeatYearly => '毎年';

  @override
  String subscriptionAmountRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get tabSubscriptions => 'サブスクリプション';

  @override
  String get tabRecurringTransactions => '定期取引';

  @override
  String get badgeSubscription => 'サブスクリプション';

  @override
  String get badgeRecurringTransaction => '定期取引';

  @override
  String get subscriptionsShowLabel => '表示';

  @override
  String get subscriptionsFilterSubscriptions => 'サブスクリプション';

  @override
  String get subscriptionsFilterRepeating => '定期取引';

  @override
  String subscriptionsWriteAheadFootnote(int count) {
    return '定期取引は$count日先まで台帳に書き込まれます。設定で変更できます。';
  }

  @override
  String get subscriptionsWriteAheadOffFootnote =>
      '定期取引は先行して書き込まれていません。設定で変更できます。';

  @override
  String get recurringTransactionPause => '一時停止';

  @override
  String get recurringTransactionResume => '再開';

  @override
  String get recurringTransactionPaused => '一時停止中';

  @override
  String recurringTransactionPausedMessage(String name) {
    return '定期取引「$name」を一時停止しました。';
  }

  @override
  String recurringTransactionResumedMessage(String name) {
    return '定期取引「$name」を再開しました。';
  }

  @override
  String get addSubscription => 'サブスクリプション';

  @override
  String get addRecurringTransaction => '定期';

  @override
  String get noSubscriptionsOrRecurrencesFound => 'サブスクリプションまたは定期取引が見つかりません。';

  @override
  String get newRecurringTransaction => '新しい定期取引';

  @override
  String get createRecurringTransaction => '定期取引を作成';

  @override
  String get editRecurringTransaction => '定期取引を編集';

  @override
  String get recurringTransactionCreated => '定期取引を作成しました。';

  @override
  String recurringTransactionDeleted(String name) {
    return '定期取引「$name」を削除しました。';
  }

  @override
  String failedToCreateRecurringTransaction(String error) {
    return '定期取引の作成に失敗しました: $error';
  }

  @override
  String failedToUpdateRecurringTransaction(String error) {
    return '定期取引の更新に失敗しました: $error';
  }

  @override
  String failedToDeleteRecurringTransaction(String error) {
    return '定期取引の削除に失敗しました: $error';
  }

  @override
  String get deleteRecurringTransaction => '定期取引を削除';

  @override
  String deleteRecurringTransactionConfirmBody(String name) {
    return '定期取引「$name」を削除してもよろしいですか？履歴から元に戻せます。';
  }

  @override
  String get noRecurringTransactionsFound => '定期取引が見つかりません。';

  @override
  String get recurringTransactionInactive => '無効';

  @override
  String get mandatoryRecurrenceFields => '必須の繰り返し情報';

  @override
  String get optionalRecurrenceFields => '任意の繰り返し情報';

  @override
  String get mandatoryTransactionFields => '必須の取引情報';

  @override
  String get optionalTransactionFields => '任意の取引情報';

  @override
  String get recurrenceTitle => 'タイトル';

  @override
  String get firstDate => '最初の日付';

  @override
  String get firstDateHelp => '最初の繰り返し予定日を指定します。未来の日付である必要があります。';

  @override
  String get typeOfRepetition => '繰り返しの種類';

  @override
  String get typeOfRepetitionHelp => '最初の日付を変更すると、より多くのオプションが表示されます。';

  @override
  String get weekendHandling => '週末';

  @override
  String get weekendCreateAnyway => 'そのまま取引を作成';

  @override
  String get weekendSkip => '取引を作成しない';

  @override
  String get weekendPreviousFriday => '前の金曜日にずらす';

  @override
  String get weekendNextMonday => '次の月曜日にずらす';

  @override
  String get weekendHelp => '定期取引が土曜日または日曜日に当たる場合、Firefly III はどうしますか？';

  @override
  String get repetitionEnds => '繰り返しの終了';

  @override
  String get repeatForever => '無期限に繰り返す';

  @override
  String get repeatUntilDate => '日付まで繰り返す';

  @override
  String get repeatCount => '固定回数繰り返す';

  @override
  String get numberOfRepetitions => '繰り返し回数';

  @override
  String get applyRules => 'ルールを適用';

  @override
  String get applyRulesHelp => '各取引作成後にルールを実行するかどうか。';

  @override
  String get recurrenceDescription => '定期取引の説明';

  @override
  String get repeatDaily => '毎日';

  @override
  String get repeatNdom => '毎月第 n 曜日';

  @override
  String recurrenceAmount(String amount) {
    return '$amount';
  }

  @override
  String get tooltipOpenSubscriptions => 'サブスクリプションと定期取引を開く。';

  @override
  String get subscriptionsTitleRaccoon => '定期レイドとスケジュール';

  @override
  String get newSubscriptionRaccoon => '新しい定期レイド';

  @override
  String get piggyBanksTitle => '貯金箱';

  @override
  String get newPiggyBank => '新しい貯金箱';

  @override
  String get createPiggyBank => '貯金箱を作成';

  @override
  String get editPiggyBank => '貯金箱を編集';

  @override
  String get piggyBankCreated => '貯金箱を作成しました。';

  @override
  String piggyBankDeleted(String name) {
    return '貯金箱「$name」を削除しました。';
  }

  @override
  String failedToCreatePiggyBank(String error) {
    return '貯金箱の作成に失敗しました: $error';
  }

  @override
  String failedToUpdatePiggyBank(String error) {
    return '貯金箱の更新に失敗しました: $error';
  }

  @override
  String failedToDeletePiggyBank(String error) {
    return '貯金箱の削除に失敗しました: $error';
  }

  @override
  String get deletePiggyBank => '貯金箱を削除';

  @override
  String deletePiggyBankConfirmBody(String name) {
    return '貯金箱「$name」を削除してもよろしいですか？履歴から元に戻せます。';
  }

  @override
  String get noPiggyBanksFound => '貯金箱が見つかりません。';

  @override
  String get targetAmount => '目標金額';

  @override
  String get piggyBankCurrencyHelp => '貯金箱は 1 つの通貨でのみ貯蓄できます。';

  @override
  String get saveOnAccounts => '貯蓄する口座';

  @override
  String get piggyBankAccountsHelp => '先に選択した通貨を使用する口座のみ受け付けられます。';

  @override
  String get targetDate => '目標日';

  @override
  String get targetDateHelp => '貯蓄を完了する予定日。';

  @override
  String get accountGroupDefaultAssets => 'デフォルトの資産口座';

  @override
  String get accountGroupSavings => '普通預金口座';

  @override
  String get accountGroupCash => '現金ウォレット';

  @override
  String get accountGroupLiabilities => '負債';

  @override
  String get selectAtLeastOneAccount => '少なくとも 1 つの口座を選択してください。';

  @override
  String piggyBankProgress(String current, String target) {
    return '$current / $target';
  }

  @override
  String jarsSummary(String saved, String target, int count) {
    return '$targetのうち$savedを貯金中、$count個の貯金箱';
  }

  @override
  String get jarFull => '満タン';

  @override
  String get jarAddMoney => 'お金を入れる';

  @override
  String get jarTakeOut => 'お金を出す';

  @override
  String get jarUpdated => '貯金箱を更新しました。';

  @override
  String jarUpdateFailed(String error) {
    return '貯金箱を更新できませんでした: $error';
  }

  @override
  String jarFilledIn(String month) {
    return '$monthに満額';
  }

  @override
  String get jarNoPace => 'まだ貯めるペースがありません';

  @override
  String get jarPace => 'ペース';

  @override
  String get jarGoal => '目標';

  @override
  String get jarSavedSoFar => '貯金額';

  @override
  String get jarLeftToSave => 'あと必要な額';

  @override
  String jarMonthlyAmount(String amount) {
    return '月$amount';
  }

  @override
  String get jarMovesTitle => '入出金';

  @override
  String get jarNoMoves => 'まだ入出金はありません。';

  @override
  String get jarMoveIn => '貯金箱に入れた';

  @override
  String get jarMoveOut => '取り出した';

  @override
  String get jarShowTransactions => '取引を表示';

  @override
  String jarHistoryUnavailable(String error) {
    return '入出金を読み込めませんでした: $error';
  }

  @override
  String jarChartLabel(String name, String saved, String target) {
    return '$name: $targetのうち$saved';
  }

  @override
  String get jarClosePanel => '閉じる';

  @override
  String jarRaccoonNote(String name, int percent, int months, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'あと$monthsか月',
      one: 'あと1か月',
    );
    return '$nameは$percent%たまりました。$_temp0で$amountずつ、それで完了です。';
  }

  @override
  String get piggyBanksTitleRaccoon => 'ミニ隠し場所';

  @override
  String get newPiggyBankRaccoon => '新しいミニ隠し場所';

  @override
  String get newBudget => '新しい予算';

  @override
  String get deleteBudget => '予算を削除';

  @override
  String deleteBudgetMessage(String name) {
    return '「$name」を削除してもよろしいですか？';
  }

  @override
  String budgetDeleted(String name) {
    return '予算「$name」を削除しました。';
  }

  @override
  String get budgetSuggestionsTitle => '判断が必要な項目';

  @override
  String get budgetSuggestionsSubtitle =>
      'アライグマが見つけたパターンです。ワンタップで対応するか、そのままにできます。';

  @override
  String budgetSuggestionRaiseTitle(String months, String window) {
    return '直近$windowか月のうち$monthsか月で上限を超過';
  }

  @override
  String budgetSuggestionRaiseBody(String average, String limit) {
    return '平均支出は$averageで、上限は$limitです。守れる上限のほうが、いつも超える上限より役に立ちます。';
  }

  @override
  String budgetSuggestionLowerTitle(String percent, String window) {
    return '直近$windowか月、上限の$percentを超えたことはありません';
  }

  @override
  String budgetSuggestionLowerBody(String peak, String limit, String freed) {
    return '最も多かった月は$peakで、上限は$limitです。上限を下げれば、リスクはほとんどなく毎月$freed浮きます。';
  }

  @override
  String budgetSuggestionAccept(String amount) {
    return '$amountに設定';
  }

  @override
  String get budgetSuggestionLeave => 'そのままにする';

  @override
  String failedToDeleteBudget(String error) {
    return '予算の削除に失敗しました: $error';
  }

  @override
  String get spent => '使用済み';

  @override
  String ofAmount(String amount) {
    return '$amount 中';
  }

  @override
  String overBudget(String amount) {
    return '予算超過 $amount';
  }

  @override
  String leftInBudget(String amount) {
    return '残り $amount';
  }

  @override
  String get budgetPaceAhead => 'ペースが速い';

  @override
  String budgetLandsNear(String amount) {
    return '$amount 前後になりそう';
  }

  @override
  String budgetPerDayLeft(String amount) {
    return '1日あたり残り $amount';
  }

  @override
  String get budgetTodayMark => '期間の中での今日の位置';

  @override
  String get budgetYearTitle => '今年これまで';

  @override
  String budgetYearSummary(int within, int total) {
    return '今年は$total回中$within回が上限内';
  }

  @override
  String get budgetYearLegendUnder => '90%未満';

  @override
  String get budgetYearLegendNear => '90〜100%';

  @override
  String get budgetYearLegendOver => '上限超過';

  @override
  String get budgetYearBudgetColumn => '予算';

  @override
  String get budgetYearTotalColumn => '年間';

  @override
  String get budgetYearCurrentMonthNote => '枠で囲んだ月はまだ終わっていないため、集計に含めていません。';

  @override
  String budgetOverInMonths(int over, int total) {
    return '$totalか月中$overか月で超過';
  }

  @override
  String get budgetNeverOverThisYear => '今年は一度も超過していません';

  @override
  String get budgetOverThisYear => '今年は超過';

  @override
  String budgetMonthAverage(String amount) {
    return '月平均 $amount';
  }

  @override
  String get budgetMonthPickHint => '月を選ぶと、その月の取引を表示します。';

  @override
  String get budgetMonthBackToPeriod => '期間に戻る';

  @override
  String get budgetMonthBarsTitle => '今年の毎月、上限との比較';

  @override
  String get budgetMonthBarsLimitNote => '各バーの目盛りはその月の上限です。';

  @override
  String budgetMonthBarTooltip(String month, String spent, String limit) {
    return '$month: $limit中$spent';
  }

  @override
  String budgetYearCellLabel(String name, String month, int percent) {
    return '$name、$month: $percent%使用';
  }

  @override
  String budgetSummaryTitle(String period) {
    return 'ここまでの使用額、$period';
  }

  @override
  String budgetSummaryUsed(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String budgetSummaryPerDay(String amount) {
    return '全予算で、1日あたり $amount まで使えます';
  }

  @override
  String budgetPerPeriod(String amount, String period) {
    return '$period あたり $amount';
  }

  @override
  String budgetLimitForPeriod(String amount, String period) {
    return '$period で $amount';
  }

  @override
  String get budgetCadenceDaily => '日';

  @override
  String get budgetCadenceWeekly => '週';

  @override
  String get budgetCadenceMonthly => '月';

  @override
  String get budgetCadenceQuarterly => '四半期';

  @override
  String get budgetCadenceHalfYear => '半年';

  @override
  String get budgetCadenceYearly => '年';

  @override
  String get budgetAmount => '予算額';

  @override
  String get editBudget => '予算を編集';

  @override
  String get createBudget => '予算を作成';

  @override
  String get createPayee => '支払先を作成';

  @override
  String get createCategory => 'カテゴリを作成';

  @override
  String get budgetLimit => '予算上限';

  @override
  String get autoBudget => '自動予算額';

  @override
  String get budgetAmountMode => '上限の種類';

  @override
  String get budgetAmountModeAuto => '繰り返し期間';

  @override
  String get budgetAmountModeDateRange => '固定日付範囲';

  @override
  String get budgetAmountModeNone => '金額なし';

  @override
  String get budgetRepeatPeriod => '繰り返し間隔';

  @override
  String get budgetAutoType => '自動予算の動作';

  @override
  String get budgetAutoTypeReset => '各期間でリセット';

  @override
  String get budgetAutoTypeRollover => '未使用分を繰り越し';

  @override
  String get budgetAutoTypeAdjusted => '支出に合わせて調整';

  @override
  String get budgetAutoTypeNone => 'なし';

  @override
  String get budgetActive => '有効';

  @override
  String get budgetPeriodDaily => '毎日';

  @override
  String get budgetPeriodWeekly => '毎週';

  @override
  String get budgetPeriodMonthly => '毎月';

  @override
  String get budgetPeriodQuarterly => '四半期ごと';

  @override
  String get budgetPeriodHalfYear => '半年ごと';

  @override
  String get budgetPeriodYearly => '毎年';

  @override
  String get tooltipBudgetAmountMode => '繰り返し自動予算、固定日付範囲、上限なしから選択';

  @override
  String get tooltipBudgetRepeatPeriod => '予算額が適用される頻度（例: 毎月）';

  @override
  String get tooltipBudgetAutoType => '各予算期間の開始時に何が起こるか';

  @override
  String get tooltipBudgetStartDate => 'この予算上限が適用される最初の日';

  @override
  String get tooltipBudgetEndDate => 'この予算上限が適用される最後の日';

  @override
  String get tooltipBudgetActive => '無効な予算は Firefly のデフォルト表示から非表示になります';

  @override
  String get tooltipBudgetNotes => '予算と一緒に保存されるメモ';

  @override
  String get tooltipBudgetCurrency => '予算額の通貨';

  @override
  String get clearFilters => 'フィルターをクリア';

  @override
  String get overview => '概要';

  @override
  String get allTypes => 'すべての種類';

  @override
  String get expensesFilter => '支出';

  @override
  String get transfers => '振替';

  @override
  String get expensePeriodAll => '全期間';

  @override
  String get dashboardPeriodThisWeek => '今週';

  @override
  String get dashboardPeriodLastWeek => '先週';

  @override
  String get dashboardPeriodThisMonth => '今月';

  @override
  String get dashboardPeriodLastMonth => '先月';

  @override
  String get dashboardPeriodThisQuarter => '今四半期';

  @override
  String get dashboardPeriodLastQuarter => '前四半期';

  @override
  String get dashboardPeriodThisYear => '今年';

  @override
  String get dashboardPeriodLastYear => '昨年';

  @override
  String get dashboardPeriodLast2Years => '過去 2 年';

  @override
  String get dashboardPeriodLast5Years => '過去 5 年';

  @override
  String get dashboardPeriodLast10Years => '過去 10 年';

  @override
  String get dashboardPeriodAll => 'すべて';

  @override
  String get periodPrevious => '前の期間';

  @override
  String get periodNext => '次の期間';

  @override
  String get periodChoose => '期間を選ぶ';

  @override
  String get periodLengthWeek => '週';

  @override
  String get periodLengthMonth => '月';

  @override
  String get periodLengthQuarter => '四半期';

  @override
  String get periodLengthYear => '年';

  @override
  String periodWeekLabel(int week, int year) {
    return '$year年 第$week週';
  }

  @override
  String get deltaComparisonPreviousWeek => '前週';

  @override
  String get deltaComparisonPreviousMonth => '前月';

  @override
  String get deltaComparisonPreviousQuarter => '前四半期';

  @override
  String get deltaComparisonPreviousYear => '前年';

  @override
  String get deltaComparisonPrevious2Years => '過去 2 年';

  @override
  String get deltaComparisonPrevious5Years => '過去 5 年';

  @override
  String get deltaComparisonPrevious10Years => '過去 10 年';

  @override
  String get deltaComparisonCustomPeriod => '前期間';

  @override
  String noChangeVsComparisonPeriod(String period) {
    return '$period と変化なし';
  }

  @override
  String newActivityVsComparisonPeriod(String period) {
    return '$period と比べて新しいアクティビティ';
  }

  @override
  String percentVsComparisonPeriod(
    String arrow,
    String percent,
    String period,
  ) {
    return '$arrow$percent% $period比';
  }

  @override
  String get dateRangeSeparator => '–';

  @override
  String get dateEllipsis => '…';

  @override
  String get projectionTitle => '予測';

  @override
  String get projectedBalance => '予測残高';

  @override
  String get visualization => '可視化';

  @override
  String get parameters => 'パラメーター';

  @override
  String predictedBalances(String period) {
    return '予測残高 · $period';
  }

  @override
  String get noAccountsLoaded => '口座が読み込まれていません';

  @override
  String get scenarioSummary => 'シナリオ概要';

  @override
  String nowAmount(String amount) {
    return '現在 $amount';
  }

  @override
  String get worstCase => '最悪ケース';

  @override
  String get expected => '予想';

  @override
  String get bestCase => '最良ケース';

  @override
  String get moveSliderToSeeImpact => 'スライダーを動かして影響を確認';

  @override
  String whatIfImpact(String amount, String period) {
    return '$period で +$amount';
  }

  @override
  String get projectionPeriod3Months => '3 か月';

  @override
  String get projectionPeriod6Months => '6 か月';

  @override
  String get projectionPeriod1Year => '1 年';

  @override
  String get projectionPeriod3Years => '3 年';

  @override
  String get projectionTypeSavings => '貯蓄率';

  @override
  String get projectionTypeCompound => '複利成長';

  @override
  String get projectionTypePortfolio => 'ポートフォリオ（変動あり）';

  @override
  String get projectionTypeCashflow => 'キャッシュフロー';

  @override
  String get projectionTypeSavingsDesc => '過去の純貯蓄からの線形予測';

  @override
  String get projectionTypeCompoundDesc => '複利と拠出による残高の成長';

  @override
  String get projectionTypePortfolioDesc => 'ボラティリティに基づく最悪/最良の予想リターン';

  @override
  String get projectionTypeCashflowDesc => '収入から支出を引いた自由調整';

  @override
  String get chartStyleFan => 'ファンチャート';

  @override
  String get chartStyleLines => '3 本線';

  @override
  String get chartStyleScenarios => 'シナリオカード';

  @override
  String get whatIfSpending => '仮想支出';

  @override
  String get annualReturn => '年間リターン';

  @override
  String get volatility => 'ボラティリティ';

  @override
  String projectionAlertLiability(String name, String balance) {
    return '最悪ケースでは、$name が予想より早く $balance に達する可能性があります。';
  }

  @override
  String get projectionAlertBelowZero => '最悪ケースの予測が選択期間内にゼロを下回ります。';

  @override
  String get projectionAlertActionLiability => '普通預金口座から資金を移すことを検討してください。';

  @override
  String get projectionAlertActionSpending => '自由支出を見直すか、貯蓄を増やしてください。';

  @override
  String get confirmTypeWord => '確認のため';

  @override
  String get confirmToConfirm => ' と入力:';

  @override
  String get confirmHint => '上の単語を入力…';

  @override
  String currencyPair(String name, String symbol) {
    return '$name ($symbol)';
  }

  @override
  String budgetSpentFraction(String spent, String total) {
    return '$spent / $total';
  }

  @override
  String get editAccount => '口座を編集';

  @override
  String get editAction => '編集';

  @override
  String get filterAllShort => 'すべて';

  @override
  String get filterAssetsShort => '資産';

  @override
  String get filterLiabilitiesShort => '負債';

  @override
  String get showInactiveAccounts => '無効な口座を表示';

  @override
  String get showInactiveAccountsShort => '無効';

  @override
  String get accountInactive => '無効';

  @override
  String get unknown => '不明';

  @override
  String showingTransactionsOfTotal(int loaded, int total) {
    return '$total 件中 $loaded 件を表示';
  }

  @override
  String transactionsCount(int count) {
    return '$count 件の取引';
  }

  @override
  String get oneTransaction => '1 件の取引';

  @override
  String deleteBudgetConfirmBody(String name) {
    return '予算「$name」を削除してもよろしいですか？履歴から元に戻せます。';
  }

  @override
  String get scrollForMore => 'スクロールして続きを表示…';

  @override
  String get noTransactionsMatchFilters => '現在のフィルターに一致する取引はありません。';

  @override
  String get category => 'カテゴリ';

  @override
  String get totalSpentPeriod => 'この期間の支出合計';

  @override
  String get totalIncomePeriod => 'この期間の収入合計';

  @override
  String get totalTransferredPeriod => 'この期間の振替合計';

  @override
  String get totalPeriod => 'この期間の合計';

  @override
  String get volatilityUncertainty => 'ボラティリティ / 不確実性';

  @override
  String get editTransaction => '取引を編集';

  @override
  String get newDeposit => '入金を作成';

  @override
  String get editDeposit => '入金を編集';

  @override
  String get newWithdrawal => '出金を作成';

  @override
  String get editWithdrawal => '出金を編集';

  @override
  String get newTransfer => '振替を作成';

  @override
  String get editTransfer => '振替を編集';

  @override
  String get revenueAccount => '収入口座';

  @override
  String get assetAccount => '資産口座';

  @override
  String get expenseAccount => '支出口座';

  @override
  String get expenseLabel => '支出';

  @override
  String get tallyIntoJars => '貯金箱へ';

  @override
  String tallyPaymentCount(int count) {
    return '$count件の支払い';
  }

  @override
  String tallyJarMoveCount(int count) {
    return '$count件の入金';
  }

  @override
  String get transactionTypeDeposit => '入金';

  @override
  String get transactionTypeWithdrawal => '出金';

  @override
  String get transactionTypeTransfer => '振替';

  @override
  String get dataAndLoading => 'データと読み込み';

  @override
  String get transactionPageSize => '1 ページあたりの取引数';

  @override
  String get transactionPageSizeDescription => 'スクロールするたびに読み込む取引数。取引一覧に適用されます。';

  @override
  String transactionPageSizeValue(int count) {
    return '1 ページ $count 件';
  }

  @override
  String get customDateRange => 'カスタム範囲';

  @override
  String get pickDates => '日付を選択';

  @override
  String get budgetStatusOnTrack => '順調';

  @override
  String get budgetStatusOver => '予算超過';

  @override
  String whatIfCutSpending(int percent) {
    return '自由支出を $percent% 削減したら？';
  }

  @override
  String get usesAveragePatterns => '取引から算出した平均的な収入・支出パターンを使用します。';

  @override
  String get historicalNetSavingsNote => '過去の純貯蓄に基づきます。不確実性を調整して帯の幅を変更できます。';

  @override
  String get accountFilterLabel => '口座';

  @override
  String get noTransactionsForBudget => 'この予算の取引はありません。';

  @override
  String get noTransactionsForAccount => 'この口座の取引はありません。';

  @override
  String get deleteAccount => '口座を削除';

  @override
  String deletePayeeConfirmBody(String name) {
    return '支払先「$name」を削除しますか？Firefly III は、この支払先とのすべての取引と、この支払先を使う定期取引も削除します。履歴から元に戻せます。';
  }

  @override
  String deleteAccountConfirmBody(String name) {
    return '口座「$name」を削除しますか？Firefly III は、この口座に関わるすべての取引と、この口座を使う定期取引も削除します。履歴から元に戻せます。';
  }

  @override
  String accountDeleted(String name) {
    return '口座「$name」を削除しました。';
  }

  @override
  String failedToDeleteAccount(String error) {
    return '口座の削除に失敗しました: $error';
  }

  @override
  String get budgetNameHint => '予算名';

  @override
  String budgetAmountWithSymbol(String symbol) {
    return '予算額（$symbol）';
  }

  @override
  String get chartLegendActual => '実績';

  @override
  String get chartLegendWorst => '最悪';

  @override
  String get chartLegendBest => '最良';

  @override
  String get chartLegendWorstBest => '最悪 ↔ 最良';

  @override
  String get today => '今日';

  @override
  String get mcpServer => 'MCP サーバー';

  @override
  String mcpStatusFailed(String error) {
    return '失敗: $error';
  }

  @override
  String mcpStatusRunning(int port) {
    return 'ポート $port で実行中';
  }

  @override
  String get mcpStatusStarting => '起動中…';

  @override
  String get mcpStatusNoKeys => 'エージェントキーがまだないため、サーバーは待機中です';

  @override
  String get mcpAgentKeys => 'エージェントキー';

  @override
  String get mcpAgentKeysHint =>
      'エージェントは Firefly III のトークンではなく FireRaccoon のキーで認証します。各キーは作成した人物として動作します。';

  @override
  String get mcpNoAgentKeys => 'エージェントキーはまだありません';

  @override
  String get mcpCreateKey => 'キーを作成';

  @override
  String get mcpKeyLabel => 'ラベル';

  @override
  String get mcpKeyLabelHint => 'Claude Desktop';

  @override
  String get mcpKeyIssuedTitle => 'エージェントキーをコピー';

  @override
  String get mcpForgetKey => 'このキーを忘れる';

  @override
  String get mcpPickKeyTitle => 'どのキーを使いますか？';

  @override
  String get mcpWithoutKey => 'キーなし';

  @override
  String get mcpShowKey => 'キーを表示';

  @override
  String get mcpKeyNotRecoverable =>
      'このキーは、キーを読み戻せるようになる前に作成されました。取り消して新しく作成してください。';

  @override
  String get mcpKeyIssuedBody =>
      'MCP クライアントの initialize.params.apiKey に貼り付けるか、FIRERACCOON_API_KEY に設定します。この一覧から後でもう一度開けます。';

  @override
  String get mcpCopyKey => 'コピー';

  @override
  String get mcpKeyCopied => 'エージェントキーをコピーしました';

  @override
  String get mcpRevokeKey => '取り消す';

  @override
  String get mcpRevokeKeyTitle => 'エージェントキーを取り消しますか？';

  @override
  String mcpRevokeKeyBody(String label) {
    return '$label はすぐに使えなくなり、開いている接続も切断されます。';
  }

  @override
  String mcpKeyCreatedAt(String date) {
    return '作成日 $date';
  }

  @override
  String mcpKeyRevokedAt(String date) {
    return '取り消し日 $date';
  }

  @override
  String get mcpServerCredentials => 'MCP サーバーの認証情報';

  @override
  String get mcpAddress => 'アドレス';

  @override
  String get mcpNotRunning => '停止中';

  @override
  String get mcpAuthParameter => '認証パラメーター';

  @override
  String get mcpTransportLabel => 'トランスポート';

  @override
  String get mcpTransportTcp => 'TCP（ローカルホストのみ）';

  @override
  String get mcpCopyConnection => '接続情報をコピー';

  @override
  String get mcpConnectionCopied => '接続情報をコピーしました';

  @override
  String mcpKeyLastUsedAt(String date) {
    return '最終使用日 $date';
  }

  @override
  String get mcpKeyNeverUsed => '未使用';

  @override
  String mcpKeyOwner(String name, String role) {
    return '$name（$role）として動作';
  }

  @override
  String get transactionDate => '日付';

  @override
  String get moreOptions => 'その他';

  @override
  String get foreignAmountLabel => '外貨金額';

  @override
  String get budgetLabel => '予算';

  @override
  String addedAt(String time) {
    return '$time に追加';
  }

  @override
  String budgetLeftHelper(String budget, String amount) {
    return '$budget、残り $amount';
  }

  @override
  String budgetOverHelper(String budget, String amount) {
    return '$budget、$amount 超過';
  }

  @override
  String budgetLeftHint(String budget, String amount, int days, String perDay) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日',
      one: '1日',
    );
    return '$budget の残りは $amount、残り $_temp0。1日あたり約 $perDay です。';
  }

  @override
  String get piggyBank => '貯金箱';

  @override
  String get noPiggyBank => '（貯金箱なし）';

  @override
  String get tags => 'タグ';

  @override
  String get addTag => 'タグを追加';

  @override
  String get subscription => 'サブスクリプション';

  @override
  String get interestDate => '利息日';

  @override
  String get attachments => '添付ファイル';

  @override
  String get notes => 'メモ';

  @override
  String get none => '（なし）';

  @override
  String get attachmentsNotSupported => 'このアプリでは添付ファイルはまだサポートされていません。';

  @override
  String get deleteTransaction => '取引を削除';

  @override
  String deleteTransactionConfirmBody(String description) {
    return '「$description」を削除してもよろしいですか？履歴から元に戻せます。';
  }

  @override
  String get transactionDeleted => '取引を削除しました。';

  @override
  String failedToDeleteTransaction(String error) {
    return '取引の削除に失敗しました: $error';
  }

  @override
  String get transactionSaved => '取引を保存しました。';

  @override
  String savedButLeftUnreconciled(String error) {
    return '保存しましたが、再度照合済みにできませんでした: $error。照合済みにチェックして保存してください。';
  }

  @override
  String failedToSaveTransaction(String error) {
    return '取引の保存に失敗しました: $error';
  }

  @override
  String get transactionDuplicated => '取引を複製しました。';

  @override
  String failedToDuplicateTransaction(String error) {
    return '取引の複製に失敗しました: $error';
  }

  @override
  String get duplicate => '複製';

  @override
  String get newTransaction => '新しい取引';

  @override
  String get transactionCreated => '取引を作成しました。';

  @override
  String failedToCreateTransaction(String error) {
    return '取引の作成に失敗しました: $error';
  }

  @override
  String get transactionFormIncomplete => '説明、金額、両方の口座を入力してください。';

  @override
  String get transactionInformation => '取引情報';

  @override
  String get addAnotherSplit => '分割を追加';

  @override
  String splitLabel(int number) {
    return '分割 $number';
  }

  @override
  String get removeSplit => '分割を削除';

  @override
  String splitCount(int count) {
    return '$count 件の分割';
  }

  @override
  String splitCategoriesCount(int count) {
    return '$count カテゴリ';
  }

  @override
  String get splitMainAmount => '合計金額';

  @override
  String get tooltipSplitMainAmount => '取引の合計金額。保存前に分割金額の合計がこれに一致する必要があります。';

  @override
  String splitTotalLabel(String amount) {
    return '分割合計: $amount';
  }

  @override
  String splitRemainder(String amount) {
    return '残り: $amount';
  }

  @override
  String splitsTotalMismatch(String expected) {
    return '分割金額の合計は $expected である必要があります。';
  }

  @override
  String get splitOptionalFields => '任意項目';

  @override
  String get foreignCurrency => '外貨';

  @override
  String get noSubscriptionsHint =>
      'サブスクリプションはまだありません。サブスクリプションページで作成して、定期支出をリンクしてください。';

  @override
  String get newTransferAction => '新しい振替';

  @override
  String get liabilitiesTitle => '負債';

  @override
  String get newIncome => '新しい収入';

  @override
  String get newIncomeRaccoon => '新しいゲット';

  @override
  String get create => '作成';

  @override
  String get accountCreated => '口座を作成しました。';

  @override
  String get liabilityCreated => '負債を作成しました。';

  @override
  String get budgetCreated => '予算を作成しました。';

  @override
  String failedToCreateAccount(String error) {
    return '口座の作成に失敗しました: $error';
  }

  @override
  String failedToCreateBudget(String error) {
    return '予算の作成に失敗しました: $error';
  }

  @override
  String get noLiabilitiesFound => '負債が見つかりません。';

  @override
  String get liabilityOwe => '残りの返済額';

  @override
  String get liabilityPaidBack => '返済済み';

  @override
  String get liabilityLimit => '利用限度額';

  @override
  String liabilityPaidInFullStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countか月連続で全額返済',
    );
    return '$_temp0';
  }

  @override
  String liabilityPaidBackOf(String percent, String total) {
    return '$totalのうち$percent%を返済済み';
  }

  @override
  String liabilityInterestAbout(String rate) {
    return '利息は約$rate';
  }

  @override
  String get liabilityExtraTitle => '毎月少し多めに払う';

  @override
  String liabilityBaselineNote(String amount) {
    return '10年で月$amountとして計算';
  }

  @override
  String get liabilityPaidOff => '完済';

  @override
  String get liabilityInterestLeft => 'これから払う利息';

  @override
  String get liabilitySoonerBy => '短縮';

  @override
  String get liabilityNeverPaidOff => 'この額では完済しません';

  @override
  String liabilityYears(int count) {
    return '$count年';
  }

  @override
  String liabilityMonths(int count) {
    return '$countか月';
  }

  @override
  String get liabilityYearByYear => '年ごとの残高';

  @override
  String get liabilityNoRate => '利率を入力すると返済計画が表示されます。';

  @override
  String get liabilityType => '負債の種類';

  @override
  String get liabilityTypeDebt => '借金';

  @override
  String get liabilityTypeLoan => 'ローン';

  @override
  String get liabilityTypeMortgage => '住宅ローン';

  @override
  String get liabilityDirection => '負債の方向';

  @override
  String get liabilityDirectionOwe => '自分が誰かに借りている';

  @override
  String get liabilityDirectionOwed => '誰かが自分に借りている';

  @override
  String get amountOwed => '借入額';

  @override
  String get debtStartDate => '借入開始日';

  @override
  String get interestRate => '金利';

  @override
  String get interestPeriod => '金利期間';

  @override
  String get interestPeriodDaily => '1 日あたり';

  @override
  String get includeInNetWorth => '純資産に含める';

  @override
  String get accountNumber => '口座番号';

  @override
  String get iban => 'IBAN';

  @override
  String get bic => 'BIC';

  @override
  String get liabilityCurrencyHelp => 'この負債口座のデフォルト通貨。';

  @override
  String get interestPeriodHelp => '表示のみ — Firefly III は金利を自動計算しません。';

  @override
  String failedToCreateLiability(String error) {
    return '負債の作成に失敗しました: $error';
  }

  @override
  String get navLiabilitiesRaccoon => '借金';

  @override
  String get newTransferActionRaccoon => '新しい隠し場所の移動';

  @override
  String get liabilitiesTitleRaccoon => '借金一覧';

  @override
  String tooltipOpenSection(String section) {
    return '$section を開く。';
  }

  @override
  String get tooltipOpenDashboard => '主要 KPI のダッシュボードを開く。';

  @override
  String get tooltipOpenAccounts => '口座と残高を開く。';

  @override
  String get tooltipOpenTransactions => 'すべての取引とフィルターを開く。';

  @override
  String get tooltipOpenBudgets => '予算と支出の進捗を開く。';

  @override
  String get tooltipOpenPiggyBanks => '貯蓄目標と貯金箱を開く。';

  @override
  String get tooltipOpenExpenses => '支出分析と内訳を開く。';

  @override
  String get tooltipOpenIncome => '収入分析とトレンドを開く。';

  @override
  String get tooltipOpenTransfers => '振替分析と履歴を開く。';

  @override
  String get tooltipOpenLiabilities => '負債と借金の概要を開く。';

  @override
  String get tooltipOpenProjection => '予測シナリオと見通しを開く。';

  @override
  String get tooltipOpenPrognosis => '月末の口座残高見通しを開く。';

  @override
  String get projectionTabLongTerm => '長期予測';

  @override
  String get tooltipOpenSettings => 'アプリ設定と Firefly 接続を開く。';

  @override
  String get tooltipToggleSidebar => 'サイドバーを展開または折りたたむ。';

  @override
  String get tooltipSearchTransactions => '現在のページでテキスト検索。';

  @override
  String get tooltipToggleViewMode => 'リスト表示とグリッド表示を切り替える。';

  @override
  String get refreshFromFirefly => '更新';

  @override
  String get tooltipRefreshFromFirefly => 'Firefly III からデータを再取得';

  @override
  String get viewModeCards => 'カード';

  @override
  String get viewModeRows => '行';

  @override
  String get viewModeTightRows => 'タイト行';

  @override
  String get columnSelection => '列の選択';

  @override
  String get columnDate => '日付';

  @override
  String get columnAccount => '口座';

  @override
  String get columnType => '種別';

  @override
  String get columnPayee => '支払先';

  @override
  String get columnDescription => 'メモ';

  @override
  String get columnCategory => 'カテゴリ';

  @override
  String get columnBudget => '予算';

  @override
  String get columnAmount => '金額';

  @override
  String get columnReconciled => '照合済み';

  @override
  String get columnBalance => '残高';

  @override
  String get tooltipTransactionType => '取引の種類を選択。';

  @override
  String get tooltipFieldDescription => 'この取引で何が起きたか。';

  @override
  String get tooltipFieldSourceAccount => 'お金の送り元口座。';

  @override
  String get tooltipFieldDestinationAccount => 'お金の送り先口座。';

  @override
  String get tooltipSwapTransferAccounts => '2つの口座を入れ替えます。';

  @override
  String get tooltipTurnDirectionRound => '向きを入れ替えます。お金の流れが逆になります。';

  @override
  String get disconnectConfirmTitle => 'Firefly III の接続を解除';

  @override
  String get connectionFailedNotFirefly =>
      'そのアドレスは応答しましたが、Firefly III の API ではありません。サーバー URL を確認してください。画面用のアドレスやサインインページは、どのパスでもウェブページを返します。';

  @override
  String get connectionFailedUnauthorized =>
      'サーバーは応答し、トークンを拒否しました。個人アクセストークンを確認してください。';

  @override
  String get connectionFailedUnreachable =>
      'そのサーバーに接続できませんでした。アドレスと稼働状況を確認してください。';

  @override
  String connectionFailedServer(String status) {
    return 'サーバーがエラーを返しました（HTTP $status）。ログを確認してから、もう一度お試しください。';
  }

  @override
  String get connectionFailedInsecure =>
      'これは平文の http:// アドレスです。意図している場合は「HTTP 接続を許可」を有効にしてください。';

  @override
  String get disconnectConfirmMessage =>
      'このデバイスのキーチェーンからサーバー URL と個人アクセストークンを削除します。再接続するには再度入力する必要があります。';

  @override
  String get tooltipFieldDate => '取引の日付と時刻。';

  @override
  String get tooltipFieldAmount => '選択した通貨での主な金額。';

  @override
  String get tooltipFieldForeignAmount => '別通貨での任意金額。';

  @override
  String get tooltipFieldForeignCurrency => '外貨金額に使用する通貨。';

  @override
  String get tooltipFieldBudget => 'この分割を予算に割り当てる。';

  @override
  String get tooltipFieldCategory => 'レポートとフィルター用のカテゴリ。';

  @override
  String get tooltipFieldPiggyBank => 'この分割を貯金箱にリンク。';

  @override
  String get tooltipFieldTags => 'すばやく絞り込むためのタグ。Enter で追加し、× で外します。';

  @override
  String get tooltipFieldSubscription => 'この分割をサブスクリプションにリンク。';

  @override
  String get tooltipFieldInterestDate => '任意の利息日または記帳日。';

  @override
  String get tooltipFieldAttachments => '添付ファイルは表示されますが、まだアップロードできません。';

  @override
  String get tooltipFieldNotes => '将来の参照用の追加詳細。';

  @override
  String get tooltipAddSplit => 'この取引に分割を追加。';

  @override
  String get tooltipRemoveSplit => 'この分割行を削除。';

  @override
  String get tooltipCancelTransaction => '変更を破棄して閉じる。';

  @override
  String get tooltipSaveTransaction => 'この取引を保存。';

  @override
  String get tooltipCancel => '変更を破棄して保存せずに閉じる。';

  @override
  String get tooltipSave => '変更を保存。';

  @override
  String get tooltipCreate => '新しい項目を作成。';

  @override
  String get tooltipConfirmDelete => 'この項目を完全に削除。';

  @override
  String get tooltipConfirmChallenge => '削除を確認するためにチャレンジワードを入力。';

  @override
  String get tooltipExpandDetails => '詳細を表示。';

  @override
  String get tooltipCollapseDetails => '追加詳細を非表示。';

  @override
  String get tooltipClearDate => '選択した日付を削除。';

  @override
  String get tooltipAccountName => '一覧とレポートに表示される名前。';

  @override
  String get tooltipAccountCurrentBalance => '本日時点の Firefly からの現在残高。';

  @override
  String get tooltipAccountEndOfMonthBalance =>
      '選択した日付の予測残高（予定取引、繰り返し取引、請求書を含む）。';

  @override
  String get tooltipBalanceDatePick => '別の日付の残高を表示';

  @override
  String get tooltipBalanceDateReset => '今月末に戻す';

  @override
  String get tooltipBalanceBeyondForecast => '予測はこの日付まで届いていないため、これは最後の予測値です。';

  @override
  String get tooltipRecordedBalance => 'この日付までに台帳が保持している残高（先付けされた取引を含む）。';

  @override
  String get tooltipBudgetName => 'この支出予算の名前。';

  @override
  String get tooltipBudgetAmount => 'この予算期間の上限額。';

  @override
  String get tooltipSubscriptionName => '定期請求またはサブスクリプションの名前。';

  @override
  String get tooltipSubscriptionCurrency => '予想金額に使用する通貨。';

  @override
  String get tooltipSubscriptionAmountMin => '期間あたりの最低予想請求額。';

  @override
  String get tooltipSubscriptionAmountMax => '期間あたりの最高予想請求額。';

  @override
  String get tooltipSubscriptionStartDate => 'サブスクリプションの開始日または最初の記録日。';

  @override
  String get tooltipSubscriptionRepeats => 'このサブスクリプションの繰り返し頻度。';

  @override
  String get tooltipSubscriptionSkip => '次回請求までにスキップする回数。';

  @override
  String get tooltipSubscriptionEndDate => 'このサブスクリプションが終了する任意の日付。';

  @override
  String get tooltipSubscriptionExtensionDate => '請求を延長または一時停止する任意の日付。';

  @override
  String get tooltipSubscriptionGroup => 'サブスクリプション整理用の任意グループラベル。';

  @override
  String get tooltipSubscriptionActive => 'このサブスクリプションが現在有効かどうか。';

  @override
  String get tooltipPiggyBankName => 'この貯蓄目標の名前。';

  @override
  String get tooltipPiggyBankTargetAmount => '合計で貯めたい金額。';

  @override
  String get tooltipPiggyBankCurrency => '目標と追跡貯蓄の通貨。';

  @override
  String get tooltipPiggyBankAccounts => 'この目標にカウントする口座の残高。';

  @override
  String tooltipPiggyBankAccount(String name) {
    return 'この貯金箱に $name を含める。';
  }

  @override
  String get tooltipPiggyBankStartDate => 'この目標の追跡を開始した日。';

  @override
  String get tooltipPiggyBankTargetDate => '目標達成の任意の期限。';

  @override
  String get tooltipPiggyBankGroup => '貯金箱整理用の任意グループラベル。';

  @override
  String get tooltipThemeLight => 'ライトカラースキームを使用。';

  @override
  String get tooltipThemeDark => 'ダークカラースキームを使用。';

  @override
  String get tooltipThemePaletteClassic => 'Firefly 風のクラシックパレット。';

  @override
  String get tooltipThemePaletteSpectrum => '鮮やかな多色カテゴリパレット。';

  @override
  String get tooltipThemePaletteRaccoon => '遊び心のあるアライグマテーマパレット。';

  @override
  String get tooltipThemeAccent => 'ボタン、リンク、ハイライトのアクセントカラー。';

  @override
  String tooltipThemeAccentOption(String name) {
    return '$name をアクセントカラーとして使用。';
  }

  @override
  String get tooltipThemeDone => '閉じて選択したテーマを保持。';

  @override
  String get repeatIntervalLabel => '間隔';

  @override
  String get repeatIntervalHelp => '繰り返しの頻度（例: 3 か月ごと）。';

  @override
  String repeatEveryNDays(int count) {
    return '$count 日ごと';
  }

  @override
  String repeatEveryNWeeks(int count) {
    return '$count 週ごと';
  }

  @override
  String repeatEveryNMonths(int count) {
    return '$count か月ごと';
  }

  @override
  String repeatEveryNYears(int count) {
    return '$count 年ごと';
  }

  @override
  String get writeAheadDays => '定期取引を事前に作成';

  @override
  String get writeAheadDaysDescription => '今後の定期取引をこの日数分先に作成します。';

  @override
  String get writeAheadOff => 'オフ';

  @override
  String writeAheadNDays(int count) {
    return '$count 日';
  }

  @override
  String get plannedLabel => '予定';

  @override
  String get navHistory => '履歴';

  @override
  String get navHistoryRaccoon => '作戦リプレイ';

  @override
  String get tooltipOpenHistory => '元に戻す/やり直し履歴を開く。';

  @override
  String get tooltipUndo => '最後の操作を元に戻す。';

  @override
  String get tooltipRedo => '最後に元に戻した操作をやり直す。';

  @override
  String get undo => '元に戻す';

  @override
  String get redo => 'やり直す';

  @override
  String get clear => 'クリア';

  @override
  String get advanced => '詳細';

  @override
  String get undoHistorySize => '元に戻す/やり直し履歴のサイズ';

  @override
  String undoHistoryStoredEntries(int count, int limit) {
    return '保存済みエントリ: $count / $limit';
  }

  @override
  String get openHistoryScreen => '履歴画面を開く';

  @override
  String undoHistoryLimitRange(int min, int defaultValue, int max) {
    return '最小 $min  •  デフォルト $defaultValue  •  最大 $max';
  }

  @override
  String get searchHistory => '履歴を検索';

  @override
  String get allActions => 'すべての操作';

  @override
  String get noHistoryEntriesMatchFilters => 'フィルターに一致する履歴エントリはありません。';

  @override
  String get historyEntryWhatChanged => '変更内容';

  @override
  String get historyEntryNothingRecorded => 'この変更には記録がありません。';

  @override
  String get historyEntryRevert => 'この変更を取り消す';

  @override
  String get historyEntryReverted => '変更を取り消しました';

  @override
  String historyEntryRevertFailed(String error) {
    return 'この変更を取り消せませんでした: $error';
  }

  @override
  String historyEntryCleared(String before) {
    return '$before（消去）';
  }

  @override
  String historyExportedTo(String path) {
    return '履歴を $path にエクスポートしました';
  }

  @override
  String get historyExportedAndShared => '履歴をエクスポートして共有シートを開きました';

  @override
  String get exportJson => 'JSON をエクスポート';

  @override
  String get jumpToCurrent => '現在に移動';

  @override
  String get historyExportSubject => '履歴エクスポート';

  @override
  String get historyExportText => 'FireRaccoon 履歴エクスポート';

  @override
  String get historySectionToday => '今日';

  @override
  String get historySectionYesterday => '昨日';

  @override
  String get historySectionOlder => 'それ以前';

  @override
  String get historyStateUndone => '取り消し済み';

  @override
  String get historyStateLatest => '最新';

  @override
  String get historyYouAreHere => '現在の位置';

  @override
  String historyEntriesCount(int count, int limit) {
    return '$count / $limit';
  }

  @override
  String get historyUndoExplainer =>
      '気が変わりましたか？元に戻すと一度に一つずつ戻り、アプリを再起動した後も有効です。やり直すと再び進みます。';

  @override
  String historyKeepLimitTitle(int count) {
    return '直近 $count 件の変更を保持中';
  }

  @override
  String historyKeepLimitStored(int count) {
    return '現在 $count 件を保存しています。上限は設定で変更できます。';
  }

  @override
  String get historyOpenSettings => '設定を開く';

  @override
  String get undoActionTypeThemeMode => 'テーマモード';

  @override
  String get undoActionTypeThemePalette => 'テーマパレット';

  @override
  String get undoActionTypeThemeAccent => 'テーマアクセント';

  @override
  String get undoActionTypeThemeFunMode => 'ファンモード';

  @override
  String get undoActionTypeLocale => '言語';

  @override
  String get undoActionTypeViewMode => '表示モード';

  @override
  String get undoActionTypeTransactionPageSize => '取引ページサイズ';

  @override
  String get undoActionTypePrognosisHorizon => '予測期間';

  @override
  String get undoActionTypePrognosisInclusion => '予測の含める項目';

  @override
  String get undoActionTypePrognosisMarginPercent => '予測マージン';

  @override
  String get undoActionTypeAccountCreate => '口座を作成';

  @override
  String get undoActionTypeAccountUpdate => '口座を更新';

  @override
  String get undoActionTypeAccountDelete => '口座を削除';

  @override
  String get undoActionTypeBudgetCreate => '予算を作成';

  @override
  String get undoActionTypeBudgetUpdate => '予算を更新';

  @override
  String get undoActionTypeBudgetDelete => '予算を削除';

  @override
  String get undoActionTypeTransactionCreate => '取引を作成';

  @override
  String get undoActionTypeTransactionUpdate => '取引を更新';

  @override
  String get undoActionTypeTransactionDelete => '取引を削除';

  @override
  String get undoActionTypeBillCreate => 'サブスクリプションを作成';

  @override
  String get undoActionTypeBillUpdate => 'サブスクリプションを更新';

  @override
  String get undoActionTypeBillDelete => 'サブスクリプションを削除';

  @override
  String get undoActionTypeRecurrenceCreate => '定期取引を作成';

  @override
  String get undoActionTypeRecurrenceUpdate => '定期取引を更新';

  @override
  String get undoActionTypeRecurrenceDelete => '定期取引を削除';

  @override
  String get undoActionTypePiggyBankCreate => '貯金箱を作成';

  @override
  String get undoActionTypePiggyBankUpdate => '貯金箱を更新';

  @override
  String get undoActionTypePiggyBankDelete => '貯金箱を削除';

  @override
  String get undoActionTypeLiabilityCreate => '負債を作成';

  @override
  String get searchHintTitle => '入力して検索';

  @override
  String get searchHintSubtitle => '説明、口座、カテゴリ、タグ、メモ、金額で検索できます。';

  @override
  String get noSuggestions => '該当する候補がありません';

  @override
  String get invalidAmount => '金額は0より大きい有効な数値である必要があります。';

  @override
  String get invalidForeignAmount => '外貨金額は0より大きい有効な数値である必要があります。';

  @override
  String get exportFireflyData => 'Firefly データをバックアップ';

  @override
  String get exportFireflyDataDescription =>
      'Firefly のデータのスナップショットを JSON ファイルに保存します。口座、各分割を含む取引、予算、カテゴリ、タグ、請求、貯金箱、繰り返しルール、通貨。\n\nこれは完全なバックアップではありません。Firefly III にバックアップ機能はなく、API 経由で通信するアプリはデータベースやインスタンスキーには到達できません。添付ファイルは一覧のみで、中身は含まれません。動作する Firefly を復元するにはサーバー上で取得したボリュームアーカイブが必要です。デプロイガイドを参照してください。';

  @override
  String fireflyDataExportedTo(String path) {
    return 'Firefly データを $path にエクスポートしました';
  }

  @override
  String get missingInformation => '未入力の項目';

  @override
  String get missingDescription => '説明を入力してください。';

  @override
  String get missingAmount => '金額を入力してください。';

  @override
  String get numberFormat => '数値の形式';

  @override
  String get dateFormat => '日付の形式';

  @override
  String get followsLanguage => '言語に合わせる';

  @override
  String get followsSystem => 'システムに合わせる';

  @override
  String get formattingDescription => '金額と日付の表記です。アプリの言語とは別に選べます。';

  @override
  String get selectNumberFormat => '数値の形式';

  @override
  String get selectDateFormat => '日付の形式';

  @override
  String get recentProblems => '最近の問題';

  @override
  String get recentProblemsDescription =>
      'アプリの起動後に失敗したものを、新しい順に下へ並べます。コピーするまで、ここの内容が端末の外に出ることはありません。';

  @override
  String get noRecentProblems => 'アプリの起動後に失敗したものはありません。';

  @override
  String get copyProblems => 'コピー';

  @override
  String get clearProblems => '消去';

  @override
  String problemsCopied(int count) {
    return '$count 行をコピーしました。';
  }

  @override
  String get missingForeignAmount => '外貨の金額を入力してください。';

  @override
  String get missingAccounts => '送金元口座と送金先口座の両方を選択してください。';

  @override
  String get appUsers => 'アプリユーザー';

  @override
  String get enableAppUsers => 'アプリユーザーを有効にする';

  @override
  String get enableAppUsersDescription =>
      'このアプリを使い、口座の持ち分を持つ世帯のメンバーを追加します。Firefly III のデータは全員で共有します。';

  @override
  String get createAdmin => '管理者アカウントを作成';

  @override
  String get createAdminDescription => '最初の人が管理者になります。ほかの人はあとから追加できます。';

  @override
  String get addUser => 'ユーザーを追加';

  @override
  String get editUser => 'ユーザーを編集';

  @override
  String get deleteUser => 'ユーザーを削除';

  @override
  String get role => '役割';

  @override
  String get roleAdmin => '管理者';

  @override
  String get roleUser => 'ユーザー';

  @override
  String get roleViewer => '閲覧者';

  @override
  String get roleAdminDescription => 'Firefly の設定と人の管理を含む、すべての操作ができます。';

  @override
  String get roleUserDescription => '財務データを追加・編集できます。';

  @override
  String get roleViewerDescription => '閲覧のみ可能です。';

  @override
  String get requireLogin => '起動のたびにログインを要求する';

  @override
  String get requireLoginDescription =>
      'オンにすると、起動のたび、および 15 分間操作がないときにパスワード（または生体認証）が必要です。オンにする前に、全員がパスワードを設定する必要があります。';

  @override
  String get switchUser => '人を切り替える';

  @override
  String get selectUserSubtitle => '使用するプロフィールを選んでください。パスワードのある人は入力が必要です。';

  @override
  String enterPersonPassword(String name) {
    return '$name のパスワード';
  }

  @override
  String get assignPerson => '関連付けられた人物';

  @override
  String get noPersonAssigned => 'なし';

  @override
  String get myAccount => 'マイアカウント';

  @override
  String get changePassword => 'パスワードを変更';

  @override
  String get setPassword => 'パスワードを設定';

  @override
  String get clearPassword => 'パスワードを削除';

  @override
  String get passwordOptionalHint =>
      '任意です。空欄なら設定しません。パスワードでのログインを有効にする場合のみ必須です。';

  @override
  String get currentPassword => '現在のパスワード';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get confirmNewPassword => '新しいパスワードの確認';

  @override
  String get logout => 'ログアウト';

  @override
  String get login => 'ログイン';

  @override
  String get username => 'ユーザー名';

  @override
  String get password => 'パスワード';

  @override
  String get loginSubtitle => '続行するにはログインしてください。';

  @override
  String get loginMissingFields => 'ユーザー名とパスワードを入力してください。';

  @override
  String get loginInvalidCredentials => 'ユーザー名またはパスワードが正しくありません。';

  @override
  String get signInWithPassword => 'パスワードでログインする';

  @override
  String get backToProfiles => 'プロフィール一覧に戻る';

  @override
  String get passwordTooWeak => 'パスワードは 10 文字以上で、大文字、小文字、数字、記号をそれぞれ含める必要があります。';

  @override
  String get passwordRequirements => '10 文字以上で、大文字、小文字、数字、記号を含めてください。';

  @override
  String passwordMissingRequirements(String requirements) {
    return 'パスワードに不足しているもの: $requirements。';
  }

  @override
  String get passwordReqMinLength => '10 文字以上';

  @override
  String get passwordReqUpper => '大文字';

  @override
  String get passwordReqLower => '小文字';

  @override
  String get passwordReqDigit => '数字';

  @override
  String get passwordReqSpecial => '記号';

  @override
  String get passwordPwned => 'このパスワードは既知の情報漏えいに含まれています。別のものを選んでください。';

  @override
  String get passwordsDoNotMatch => 'パスワードが一致しません。';

  @override
  String get usernameTaken => 'このユーザー名はすでに使用されています。';

  @override
  String get currentPasswordIncorrect => '現在のパスワードが正しくありません。';

  @override
  String get userCreated => 'ユーザーを作成しました。';

  @override
  String get userUpdated => 'ユーザーを更新しました。';

  @override
  String get userDeleted => 'ユーザーを削除しました。';

  @override
  String get passwordChanged => 'パスワードを更新しました。';

  @override
  String get passwordCleared => 'パスワードを削除しました。';

  @override
  String get deleteUserConfirmTitle => 'ユーザーを削除';

  @override
  String deleteUserConfirmMessage(String username) {
    return '$username とその口座の持ち分を削除します。Firefly III のデータには影響しません。';
  }

  @override
  String signedInAs(String username) {
    return '$username としてサインイン中';
  }

  @override
  String get usernameRequired => 'ユーザー名を入力してください。';

  @override
  String get unlockWithBiometrics => '生体認証でロック解除';

  @override
  String get unlockWithBiometricsDescription =>
      'ログイン画面で Face ID、Touch ID、指紋、または端末の PIN を使います。';

  @override
  String get biometricUnlockReason => 'FireRaccoon のロックを解除';

  @override
  String get biometricEnableReason => '生体認証のロック解除を有効にするには確認してください';

  @override
  String get biometricUnlockFailed => '生体認証によるロック解除がキャンセルされたか失敗しました。';

  @override
  String get biometricTouchReader => '指紋リーダーに触れてください';

  @override
  String get peopleMissingPasswordsTitle => 'パスワードが必要です';

  @override
  String peopleMissingPasswordsMessage(String names) {
    return 'パスワードでのログインを有効にする前に、次の人物のパスワードを設定してください: $names。';
  }

  @override
  String get hasPassword => 'パスワード設定済み';

  @override
  String get noPasswordSet => 'パスワードなし';

  @override
  String get cropAvatarTitle => '写真を調整';

  @override
  String get saveAvatar => '写真を保存';

  @override
  String get chooseAvatar => 'プロフィール写真';

  @override
  String get uploadAvatar => '写真をアップロード';

  @override
  String get avatarPresets => 'アライグマのプリセット';

  @override
  String get avatarTooSmall => '画像が小さすぎます（最小 10 KB）。';

  @override
  String get avatarTooLarge => '画像が大きすぎます（最大 5 MB）。';

  @override
  String get avatarInvalidFormat => '画像を読み込めませんでした。JPG または PNG ファイルを使ってください。';

  @override
  String get personAppearance => '外観';

  @override
  String get personLanguage => '言語';

  @override
  String get allPeople => '全員';

  @override
  String get filterByPersonTooltip => '人物で絞り込む';

  @override
  String get peopleAndOwnership => '人物';

  @override
  String get peopleAndOwnershipSubtitle => 'プロフィール、役割、パスワード、口座の所有者';

  @override
  String get addPerson => '人物を追加';

  @override
  String get editPerson => '人物を編集';

  @override
  String get deletePerson => '人物を削除';

  @override
  String get cannotDeleteOnlyAdmin => '唯一の管理者は削除できません。先に別の人を管理者にしてください。';

  @override
  String get cannotDemoteOnlyAdmin => '唯一の管理者は降格できません。先に別の人を管理者にしてください。';

  @override
  String get personName => '人物名';

  @override
  String get selectOwners => '所有者を割り当て';

  @override
  String get customSplit => '割合を指定して分割';

  @override
  String get accountAssignments => '口座の割り当てと分割比率';

  @override
  String get colorBadge => 'カラーバッジ';

  @override
  String get settingsBackup => 'バックアップと復元';

  @override
  String get exportSettingsDisclosureTitle => 'ファイルに含まれるもの';

  @override
  String get exportSettingsDisclosure =>
      '含まれるもの:\n• 人物、その役割、口座の割り当て\n• 口座の分類、レイアウト、各種設定\n• 予測の設定と Firefly の URL\n\n含まれないもの:\n• MCP エージェントキー。キーはこの端末から出ないため、エージェントには実行する場所で発行したキーが必要です。\n• Firefly のデータ本体（口座、取引、予算）。これは Firefly III に残ります。\n• カスタムのプロフィール写真と生体認証によるロック解除\n• Firefly の API トークンとパスワードのハッシュ。次の画面でバックアップ用パスフレーズを設定した場合のみ、暗号化してファイルに含めます';

  @override
  String get exportSettingsContinue => 'エクスポート';

  @override
  String get exportSettings => '設定をエクスポート';

  @override
  String get exportSettingsDescription =>
      '人物とその役割、口座の割り当てと分類、レイアウト、各種設定、予測の設定、Firefly の URL を JSON ファイルに保存します。\n\n除外されるもの: この端末から出ない MCP エージェントキー、Firefly III に残る Firefly のデータ本体（口座、取引、予算）、カスタムのプロフィール写真、生体認証によるロック解除。Firefly の API トークンとパスワードのハッシュは、バックアップ用パスフレーズを設定して暗号化した場合のみ含まれます。';

  @override
  String get importSettings => '設定をインポート';

  @override
  String get importSettingsDescription =>
      'この端末の内容を、以前にエクスポートしたファイルで置き換えます。対象は人物とその役割、口座の割り当てと分類、レイアウト、各種設定、予測の設定、ファイルに含まれていれば Firefly の接続です。\n\n実行後、所有者がいなくなった MCP エージェントキーは削除されます。人物を設定する前に作成したキーは「この端末」のものなので、人物をインポートすると削除され、そのキーを使うエージェントは動かなくなります。\n\nカスタムのプロフィール写真と生体認証によるロック解除は復元されません。ファイルに持ち運べるパスワードのハッシュがあり、そのパスフレーズを入力しない限り、パスワードログインはオフのままです。';

  @override
  String get importConnectionTitle => 'これはあなたのサーバーですか？';

  @override
  String importConnectionMessage(String url) {
    return 'このバックアップは、接続先アドレスを保護していなかった古いバージョンで作成されました。Firefly III のトークンは次の宛先に送信されます:\n\n$url\n\nあなたのサーバーである場合のみ続行してください。';
  }

  @override
  String get importSettingsConfirmTitle => '設定を上書きしますか？';

  @override
  String get importSettingsConfirmMessage =>
      'この端末で置き換えられるもの:\n• 人物、その役割、口座の割り当て\n• 口座の分類\n• レイアウト: サイドメニュー、列、表示モード、行の密度\n• テーマ、言語、ダッシュボードの期間、ページサイズ、先行入力の日数、元に戻す上限\n• 予測の設定\n• ファイルにあれば Firefly の接続\n\n削除されるもの:\n• 実行後に所有者がいなくなる MCP エージェントキー。人物を設定する前に作成したキーは「この端末」のものなので削除され、そのキーを使うエージェントは動かなくなり、新しいキーが必要です。\n\n復元されないもの:\n• カスタムのプロフィール写真と生体認証によるロック解除\n• パスワードログイン。ファイルに持ち運べるパスワードのハッシュがあり、そのパスフレーズを入力した場合を除きます';

  @override
  String get backupPassphraseExportTitle => 'バックアップを保護';

  @override
  String get backupPassphraseExportMessage =>
      'このファイル内の Firefly API トークンとパスワードのハッシュを暗号化するパスフレーズを決めてください。インポート時にも同じパスフレーズが必要です。';

  @override
  String get backupPassphraseImportTitle => 'バックアップのロックを解除';

  @override
  String get backupPassphraseImportMessage =>
      'この設定ファイルをエクスポートしたときのパスフレーズを入力してください。';

  @override
  String get backupPassphrase => 'バックアップ用パスフレーズ';

  @override
  String get backupPassphraseRequired => 'バックアップ用パスフレーズを入力してください。';

  @override
  String get backupPassphraseShow => 'パスフレーズを表示';

  @override
  String get backupPassphraseHide => 'パスフレーズを隠す';

  @override
  String settingsExportedTo(String path) {
    return '設定を $path にエクスポートしました';
  }

  @override
  String get settingsImported => '設定をインポートしました。';

  @override
  String settingsImportFailed(String error) {
    return '設定をインポートできませんでした: $error';
  }

  @override
  String get settingsExportSubject => 'FireRaccoon の設定';

  @override
  String get settingsExportText => 'FireRaccoon の設定バックアップ';

  @override
  String get recordedBalance => '記録済み';

  @override
  String get upcoming => '今後';

  @override
  String get fireflyBackups => 'Firefly のバックアップ';

  @override
  String get fireflyBackupsHint =>
      'バックアップは Firefly API が渡すもの、つまり口座、取引、予算、請求、貯金箱、繰り返し、添付ファイルに加えて、ルールと予算上限の唯一の写しである Firefly 自身のエクスポートを控えます。データベースやインスタンスキーには届かないため、壊れたインスタンスの復旧にはボリュームのアーカイブが必要です。';

  @override
  String get backupTakeNow => 'バックアップを取る';

  @override
  String backupReading(String stage) {
    return '$stage を読み込み中…';
  }

  @override
  String get backupNone => 'バックアップはまだありません';

  @override
  String get backupUnavailableHere => 'このビルドにはバックアップの置き場所がないため、ここでは取れません。';

  @override
  String get backupKeptInBrowser =>
      'バックアップはこのブラウザに保存されます。サイトデータを消去すると失われるため、大切なものはダウンロードしてください。';

  @override
  String get backupIncomplete => '欠けている部分があります';

  @override
  String backupSize(int files, String kilobytes) {
    return '$files ファイル、$kilobytes kB';
  }

  @override
  String backupCountsSummary(int transactions, int accounts) {
    return '取引 $transactions 件、口座 $accounts 件';
  }

  @override
  String get backupDeleteTitle => 'このバックアップを削除しますか？';

  @override
  String backupDeleteBody(String id) {
    return '$id は中身ごと消え、ほかに写しはありません。';
  }

  @override
  String get backupPrune => '古いバックアップを削除';

  @override
  String get backupPruneTitle => '次より古いバックアップを削除';

  @override
  String backupPruneDays(int count) {
    return '$count日';
  }

  @override
  String get backupPruneYear => '1年';

  @override
  String get backupPruneCustom => '日数';

  @override
  String backupPrunePreview(int count, String kilobytes) {
    return '$count件のバックアップ、$kilobytes kB。最新の完全なバックアップは常に残ります。';
  }

  @override
  String get backupPruneNothing => '最新の完全なバックアップ以外に、それほど古いバックアップはありません。';

  @override
  String backupSelected(int count) {
    return '$count件選択';
  }

  @override
  String get backupSelectAll => 'すべて選択';

  @override
  String get backupDownloadSelected => 'ダウンロード';

  @override
  String backupDeleteManyTitle(int count) {
    return '$count件のバックアップを削除しますか？';
  }

  @override
  String backupDeleteManyBody(String kilobytes) {
    return '$kilobytes kBが削除され、他にコピーはありません。';
  }

  @override
  String backupsDeleted(int deleted, int failed) {
    return '$deleted件削除、$failed件失敗';
  }

  @override
  String backupTaken(String id) {
    return 'バックアップ $id を取りました';
  }

  @override
  String backupFailed(String error) {
    return 'バックアップを取れませんでした: $error';
  }

  @override
  String get backupSaveSnapshot => 'スナップショットを保存';

  @override
  String backupSavedTo(String path) {
    return 'スナップショットを $path に保存しました';
  }

  @override
  String get backupRestore => '復元';

  @override
  String get backupRestoreTitle => 'このバックアップから復元しますか？';

  @override
  String get backupRestorePlanning => '何が変わるかを確認しています…';

  @override
  String get backupRestoreNothing => '戻すものはありません。台帳はすでにこのバックアップと一致しています。';

  @override
  String backupRestoreSummary(int creates, int updates, int deletes) {
    return '戻す $creates 件、上書きする $updates 件、削除する $deletes 件。';
  }

  @override
  String get backupRestoreDeletes => 'このバックアップ以降に追加された行も削除する';

  @override
  String get backupRestoreNote =>
      '戻した行には新しい識別子が付き、書き込む前に新しいバックアップを取ります。ルール、予算上限、通貨は API では書き戻せません。';

  @override
  String backupRestoreDone(int applied, int failed) {
    return '$applied 件を復元、$failed 件が失敗';
  }

  @override
  String backupRestoreFailed(String error) {
    return '復元できませんでした: $error';
  }

  @override
  String get backupRestoreWrongLedger =>
      'このバックアップは別の Firefly ユーザーが取ったものなので、ここには復元できません。';

  @override
  String backupRestoring(int done, int total) {
    return '$total 件中 $done 件を復元中';
  }

  @override
  String get backupTakeProtected => '保護されたバックアップを取る';

  @override
  String get backupEncryptedBadge => 'パスワード保護';

  @override
  String get backupPasswordNeeded => 'このバックアップはパスワードで保護されています。';

  @override
  String get backupPasswordWrong => 'そのパスワードではこのバックアップを開けません。';

  @override
  String get backupVerify => '検証';

  @override
  String get backupVerifyIntact => '問題なし。台帳とも一致しています';

  @override
  String backupVerifyDrifted(int creates, int updates, int deletes) {
    return '問題なし。台帳は変わっています: 不足 $creates 件、変更 $updates 件、追加 $deletes 件。';
  }

  @override
  String backupVerifyBroken(int count, String first) {
    return 'このバックアップには $count 件の問題があります: $first';
  }

  @override
  String get backupOpen => '開く';

  @override
  String get notConnectedTitle => 'おっと、サーバーがまだありません';

  @override
  String get notConnectedBody =>
      'FireRaccoon は Firefly III に接続していないため、表示できるものがありません。サーバーを接続すると、口座がここに表示されます。';

  @override
  String get notConnectedAction => '設定を開く';

  @override
  String get notConnectedTitleRaccoon => 'おっと、ゴミ箱が空っぽです';

  @override
  String get notConnectedBodyRaccoon =>
      'まだあさるものがありません。FireRaccoon を Firefly III サーバーに向ければ、お宝がここに現れます。';

  @override
  String get credentialsLockedTitle => 'キーチェーンを待っています';

  @override
  String get credentialsLockedBody =>
      '接続は保存されていますが、システムのキーチェーンがロックされているため取り出せません。ロックを解除してから、もう一度お試しください。';

  @override
  String get credentialsLockedAction => 'もう一度試す';

  @override
  String get credentialsLockedRetrying => '再試行しています...';

  @override
  String get credentialsLockedTitleRaccoon => '隠し場所が閉まっています';

  @override
  String get credentialsLockedBodyRaccoon =>
      'このアライグマは場所を知っていますが、ふたが開きません。キーチェーンのロックを解除すれば、もう一度挑戦します。';

  @override
  String get insecureConnectionBadge => '暗号化なし';

  @override
  String get insecureConnectionWarning =>
      'トークンとすべての応答が http:// で平文のまま流れます。あなたとサーバーの間のネットワーク上の誰もが読み取れます。リスクを理解している場合を除き、https:// を使ってください。';

  @override
  String get secureConnectionTooltip => '暗号化された接続 (https)';

  @override
  String get cosmosSsoTitle => 'Cosmos SSO';

  @override
  String get cosmosSsoNotSignedIn => '未サインイン';

  @override
  String cosmosSsoSignedIn(String host) {
    return '$host にサインイン中';
  }

  @override
  String get cosmosSsoSignIn => 'サインイン';

  @override
  String get cosmosSsoSignOut => 'サインアウト';

  @override
  String get cosmosSsoUnsupported => 'このプラットフォームでは Cosmos へのサインインは利用できません';

  @override
  String get cosmosSsoWebNote => 'ブラウザーがすでに Cosmos のセッションを保持しています';

  @override
  String get cosmosSsoExplainer =>
      'Firefly III サーバーがログインを求める Cosmos Cloud のルートの背後にある場合にサインインします。Firefly 自体には引き続き Firefly のトークンを使います。';

  @override
  String get cosmosSsoCancelled => 'サインインは完了する前に閉じられました';

  @override
  String get connectionFailedCosmos =>
      'そのサーバーは Cosmos Cloud のサインインの背後にあります。Cosmos にサインインしてから、もう一度お試しください。';

  @override
  String get cosmosSsoSignInAction => 'Cosmos にサインイン';

  @override
  String get mcpBasePortLabel => '開始ポート';

  @override
  String mcpBasePortHelp(int count) {
    return 'サーバーはここから $count 個のポートを試し、最初に空いているものを使います。この範囲が他で使われている場合は変更してください。';
  }

  @override
  String mcpBasePortInvalid(int min, int max) {
    return '$min から $max の間のポートを入力してください';
  }

  @override
  String get mcpBasePortReset => '既定値に戻す';

  @override
  String get scheduleRuleSection => '銀行営業日ルール';

  @override
  String get scheduleRuleEnable => '銀行営業日ルールを使う';

  @override
  String get scheduleRuleHelp =>
      'FireRaccoon の予測と先行作成される行は、上の日付番号ではなくこのルールに従います。Firefly III 自身が生成する分にはその日付番号が使われるため、ルールにできるだけ近い値にしておいてください。';

  @override
  String get scheduleAnchorKind => '基準日';

  @override
  String get scheduleAnchorDayOfMonth => '月の特定の日';

  @override
  String get scheduleAnchorWeekday => '月の特定の曜日';

  @override
  String get scheduleAnchorDay => '月の日';

  @override
  String get scheduleAnchorDayHelp => '31 は月末を意味し、短い月では手前の日に戻ります。';

  @override
  String get scheduleAnchorWhich => '何番目';

  @override
  String get scheduleNthFirst => '第 1';

  @override
  String get scheduleNthSecond => '第 2';

  @override
  String get scheduleNthThird => '第 3';

  @override
  String get scheduleNthFourth => '第 4';

  @override
  String get scheduleNthFifth => '第 5';

  @override
  String get scheduleNthLast => '最後';

  @override
  String scheduleNthFromLast(int count) {
    return '最後から $count 番目';
  }

  @override
  String get scheduleAnchorWeekdayName => '曜日';

  @override
  String get scheduleAdjustment => 'その後の移動先';

  @override
  String get scheduleAdjustNone => 'そのままにする';

  @override
  String get scheduleAdjustPreviousBanking => '前の銀行営業日';

  @override
  String get scheduleAdjustNextBanking => '次の銀行営業日';

  @override
  String get scheduleCalendar => '銀行カレンダー';

  @override
  String get scheduleCalendarWeekend => '週末のみ';

  @override
  String get scheduleCalendarSweden => 'スウェーデン';

  @override
  String get scheduleCalendarHelp =>
      'どの日を休業日として数えるか。スウェーデンは祝日に加えて夏至祭前夜、クリスマスイブ、大晦日も数えます。';

  @override
  String scheduleRuleNextDates(String dates) {
    return '次回: $dates';
  }

  @override
  String get scheduleRuleNoDates => 'このルールでは日付が生成されません。';

  @override
  String get navStats => '統計';

  @override
  String get navStatsRaccoon => '戦利品レポート';

  @override
  String get statsTitle => '統計';

  @override
  String get statsTitleRaccoon => '戦利品レポート';

  @override
  String get filterTag => 'タグ';

  @override
  String get noTagsFound => 'タグが見つかりません。';

  @override
  String get filterBudget => '予算';

  @override
  String get noBudgetsFound => '予算が見つかりません。';

  @override
  String get noCategoriesFound => 'カテゴリが見つかりません。';

  @override
  String get filterWords => '単語';

  @override
  String get filterWordsHint => 'すべての単語を含むもの';

  @override
  String get applyFilter => '適用';

  @override
  String get netFlow => '差引';

  @override
  String get prognosisLeaveOut => '除外';

  @override
  String get prognosisLeaveOutHelp =>
      'これらのカテゴリやタグの流れ、またはこれらの単語をすべて含む流れは予測に含めません。';

  @override
  String filterSelectedCount(int count) {
    return '$count 件を選択';
  }

  @override
  String get statsByCategory => 'カテゴリ別';

  @override
  String get statsOverTime => '推移';

  @override
  String get statsIntervalAuto => '自動';

  @override
  String get statsIntervalDay => '日別';

  @override
  String get statsIntervalWeek => '週別';

  @override
  String get statsIntervalMonth => '月別';

  @override
  String get statsIntervalQuarter => '四半期別';

  @override
  String get statsIntervalYear => '年別';

  @override
  String get statsChartBars => '棒グラフ';

  @override
  String get statsChartLine => '折れ線';

  @override
  String get statsTableTotal => '合計';

  @override
  String get statsTablePeriod => '期間';

  @override
  String statsQuarterLabel(int quarter, int year) {
    return '$year年 第$quarter四半期';
  }

  @override
  String statsWeekOf(String date) {
    return '$date の週';
  }

  @override
  String get statsByTag => 'タグ別';

  @override
  String get statsByBudget => '予算別';

  @override
  String get statsByAccount => '口座別';

  @override
  String get statsByPayee => '取引先別';

  @override
  String get statsStackedByCategory => 'カテゴリで積み上げ';

  @override
  String get statsStackedByTag => 'タグで積み上げ';

  @override
  String get statsStackedByBudget => '予算で積み上げ';

  @override
  String get statsChartDonut => 'ドーナツ';

  @override
  String get statsOtherSplit => 'その他';

  @override
  String statsStackOrder(String types) {
    return '棒は左から順に：$types';
  }

  @override
  String get statsLevelTypes => '種類';

  @override
  String get statsLevelTypesHint => '支出・収入・振替の合計';

  @override
  String get statsLevelGroups => '詳細';

  @override
  String get statsLevelGroupsHint => '各種類の内訳：カテゴリやタグなど';

  @override
  String get statsSeparated => '分けて表示';

  @override
  String get statsMerged => 'まとめて表示';

  @override
  String get sidebarMoveUp => '上へ移動';

  @override
  String get sidebarMoveDown => '下へ移動';

  @override
  String get sidebarHide => '非表示';

  @override
  String get sidebarCustomize => 'サイドバーをカスタマイズ';

  @override
  String sidebarHidden(String name) {
    return '$nameを非表示にしました';
  }

  @override
  String sidebarFoldSection(String name) {
    return '$nameを折りたたむ';
  }

  @override
  String sidebarUnfoldSection(String name) {
    return '$nameを展開';
  }

  @override
  String get mainAccounts => 'メインアカウント';

  @override
  String get mainAccountsSubtitle => '概要、先の見通し、統計が最初に表示するアカウント';

  @override
  String get mainAccountsDefaultHint => '未選択のため、デフォルトのアカウントを使います';

  @override
  String mainAccountsCombined(int count) {
    return 'メインアカウント（$count件）';
  }

  @override
  String get mainAccountsNoneToPick => '表示できる資産アカウントがまだありません';

  @override
  String get mainAccountsOtherPersonHint => '変更できるのはサインイン中の人か管理者だけです';

  @override
  String get debtFreeTitle => '全ての借入の完済予定日';

  @override
  String get debtFreeBudgetLabel => '月間の返済予算';

  @override
  String debtFreeBudgetHint(String amount) {
    return '推奨額 月 $amount：直近3か月の通常の返済額';
  }

  @override
  String get debtFreeBudgetReset => '推奨額に戻す';

  @override
  String get debtFreeAvalanche => '利率の高い順';

  @override
  String get debtFreeSnowball => '残高の少ない順';

  @override
  String get debtFreeAvalancheShort => '利率順';

  @override
  String get debtFreeSnowballShort => '残高順';

  @override
  String get debtFreeRecommended => 'おすすめ';

  @override
  String get debtFreeBy => '完済予定';

  @override
  String get debtFreeInterest => '利息の合計';

  @override
  String get debtFreeDebtsTitle => '借入';

  @override
  String get debtFreeAddRate => '利率を入力してください';

  @override
  String get debtFreeInterestUnknown => '不明';

  @override
  String debtFreeNeedsRate(String debts) {
    return '正確な完済日と利息総額を出すには、$debtsの利率を入力してください。';
  }

  @override
  String get debtFreeBelowMinimums => 'この予算では最低返済額をまかなえないため、完済できません。';

  @override
  String liabilityFixedRateEnds(String date) {
    return '固定金利は$dateに終了';
  }

  @override
  String liabilityFixedRatePayment(
    String now,
    String rate,
    String after,
    String change,
  ) {
    return '現在は月$now。その後$rateなら月$after($change)。';
  }

  @override
  String get liabilityFixedRateEndsLabel => '固定金利の終了日';

  @override
  String get liabilityFixedRateAfterLabel => '終了後の金利(%)';

  @override
  String get liabilityFixedRateNotSet => '未設定';

  @override
  String get liabilityFixedRateClear => 'クリア';

  @override
  String cardPaymentExpected(String amount, String date, String account) {
    return '$dateに$accountから$amountを支払う予定';
  }

  @override
  String cardPaymentNothingYet(String account) {
    return '$accountからの支払いはまだありません';
  }

  @override
  String get cardPaymentChoose => 'このカードを支払う口座を選んでください';

  @override
  String get cardPaymentChange => '変更';

  @override
  String get cardPaymentCount => '予測に含める';

  @override
  String get cardPaymentPickTitle => 'このカードの支払い元';

  @override
  String get cardPaymentMonthEnd => '支払日が未設定のため月末扱いです';

  @override
  String cardPaymentUpcomingRow(String card) {
    return '$cardへの支払い予定';
  }

  @override
  String get cardPaymentExpectedTag => '予定';

  @override
  String get cardPaymentExpectedNotCounted => '予定、予測に含まず';

  @override
  String get recurrenceEndsOn => '終了日';

  @override
  String get aheadIncomeEndsMarker => '終了';

  @override
  String aheadIncomeEndsLine(String name, String date) {
    return '$nameは$dateに終了します。';
  }

  @override
  String aheadIncomeEndsRunwayLine(String name, String date, String months) {
    return '$nameは$dateに終了します。その後は、いつもの支出なら貯蓄で$monthsか月分まかなえます。';
  }

  @override
  String get periodLengthPayCycle => '給与サイクル';

  @override
  String get paydayDay => '給料日';

  @override
  String get paydayDayDescription =>
      '給料が入る日。給与サイクルは給料日から次の給料日の前日までです。給料日が週末の場合は、その前の金曜日からサイクルが始まります。';

  @override
  String get jarGoalOnTrack => '順調';

  @override
  String get jarGoalBehind => '遅れ';

  @override
  String get jarGoalAhead => '前倒し';

  @override
  String get jarGoalPassed => '目標日を過ぎました';

  @override
  String jarNeededPerMonth(String amount) {
    return '必要額：月$amount';
  }

  @override
  String jarPutInPerMonth(String amount) {
    return '積立額：月$amount';
  }

  @override
  String jarReachingAtPace(String month) {
    return 'このペースでの達成：$month';
  }

  @override
  String get fireTitle => 'FIRE目標額';

  @override
  String get fireHint => '運用益で暮らすために必要な資産額です。直近12か月分の支出から計算します。';

  @override
  String get fireNumberLabel => 'あなたのFIRE目標額';

  @override
  String fireProgress(String percent) {
    return '達成率 $percent%';
  }

  @override
  String fireAssetsLine(String amount) {
    return '投資と貯蓄 $amount';
  }

  @override
  String get fireAssetsNote => 'すべての資産アカウントを含みます。口座は分類されていないため、住宅と年金も含まれます。';

  @override
  String get fireNoSpending => '直近12か月に支出がないため、目標額を計算できません。';

  @override
  String fireYearsLine(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'あと約$years年',
    );
    return '$_temp0';
  }

  @override
  String get fireYearsReached => '達成しています';

  @override
  String get fireYearsOver => '今の貯蓄ペースでは60年超';

  @override
  String get fireYearsNever => '今の貯蓄ペースでは届きません';

  @override
  String fireYearsBasis(String rate) {
    return '直近12か月の貯蓄と実質利回り$rate%で計算';
  }

  @override
  String get fireSavingsRateTitle => '貯蓄率';

  @override
  String fireSavingsRateNow(String percent) {
    return '先月 $percent%';
  }

  @override
  String get fireSavingsRateNone => '先月は収入がありません';

  @override
  String get fireSavingsRateHint => '毎月の収入のうち手元に残した割合です。振替は含みません。';

  @override
  String get fireWithdrawalRateLabel => '取り崩し率';

  @override
  String get fireRealReturnLabel => '実質利回り';

  @override
  String get scenarioTabScenarios => 'シナリオ';

  @override
  String get scenarioTitle => '長期シナリオ';

  @override
  String get scenarioHint => '今の状況に変更を重ね、1年から10年先までの最大4つの道筋を比べます。';

  @override
  String get scenarioYears => '何年先まで';

  @override
  String scenarioYearsValue(int count) {
    return '$count年';
  }

  @override
  String get scenarioAdd => 'シナリオを追加';

  @override
  String get scenarioEmpty =>
      '2つから4つのシナリオを保存すると、ここで比べられます。それぞれ今の状況に対する変更の組み合わせです。';

  @override
  String get scenarioBaseline => '現在の基準';

  @override
  String get scenarioFull => 'シナリオは最大4つです。追加するには1つ削除してください。';

  @override
  String get scenarioNewTitle => '新しいシナリオ';

  @override
  String get scenarioEditTitle => 'シナリオを編集';

  @override
  String get scenarioChangesTitle => '変更';

  @override
  String get scenarioNoChanges => 'まだ変更はありません。今は現在の基準と同じです。';

  @override
  String get scenarioAddChange => '変更を追加';

  @override
  String get scenarioChangeTitle => '新しい変更';

  @override
  String get scenarioChangeKind => '種類';

  @override
  String get changeIncome => '収入の変更';

  @override
  String get changeSpending => '支出の変更';

  @override
  String get changeOneOff => '一度きりの金額';

  @override
  String get changeNewLoan => '新しいローン';

  @override
  String get changeLoanRate => 'ローン金利の変更';

  @override
  String get changeMonthlyAmount => '月ごとの金額';

  @override
  String get changeFromDate => '開始月';

  @override
  String get changeStartDate => '開始日';

  @override
  String get changeDate => '日付';

  @override
  String get changeMonths => '期間の月数（空欄で最後まで）';

  @override
  String get changeIncomeHint => '減額はマイナスで入力します。例えば休業中の給与減など。';

  @override
  String get changeSpendingHint => '月ごとの追加の支出。正の金額を入力します。';

  @override
  String get changeOneOffHint => '支出はマイナスで入力します。例えば頭金など。';

  @override
  String get changePrincipal => '借入額';

  @override
  String get changeRate => '年利（%）';

  @override
  String get changeTerm => '返済期間（月）';

  @override
  String get changeLoan => 'ローン';

  @override
  String get changeNewRate => '新しい年利（%）';

  @override
  String get changeNoLoans => '金利を変更できる借入はありません。';

  @override
  String changeRecurringDetail(String amount, String from) {
    return '毎月$amount、$fromから';
  }

  @override
  String changeRecurringDetailFor(String amount, String from, String months) {
    return '毎月$amount、$fromから$monthsか月間';
  }

  @override
  String changeOneOffDetail(String amount, String date) {
    return '$dateに$amount';
  }

  @override
  String changeNewLoanDetail(
    String amount,
    String rate,
    String months,
    String start,
  ) {
    return '$startから、$amountを年利$rate%、$monthsか月で返済';
  }

  @override
  String changeLoanRateDetail(String account, String rate, String from) {
    return '$account、$fromから年利$rate%';
  }

  @override
  String get scenarioChartTitle => 'シナリオ別の純資産';

  @override
  String get scenarioColScenario => 'シナリオ';

  @override
  String get scenarioColEnd => '期末の純資産';

  @override
  String get scenarioColLowest => '主要口座の最低残高';

  @override
  String get scenarioColBelow => 'クッションを下回る月数';

  @override
  String get scenarioCushionMissing => 'Ahead でクッションを設定すると、下回る月数を数えます。';

  @override
  String scenarioRowChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の変更',
      zero: '変更なし',
    );
    return '$_temp0';
  }

  @override
  String get scenarioNeedTwo => '比べるには2つ目のシナリオを追加してください。';

  @override
  String get accessNow => 'すぐ';

  @override
  String get accessWithinDays => '数日以内';

  @override
  String get accessLocked => '拘束中';

  @override
  String get accessNowHint => '普通預金、貯蓄、現金';

  @override
  String get accessWithinDaysHint => '投資信託や投資口座';

  @override
  String get accessLockedHint => '年金や不動産';

  @override
  String get accessSpeedTitle => 'お金に手が届くまでの早さ';

  @override
  String get accessSpeedField => '手が届くまでの早さ';

  @override
  String get accessSpeedAuto => '自動';

  @override
  String get emergencyFundTitle => '緊急資金';

  @override
  String emergencyFundProgress(String months, int target) {
    return '$targetか月のうち$monthsか月';
  }

  @override
  String emergencyFundSaveAside(String amount, int target, String month) {
    return '$monthまでに$targetか月分に届くには、毎月$amountを取り分けましょう';
  }

  @override
  String emergencyFundReached(int target) {
    return '必要な支出の$targetか月分をまかなえます。';
  }

  @override
  String get emergencyFundSetUp => '設定で必須カテゴリを選ぶと、手元のお金が何か月分かわかります。';

  @override
  String get emergencySettingsSubtitle => '必須カテゴリと目標の月数';

  @override
  String emergencyTargetMonths(int count) {
    return '目標: $countか月';
  }

  @override
  String get emergencyNoCategories => 'カテゴリはまだありません';

  @override
  String get emergencyEssentialCategory => '緊急資金の必須カテゴリ';

  @override
  String get emergencyEssentialCategoryHint => '毎月の必須支出に含まれます';

  @override
  String get navWealth => '資産推移';

  @override
  String get navWealthRaccoon => '宝物の集計';

  @override
  String get wealthChartTitle => '純資産の推移';

  @override
  String get wealthMoveTitle => '純資産を動かしたもの';

  @override
  String get wealthMoveIntro =>
      '各月の変化を、支出後に収入から残ったお金と、投資の値動きに分けて表示します。月を選ぶと詳細を表示します。';

  @override
  String wealthChangeOverPeriod(String amount) {
    return '期間中 $amount';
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
    return '$month：純資産 $change（$start から $end）。収入から残った額：$saved。市場：$market。';
  }

  @override
  String get wealthLegendCash => '現金';

  @override
  String get wealthLegendInvestments => '投資';

  @override
  String get wealthLegendHome => '住宅';

  @override
  String get wealthLegendPension => '年金';

  @override
  String get wealthLegendDebts => '負債';

  @override
  String get wealthMoveKept => '収入から残った額';

  @override
  String get wealthMoveMarket => '市場';

  @override
  String get wealthNoHistory => 'この期間の残高履歴はまだ十分ではありません。';

  @override
  String get wealthNoMonthMove => '変化を分けるには前月のデータが必要です。';

  @override
  String get investmentValues => '投資の評価額';

  @override
  String investmentPaidIn(String amount) {
    return '払込額 $amount';
  }

  @override
  String get investmentHoldingColumn => '銘柄';

  @override
  String get investmentValueColumn => '評価額';

  @override
  String get investmentReturnColumn => '払込比';

  @override
  String get investmentImportAvanza => 'Avanzaのエクスポートを読み込む';

  @override
  String get investmentUpdateValue => '評価額を更新';

  @override
  String get investmentImportTitle => '銘柄を読み込む';

  @override
  String investmentImportMessage(String count, String value, String delta) {
    return '$count件の銘柄、評価額 $value。残高に合わせて $delta の変動を記録します。';
  }

  @override
  String get investmentPostChange => '変動を記録';

  @override
  String investmentImportFailed(String reason) {
    return 'これはAvanzaの銘柄エクスポートではありません: $reason';
  }

  @override
  String get investmentNoHoldings =>
      'まだ銘柄を読み込んでいません。Avanzaのエクスポートを読み込むか、評価額を更新してください。';

  @override
  String get investmentValueUpdated => '評価額を更新しました';

  @override
  String get investmentAlreadyAtValue => '口座にはすでにその評価額が記録されています';

  @override
  String get investmentNewValue => '新しい評価額';

  @override
  String get homeEquity => '住宅の純資産';

  @override
  String get homeTrack => '住宅として追跡';

  @override
  String get homeStopTracking => '追跡をやめる';

  @override
  String get homeSettings => '住宅の設定';

  @override
  String get homeMortgage => '住宅ローン';

  @override
  String get homeNoMortgage => 'ローンは紐付けなし';

  @override
  String get homeAssociationDebt => '管理組合の負債の持ち分';

  @override
  String homeEquityAmount(String amount) {
    return '純資産 $amount';
  }

  @override
  String get homeLoanPart => 'ローン';

  @override
  String get homeAssociationPart => '管理組合';

  @override
  String get homeYourPart => '自分の持ち分';

  @override
  String get currencyEffectTitle => '為替の影響';

  @override
  String currencyEffectSpent(String amount) {
    return '支出 $amount';
  }

  @override
  String currencyEffectReceived(String amount) {
    return '受取 $amount';
  }

  @override
  String currencyEffectRate(String amount) {
    return '為替レート $amount';
  }

  @override
  String currencyEffectFell(String currency, String percent, String primary) {
    return 'この期間、$currencyは$primaryに対して$percent%下落しました。';
  }

  @override
  String currencyEffectRose(String currency, String percent, String primary) {
    return 'この期間、$currencyは$primaryに対して$percent%上昇しました。';
  }

  @override
  String currencyEffectSteady(String currency, String primary) {
    return 'この期間、$currencyは$primaryに対してほぼ横ばいでした。';
  }

  @override
  String get currencyEffectUnavailable => 'この期間の為替レートがないため、為替の影響は非表示です。';

  @override
  String get navReview => 'レビュー';

  @override
  String get reviewBankTitle => '口座が銀行と一致';

  @override
  String get reviewBankClear => 'すべての口座が一致';

  @override
  String reviewBankPending(int count) {
    return '未確認 $count 件';
  }

  @override
  String reviewBankAttention(int count) {
    return '銀行と違うものが $count 件';
  }

  @override
  String get reviewUncategorisedTitle => 'カテゴリーのない取引';

  @override
  String get reviewUncategorisedClear => 'すべてにカテゴリーがあります';

  @override
  String reviewUncategorisedCount(int count) {
    return 'カテゴリー未設定 $count 件';
  }

  @override
  String get reviewShowTransactions => '取引を表示';

  @override
  String get reviewUnusualTitle => 'いつもと違う支出';

  @override
  String get reviewUnusualClear => 'いつもと違う支出はありません';

  @override
  String reviewUnusualCount(int count) {
    return 'いつもより大幅に多い支出 $count 件';
  }

  @override
  String reviewUnusualLine(String amount, String payee, String usual) {
    return '$payeeで$amount、いつもは$usual';
  }

  @override
  String get reviewBudgetsTitle => '予算の結果';

  @override
  String reviewBudgetsSummary(int onTrack, int counted) {
    return '$counted件中$onTrack件が予算内';
  }

  @override
  String get reviewBudgetsNone => '上限が設定された予算はありません';

  @override
  String get reviewLoading => '読み込み中…';

  @override
  String get reviewNetWorthTitle => '純資産';

  @override
  String reviewNetWorthChange(String change) {
    return '今月で$change';
  }

  @override
  String get reviewCloseMonth => '今月を締める';

  @override
  String reviewClosedOn(String month, String date) {
    return '$monthは$dateに締めました';
  }

  @override
  String get reviewReopen => '締めを取り消す';

  @override
  String get reviewRecapTitle => 'いつもと比べて';

  @override
  String get recapShowAll => 'すべて表示';

  @override
  String get recapShowFewer => '一部だけ表示';

  @override
  String get moreStatusReview => '今月を確認';

  @override
  String recapKept(String month, String amount) {
    return '$monthが締まりました。$amountを残せました。';
  }

  @override
  String recapKeptBest(String month, String amount, String since) {
    return '$monthが締まりました。$amountを残せました。$since以来で最高の月です！';
  }

  @override
  String recapSpentMore(String month, String amount) {
    return '$monthが締まりました。入ってきたお金より$amount多く使いました。';
  }

  @override
  String get recapAboutUsual => 'いつも通り';

  @override
  String get recapBestThisYear => '今年の最高';

  @override
  String get recapNewThisMonth => '今月が初めて';

  @override
  String recapMoreThanUsual(int percent) {
    return 'いつもより$percent%多い';
  }

  @override
  String recapLessThanUsual(int percent) {
    return 'いつもより$percent%少ない';
  }

  @override
  String get recapEarlierMonth => '前の月';

  @override
  String get recapLaterMonth => '次の月';

  @override
  String get recapSwipeHint => 'スワイプで前の月へ';

  @override
  String ruleSuggestionPrompt(String payee, String category) {
    return '$payee を $category に2回分類しました。毎回そうしますか？';
  }

  @override
  String get ruleSuggestionMake => 'ルールにする';

  @override
  String get ruleSuggestionNotNow => '今はしない';

  @override
  String get ruleSuggestionStemLabel => '名前に含む文字';

  @override
  String ruleSuggestionCreated(String payee, String category) {
    return 'ルールを作成しました: $payee は今後 $category に分類されます。';
  }

  @override
  String ruleSuggestionFailed(String error) {
    return 'ルールを作成できませんでした: $error';
  }

  @override
  String get householdSplitTitle => '世帯の割り勘';

  @override
  String get householdSplitSubtitle => '共有の支出、支払った人、未精算の金額';

  @override
  String get householdSplitSettings => '割り勘の設定';

  @override
  String get householdSplitTagLabel => '共有タグ';

  @override
  String householdSplitRatioLabel(String name) {
    return '$nameの割合';
  }

  @override
  String get householdSplitRatioHint => '相対的な重み。60 と 40 なら 60/40 に分けます。';

  @override
  String get householdSplitMonthPrevious => '前の月';

  @override
  String get householdSplitMonthNext => '次の月';

  @override
  String householdSplitTotals(String paid, String share) {
    return '支払い $paid · 適正な負担 $share';
  }

  @override
  String get householdSplitEmptyMonth => '今月の共有支出はありません。';

  @override
  String householdSplitPaidBy(String name) {
    return '支払い: $name';
  }

  @override
  String get householdSplitNoPayer => '支払者なし: 口座に所有者がいません';

  @override
  String householdSplitOwesYou(String name, String amount) {
    return '$nameからの未払い: $amount';
  }

  @override
  String householdSplitYouOwe(String name, String amount) {
    return '$nameへ $amount 支払う必要があります';
  }

  @override
  String get householdSplitSettled => '精算済み。未払いはありません。';

  @override
  String get householdSplitSettleUp => '精算する';

  @override
  String householdSplitSettleConfirmTitle(String name) {
    return '$nameと精算しますか？';
  }

  @override
  String householdSplitSettleConfirmBody(
    String amount,
    String from,
    String to,
  ) {
    return '$fromから$toへ $amount を移動し、settlement タグを付けます。';
  }

  @override
  String householdSplitSettledSnack(String amount) {
    return '$amountを精算しました。';
  }

  @override
  String get householdSplitNoSettleAccount => '精算に使える資産口座が両方にありません。';

  @override
  String get householdSplitSettleFailed => '精算を記録できませんでした。';

  @override
  String get householdSplitNeedsTwo => '費用を分けるには2人目を追加してください。';

  @override
  String get importStatement => '明細を取り込む';

  @override
  String get importStatementChooseFile => '銀行の書き出しファイルを選ぶ';

  @override
  String get importStatementAccount => '口座';

  @override
  String get importStatementNotRecognised =>
      'このファイルは認識できません。Handelsbanken、Revolut、Bank Norwegian、Avanza の書き出しに対応しています。';

  @override
  String get importStatementAlreadyInFirefly => 'Firefly に登録済み';

  @override
  String get importStatementNew => '新規';

  @override
  String importStatementLikePayee(String payee) {
    return '$payee と同様';
  }

  @override
  String get importStatementNoSuggestion => '似た支払いはありません。銀行の文字列を使います。';

  @override
  String importStatementCounts(int existing, int fresh) {
    return 'Firefly に $existing 件登録済み、新規 $fresh 件';
  }

  @override
  String importStatementSkipped(int count) {
    return '$count 行を除外（保留中、別通貨、読み取り不可）';
  }

  @override
  String importStatementAddNew(int count) {
    return '$count 件を追加';
  }

  @override
  String importStatementAdded(int count) {
    return '$count 件の取引を追加しました。';
  }

  @override
  String importStatementStopped(int added, String error) {
    return '$added 件の後で中断: $error';
  }

  @override
  String get importStatementNothingNew => 'この明細の行はすべて Firefly に登録済みです。';

  @override
  String get accountDetails => '口座の詳細';

  @override
  String get categoriesTagsTitle => 'カテゴリとタグ';

  @override
  String get categoriesTagsSubtitle => '支出をカテゴリとカスタムタグで整理します。';

  @override
  String get categoriesTabLabel => 'カテゴリ';

  @override
  String get sideMenuAddContainer => '新しいコンテナ';

  @override
  String get sideMenuEditContainer => 'コンテナを編集';

  @override
  String get sideMenuContainerName => 'コンテナ名';

  @override
  String get sideMenuContainerNameHint => '例: レポート、個人、ツール';

  @override
  String get sideMenuContainerIcon => 'コンテナのアイコン';

  @override
  String get sideMenuCollapsibleContainer => '折りたたみ可能なコンテナ';

  @override
  String get sideMenuCollapsibleHelp => 'シェブロンの矢印で項目を折りたたんだり展開したりできます';

  @override
  String get sideMenuReset => 'リセット';

  @override
  String get sideMenuResetTitle => 'サイドメニューのレイアウトをリセット';

  @override
  String get sideMenuResetMessage => 'サイドメニューのレイアウトを初期設定に戻しますか？';

  @override
  String get sideMenuLayoutTitle => 'サイドメニューのレイアウト';

  @override
  String get sideMenuLayoutSubtitle =>
      '項目を長押しするか、行をドラッグしてコンテナに入れたり出したりして並べ替えます';

  @override
  String get sideMenuAddContainerAction => 'コンテナを追加';

  @override
  String get sideMenuDeleteContainer => 'コンテナを削除';

  @override
  String get sideMenuMoveOutOfContainer => 'コンテナから出す';

  @override
  String get sideMenuMoveIntoContainer => 'コンテナに入れる';

  @override
  String get sideMenuBadgeCollapsible => '折りたたみ可';

  @override
  String get sideMenuBadgeStatic => '固定セクション';

  @override
  String get sideMenuIconFolder => 'フォルダ';

  @override
  String get sideMenuIconDashboard => 'ダッシュボード';

  @override
  String get sideMenuIconWallet => 'ウォレット';

  @override
  String get sideMenuIconScale => 'はかり';

  @override
  String get sideMenuIconArrows => '矢印';

  @override
  String get sideMenuIconTarget => 'ターゲット';

  @override
  String get sideMenuIconPiggyBank => '貯金箱';

  @override
  String get sideMenuIconRepeat => '繰り返し';

  @override
  String get sideMenuIconPieChart => '円グラフ';

  @override
  String get sideMenuIconIncome => '収入';

  @override
  String get sideMenuIconStore => 'ストア';

  @override
  String get sideMenuIconSparkles => 'きらめき';

  @override
  String get sideMenuIconHistory => '履歴';

  @override
  String get sideMenuIconLayers => 'レイヤー';

  @override
  String get sideMenuIconList => 'リスト';

  @override
  String get sideMenuIconBookmark => 'ブックマーク';

  @override
  String get sideMenuIconStar => '星';

  @override
  String get sideMenuIconBox => '箱';

  @override
  String get sideMenuIconBriefcase => 'ブリーフケース';

  @override
  String get sideMenuIconBank => '銀行';

  @override
  String get sideMenuIconCoins => 'コイン';

  @override
  String get sideMenuIconGrid => 'グリッド';

  @override
  String get undoTitleLiabilityDeleted => '負債を削除';

  @override
  String get navPayeesSubtitle => 'お金の支払先となる店舗、個人、会社';

  @override
  String get newPayeeLabel => '新しい支払先';

  @override
  String get deleteCategoryTitle => 'カテゴリを削除';

  @override
  String deleteCategoryMessage(String name) {
    return 'カテゴリ「$name」を削除しますか？すべての取引から外れます。';
  }

  @override
  String get deleteTagTitle => 'タグを削除';

  @override
  String deleteTagMessage(String name) {
    return 'タグ「$name」を削除しますか？すべての取引から外れます。';
  }

  @override
  String failedToDeleteCategory(String error) {
    return 'カテゴリの削除に失敗しました: $error';
  }

  @override
  String failedToDeleteTag(String error) {
    return 'タグの削除に失敗しました: $error';
  }

  @override
  String get categoryNameLabel => 'カテゴリ名';

  @override
  String get tagNameLabel => 'タグ名';

  @override
  String get payeeNameLabel => '支払先・宛先の名前';

  @override
  String get notesOptional => 'メモ（任意）';

  @override
  String get descriptionOptional => '説明（任意）';

  @override
  String get accountTypeLabel => '口座の種類';

  @override
  String get accountTypeAsset => '資産口座';

  @override
  String get accountTypeExpense => '支出口座';

  @override
  String get accountTypeRevenue => '収入口座';

  @override
  String get accountTypeLiability => '負債口座';

  @override
  String get currencyLabel => '通貨';

  @override
  String get fireflyAssetRoleLabel => 'Firefly の資産ロール';

  @override
  String get liabilitySubtypeLabel => '負債のサブタイプ';

  @override
  String get creditCardSubtype => 'クレジットカード';

  @override
  String get directionLabel => '方向';

  @override
  String get directionOwe => '借りている（貸方）';

  @override
  String get directionOwed => '貸している（借方）';

  @override
  String get customClassificationLabel => 'カスタム分類';

  @override
  String get customClassificationHelp => 'アカウントが表示されるセクションを決めます';

  @override
  String get savingsAccountsGroup => '貯蓄口座';

  @override
  String get creditCardsGroup => 'クレジットカード';

  @override
  String get investmentAccountsGroup => '投資口座';

  @override
  String get loansLiabilitiesGroup => 'ローン（負債）';

  @override
  String get openingBalanceLabel => '期首残高';

  @override
  String get virtualBalanceLabel => '仮想残高';

  @override
  String get virtualBalanceHelp => '計算に使うカスタム残高';

  @override
  String get accountNumberField => '口座番号';

  @override
  String get activeAccountTitle => '有効な口座';

  @override
  String get includeInNetWorthTitle => '純資産に含める';

  @override
  String get interestRateLabel => '金利（%）';

  @override
  String get interestPeriodLabel => '金利期間';

  @override
  String get accountOwnerLabel => '口座の所有者';

  @override
  String get inactiveAccountsHelp => '無効な口座はデフォルトの表示から隠れます';

  @override
  String get netWorthHelp => 'この口座を純資産の合計に含めます';

  @override
  String get bulkLinkConfirmTitle => '一括リンクと割り当てを確認';

  @override
  String bulkLinkConfirmBody(
    String source,
    String sourceType,
    String target,
    String targetType,
    int txCount,
  ) {
    return '$sourceType「$source」に一致する$txCount件の取引に$targetType「$target」を割り当てます。';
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
    return '$sourceType「$source」に一致する$txCount件の取引と$recCount件の定期取引に$targetType「$target」を割り当てます。';
  }

  @override
  String get bulkLinkApplyAction => '一括リンクを適用';

  @override
  String bulkLinkSuccess(int txCount) {
    return '$txCount件の取引をリンクして更新しました！';
  }

  @override
  String bulkLinkSuccessRecurring(int recCount, int txCount) {
    return '$txCount件の取引と$recCount件の定期取引をリンクして更新しました！';
  }

  @override
  String get targetAttributeToAssign => '割り当てる対象の属性';

  @override
  String get linkApplyAction => 'リンクを適用';

  @override
  String get linkApplyingAction => '適用中...';

  @override
  String linkSelectTarget(String type) {
    return '対象の$typeを選択';
  }

  @override
  String get linkChooseCategory => 'カテゴリを選択...';

  @override
  String get linkChooseTag => 'タグを選択...';

  @override
  String get linkChooseBudget => '予算を選択...';

  @override
  String failedToLoadCategories(String error) {
    return 'カテゴリの読み込みに失敗しました: $error';
  }

  @override
  String failedToLoadTags(String error) {
    return 'タグの読み込みに失敗しました: $error';
  }

  @override
  String failedToLoadBudgets(String error) {
    return '予算の読み込みに失敗しました: $error';
  }

  @override
  String get linkNotSelected => '未選択';

  @override
  String get linkTargetToAssign => '割り当てる対象:';

  @override
  String get linkImpactSummary => '影響の概要';

  @override
  String get linkMatchingTransactions => '一致する取引:';

  @override
  String get linkMatchingRecurring => '一致する定期取引:';

  @override
  String get linkRecurringDisabled => '0（無効）';

  @override
  String get linkApplyToRecurring => '定期取引・サブスクリプションにも適用';

  @override
  String linkEntityTitle(String name, String type) {
    return '$typeをリンク: 「$name」';
  }

  @override
  String get linkAutoAssignTooltip => 'リンク / 自動割り当て...';

  @override
  String get personNameHint => '例: アレックス、サム、レオ';

  @override
  String customSplitTitle(String name) {
    return 'カスタム分割: $name';
  }

  @override
  String get resetEqualSplit => '均等割りに戻す';

  @override
  String get saveSplit => '分割を保存';

  @override
  String filterChipAccountPayee(String value) {
    return '口座・支払先: $value';
  }

  @override
  String filterChipSearch(String query) {
    return '検索: 「$query」';
  }

  @override
  String filterChipType(String type) {
    return '種類: $type';
  }

  @override
  String get chartMarkerEndOfMonth => '月末';

  @override
  String get chartMarkerEndOfNextMonth => '翌月末';

  @override
  String get chartMarkerEnd => '終了';

  @override
  String get searchHintAccounts => '口座名、種類、ロール、IBAN、番号で検索します。';

  @override
  String get searchHintTransactions => '説明、口座、カテゴリ、タグ、メモで検索します。';

  @override
  String get fileTypeBankExport => '銀行明細';

  @override
  String get fileTypeImages => '画像';

  @override
  String historyDetailSubscriptionDeleted(String name) {
    return 'サブスクリプション「$name」を削除';
  }

  @override
  String historyDetailSubscriptionCreated(String name) {
    return 'サブスクリプション「$name」を作成';
  }

  @override
  String historyDetailSubscriptionUpdated(String name) {
    return 'サブスクリプション「$name」を更新';
  }

  @override
  String historyDetailRecurrenceDeleted(String name) {
    return '定期取引「$name」を削除';
  }

  @override
  String historyDetailRecurrenceCreated(String name) {
    return '定期取引「$name」を作成';
  }

  @override
  String historyDetailRecurrenceUpdated(String name) {
    return '定期取引「$name」を更新';
  }

  @override
  String historyDetailAccountDeleted(String name) {
    return '口座「$name」を削除';
  }

  @override
  String historyDetailAccountCreated(String name) {
    return '口座「$name」を作成';
  }

  @override
  String historyDetailAccountRenamed(String from, String to) {
    return '口座名: $from -> $to';
  }

  @override
  String historyDetailBudgetDeleted(String name) {
    return '予算「$name」を削除';
  }

  @override
  String historyDetailBudgetCreated(String name) {
    return '予算「$name」を作成';
  }

  @override
  String historyDetailBudgetUpdated(String name) {
    return '予算「$name」を更新';
  }

  @override
  String historyDetailLiabilityDeleted(String name) {
    return '負債「$name」を削除';
  }

  @override
  String historyDetailLiabilityCreated(String name) {
    return '負債「$name」を作成';
  }

  @override
  String historyDetailPiggyBankCreated(String name) {
    return '貯金箱「$name」を作成';
  }

  @override
  String historyDetailPiggyBankUpdated(String name) {
    return '貯金箱「$name」を更新';
  }

  @override
  String historyDetailPiggyBankDeleted(String name) {
    return '貯金箱「$name」を削除';
  }

  @override
  String historyDetailTransactionCreated(String description) {
    return '取引「$description」を作成';
  }

  @override
  String historyDetailTransactionUpdated(String description) {
    return '取引「$description」を更新';
  }

  @override
  String historyDetailTransactionDeleted(String description) {
    return '取引「$description」を削除';
  }

  @override
  String historyDetailReconciled(String description) {
    return '「$description」を照合済みにしました';
  }

  @override
  String historyDetailUnreconciled(String description) {
    return '「$description」を照合解除しました';
  }

  @override
  String historyDetailProjectionMargin(String from, String to) {
    return '予測の余裕: $from -> $to';
  }

  @override
  String historyDetailProjectionHorizon(String from, String to) {
    return '予測期間: $from -> $to';
  }

  @override
  String get historyDetailProjectionInclusion => '予測の対象オプションを更新しました';

  @override
  String historyDetailLanguage(String from, String to) {
    return '言語: $from -> $to';
  }

  @override
  String historyDetailFunMode(String from, String to) {
    return 'お楽しみモード: $from -> $to';
  }

  @override
  String historyDetailTransactionPageSize(String from, String to) {
    return '取引の1ページあたりの件数: $from -> $to';
  }

  @override
  String historyDetailThemeMode(String from, String to) {
    return 'テーマモード: $from -> $to';
  }

  @override
  String historyDetailThemePalette(String from, String to) {
    return 'テーマパレット: $from -> $to';
  }

  @override
  String historyDetailThemeAccent(String from, String to) {
    return 'テーマのアクセント: $from -> $to';
  }

  @override
  String historyRevertedText(String text) {
    return '元に戻しました: $text';
  }

  @override
  String get searchHintBudgets => '予算名またはカテゴリで検索します。';

  @override
  String get searchHintSubscriptions => 'サブスクリプション名またはカテゴリで検索します。';

  @override
  String get searchHintPiggyBanks => '貯金箱の名前で検索します。';

  @override
  String get deletePayeeTitle => '支払先を削除';

  @override
  String get editPayeeTitle => '支払先を編集';

  @override
  String get accountMismatchLiability =>
      'このアカウントは Firefly III では負債です。資産口座または投資口座に分類するには、口座の種類を変更してください。';

  @override
  String get accountMismatchAsset =>
      'このアカウントは Firefly III では資産です。ローン（負債）に分類するには、口座の種類を変更してください。';

  @override
  String get accountTabBasic => '基本';

  @override
  String get accountTabBanking => '銀行';

  @override
  String get accountTabSettings => '設定';

  @override
  String get openingDateLabel => '開始日';

  @override
  String get noPeopleConfiguredYet => 'まだ人が設定されていません。設定 → 人と所有者 で追加してください。';

  @override
  String failedToApplyLink(String error) {
    return 'リンクの適用に失敗しました: $error';
  }

  @override
  String get activeFiltersLabel => '有効なフィルタ:';

  @override
  String filterChipReconciled(String value) {
    return '照合: $value';
  }

  @override
  String get undoRepeatingMoreLines =>
      '元に戻しません: この定期取引は、履歴に残っている行より多くの行があり、元に戻すと削除されてしまいます。';

  @override
  String get undoAccountHoldsTransactions =>
      'この口座には取引があり、削除するとそれも削除されます。削除したい場合は、口座のページから削除してください。';

  @override
  String undoCannotEmptyFields(String fields) {
    return '元に戻しません: Firefly III は API 経由で $fields を空にできません。Firefly III 本体で削除してください。';
  }

  @override
  String get noPayeesCreateFirst => '支払先が見つかりません。最初の支払先を作成してください。';

  @override
  String noPayeesMatching(String query) {
    return '「$query」に一致する支払先はありません。';
  }

  @override
  String get newCategoryLabel => '新しいカテゴリ';

  @override
  String get newTagLabel => '新しいタグ';

  @override
  String get noCategoriesCreateFirst => 'カテゴリが見つかりません。最初のカテゴリを作成してください。';

  @override
  String noCategoriesMatching(String query) {
    return '「$query」に一致するカテゴリはありません。';
  }

  @override
  String get noTagsCreateFirst => 'タグが見つかりません。最初のタグを作成してください。';

  @override
  String noTagsMatching(String query) {
    return '「$query」に一致するタグはありません。';
  }

  @override
  String noPiggyBanksMatching(String query) {
    return '「$query」に一致する貯金箱はありません。';
  }

  @override
  String failedToDeletePayee(String error) {
    return '支払先の削除に失敗しました: $error';
  }

  @override
  String get confirmUnreconcileBody => 'この取引を照合解除にしますか？';

  @override
  String get confirmReconcileBody => 'この取引を照合済みにしますか？';

  @override
  String loadMcpKeysFailed(String error) {
    return 'MCP エージェントキーの読み込みに失敗しました: $error';
  }

  @override
  String get inactiveShownStatus => '無効: 表示中';

  @override
  String get inactiveHiddenStatus => '無効: 非表示';

  @override
  String get ownerSharePercentHint => '所有者ごとの割合を設定してください（合計は 100% にする必要があります）:';

  @override
  String writeAheadResultFailed(String created, String failed) {
    return '先行書き込み: $created 件作成、$failed 件失敗';
  }

  @override
  String get passwordChangeEndsKeys => '変更すると、以前のパスワードで作成されたエージェントキーも無効になります。';

  @override
  String get mcpKeyIssuedBodyServer =>
      'このキーをベアラートークンとしてサーバーに送信します。下の接続情報には入力済みです。後でこの一覧から再表示できます。';

  @override
  String get mcpServerHint => 'このサーバーがエージェントに直接応答するため、ブラウザーでも利用できます。';

  @override
  String undoPartlyRestored(int count, String error) {
    return '口座は元に戻りましたが、一緒に削除された行のうち $count 件が戻っていません。履歴でこの項目を取り消すと、もう一度試せます。Firefly III の応答: $error';
  }

  @override
  String undoFilesNotRestored(int count, String error) {
    return '取引は元に戻りましたが、添付ファイル $count 件が拒否されました。Firefly III の応答: $error';
  }

  @override
  String nameAlreadyExists(String name) {
    return '「$name」はすでに存在します。';
  }

  @override
  String couldNotSave(String error) {
    return '保存できませんでした: $error';
  }

  @override
  String get editCategory => 'カテゴリを編集';

  @override
  String get editTag => 'タグを編集';

  @override
  String get linkDialogHint => '一致する取引に予算、カテゴリ、タグを自動で割り当てます。';

  @override
  String get sideMenuNewContainer => '新しいコンテナ';

  @override
  String get passwordNeededForLogin => 'パスワードでのサインインが必須の間は、パスワードを削除できません。';

  @override
  String get passwordNotSavedByServer => 'サーバーは新しいパスワードを保存しませんでした。';

  @override
  String get serverNotConnected => 'FireRaccoonサーバーに接続されていません。';

  @override
  String get agentKeyNotYours => 'このキーを変更できるのは、所有者または管理者だけです。';

  @override
  String get agentKeySignInFirst => 'エージェントキーを作成するにはサインインしてください。';

  @override
  String get backupsUnavailable => 'バックアップには、Firefly IIIへの接続と保存先が必要です。';

  @override
  String get backupNothingToRestore => 'このバックアップには復元できるものがありません。';

  @override
  String accountNotFound(String name) {
    return '口座「$name」が見つかりません。';
  }

  @override
  String get settingsPassphraseWrong => 'パスフレーズが違うか、ファイルが壊れています。';

  @override
  String get settingsFileNotReadable =>
      'このバージョンのFireRaccoonで読み取れる設定ファイルではありません。';

  @override
  String get undoLinesChanged =>
      '元に戻していません: その後ここで行が追加または削除されており、それも取り消されてしまいます。';

  @override
  String get serverSetupCode => 'セットアップコード';

  @override
  String get serverSetupCodeHint =>
      'サーバーの起動時にログへ表示されます (docker logs fireraccoon)。';

  @override
  String get undoNotConnected => 'Firefly III に接続していません。';

  @override
  String get undoOnlyTheAccount => '口座は元に戻りましたが、量が多すぎて保存できなかったため、取引は戻っていません。';

  @override
  String get deletionLosesTitle => 'すべては元に戻せません';

  @override
  String get credentialsNotSaved => '接続しましたが、この端末に接続情報を保存できませんでした。次回は再入力が必要です。';

  @override
  String get loginPasswordsUnread =>
      'この端末からパスワードを読み取れませんでした。キーチェーンのロックを解除して、もう一度お試しください。';

  @override
  String undoFilesNotKept(String names) {
    return '次のファイルは大きすぎて保存できなかったため、戻っていません: $names';
  }

  @override
  String deletionLosesFiles(String names) {
    return '次のファイルは履歴に保存できないため、完全に失われます: $names。それでも削除しますか？';
  }

  @override
  String deletionLosesRows(int count) {
    return 'この口座のデータは多すぎて保存できません。口座は履歴から戻せますが、$count 件の取引は完全に失われます。それでも削除しますか？';
  }

  @override
  String householdSplitOtherCurrency(int count) {
    return '別の通貨のため集計に含まれていない件数: $count';
  }

  @override
  String moreTransactions(int count) {
    return '…ほか$count件';
  }

  @override
  String get columnHeaderHint =>
      'ドラッグで移動します。キーボードでは左右キーで移動し、Shiftキーを押しながらで幅を変えます。';

  @override
  String get columnMoveLeft => '左へ移動';

  @override
  String get columnMoveRight => '右へ移動';

  @override
  String get columnWiden => '幅を広げる';

  @override
  String get columnNarrow => '幅を狭める';

  @override
  String clipboardClearsSoon(int minutes) {
    return '$minutes分後にクリップボードから消去されます。';
  }

  @override
  String totalsLeaveOut(String currencies) {
    return '合計に含まれていません：$currencies。Firefly IIIにこの通貨の為替レートがありません。';
  }
}
