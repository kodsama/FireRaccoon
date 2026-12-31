import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:fireraccoon/deployment/deployment_providers.dart';
import 'package:fireraccoon/deployment/fireraccoon_mode.dart';
import 'package:fireraccoon/providers/auto_lock_provider.dart';
import 'package:fireraccoon/providers/backup_providers.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/static_people_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  void withApp(
    void Function(FakeAsync async, ProviderContainer container) body, {
    bool requirePassword = true,
    bool server = false,
    ValueNotifier<BackupActivity>? activity,
  }) {
    fakeAsync((async) {
      withClock(async.getClock(DateTime.utc(2026, 1, 1, 12)), () {
        final container = ProviderContainer(
          overrides: [
            deploymentConfigProvider.overrideWithValue(
              server
                  ? const DeploymentConfig(mode: FireraccoonMode.server)
                  : const DeploymentConfig(mode: FireraccoonMode.local),
            ),
            peopleProvider.overrideWith(() => _People(requirePassword)),
            backupsProvider.overrideWith(() => _Backups(activity)),
          ],
        );
        if (activity != null) container.read(backupsProvider);
        container.listen(autoLockProvider, (_, _) {});
        body(async, container);
        container.dispose();
      });
    });
  }

  bool signedIn(ProviderContainer container) =>
      container.read(peopleProvider).currentPerson != null;

  void tap() => GestureBinding.instance.pointerRouter.route(
    const PointerDownEvent(pointer: 7),
  );

  test('an app left untouched asks for the password again', () {
    withApp((async, container) {
      async.elapse(kAutoLockAfter - const Duration(seconds: 1));
      expect(signedIn(container), isTrue);
      async.elapse(const Duration(seconds: 1));
      expect(signedIn(container), isFalse);
      expect(container.read(peopleProvider).lastSessionPerson?.name, 'Anna');
    });
  });

  test('a touch or a key starts the count again', () {
    withApp((async, container) {
      async.elapse(const Duration(minutes: 10));
      tap();
      async.elapse(const Duration(minutes: 10));
      HardwareKeyboard.instance.handleKeyEvent(
        const KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.keyA,
          logicalKey: LogicalKeyboardKey.keyA,
          timeStamp: Duration.zero,
        ),
      );
      async.elapse(const Duration(minutes: 10));
      expect(signedIn(container), isTrue);
      async.elapse(const Duration(minutes: 5));
      expect(signedIn(container), isFalse);
    });
  });

  test('the first touch after a night asleep does not keep it open', () {
    withApp((async, container) {
      // Asleep, a computer runs no timers: only the clock has moved.
      withClock(Clock.fixed(DateTime.utc(2026, 1, 2, 8)), tap);
      expect(signedIn(container), isFalse);
    });
  });

  test('coming back to it later locks before anything is touched', () {
    withApp((async, container) {
      final binding = WidgetsBinding.instance;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
      withClock(Clock.fixed(DateTime.utc(2026, 1, 2, 8)), () {
        for (final state in [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          binding.handleAppLifecycleStateChanged(state);
        }
      });
      expect(signedIn(container), isFalse);
    });
  });

  test('a running backup or restore is not interrupted', () {
    final activity = ValueNotifier(const BackupActivity(running: true));
    withApp((async, container) {
      async.elapse(const Duration(hours: 1));
      expect(signedIn(container), isTrue);
      activity.value = BackupActivity.idle;
      async.elapse(kAutoLockAfter);
      expect(signedIn(container), isFalse);
    }, activity: activity);
  });

  test('without password login, or on a server, nobody is signed out', () {
    withApp((async, container) {
      async.elapse(const Duration(days: 1));
      expect(signedIn(container), isTrue);
    }, requirePassword: false);
    withApp((async, container) {
      async.elapse(const Duration(days: 1));
      expect(signedIn(container), isTrue);
    }, server: true);
  });
}

class _People extends StaticPeopleNotifier {
  _People(this.requirePassword) : super([testPerson('1', 'Anna')]);

  final bool requirePassword;

  @override
  PeopleState build() =>
      super.build().copyWith(requirePasswordLogin: requirePassword);
}

class _Backups extends BackupsNotifier {
  _Backups(this._activity);

  final ValueNotifier<BackupActivity>? _activity;

  @override
  ValueListenable<BackupActivity> get progress => _activity ?? super.progress;
}
