import '../l10n/fun_l10n.dart';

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

/// Every page that is not fixed on the phone tab bar, in the order the More
/// grid shows them. Home and Activity stay fixed; Budgets is the default pin.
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

PhoneDestination? phoneDestinationById(String id) {
  for (final destination in kPhoneDestinations) {
    if (destination.id == id) return destination;
  }
  return null;
}
