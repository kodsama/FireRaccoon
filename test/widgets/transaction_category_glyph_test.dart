import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:fireraccoon/widgets/transaction_category_glyph.dart';

void main() {
  test('categoryGlyph maps known names and falls back to null', () {
    expect(categoryGlyph('Groceries'), LucideIcons.shoppingCart);
    expect(categoryGlyph('  Eating out '), LucideIcons.utensils);
    expect(categoryGlyph('Zzz unknown'), isNull);
    expect(categoryGlyph(''), isNull);
    expect(categoryGlyph(null), isNull);
  });
}
