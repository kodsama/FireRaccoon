import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';

import 'data_providers.dart';
import 'firefly_data_refresh.dart';
import 'mcp_provider.dart';

/// Decides when the cached Firefly data is re-read without the user asking.
///
/// Three sources reach it. A write that an agent made through the MCP server
/// arrives as [writeHappened] and is coalesced, because an agent often writes
/// several rows in a row and one reload covers them all. Returning to the app
/// or its window arrives as [checkForChanges], which is throttled, since focus
/// flips often and each reload is a full set of API calls. A periodic timer
/// also calls [checkForChanges] while the app is in the foreground, for changes
/// made in Firefly itself, which nothing pushes to the app, once [hasChanged]
/// says there are any.
class FireflyRefreshScheduler {
  FireflyRefreshScheduler({
    required this.refresh,
    required this.hasChanged,
    this.coalesce = const Duration(seconds: 1),
    this.minInterval = const Duration(seconds: 60),
    this.period = const Duration(minutes: 5),
  });

  static final _log = AppLogger.scoped('firefly.refresh');

  final Future<void> Function() refresh;

  /// Asked by the timer before it reloads. Reloading reads the last year and
  /// more, which on a phone left open was most of what it did.
  final Future<bool> Function() hasChanged;

  /// Window a burst of writes is folded into. Starts at the first write, so a
  /// steady stream still reloads once per window rather than never.
  final Duration coalesce;

  /// Fewest time between reloads started by [checkForChanges].
  final Duration minInterval;

  /// How often the periodic check runs while the app is in the foreground.
  final Duration period;

  Timer? _pendingWrite;
  Timer? _periodic;
  DateTime? _lastStarted;
  bool _inFlight = false;
  bool _disposed = false;

  void writeHappened() {
    if (_disposed || _pendingWrite != null) return;
    _pendingWrite = Timer(coalesce, () {
      _pendingWrite = null;
      _start();
    });
  }

  void checkForChanges() {
    if (_disposed || _inFlight) return;
    final last = _lastStarted;
    if (last != null && clock.now().difference(last) < minInterval) return;
    _start();
  }

  /// Runs the periodic check only while in the foreground. A timer left going
  /// in the background would reload data nobody is looking at.
  void setForeground(bool foreground) {
    _periodic?.cancel();
    _periodic = null;
    if (foreground && !_disposed) {
      _periodic = Timer.periodic(period, (_) => unawaited(_checkCheaply()));
    }
  }

  Future<void> _checkCheaply() async {
    try {
      if (await hasChanged()) checkForChanges();
    } on Object catch (error, stack) {
      _log.warning('Could not ask Firefly what changed', error, stack);
    }
  }

  void dispose() {
    _disposed = true;
    _pendingWrite?.cancel();
    _periodic?.cancel();
  }

  void _start() {
    _inFlight = true;
    _lastStarted = clock.now();
    unawaited(
      refresh()
          .catchError((Object error, StackTrace stack) {
            _log.warning('Background Firefly refresh failed', error, stack);
          })
          .whenComplete(() => _inFlight = false),
    );
  }
}

/// The reload the background refresh performs. A seam so tests can count
/// reloads without standing up every Firefly-backed provider.
final fireflyRefreshActionProvider = Provider<Future<void> Function()>((ref) {
  final container = ref.container;
  return () => refreshFireflyData(container);
});

/// Whether the balances or the newest transactions differ from the last time it
/// was asked. Two requests, against the dozens a reload takes. A new category on
/// an old row goes unseen until the next return to the app.
final fireflyChangedProvider = Provider<Future<bool> Function()>((ref) {
  String? last;
  return () async {
    final service = ref.read(apiServiceProvider);
    if (service == null) return false;
    final (accounts, newest) = await (
      service.getAccounts(),
      service.getTransactionsPage(page: 1, limit: 50),
    ).wait;
    final now = jsonEncode([
      newest.total,
      for (final account in accounts)
        [account.id, account.name, account.currentBalance],
      for (final row in newest.transactions) transactionRow(row),
    ]);
    final changed = now != last;
    last = now;
    return changed;
  };
});

/// Keeps the app's Firefly caches current. Watched once from the app shell, so
/// it lives as long as the session and is not repeated per screen.
final fireflyLiveRefreshProvider = Provider<void>((ref) {
  final scheduler = FireflyRefreshScheduler(
    refresh: ref.read(fireflyRefreshActionProvider),
    hasChanged: ref.read(fireflyChangedProvider),
  );
  final mcp = ref.read(mcpServiceProvider);
  mcp.onDataChanged = scheduler.writeHappened;

  // A desktop window coming back from hidden is a show, not a resume, so both
  // count as a return. This Flutter has no focus callback to use instead.
  final lifecycle = AppLifecycleListener(
    onResume: scheduler.checkForChanges,
    onShow: scheduler.checkForChanges,
    onStateChange: (state) =>
        scheduler.setForeground(state == AppLifecycleState.resumed),
  );
  scheduler.setForeground(true);

  ref.onDispose(() {
    mcp.onDataChanged = null;
    lifecycle.dispose();
    scheduler.dispose();
  });
});
