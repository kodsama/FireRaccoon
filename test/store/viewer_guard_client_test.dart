import 'package:fireraccoon/store/viewer_guard_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<String> sent;
  var canWrite = false;

  late http.Client client;
  setUp(() {
    sent = [];
    client = ViewerGuardClient(
      canWrite: () => canWrite,
      inner: MockClient((request) async {
        sent.add('${request.method} ${request.url.path}');
        return http.Response('{}', 200);
      }),
    );
  });

  final transactions = Uri.parse('https://firefly.example/api/v1/transactions');

  test('a viewer reads, and is refused every kind of write', () async {
    canWrite = false;
    expect((await client.get(transactions)).statusCode, 200);
    for (final write in [client.post, client.put, client.patch]) {
      expect((await write(transactions, body: '{}')).statusCode, 403);
    }
    expect((await client.delete(transactions)).statusCode, 403);
    expect(sent, ['GET /api/v1/transactions']);
  });

  test(
    'the role is asked for per request, not when the client is made',
    () async {
      canWrite = false;
      expect((await client.post(transactions)).statusCode, 403);
      canWrite = true;
      expect((await client.post(transactions)).statusCode, 200);
    },
  );

  test('the People mirror still reaches Firefly for a viewer', () async {
    canWrite = false;
    final response = await client.put(
      Uri.parse('https://firefly.example/api/v1/preferences/people'),
    );
    expect(response.statusCode, 200);
  });
}
