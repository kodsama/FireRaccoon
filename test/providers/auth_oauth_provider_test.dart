import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_web_auth_2_platform_interface/flutter_web_auth_2_platform_interface.dart';
import 'package:xml/xml.dart';

class _WebAuthPlatform extends FlutterWebAuth2Platform {
  _WebAuthPlatform({this.forgedState});

  /// Answers with this instead of the state the app sent, the way a callback
  /// opened by somebody else would.
  final String? forgedState;

  @override
  Future<String> authenticate({
    required String url,
    required String callbackUrlScheme,
    required Map<String, dynamic> options,
  }) async {
    final state = forgedState ?? Uri.parse(url).queryParameters['state'];
    return Uri(
      scheme: callbackUrlScheme,
      host: 'oauth-callback',
      queryParameters: {'code': 'authorization-code', 'state': state},
    ).toString();
  }

  @override
  Future<void> clearAllDanglingCalls() async {}
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  test('a browser comes back to a page of the app, an app to its scheme', () {
    expect(
      oauthRedirectUrl(
        isWeb: true,
        base: Uri.parse('https://money.example/app/#/settings'),
      ).toString(),
      'https://money.example/app/auth.html',
    );
    expect(File('web/auth.html').existsSync(), isTrue);
    expect(
      oauthRedirectUrl(isWeb: false).toString(),
      'fireraccoon://oauth-callback',
    );
  });

  test('Android opens the app on the OAuth redirect', () {
    // Nothing fails to build without this. The browser simply has nowhere to
    // go once the person has signed in, and the app waits for ever.
    final manifest = XmlDocument.parse(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
    );
    final callback = manifest
        .findAllElements('activity')
        .singleWhere(
          (activity) =>
              activity.getAttribute('android:name') ==
              'com.linusu.flutter_web_auth_2.CallbackActivity',
        );

    expect(
      callback.findAllElements('data').single.getAttribute('android:scheme'),
      kOAuthCallbackScheme,
    );
    expect(callback.getAttribute('android:exported'), 'true');
  });

  test('authenticateOAuth exchanges the code and stores credentials', () async {
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      {},
    );
    FlutterWebAuth2Platform.instance = _WebAuthPlatform();
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await utf8.decoder.bind(request).join();
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'access_token': 'oauth-token',
          'token_type': 'bearer',
          'expires_in': 3600,
        }),
      );
      await request.response.close();
    });
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(
          () => AuthNotifier(
            storage: const FlutterSecureStorage(),
            // Otherwise hydration reads .env from the working directory and the
            // developer's own Firefly credentials leak into the assertions.
            debugEnvLoader: () async => const {},
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final baseUrl = 'http://${server.address.host}:${server.port}';

    await container
        .read(authProvider.notifier)
        .authenticateOAuth('$baseUrl/', 'client-id', true);

    final settings = container.read(authProvider);
    expect(settings.serverUrl, baseUrl);
    expect(settings.apiToken, 'oauth-token');
    expect(settings.authMode, AuthMode.oauth2);
    expect(settings.allowInsecure, isTrue);
  });

  test('authenticateOAuth refuses an answer to a sign-in it did not start', () {
    FlutterSecureStoragePlatform.instance = TestFlutterSecureStoragePlatform(
      {},
    );
    FlutterWebAuth2Platform.instance = _WebAuthPlatform(forgedState: 'forged');
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(
          () => AuthNotifier(
            storage: const FlutterSecureStorage(),
            debugEnvLoader: () async => const {},
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    return expectLater(
      container
          .read(authProvider.notifier)
          .authenticateOAuth('https://firefly.test', 'client-id', false),
      throwsFormatException,
    );
  });
}
