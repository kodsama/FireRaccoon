import 'package:fireraccoon/router/piggy_banks_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the piggy banks location carries a search only when there is one', () {
    expect(PiggyBanksRoute.location(), '/piggy-banks');
    expect(
      PiggyBanksRoute.location(search: 'holiday fund'),
      '/piggy-banks?search=holiday+fund',
    );
  });
}
