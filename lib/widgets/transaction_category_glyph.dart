import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Icon for a category, picked from keywords in its name. Null when the
/// category is empty or matches nothing, so the caller keeps its direction
/// arrow.
IconData? categoryGlyph(String? categoryName) {
  final name = (categoryName ?? '').trim().toLowerCase();
  if (name.isEmpty) return null;
  for (final entry in _glyphs) {
    if (entry.$1.any(name.contains)) return entry.$2;
  }
  return null;
}

const _glyphs = <(List<String>, IconData)>[
  (['grocer', 'supermarket', 'food'], LucideIcons.shoppingCart),
  (['eating', 'restaurant', 'dining', 'coffee', 'cafe'], LucideIcons.utensils),
  (['transport', 'car', 'fuel', 'taxi', 'bus', 'train'], LucideIcons.car),
  (['subscription', 'recurring'], LucideIcons.repeat),
  (['rent', 'home', 'house', 'mortgage'], LucideIcons.house),
  (['fun', 'hobb', 'entertain', 'music'], LucideIcons.music),
  (['shopping', 'clothes'], LucideIcons.shoppingBag),
  (['health', 'pharmac', 'medical'], LucideIcons.heart),
  (['gift'], LucideIcons.gift),
  (['bill', 'utilit'], LucideIcons.receipt),
  (['travel', 'holiday', 'flight'], LucideIcons.plane),
  (['salary', 'income', 'wage'], LucideIcons.banknote),
  (['shared'], LucideIcons.users),
  (['saving', 'jar'], LucideIcons.piggyBank),
  (['energy', 'electric'], LucideIcons.zap),
  (['insurance'], LucideIcons.shield),
  (['card'], LucideIcons.creditCard),
  (['school', 'education'], LucideIcons.graduationCap),
  (['invest'], LucideIcons.trendingUp),
  (['interest', 'tax'], LucideIcons.percent),
  (['refund'], LucideIcons.undo2),
  (['bike', 'cycl'], LucideIcons.bike),
];
