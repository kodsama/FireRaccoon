import 'dart:convert';
import 'dart:io';

import 'package:fireraccoon_app_backend/src/http/web_files.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;
  late Handler handler;
  const script = 'console.log("the app")';

  setUp(() async {
    root = await Directory.systemTemp.createTemp('fireraccoon_web_');
    File('${root.path}/index.html').writeAsStringSync('<html>app</html>');
    File('${root.path}/main.dart.js').writeAsStringSync(script);
    File('${root.path}/main.dart.js.gz')
        .writeAsBytesSync(gzip.encode(utf8.encode(script)));
    File('${root.path}/plain.css').writeAsStringSync('body{}');
    handler = webFiles(root.path);
  });

  tearDown(() => root.delete(recursive: true));

  Future<Response> get(
    String path, {
    Map<String, String> headers = const {'accept-encoding': 'gzip, br'},
  }) async => handler(
    Request('GET', Uri.parse('http://localhost$path'), headers: headers),
  );

  test('a file packed by the build goes out packed', () async {
    final response = await get('/main.dart.js');
    expect(response.headers['content-encoding'], 'gzip');
    expect(response.headers['content-type'], startsWith('text/javascript'));
    final bytes = await response.read().expand((c) => c).toList();
    expect(utf8.decode(gzip.decode(bytes)), script);
  });

  test('a browser may not guess what a file is', () async {
    final response = await get('/plain.css');
    expect(response.headers['x-content-type-options'], 'nosniff');
  });

  test('a client that cannot unpack gets the file itself', () async {
    final response = await get('/main.dart.js', headers: const {});
    expect(response.headers['content-encoding'], isNull);
    expect(await response.readAsString(), script);
  });

  test('a file with no packed copy is served as it is', () async {
    final response = await get('/plain.css');
    expect(response.statusCode, 200);
    expect(await response.readAsString(), 'body{}');
  });

  test('an app route gets the page, a missing upload does not', () async {
    final page = await get('/transactions/42');
    expect(page.statusCode, 200);
    expect(await page.readAsString(), contains('app'));

    final post = await handler(
      Request('POST', Uri.parse('http://localhost/transactions')),
    );
    expect(post.statusCode, 404);
  });

  test('a browser holding the current version is told so', () async {
    final first = await get('/main.dart.js');
    expect(first.headers['cache-control'], 'no-cache');
    final again = await get(
      '/main.dart.js',
      headers: {
        'accept-encoding': 'gzip',
        'if-modified-since': first.headers['last-modified']!,
      },
    );
    expect(again.statusCode, 304);
  });

  test('scripts may come from this server only', () async {
    final policy = (await get('/')).headers['content-security-policy']!;
    expect(policy, contains("script-src 'self' 'wasm-unsafe-eval';"));
    expect(policy, contains("object-src 'none'"));
  });

  test('nothing outside the web root is reachable', () async {
    File('${root.parent.path}/fr-secret.js').writeAsStringSync('secret');
    addTearDown(() => File('${root.parent.path}/fr-secret.js').deleteSync());
    for (final path in ['/../fr-secret.js', '/..%2Ffr-secret.js']) {
      expect(await (await get(path)).readAsString(), isNot('secret'));
    }
  });
}
