import '../l10n/fun_l10n.dart';
import 'side_menu_config.dart';

/// A page the phone's More grid lists and the tab bar can pin.
class PhoneDestination {
  const PhoneDestination({
    required this.id,
    required this.route,
    required this.iconName,
    required this.title,
  });

  final String id;
  final String route;
  final String iconName;
  final String Function(FunL10n fun) title;
}

/// Every page that is not fixed on the phone tab bar. Home and Activity stay
/// fixed; Budgets is the default pin.
final List<PhoneDestination> kPhoneDestinations = [
  PhoneDestination(
    id: 'projection',
    route: '/projection',
    iconName: 'sparkles',
    title: (fun) => fun.navProjection,
  ),
  PhoneDestination(
    id: 'budgets',
    route: '/budgets',
    iconName: 'target',
    title: (fun) => fun.navBudgets,
  ),
  PhoneDestination(
    id: 'accounts',
    route: '/accounts',
    iconName: 'wallet',
    title: (fun) => fun.navAccounts,
  ),
  PhoneDestination(
    id: 'liabilities',
    route: '/liabilities',
    iconName: 'scale',
    title: (fun) => fun.navLiabilities,
  ),
  PhoneDestination(
    id: 'piggy_banks',
    route: '/piggy-banks',
    iconName: 'piggyBank',
    title: (fun) => fun.navPiggyBanks,
  ),
  PhoneDestination(
    id: 'subscriptions',
    route: '/subscriptions',
    iconName: 'repeat',
    title: (fun) => fun.navSubscriptions,
  ),
  PhoneDestination(
    id: 'stats',
    route: '/stats',
    iconName: 'pieChart',
    title: (fun) => fun.navStats,
  ),
  PhoneDestination(
    id: 'wealth',
    route: '/wealth',
    iconName: 'coins',
    title: (fun) => fun.navWealth,
  ),
  PhoneDestination(
    id: 'payees',
    route: '/payees',
    iconName: 'store',
    title: (fun) => fun.l10n.navPayees,
  ),
  PhoneDestination(
    id: 'categories_tags',
    route: '/categories-tags',
    iconName: 'tags',
    title: (fun) => fun.l10n.navCategoriesTags,
  ),
  PhoneDestination(
    id: 'history',
    route: '/history',
    iconName: 'history',
    title: (fun) => fun.navHistory,
  ),
  PhoneDestination(
    id: 'review',
    route: '/review',
    iconName: 'clipboardCheck',
    title: (fun) => fun.l10n.navReview,
  ),
  PhoneDestination(
    id: 'settings',
    route: '/settings',
    iconName: 'settings',
    title: (fun) => fun.navSettings,
  ),
];

/// The pages the More grid and the tab bar's pin choose from, in the order of
/// the side menu and without what it hides. Settings is not a menu entry, so it
/// is always there, which is what keeps a hide undoable.
List<PhoneDestination> phoneDestinationsFor(SideMenuConfig menu) {
  final items = [
    for (final node in menu.nodes)
      if (!node.isHidden)
        if (node.item case final item?) item else ...node.group!.items,
  ];
  return [
    for (final item in items)
      if (!item.isHidden) ?phoneDestinationById(item.id),
    phoneDestinationById('settings')!,
  ];
}

/// The pinned page, or the first one left when the side menu hides it.
PhoneDestination pinnedPhoneDestination(
  List<PhoneDestination> visible,
  String pinnedId,
) => visible.firstWhere(
  (destination) => destination.id == pinnedId,
  orElse: () => visible.first,
);

PhoneDestination? phoneDestinationById(String id) {
  for (final destination in kPhoneDestinations) {
    if (destination.id == id) return destination;
  }
  return null;
}
