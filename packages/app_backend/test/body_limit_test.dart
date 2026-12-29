import 'dart:convert';

import 'package:fireraccoon_app_backend/src/http/body_limit.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  final handler = limitBodies((request) async {
    final body = await request.readAsString();
    return Response.ok('${(jsonDecode(body) as String).length}');
  });

  Request post(String path, Object body) =>
      Request('POST', Uri.parse('http://localhost/$path'), body: body);

  test('a sign-in body past its limit is refused before it is read', () async {
    final response = await handler(
      post('api/login', jsonEncode('x' * (kSignInBodyLimit + 1))),
    );
    expect(response.statusCode, 413);
  });

  test('one sent without a length is cut off while reading', () async {
    var sent = 0;
    Stream<List<int>> endless() async* {
      while (true) {
        sent += 1024;
        yield List.filled(1024, 0x78);
      }
    }

    final response = await handler(post('api/login', endless()));
    expect(response.statusCode, 413);
    expect(sent, lessThan(kSignInBodyLimit * 2));
  });

  test('a backup part may be larger than a sign-in', () async {
    final response = await handler(
      post('api/backups/b/files/f', jsonEncode('x' * (kSignInBodyLimit * 2))),
    );
    expect(response.statusCode, 200);
  });

  test('malformed JSON is the caller\'s fault and is not quoted', () async {
    final response = await handler(post('api/login', '{"password": hunter2'));
    expect(response.statusCode, 400);
    expect(await response.readAsString(), isNot(contains('hunter2')));
  });
}
