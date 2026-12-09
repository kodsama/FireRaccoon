import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fireraccoon/providers/firefly_live_refresh_provider.dart';
import 'package:fireraccoon/providers/mcp_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var reloads = 0;

  /// A container with the live refresh mounted, as the app shell does, and a
  /// reload that only counts. Runs inside fake time so the coalescing window,
  /// the 60 s throttle and the 5 min timer are driven by [async].
  ProviderContainer mount(FakeAsync async, {Future<void> Function()? action}) {
    final container = ProviderContainer(
      overrides: [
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
}
