import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../deployment/deployment_providers.dart';
import 'backup_providers.dart';
import 'people_providers.dart';

/// How long the app may sit untouched before it asks who is there again.
const Duration kAutoLockAfter = Duration(minutes: 15);

/// Signs out whoever left the app untouched, where people sign in with a
/// password.
///
/// A phone keeps an app alive for days, and a window stays open for longer, so
/// asking at launch alone meant hardly ever asking. A server ends its own
/// sessions and is left to it.
///
/// Watched from the app shell, and disposed with it: nothing is counted while
/// the login page shows, and a new sign-in starts from nothing.
final autoLockProvider = Provider.autoDispose<void>((ref) {
  final wanted =
      !ref.watch(deploymentConfigProvider).isServer &&
      ref.watch(peopleProvider.select((people) => people.requirePasswordLogin));
  if (!wanted) return;

  var touchedAt = clock.now();
  Timer? timer;

  // Nobody touches anything while a ledger is restored, and leaving the screen
  // halfway takes the answer about what was written with it.
  bool working() =>
      ref.read(backupsProvider.exists) &&
      ref.read(backupsProvider.notifier).progress.value.running;

  void check() {
    if (working()) touchedAt = clock.now();
    final left = kAutoLockAfter - clock.now().difference(touchedAt);
    timer?.cancel();
    if (left > Duration.zero) {
      timer = Timer(left, check);
    } else {
      unawaited(ref.read(peopleProvider.notifier).logout());
    }
  }

  // Checked before it is counted: after a computer slept, the first touch can
  // arrive ahead of the timer, and would have excused the whole night.
  void touched() {
    if (clock.now().difference(touchedAt) >= kAutoLockAfter) {
      check();
    } else {
      touchedAt = clock.now();
    }
  }

  void onPointer(PointerEvent _) => touched();
  bool onKey(KeyEvent _) {
    touched();
    return false;
  }

  final pointers = GestureBinding.instance.pointerRouter;
  pointers.addGlobalRoute(onPointer);
  HardwareKeyboard.instance.addHandler(onKey);
  final lifecycle = AppLifecycleListener(onShow: check, onResume: check);
  check();

  ref.onDispose(() {
    timer?.cancel();
    lifecycle.dispose();
    HardwareKeyboard.instance.removeHandler(onKey);
    pointers.removeGlobalRoute(onPointer);
  });
});
