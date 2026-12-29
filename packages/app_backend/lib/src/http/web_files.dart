import 'package:shelf/shelf.dart';
import 'package:shelf_static/shelf_static.dart';

/// What the web app may load and talk to.
///
/// The session token sits in browser storage, so a script that got into the
/// page would have it. Scripts therefore come from this server only. The two
/// outside hosts are the password breach check and the fonts Flutter fetches
/// for scripts the bundled ones do not cover.
const String kWebContentSecurityPolicy =
    "default-src 'self'; "
    "script-src 'self' 'wasm-unsafe-eval'; "
    "style-src 'self' 'unsafe-inline'; "
    "img-src 'self' data: blob:; "
    "font-src 'self' data: https://fonts.gstatic.com; "
    "connect-src 'self' data: blob: https://fonts.gstatic.com "
    'https://api.pwnedpasswords.com; '
    "worker-src 'self' blob:; "
    "object-src 'none'; "
    "base-uri 'self'; "
    "form-action 'self'; "
    "frame-ancestors 'self'";

const _types = {
  'html': 'text/html; charset=utf-8',
  'js': 'text/javascript; charset=utf-8',
  'mjs': 'text/javascript; charset=utf-8',
  'json': 'application/json; charset=utf-8',
  'css': 'text/css; charset=utf-8',
  'wasm': 'application/wasm',
  'ttf': 'font/ttf',
  'otf': 'font/otf',
};

/// Serves the web build under [root], with index.html for any path that is not
/// a file, since the app routes those itself.
Handler webFiles(String root) {
  final files = createStaticHandler(
    root,
    defaultDocument: 'index.html',
    listDirectories: false,
  );

  Future<Response> serve(Request request, String path) async {
    final type = _types[path.split('.').last];
    if (type != null &&
        !request.headers.containsKey('range') &&
        (request.headers['accept-encoding'] ?? '').contains('gzip')) {
      // The image build leaves a .gz beside every file that shrinks.
      final packed = await files(_at(request, '$path.gz'));
      if (packed.statusCode != 404) {
        return packed.change(
          headers: {'content-encoding': 'gzip', 'content-type': type},
        );
      }
    }
    return files(_at(request, path));
  }

  return (request) async {
    if (request.method != 'GET' && request.method != 'HEAD') {
      return Response.notFound('Not found');
    }
    final asked = request.url.path;
    var response = await serve(request, asked.isEmpty ? 'index.html' : asked);
    if (response.statusCode == 404) {
      response = await serve(request, 'index.html');
    }
    // shelf_static compares against the file's time to the microsecond, which no
    // date header carries, so on most disks it never finds a match.
    final held = request.headers['if-modified-since'];
    if (held != null && held == response.headers['last-modified']) {
      response = Response.notModified();
    }
    return response.change(
      headers: {
        // Names carry no content hash, so a browser asks every time and is told
        // 304. Left to guess, it mixed a cached engine with a newer app.
        'cache-control': 'no-cache',
        'vary': 'accept-encoding',
        'content-security-policy': kWebContentSecurityPolicy,
        'referrer-policy': 'same-origin',
        'x-content-type-options': 'nosniff',
      },
    );
  };
}

Request _at(Request request, String path) => Request(
  request.method,
  request.requestedUri.replace(path: '/$path'),
  headers: {
    for (final name in const ['if-modified-since', 'range'])
      name: ?request.headers[name],
  },
);
