import 'package:fireraccoon_app_backend/fireraccoon_app_backend.dart';
import 'package:fireraccoon_app_backend/src/http/caller_address.dart';
import 'package:test/test.dart';

void main() {
  String caller(
    String peer,
    String? forwardedFor, [
    List<String> trusted = const [],
  ]) => callerAddress(
    peer: peer,
    forwardedFor: forwardedFor,
    trustedProxies: trusted,
  );

  test('a header from a caller nobody vouched for is ignored', () {
    expect(caller('9.9.9.9', '1.2.3.4'), '9.9.9.9');
    expect(caller('9.9.9.9', '1.2.3.4', ['10.0.0.1']), '9.9.9.9');
  });

  test('a trusted proxy names the caller, by address or by range', () {
    expect(caller('10.0.0.1', '1.2.3.4', ['10.0.0.1']), '1.2.3.4');
    expect(caller('172.18.0.1', '1.2.3.4', ['172.16.0.0/12']), '1.2.3.4');
    expect(
      caller('::ffff:172.18.0.1', '1.2.3.4', ['172.16.0.0/12']),
      '1.2.3.4',
    );
    expect(caller('::1', '1.2.3.4', ['::1']), '1.2.3.4');
    expect(caller('172.32.0.1', '1.2.3.4', ['172.16.0.0/12']), '172.32.0.1');
  });

  test('only the entry the proxy added counts', () {
    // Everything before the last is what the caller wrote, and believing it
    // would hand out a fresh set of guesses per request.
    expect(caller('10.0.0.1', '8.8.8.8, 1.2.3.4', ['10.0.0.1']), '1.2.3.4');
  });

  test('nonsense falls back to the peer', () {
    expect(caller('10.0.0.1', 'unknown', ['10.0.0.1']), '10.0.0.1');
    expect(caller('10.0.0.1', '1.2.3.4', ['10.0.0.0/99']), '10.0.0.1');
    expect(caller('10.0.0.1', null, ['10.0.0.1']), '10.0.0.1');
  });

  test('the list is read from the environment', () {
    final config = ServerConfig.fromEnvironment(
      environment: {
        'FIRERACCOON_MODE': 'server',
        'TRUSTED_PROXIES': '10.0.0.1, 172.16.0.0/12',
      },
    );
    expect(config.trustedProxies, ['10.0.0.1', '172.16.0.0/12']);
  });
}
