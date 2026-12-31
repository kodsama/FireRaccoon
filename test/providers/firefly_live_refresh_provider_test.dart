import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/firefly_live_refresh_provider.dart';
import 'package:fireraccoon/providers/mcp_provider.dart';
import 'package:fireraccoon_engine/models/account.dart';
import 'package:fireraccoon_engine/models/transaction.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mock_firefly_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var reloads = 0;

  /// A container with the live refresh mounted, as the app shell does, and a
  /// reload that only counts. Runs inside fake time so the coalescing window,
  /// the 60 s throttle and the 5 min timer are driven by [async].
  ProviderContainer mount(
    FakeAsync async, {
    Future<void> Function()? action,
    Future<bool> Function()? hasChanged,
  }) {
    final container = ProviderContainer(
      overrides: [
        fireflyChangedProvider.overrideWithValue(
          hasChanged ?? () async => true,
        ),
        fireflyRefreshActionProvider.overrideWithValue(
          action ??
              () {
                reloads++;
                return Future<void>.value();
              },
        ),
      ],
    );
    container.read(fireflyLiveRefreshProvider);
    return container;
  }

  void inFakeTime(void Function(FakeAsync async) body) {
    reloads = 0;
    fakeAsync((async) {
      withClock(async.getClock(DateTime.utc(2026, 1, 1, 12)), () {
        body(async);
      });
    });
  }

  void lifecycle(AppLifecycleState state) =>
      WidgetsBinding.instance.handleAppLifecycleStateChanged(state);

  // The framework asserts the legal transitions, so a return goes through
  // inactive as it does on a real window losing and regaining focus.
  void returnToApp() {
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
  }

  group('writes made through the MCP server', () {
    test('a burst of writes reloads once, after the window closes', () {
      inFakeTime((async) {
        final container = mount(async);
        final mcp = container.read(mcpServiceProvider);

        mcp.onDataChanged!();
        async.elapse(const Duration(milliseconds: 300));
        mcp.onDataChanged!();
        async.elapse(const Duration(milliseconds: 300));
        mcp.onDataChanged!();
        async.elapse(const Duration(milliseconds: 300));
        expect(reloads, 0, reason: 'still inside the first 1 s window');

        async.elapse(const Duration(milliseconds: 200));
        expect(reloads, 1);

        async.elapse(const Duration(minutes: 1));
        expect(reloads, 1, reason: 'no write, no reload');
        container.dispose();
      });
    });

    test('a write does not wait out the 60 s throttle', () {
      inFakeTime((async) {
        final container = mount(async);
        final mcp = container.read(mcpServiceProvider);

        mcp.onDataChanged!();
        async.elapse(const Duration(seconds: 2));
        expect(reloads, 1);

        mcp.onDataChanged!();
        async.elapse(const Duration(seconds: 2));
        expect(reloads, 2);
        container.dispose();
      });
    });
  });

  group('returning to the app', () {
    test('resume reloads, and another resume within 60 s does not', () {
      inFakeTime((async) {
        final container = mount(async);

        returnToApp();
        async.flushMicrotasks();
        expect(reloads, 1);

        async.elapse(const Duration(seconds: 10));
        returnToApp();
        async.flushMicrotasks();
        expect(reloads, 1, reason: 'a reload ran 10 s ago');

        async.elapse(const Duration(seconds: 60));
        returnToApp();
        async.flushMicrotasks();
        expect(reloads, 2);
        container.dispose();
      });
    });

    test('a resume while a reload is in flight does not start another', () {
      inFakeTime((async) {
        final pending = Completer<void>();
        final container = mount(
          async,
          action: () {
            reloads++;
            return pending.future;
          },
        );

        returnToApp();
        async.flushMicrotasks();
        expect(reloads, 1);

        async.elapse(const Duration(minutes: 5));
        expect(reloads, 1, reason: 'the periodic tick found a reload running');

        pending.complete();
        async.flushMicrotasks();
        async.elapse(const Duration(minutes: 5));
        expect(
          reloads,
          2,
          reason: 'the next tick runs once the reload is done',
        );
        container.dispose();
      });
    });

    test('a failed reload is logged and does not block the next one', () {
      inFakeTime((async) {
        var calls = 0;
        final container = mount(
          async,
          action: () {
            calls++;
            return calls == 1
                ? Future<void>.error(StateError('offline'))
                : Future<void>.value();
          },
        );

        returnToApp();
        async.flushMicrotasks();
        expect(calls, 1);

        async.elapse(const Duration(seconds: 61));
        returnToApp();
        async.flushMicrotasks();
        expect(calls, 2);
        container.dispose();
      });
    });
  });

  group('periodic check', () {
    test('reloads every five minutes while in the foreground', () {
      inFakeTime((async) {
        final container = mount(async);

        async.elapse(const Duration(minutes: 5));
        expect(reloads, 1);

        async.elapse(const Duration(minutes: 5));
        expect(reloads, 2);
        container.dispose();
      });
    });

    test('stops while in the background and resumes with the app', () {
      inFakeTime((async) {
        final container = mount(async);

        lifecycle(AppLifecycleState.inactive);
        lifecycle(AppLifecycleState.hidden);
        async.elapse(const Duration(minutes: 10));
        expect(reloads, 0, reason: 'nothing reloads behind the user');

        returnToApp();
        async.flushMicrotasks();
        expect(reloads, 1);
        container.dispose();
      });
    });
  });

  group('disposal', () {
    test('a disposed container stops reloading and ignores writes', () {
      inFakeTime((async) {
        final container = mount(async);
        final mcp = container.read(mcpServiceProvider);
        container.dispose();

        expect(mcp.onDataChanged, isNull);
        async.elapse(const Duration(minutes: 10));
        expect(reloads, 0);
      });
    });

    test('a scheduler ignores every call after dispose', () {
      inFakeTime((async) {
        final scheduler = FireflyRefreshScheduler(
          refresh: () async => reloads++,
          hasChanged: () async => true,
        );
        scheduler.dispose();

        scheduler.writeHappened();
        scheduler.checkForChanges();
        scheduler.setForeground(true);
        async.elapse(const Duration(minutes: 10));
        expect(reloads, 0);
      });
    });
  });

  test('the timer reloads only what changed', () {
    inFakeTime((async) {
      var changed = false;
      final container = mount(async, hasChanged: () async => changed);
      async.elapse(const Duration(minutes: 11));
      expect(reloads, 0);
      changed = true;
      async.elapse(const Duration(minutes: 5));
      expect(reloads, 1);
      container.dispose();
    });
  });

  test('a check that fails is not a change', () {
    inFakeTime((async) {
      final container = mount(
        async,
        hasChanged: () async => throw StateError('offline'),
      );
      async.elapse(const Duration(minutes: 6));
      expect(reloads, 0);
      container.dispose();
    });
  });

  test('a new row, an edit and a balance each count as a change', () async {
    Transaction row(String id, String text) => Transaction(
      id: id,
      type: 'withdrawal',
      date: DateTime(2026, 3, 1),
      amount: 5,
      description: text,
      sourceName: 'Savings',
      destinationName: 'Shop',
      categoryName: '',
      currencySymbol: '€',
      currencyCode: 'EUR',
    );
    Account savings(double balance) => Account(
      id: '1',
      name: 'Savings',
      type: 'asset',
      role: 'defaultAsset',
      currentBalance: balance,
      currencySymbol: '€',
      currencyCode: 'EUR',
    );
    final firefly = FakeFireflyService(
      accounts: [savings(10)],
      transactions: [row('1', 'Food')],
    );
    final container = ProviderContainer(
      overrides: [apiServiceProvider.overrideWithValue(firefly)],
    );
    addTearDown(container.dispose);
    final changed = container.read(fireflyChangedProvider);

    expect(await changed(), isTrue, reason: 'nothing to compare with yet');
    expect(await changed(), isFalse);
    firefly.transactions[0] = row('1', 'Bread');
    expect(await changed(), isTrue);
    firefly.accounts[0] = savings(11);
    expect(await changed(), isTrue);
    firefly.transactions.add(row('2', 'Soap'));
    expect(await changed(), isTrue);
    expect(await changed(), isFalse);
  });

  test('nothing changes while there is no connection', () async {
    final container = ProviderContainer(
      overrides: [apiServiceProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);
    expect(await container.read(fireflyChangedProvider)(), isFalse);
  });
}
