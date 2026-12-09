import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/router/transactions_route.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('TransactionsRoute tag and budget', () {
    test('locationWithEntities keeps the sets it is not handed', () {
      const base = TransactionsRouteFilters(
        tags: {'Holiday'},
        budgets: {'Fun'},
      );
      final next = TransactionsRoute.filtersFromUri(
        Uri.parse(
          TransactionsRoute.locationWithEntities(base, categories: {'Food'}),
        ),
      );
      expect(next.categories, {'Food'});
      expect(next.tags, {'Holiday'});
      expect(next.budgets, {'Fun'});
    });

    test('locationPreservingScope carries them', () {
      const base = TransactionsRouteFilters(
        tags: {'Holiday', 'Work'},
        budgets: {'Fun'},
      );
      final uri = Uri.parse(
        TransactionsRoute.locationPreservingScope(base, account: 'Checking'),
      );
      expect(uri.queryParametersAll['tag'], ['Holiday', 'Work']);
      expect(uri.queryParameters['budget'], 'Fun');
    });
  });

  group('TransactionsRoute', () {
    test('location without filters returns base path', () {
      expect(TransactionsRoute.location(), '/transactions');
    });

    test('location with group adds group query parameter', () {
      expect(
        TransactionsRoute.location(group: TransactionGroupType.category),
        '/transactions?group=category',
      );
    });

    test('location with account and group includes both parameters', () {
      final uri = Uri.parse(
        TransactionsRoute.location(
          account: 'Checking',
          group: TransactionGroupType.payee,
        ),
      );
      expect(uri.path, '/transactions');
      expect(uri.queryParameters['account'], 'Checking');
      expect(uri.queryParameters['group'], 'payee');
    });

    test('location with accounts encodes as a csv query parameter', () {
      final uri = Uri.parse(
        TransactionsRoute.location(accounts: ['Checking', 'Savings']),
      );
      expect(uri.path, '/transactions');
      expect(uri.queryParameters['accounts'], 'Checking,Savings');
    });

    test('accountFromUri reads account query parameter', () {
      final uri = Uri.parse('/transactions?account=Savings');
      expect(TransactionsRoute.accountFromUri(uri), 'Savings');
    });

    test('accountsFromUri reads and normalizes account list', () {
      final uri = Uri.parse(
        '/transactions?accounts=Checking,Savings,Checking,%20',
      );
      expect(TransactionsRoute.accountsFromUri(uri), ['Checking', 'Savings']);
    });

    test('groupFromUri reads group query parameter', () {
      final uri = Uri.parse('/transactions?group=type');
      expect(TransactionsRoute.groupFromUri(uri), TransactionGroupType.type);
    });

    test('location normalizes accounts and emits reconciliation filters', () {
      final uri = Uri.parse(
        TransactionsRoute.location(
          accounts: [' Checking ', '', 'Checking', 'Savings'],
          reconcile: true,
          reconciledFilter: ReconciledFilter.reconciled,
        ),
      );

      expect(uri.queryParameters['accounts'], 'Checking,Savings');
      expect(uri.queryParameters['reconcile'], '1');
      expect(uri.queryParameters['reconciled_filter'], 'reconciled');
    });

    test('missing-field filters round-trip through the query', () {
      final uri = Uri.parse(
        TransactionsRoute.location(
          missingFields: const {
            TransactionField.tags,
            TransactionField.category,
          },
        ),
      );

      // Declaration order, so the same selection always makes the same link.
      expect(uri.queryParameters['missing'], 'category,tags');
      expect(TransactionsRoute.filtersFromUri(uri).missingFields, {
        TransactionField.category,
        TransactionField.tags,
      });
    });

    test('an unrecognised missing field is ignored, not fatal', () {
      // A stale link narrows the list less than it asked rather than failing
      // to open at all.
      final filters = TransactionsRoute.filtersFromUri(
        Uri.parse('/transactions?missing=category,colour'),
      );

      expect(filters.missingFields, {TransactionField.category});
    });

    test('the period share round-trips and is off unless asked for', () {
      final narrowed = Uri.parse(
        TransactionsRoute.location(
          missingFields: const {TransactionField.category},
          inPeriod: true,
        ),
      );

      expect(narrowed.queryParameters['in_period'], '1');
      expect(TransactionsRoute.filtersFromUri(narrowed).inPeriod, isTrue);

      final whole = Uri.parse(
        TransactionsRoute.location(
          missingFields: const {TransactionField.category},
        ),
      );
      expect(whole.queryParameters.containsKey('in_period'), isFalse);
      expect(TransactionsRoute.filtersFromUri(whole).inPeriod, isFalse);
    });

    test('no missing filter leaves the parameter off entirely', () {
      final uri = Uri.parse(TransactionsRoute.location());

      expect(uri.queryParameters.containsKey('missing'), isFalse);
      expect(TransactionsRoute.filtersFromUri(uri).missingFields, isEmpty);
    });

    test('state helpers read account, accounts, group, and filters', () {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/transactions',
            builder: (_, _) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(router.dispose);
      final uri = Uri.parse(
        '/transactions?account=Checking&accounts=Checking,Savings'
        '&group=payee&type=expense',
      );
      final state = GoRouterState(
        router.configuration,
        uri: uri,
        matchedLocation: '/transactions',
        fullPath: '/transactions',
        pathParameters: const {},
        pageKey: const ValueKey('transactions'),
      );

      expect(TransactionsRoute.accountFrom(state), 'Checking');
      expect(TransactionsRoute.accountsFrom(state), ['Checking', 'Savings']);
      expect(TransactionsRoute.groupFrom(state), TransactionGroupType.payee);
      expect(
        TransactionsRoute.filtersFrom(state).type,
        TransactionTypeFilter.expense,
      );
    });
  });
}
