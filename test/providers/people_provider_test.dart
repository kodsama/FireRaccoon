import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:fireraccoon_engine/fireraccoon_engine.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fireraccoon/fun_modes/fun_mode.dart';
import 'package:fireraccoon/models/people_models.dart';
import 'package:fireraccoon/providers/agent_keys_provider.dart';
import 'package:fireraccoon/store/agent_key_store.dart';
import 'package:fireraccoon/providers/data_providers.dart';
import 'package:fireraccoon/providers/locale_provider.dart';
import 'package:fireraccoon/providers/people_providers.dart';
import 'package:fireraccoon/providers/theme_provider.dart';
import 'package:fireraccoon/services/biometric_auth.dart';
import 'package:fireraccoon/utils/password_policy.dart';

import '../helpers/fake_biometric_auth.dart';
import '../helpers/mock_firefly_service.dart';
import '../helpers/password_cost.dart';

const String _kStrongPassword = 'Correct-Horse9!';
const int _kColor = 0xFF3B82F6;

class _ThrowingStoragePlatform extends TestFlutterSecureStoragePlatform {
  _ThrowingStoragePlatform() : super({});

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => throw Exception('storage unavailable');

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async => throw Exception('storage unavailable');

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async => throw Exception('storage unavailable');
}

/// A keychain that can be locked and opened again.
class _LockableStoragePlatform extends TestFlutterSecureStoragePlatform {
  _LockableStoragePlatform(super.data);

  bool locked = false;

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async {
    if (locked) throw Exception('keychain is locked');
    return super.read(key: key, options: options);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, String> secureStorage;
  late FakeBiometricAuth biometricAuth;

  setUp(() async {
    secureStorage = {};
    biometricAuth = FakeBiometricAuth();
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      secureStorage,
    );
    SharedPreferences.setMockInitialValues({});
  });

  Future<Person> addAdmin(
    ProviderContainer container, {
    String name = 'alex',
    String? password = _kStrongPassword,
  }) {
    return container
        .read(peopleProvider.notifier)
        .addPerson(name: name, colorValue: _kColor, password: password);
  }

  Future<void> waitHydrated(ProviderContainer container) async {
    for (var i = 0; i < 40; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      if (container.read(peopleProvider).isHydrated) return;
    }
    fail('people provider never hydrated');
  }

