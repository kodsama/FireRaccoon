import 'package:fireraccoon/widgets/view_mode_switch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool shown(String location, double width) =>
      pageHonoursViewMode(Uri.parse(location), width: width);

  test('a phone transaction list has one layout, so no switch', () {
    expect(shown('/transactions', 390), isFalse);
    expect(shown('/transactions?account=Checking', 599), isFalse);
    expect(shown('/transactions', 600), isTrue);
  });

  test('the categories table only changes beside its side panel', () {
    expect(shown('/categories-tags', 390), isFalse);
    expect(shown('/categories-tags', 900), isTrue);
    expect(shown('/categories-tags?tab=tags', 390), isTrue);
  });

  test('a list that does change keeps the switch on a phone', () {
    expect(shown('/payees', 360), isTrue);
    expect(shown('/history', 360), isTrue);
    expect(shown('/', 1400), isFalse);
  });
}
