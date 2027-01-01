import 'package:fireraccoon/l10n/app_localizations_en.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/utils/locale_formatting.dart';
import 'package:fireraccoon/utils/stats_breakdown.dart';
import 'package:fireraccoon/utils/transaction_list_grouping.dart';
import 'package:fireraccoon/widgets/category_stats.dart';
import 'package:fireraccoon/widgets/payee_stats.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

const _euro = FireflyCurrency(id: '1', code: 'EUR', name: 'Euro', symbol: '€');
final _now = DateTime(2026, 11, 20);

Transaction _spent(String id, double amount, String code, String symbol) =>
    Transaction(
      id: id,
      type: 'withdrawal',
      date: DateTime(2026, 11, 10),
      amount: amount,
      description: 'x',
      sourceName: 'Checking',
      destinationName: 'Shop',
      categoryName: 'Food',
      currencySymbol: symbol,
      currencyCode: code,
    );

void main() {
  final rates = PrimaryRates(_euro, lookedUp: const {'SEK': 0.1});
  final paid = [
    _spent('kronor', 200, 'SEK', 'kr'),
    _spent('euro', 50, 'EUR', '€'),
    _spent('dong', 9000, 'VND', '₫'),
  ];

  test('stats add up in euro and list what the ledger has', () {
    final breakdown = buildStatsBreakdown(
      paid,
      types: const [TransactionTypeFilter.expense],
      rates: rates,
    );

    expect(
      breakdown.totalsFor(TransactionTypeFilter.expense)!.groupSums.values,
      [70],
    );
    expect(breakdown.transactions, paid.take(2));
  });

  test('a category adds up in euro and lists every payment', () {
    final stats = CategoryStats.of(
      'Food',
      transactions: paid,
      now: _now,
      rates: rates,
    );

    expect(stats.monthly.last, 70);
    expect(stats.recent, unorderedEquals(paid));
  });

  test('a payee adds up in euro and lists every payment', () {
    final stats = PayeeStats.byPayee(paid, rates: rates, now: _now)['Shop']!;

    expect(stats.total, 70);
    expect(stats.currencySymbol, '€');
    expect(stats.recent, unorderedEquals(paid));
  });

  test('a list adds up in euro, or in the one currency its rows share', () {
    TransactionListGroup groupOf(
      List<Transaction> rows, {
      String? sumAccount,
      String? sumSymbol,
    }) => buildTransactionListGroups(
      transactions: rows,
      activeAccountFilters: const {},
      searchQuery: '',
      groupType: TransactionGroupType.date,
      format: LocaleFormatting(const Locale('en')),
      l10n: AppLocalizationsEn(),
      referenceDate: _now,
      sumAccount: sumAccount,
      sumSymbol: sumSymbol,
      rates: rates,
    ).groups.single;

    final mixed = groupOf(paid);
    expect((mixed.sum, mixed.currencySymbol), (-70, '€'));
    expect(mixed.transactions, unorderedEquals(paid));

    final kronor = groupOf([paid.first, paid.first]);
    expect((kronor.sum, kronor.currencySymbol), (-400, 'kr'));

    // A transfer from a krona account into a euro one is euro on the euro side.
    final moved = paid.first.copyWith(
      type: 'transfer',
      destinationName: 'Euro account',
      foreignAmount: 20,
      foreignCurrencyCode: 'EUR',
    );
    final account = groupOf(
      [moved],
      sumAccount: 'Euro account',
      sumSymbol: '€',
    );
    expect((account.sum, account.currencySymbol), (20, '€'));

    // A payee has no currency of its own: two payments from two accounts.
    final payee = groupOf(paid, sumAccount: 'Shop');
    expect((payee.sum, payee.currencySymbol), (70, '€'));
  });
}