  Future<ProviderContainer> buildContainer({BiometricAuth? biometrics}) async {
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        peopleProvider.overrideWith(
          () => PeopleNotifier(
            storage: const FlutterSecureStorage(),
            biometricAuth: biometrics ?? biometricAuth,
            pbkdf2Iterations: kTestPbkdf2Iterations,
          ),
        ),
      ],
    );
  }

  group('bootstrap and first admin', () {
    test('starts empty with no people', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);

      final state = container.read(peopleProvider);
      expect(state.isEnabled, isFalse);
      expect(state.requiresLoginGate, isFalse);
      expect(container.read(canWriteFinancialDataProvider), isTrue);
    });

    test('addPerson makes the first person admin and signs them in', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);

      final admin = await addAdmin(container);

      final state = container.read(peopleProvider);
      expect(state.isEnabled, isTrue);
      expect(state.people.single.role, PersonRole.admin);
      expect(state.currentPerson?.id, admin.id);
      expect(state.requiresLoginGate, isFalse);
      expect(container.read(currentPersonProvider)?.name, 'alex');
    });

    test('addPerson rejects a weak password', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);

      expect(
        () => container
            .read(peopleProvider.notifier)
            .addPerson(name: 'alex', colorValue: _kColor, password: 'weak'),
        throwsStateError,
      );
      expect(container.read(peopleProvider).isEnabled, isFalse);
    });

    test('second person is a regular user, not admin', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);

      await addAdmin(container);
      final other = await container
          .read(peopleProvider.notifier)
          .addPerson(
            name: 'sam',
            colorValue: 0xFF10B981,
            password: _kStrongPassword,
          );

      expect(other.role, PersonRole.user);
      expect(container.read(peopleProvider).people, hasLength(2));
    });

    test('keeps in-memory people when secure storage is unavailable', () async {
      FlutterSecureStoragePlatform.instance = _ThrowingStoragePlatform();
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);

      await addAdmin(container);
      await container.read(peopleProvider.notifier).logout();

      expect(container.read(peopleProvider).people.single.name, 'alex');
      expect(container.read(peopleProvider).currentPerson, isNull);
    });
  });

  test('a keychain that will not answer does not cost the passwords', () async {
    final first = await buildContainer();
    await waitHydrated(first);
    await addAdmin(first);
    await first.read(peopleProvider.notifier).setRequirePasswordLogin(true);
    first.dispose();
    final stored = secureStorage[kPeopleAuthStorageKey];
    expect(stored, contains('passwordHash'));

    final keychain = _LockableStoragePlatform(secureStorage)..locked = true;
    FlutterSecureStoragePlatform.instance = keychain;
    final service = StateProvider<FireflyService?>((_) => null);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        apiServiceProvider.overrideWith((ref) => ref.watch(service)),
        peopleProvider.overrideWith(
          () => PeopleNotifier(
            storage: const FlutterSecureStorage(),
            biometricAuth: biometricAuth,
            pbkdf2Iterations: kTestPbkdf2Iterations,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await waitHydrated(container);

    // Nor does it make everybody look like having none.
    final locked = container.read(peopleProvider);
    expect(locked.passwordsUnread, isTrue);
    expect(locked.requiresLoginGate, isTrue);
    expect(
      await container
          .read(peopleProvider.notifier)
          .selectPerson(locked.people.single.id),
      isNull,
    );
    keychain.locked = false;
    // A change made while nobody knows who has a password.
    await container
        .read(peopleProvider.notifier)
        .updatePerson(
          container.read(peopleProvider).people.single.copyWith(name: 'Alexa'),
        );
    expect(secureStorage[kPeopleAuthStorageKey], stored);

    // The credentials arriving is how the app learns the keychain opened.
    container.read(service.notifier).state = FakeFireflyService();
    for (var i = 0; i < 40; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      if (container.read(peopleProvider).requirePasswordLogin) break;
    }
    final state = container.read(peopleProvider);
    expect(state.requirePasswordLogin, isTrue);
    expect(state.people.single.hasPassword, isTrue);
    expect(state.currentPerson, isNull);
  });

  group('login', () {
    Future<ProviderContainer> containerWithAdmin() async {
      final container = await buildContainer();
      await waitHydrated(container);
      await addAdmin(container);
      await container.read(peopleProvider.notifier).logout();
      return container;
    }

    test('requires login once signed out and people exist', () async {
      final container = await containerWithAdmin();
      addTearDown(container.dispose);

      expect(container.read(peopleProvider).requiresLoginGate, isTrue);
    });

    test('succeeds with the correct name and password', () async {
      final container = await containerWithAdmin();
      addTearDown(container.dispose);

      final person = await container
          .read(peopleProvider.notifier)
          .login('alex', _kStrongPassword);

      expect(person, isNotNull);
      expect(container.read(peopleProvider).currentPerson?.name, 'alex');
      expect(container.read(peopleProvider).requiresLoginGate, isFalse);
    });

    test('is case-insensitive on name', () async {
      final container = await containerWithAdmin();
      addTearDown(container.dispose);

      final person = await container
          .read(peopleProvider.notifier)
          .login('ALEX', _kStrongPassword);

      expect(person, isNotNull);
    });

    test('rejects an incorrect password', () async {
      final container = await containerWithAdmin();
      addTearDown(container.dispose);

      final person = await container
          .read(peopleProvider.notifier)
          .login('alex', 'wrong-password');

      expect(person, isNull);
      expect(container.read(peopleProvider).currentPerson, isNull);
    });

    test('rejects an unknown name', () async {
      final container = await containerWithAdmin();
      addTearDown(container.dispose);

      final person = await container
          .read(peopleProvider.notifier)
          .login('nobody', _kStrongPassword);

      expect(person, isNull);
    });

    test('logout clears the current session', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      await addAdmin(container);

      await container.read(peopleProvider.notifier).logout();

      expect(container.read(peopleProvider).currentPerson, isNull);
      expect(container.read(peopleProvider).requiresLoginGate, isTrue);
    });
  });

  group('person management and roles', () {
    Future<ProviderContainer> containerWithAdminSignedIn() async {
      final container = await buildContainer();
      await waitHydrated(container);
      await addAdmin(container);
      return container;
    }

    test('admin can add another person with a distinct role', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);

      final viewer = await container
          .read(peopleProvider.notifier)
          .addPerson(
            name: 'sam',
            colorValue: 0xFF10B981,
            password: _kStrongPassword,
            role: PersonRole.viewer,
          );

      expect(container.read(peopleProvider).people, hasLength(2));
      expect(viewer.role, PersonRole.viewer);
    });

    test('addPerson rejects a duplicate name', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);

      expect(
        () => container
            .read(peopleProvider.notifier)
            .addPerson(
              name: 'Alex',
              colorValue: 0xFF10B981,
              password: _kStrongPassword,
            ),
        throwsStateError,
      );
    });

    test('viewer cannot manage people; admin can', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);
      await container
          .read(peopleProvider.notifier)
          .addPerson(
            name: 'sam',
            colorValue: 0xFF10B981,
            password: _kStrongPassword,
            role: PersonRole.viewer,
          );

      expect(container.read(canManagePeopleProvider), isTrue);
      expect(container.read(canWriteFinancialDataProvider), isTrue);
      expect(container.read(canManageFireflyConnectionProvider), isTrue);

      await container.read(peopleProvider.notifier).logout();
      await container
          .read(peopleProvider.notifier)
          .login('sam', _kStrongPassword);

      expect(container.read(canManagePeopleProvider), isFalse);
      expect(container.read(canWriteFinancialDataProvider), isFalse);
      expect(container.read(canManageFireflyConnectionProvider), isFalse);
    });

    test(
      'removePerson signs the deleted person out if they were active',
      () async {
        final container = await containerWithAdminSignedIn();
        addTearDown(container.dispose);
        final viewer = await container
            .read(peopleProvider.notifier)
            .addPerson(
              name: 'sam',
              colorValue: 0xFF10B981,
              password: _kStrongPassword,
              role: PersonRole.viewer,
            );
        await container.read(peopleProvider.notifier).logout();
        await container
            .read(peopleProvider.notifier)
            .login('sam', _kStrongPassword);

        await container.read(peopleProvider.notifier).removePerson(viewer.id);

        expect(container.read(peopleProvider).people, hasLength(1));
        expect(container.read(peopleProvider).currentPerson, isNull);
      },
    );

    test(
      'removePerson keeps the session when deleting another person',
      () async {
        final container = await containerWithAdminSignedIn();
        addTearDown(container.dispose);
        final viewer = await container
            .read(peopleProvider.notifier)
            .addPerson(
              name: 'sam',
              colorValue: 0xFF10B981,
              password: _kStrongPassword,
              role: PersonRole.viewer,
            );

        await container.read(peopleProvider.notifier).removePerson(viewer.id);

        expect(container.read(peopleProvider).currentPerson?.name, 'alex');
        expect(container.read(peopleProvider).lastSessionPerson?.name, 'alex');
      },
    );

    test('removePerson refuses to delete the only admin', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);
      final admin = container.read(peopleProvider).people.single;

      await expectLater(
        container.read(peopleProvider.notifier).removePerson(admin.id),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('only admin'),
          ),
        ),
      );
      expect(container.read(peopleProvider).people, hasLength(1));
      expect(
        container.read(peopleProvider).people.single.role,
        PersonRole.admin,
      );
    });

    test('updatePerson refuses to demote the only admin', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);
      final admin = container.read(peopleProvider).people.single;

      await expectLater(
        container
            .read(peopleProvider.notifier)
            .updatePerson(admin.copyWith(role: PersonRole.user)),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('only admin'),
          ),
        ),
      );
      expect(
        container.read(peopleProvider).people.single.role,
        PersonRole.admin,
      );
    });

    test('hydrate promotes a person when no admin remains', () async {
      SharedPreferences.setMockInitialValues({
        kPeopleConfigPreferenceKey: AccountOwnershipConfig(
          people: [
            Person(
              id: 'p1',
              name: 'Alex',
              colorValue: _kColor,
              role: PersonRole.user,
              createdAtIso: '2026-01-01T00:00:00.000Z',
            ),
          ],
        ).encode(),
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          peopleProvider.overrideWith(
            () => PeopleNotifier(
              storage: const FlutterSecureStorage(),
              biometricAuth: biometricAuth,
              pbkdf2Iterations: kTestPbkdf2Iterations,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await waitHydrated(container);

      expect(
        container.read(peopleProvider).people.single.role,
        PersonRole.admin,
      );
    });

    test('changePassword rejects the wrong old password', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);
      final admin = container.read(peopleProvider).people.single;

      final changed = await container
          .read(peopleProvider.notifier)
          .changePassword(
            admin.id,
            oldPassword: 'not-the-password',
            newPassword: 'New-Password9!',
          );

      expect(changed, isFalse);
      final stillWorks = await container
          .read(peopleProvider.notifier)
          .login('alex', _kStrongPassword);
      expect(stillWorks, isNotNull);
    });

    test('signing in makes an old hash again at today\'s cost', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);
      final notifier = container.read(peopleProvider.notifier);
      final weak = await hashPassword(
        _kStrongPassword,
        iterations: kTestPbkdf2Iterations ~/ 2,
      );
      await notifier.updatePerson(
        container
            .read(peopleProvider)
            .people
            .single
            .copyWith(passwordHash: weak.hash, salt: weak.salt),
      );

      await notifier.logout();
      expect(await notifier.login('alex', _kStrongPassword), isNotNull);

      final hash = container.read(peopleProvider).people.single.passwordHash!;
      expect(decodePasswordHash(hash).iterations, kTestPbkdf2Iterations);
      await notifier.logout();
      expect(await notifier.login('alex', _kStrongPassword), isNotNull);
    });

    test('changePassword updates the password used to log in', () async {
      final container = await containerWithAdminSignedIn();
      addTearDown(container.dispose);
      final admin = container.read(peopleProvider).people.single;

      final changed = await container
          .read(peopleProvider.notifier)
          .changePassword(
            admin.id,
            oldPassword: _kStrongPassword,
            newPassword: 'New-Password9!',
          );
      expect(changed, isTrue);

      await container.read(peopleProvider.notifier).logout();
      final oldFails = await container
          .read(peopleProvider.notifier)
          .login('alex', _kStrongPassword);
      final newWorks = await container
          .read(peopleProvider.notifier)
          .login('alex', 'New-Password9!');

      expect(oldFails, isNull);
      expect(newWorks, isNotNull);
    });

    test(
      'changePassword rejects unknown people and weak new passwords',
      () async {
        final container = await containerWithAdminSignedIn();
        addTearDown(container.dispose);
        final admin = container.read(peopleProvider).people.single;

        expect(
          () => container
              .read(peopleProvider.notifier)
              .changePassword(
                'missing',
                oldPassword: _kStrongPassword,
                newPassword: 'New-Password9!',
              ),
          throwsArgumentError,
        );
        expect(
          () => container
              .read(peopleProvider.notifier)
              .changePassword(
                admin.id,
                oldPassword: _kStrongPassword,
                newPassword: 'weak',
              ),
          throwsStateError,
        );
      },
    );

    test('a new password ends the agent keys made under the old one', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      final admin = await addAdmin(container);
      final keys = container.read(agentKeysProvider.notifier);
      await container.read(agentKeysProvider.future);
      await keys.issue('Claude Code');
      Future<bool> change(String from, String to) => container
          .read(peopleProvider.notifier)
          .changePassword(admin.id, oldPassword: from, newPassword: to);

      expect(await change('Wrong-pass1!', 'Brand-new-pass9!'), isFalse);
      expect(keys.localRecords.single.isActive, isTrue);

      expect(await change(_kStrongPassword, 'Brand-new-pass9!'), isTrue);
      await container.read(agentKeysProvider.future);
      expect(keys.localRecords.single.isActive, isFalse);
      expect((await AgentKeyStore().load()).single.isActive, isFalse);
    });

    test('setPassword and clearPassword round-trip', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);

      final admin = await container
          .read(peopleProvider.notifier)
          .addPerson(name: 'alex', colorValue: _kColor);
      expect(admin.hasPassword, isFalse);

      await container
          .read(peopleProvider.notifier)
          .setPassword(admin.id, _kStrongPassword);
      expect(container.read(peopleProvider).people.single.hasPassword, isTrue);

      await container.read(peopleProvider.notifier).clearPassword(admin.id);
      expect(container.read(peopleProvider).people.single.hasPassword, isFalse);
      expect(
        container.read(peopleProvider).people.single.biometricsEnabled,
        isFalse,
      );
    });
  });

  group('requirePasswordLogin and session persistence', () {
    test('a persistent session survives reload by default', () async {
      final firstContainer = await buildContainer();
      await waitHydrated(firstContainer);
      await addAdmin(firstContainer);
      firstContainer.dispose();

      final secondContainer = await buildContainer();
      addTearDown(secondContainer.dispose);
      await waitHydrated(secondContainer);

      expect(secondContainer.read(peopleProvider).currentPerson?.name, 'alex');
      expect(secondContainer.read(peopleProvider).requiresLoginGate, isFalse);
    });

    test('requirePasswordLogin forces a fresh login even with a remembered session', () async {
      final firstContainer = await buildContainer();
      await waitHydrated(firstContainer);
      await addAdmin(firstContainer);
      final missing = await firstContainer
          .read(peopleProvider.notifier)
          .setRequirePasswordLogin(true);
      expect(missing, isEmpty);
      firstContainer.dispose();

      final secondContainer = await buildContainer();
      addTearDown(secondContainer.dispose);
      await waitHydrated(secondContainer);

      expect(secondContainer.read(peopleProvider).currentPerson, isNull);
      expect(secondContainer.read(peopleProvider).requiresLoginGate, isTrue);

      final person = await secondContainer
          .read(peopleProvider.notifier)
          .login('alex', _kStrongPassword);
      expect(person, isNotNull);
    });

    test(
      'setRequirePasswordLogin is blocked when people are missing passwords',
      () async {
        final container = await buildContainer();
        addTearDown(container.dispose);
        await waitHydrated(container);

        await container
            .read(peopleProvider.notifier)
            .addPerson(name: 'alex', colorValue: _kColor);
        await container
            .read(peopleProvider.notifier)
            .addPerson(name: 'sam', colorValue: 0xFF10B981);

        final missing = await container
            .read(peopleProvider.notifier)
            .setRequirePasswordLogin(true);

        expect(missing.map((p) => p.name), ['alex', 'sam']);
        expect(container.read(peopleProvider).requirePasswordLogin, isFalse);
      },
    );

    test(
      'login restores appearance prefs and defaults filter to person id',
      () async {
        final container = await buildContainer();
        addTearDown(container.dispose);
        await waitHydrated(container);
        final admin = await addAdmin(container);
        await container
            .read(peopleProvider.notifier)
            .updatePerson(
              admin.copyWith(
                preferences: const PersonPreferences(
                  themeModeName: 'dark',
                  funModeName: 'none',
                  localeCode: 'fr',
                ),
              ),
            );
        await container.read(peopleProvider.notifier).logout();

        await container
            .read(peopleProvider.notifier)
            .login('alex', _kStrongPassword);

        expect(container.read(themeProvider).themeMode, ThemeMode.dark);
        expect(container.read(localeProvider).languageCode, 'fr');
        expect(container.read(activePersonFilterProvider), admin.id);

        container
            .read(localeProvider.notifier)
            .setLocale(AppLocale.fromCode('en'));
        await Future<void>.delayed(Duration.zero);
        expect(
          container.read(peopleProvider).currentPerson?.preferences.localeCode,
          'en',
        );
      },
    );

    test('login applies a stored personFilterId preference', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      final admin = await addAdmin(container);
      await container
          .read(peopleProvider.notifier)
          .updatePerson(
            admin.copyWith(
              preferences: const PersonPreferences(
                personFilterId: 'custom-filter',
              ),
            ),
          );
      await container.read(peopleProvider.notifier).logout();

      await container
          .read(peopleProvider.notifier)
          .login('alex', _kStrongPassword);

      expect(container.read(activePersonFilterProvider), 'custom-filter');
    });

    test(
      'selectPerson refuses a password holder when password login is off',
      () async {
        final container = await buildContainer();
        addTearDown(container.dispose);
        await waitHydrated(container);
        final admin = await addAdmin(container);
        final other = await container
            .read(peopleProvider.notifier)
            .addPerson(
              name: 'bob',
              colorValue: 0xFF10B981,
              password: _kStrongPassword,
            );

        expect(
          await container.read(peopleProvider.notifier).selectPerson(other.id),
          isNull,
        );
        expect(
          container.read(peopleProvider).loggedInPersonId,
          isNot(other.id),
        );

        expect(
          await container
              .read(peopleProvider.notifier)
              .selectPersonWithPassword(other.id, 'Wrong-Horse9!'),
          isNull,
        );
        expect(
          container.read(peopleProvider).loggedInPersonId,
          isNot(other.id),
        );

        final selected = await container
            .read(peopleProvider.notifier)
            .selectPersonWithPassword(other.id, _kStrongPassword);
        expect(selected?.name, 'bob');
        expect(container.read(peopleProvider).currentPerson?.id, other.id);
        expect(container.read(activePersonFilterProvider), other.id);

        await container.read(peopleProvider.notifier).logout();
        final missing = await container
            .read(peopleProvider.notifier)
            .setRequirePasswordLogin(true);
        expect(missing, isEmpty);
        expect(
          await container.read(peopleProvider.notifier).selectPerson(admin.id),
          isNull,
        );
        expect(container.read(peopleProvider).loggedInPersonId, isNull);
      },
    );

    test('selectPerson logs in a person without a password when password login is off', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      await addAdmin(container);
      final guest = await container
          .read(peopleProvider.notifier)
          .addPerson(name: 'guest', colorValue: 0xFF10B981);

      final selected = await container
          .read(peopleProvider.notifier)
          .selectPerson(guest.id);
      expect(selected?.name, 'guest');
      expect(container.read(peopleProvider).currentPerson?.id, guest.id);
    });

    test('login falls back for unknown stored appearance names', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      final admin = await addAdmin(container);
      await container
          .read(peopleProvider.notifier)
          .updatePerson(
            admin.copyWith(
              preferences: const PersonPreferences(
                themeModeName: 'unknown',
                funModeName: 'unknown',
              ),
            ),
          );
      await container.read(peopleProvider.notifier).logout();

      await container
          .read(peopleProvider.notifier)
          .login('alex', _kStrongPassword);

      expect(container.read(themeProvider).themeMode, ThemeMode.system);
      expect(container.read(themeProvider).funMode, FunMode.none);
    });
  });

  group('biometrics', () {
    test('setBiometricsEnabled requires a successful auth prompt', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      final admin = await addAdmin(container);

      biometricAuth.authenticateResult = false;
      final failed = await container
          .read(peopleProvider.notifier)
          .setBiometricsEnabled(
            admin.id,
            enabled: true,
            localizedReason: 'Enable',
          );
      expect(failed, isFalse);
      expect(
        container.read(peopleProvider).currentPerson?.biometricsEnabled,
        isFalse,
      );

      biometricAuth.authenticateResult = true;
      final ok = await container
          .read(peopleProvider.notifier)
          .setBiometricsEnabled(
            admin.id,
            enabled: true,
            localizedReason: 'Enable',
          );
      expect(ok, isTrue);
      expect(
        container.read(peopleProvider).currentPerson?.biometricsEnabled,
        isTrue,
      );
      expect(biometricAuth.authenticateCalls, greaterThanOrEqualTo(2));
    });

    test(
      'setBiometricsEnabled rejects missing people and unavailable auth',
      () async {
        final container = await buildContainer();
        addTearDown(container.dispose);
        await waitHydrated(container);
        final admin = await addAdmin(container);

        expect(
          () => container
              .read(peopleProvider.notifier)
              .setBiometricsEnabled(
                'missing',
                enabled: true,
                localizedReason: 'Enable',
              ),
          throwsArgumentError,
        );
        biometricAuth.available = false;
        expect(
          await container
              .read(peopleProvider.notifier)
              .setBiometricsEnabled(
                admin.id,
                enabled: true,
                localizedReason: 'Enable',
              ),
          isFalse,
        );
      },
    );

    test('setBiometricsEnabled requires a password', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      final admin = await container
          .read(peopleProvider.notifier)
          .addPerson(name: 'alex', colorValue: _kColor);

      expect(
        await container
            .read(peopleProvider.notifier)
            .setBiometricsEnabled(
              admin.id,
              enabled: true,
              localizedReason: 'Enable',
            ),
        isFalse,
      );
    });

    test('loginWithBiometrics unlocks the last session person', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      final admin = await addAdmin(container);
      await container
          .read(peopleProvider.notifier)
          .setBiometricsEnabled(
            admin.id,
            enabled: true,
            localizedReason: 'Enable',
          );
      await container.read(peopleProvider.notifier).logout();

      expect(container.read(peopleProvider).requiresLoginGate, isTrue);
      expect(container.read(peopleProvider).canUnlockWithBiometrics, isTrue);

      final unlocked = await container
          .read(peopleProvider.notifier)
          .loginWithBiometrics(localizedReason: 'Unlock');
      expect(unlocked?.name, 'alex');
      // Turning it on sets the browser's passkey up, and an unlock only ever
      // asks for the one that is there.
      expect(biometricAuth.enrollments, 1);
      expect(biometricAuth.authenticateCalls, 2);
      expect(container.read(peopleProvider).requiresLoginGate, isFalse);
    });

    test('loginWithBiometrics fails when auth is cancelled', () async {
      final container = await buildContainer();
      addTearDown(container.dispose);
      await waitHydrated(container);
      final admin = await addAdmin(container);
      await container
          .read(peopleProvider.notifier)
          .setBiometricsEnabled(
            admin.id,
            enabled: true,
            localizedReason: 'Enable',
          );
      await container.read(peopleProvider.notifier).logout();

      biometricAuth.authenticateResult = false;
      final unlocked = await container
          .read(peopleProvider.notifier)
          .loginWithBiometrics(localizedReason: 'Unlock');
      expect(unlocked, isNull);
      expect(container.read(peopleProvider).requiresLoginGate, isTrue);
    });
  });

  test('the default derivation cost is the production one', () {
    // Every container in this file asks for the cheap count so the suite does
    // not spend minutes deriving keys. A default that picked that up would hash
    // real passwords at a thousandth of the intended work, and nothing about
    // the app would look wrong.
    expect(PeopleNotifier().pbkdf2Iterations, kPbkdf2Iterations);
    expect(kTestPbkdf2Iterations, lessThan(kPbkdf2Iterations));
  });

  test('people without passwords get in without a keychain', () async {
    final first = await buildContainer();
    await waitHydrated(first);
    await addAdmin(first, password: null);
    first.dispose();

    FlutterSecureStoragePlatform.instance = _ThrowingStoragePlatform();
    final container = await buildContainer();
    addTearDown(container.dispose);
    await waitHydrated(container);
    final state = container.read(peopleProvider);
    expect(state.passwordsUnread, isFalse);
    expect(
      await container
          .read(peopleProvider.notifier)
          .selectPerson(state.people.single.id),
      isNotNull,
    );
  });

  test('trying the passwords again opens the gate to them', () async {
    final first = await buildContainer();
    await waitHydrated(first);
    await addAdmin(first);
    first.dispose();

    final keychain = _LockableStoragePlatform(secureStorage)..locked = true;
    FlutterSecureStoragePlatform.instance = keychain;
    final container = await buildContainer();
    addTearDown(container.dispose);
    await waitHydrated(container);
    expect(container.read(peopleProvider).passwordsUnread, isTrue);

    keychain.locked = false;
    await container.read(peopleProvider.notifier).retryPasswords();
    final state = container.read(peopleProvider);
    expect(state.passwordsUnread, isFalse);
    expect(state.people.single.hasPassword, isTrue);
  });
}
