import 'package:clock/clock.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/people_models.dart';
import '../utils/household_split.dart';
import 'data_providers.dart';
import 'people_providers.dart';

typedef HouseholdMonth = ({int year, int month});

/// The whole ledger, since a debt does not lapse. The last year alone forgot an
/// expense once it was old enough, and kept the payment that settled it.
final DateWindowKey householdWindow = (start: kFireflyLedgerStart, end: null);

/// The household split for [month], as seen by the signed-in person.
final householdSplitProvider = Provider.autoDispose
    .family<AsyncValue<HouseholdSplit>, HouseholdMonth>((ref, month) {
      final people = ref.watch(peopleProvider);
      final currency = ref.watch(primaryCurrencyProvider).asData?.value.code;
      return ref
          .watch(rangedTransactionsProvider(householdWindow))
          .whenData(
            (transactions) => householdSplitFor(
              transactions: transactions,
              config: people.config,
              year: month.year,
              month: month.month,
              viewerId: people.loggedInPersonId,
              currencyCode: currency,
            ),
          );
    });

/// Books [transfer] as a settlement dated now. Null when either person holds
/// no asset account to move the money through.
Future<Transaction?> recordSettlement({
  required FireflyService service,
  required AccountOwnershipConfig config,
  required List<Account> accounts,
  required Transfer transfer,
  required String description,
}) async {
  final from = settlementAccountFor(
    personId: transfer.fromId,
    config: config,
    accounts: accounts,
  );
  final to = settlementAccountFor(
    personId: transfer.toId,
    config: config,
    accounts: accounts,
  );
  if (from == null || to == null) return null;
  return service.createTransaction(
    settlementTransaction(
      transfer: transfer,
      from: from,
      to: to,
      date: clock.now(),
      description: description,
    ),
  );
}
