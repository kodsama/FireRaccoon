import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:confetti/confetti.dart';

import '../theme/app_theme.dart';
import '../providers/firefly_connection_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/undo_history_provider.dart';
import '../fun_modes/fun_mode.dart';
import '../providers/data_providers.dart';
import '../providers/firefly_data_refresh.dart';
import '../providers/firefly_live_refresh_provider.dart';
import '../providers/suggestion_providers.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/transactions_warmup_provider.dart';
import '../providers/write_ahead_provider.dart';
import '../l10n/l10n_extensions.dart';
import '../utils/locale_formatting.dart';
import '../providers/auth_provider.dart';
import '../utils/app_feedback.dart';
import '../widgets/firefly_refresh_button.dart';
import '../widgets/insecure_connection_notice.dart';
import '../widgets/view_mode_switch.dart';
import '../widgets/person_selector_widget.dart';
import '../widgets/fun_decorated_surface.dart';
import '../utils/create_flows.dart';
import '../widgets/autocomplete_text_field.dart';
import '../models/phone_destinations.dart';
import '../models/side_menu_config.dart';
import '../providers/phone_tab_pin_provider.dart';
import '../providers/side_menu_config_provider.dart';
import '../providers/stats_layout_provider.dart';
import '../router/budgets_route.dart';
import '../router/dashboard_route.dart';
import '../router/stats_route.dart';
import '../router/transactions_route.dart';
import '../router/wealth_route.dart';
import '../widgets/period_selector.dart';
import '../router/route_query.dart';
import '../utils/layout_breakpoints.dart';
import 'more_screen.dart';

/// Whether the sidebar is the full menu or the narrow rail, remembered.
///
/// The menu is furniture: somebody who works in the rail wants the rail
/// tomorrow too, and having to collapse it on every launch is the kind of
/// thing that is noticed daily and reported never.
class SidebarExpandedNotifier extends Notifier<bool> {
  static const _prefsKey = 'sidebarExpanded';

  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(_prefsKey) ?? true;

  Future<void> toggle() async {
    state = !state;
    await ref.read(sharedPreferencesProvider).setBool(_prefsKey, state);
  }
}

final sidebarExpandedProvider = NotifierProvider<SidebarExpandedNotifier, bool>(
  SidebarExpandedNotifier.new,
);

/// Which menu groups are open, remembered between launches.
class ExpandedSidebarGroupsNotifier extends Notifier<Set<String>> {
  static const _prefsKey = 'expandedSidebarGroups';

  /// Open on a menu nobody has collapsed anything on yet.
  static const _initiallyOpen = {
    'group_accounts',
    'group_budgets',
    'group_stats',
    'group_details',
    'accounts',
    'budgets',
    'stats',
    'details',
  };

  @override
  Set<String> build() {
    // Nothing stored is a first run; a stored empty list is somebody who
    // collapsed every group, and springing them back open would undo exactly
    // the work this is here to keep.
    final stored = ref
        .watch(sharedPreferencesProvider)
        .getStringList(_prefsKey);
    return stored == null ? _initiallyOpen : stored.toSet();
  }

  Future<void> toggleGroup(String groupId) async {
    final open = Set<String>.from(state);
    if (!open.remove(groupId)) open.add(groupId);
    state = open;
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(_prefsKey, open.toList());
  }
}

final expandedSidebarGroupsProvider =
    NotifierProvider<ExpandedSidebarGroupsNotifier, Set<String>>(
      ExpandedSidebarGroupsNotifier.new,
    );

/// Sidebar sections folded down to their heading, remembered between launches.
class FoldedSidebarSectionsNotifier extends Notifier<Set<String>> {
  static const _prefsKey = 'foldedSidebarSections';

  @override
  Set<String> build() =>
      (ref.watch(sharedPreferencesProvider).getStringList(_prefsKey) ??
              const [])
          .toSet();

  Future<void> toggle(String sectionId) async {
    final folded = Set<String>.from(state);
    if (!folded.remove(sectionId)) folded.add(sectionId);
    state = folded;
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(_prefsKey, folded.toList());
  }
}

final foldedSidebarSectionsProvider =
    NotifierProvider<FoldedSidebarSectionsNotifier, Set<String>>(
      FoldedSidebarSectionsNotifier.new,
    );

/// Indexes of the entries either side of [index] that are on show, so a move
/// past a hidden entry is not a move that looks like nothing happened.
({int? before, int? after}) visibleNeighbours(List<bool> hidden, int index) {
  int? before;
  for (var i = index - 1; i >= 0; i--) {
    if (!hidden[i]) {
      before = i;
      break;
    }
  }
  int? after;
  for (var i = index + 1; i < hidden.length; i++) {
    if (!hidden[i]) {
      after = i;
      break;
    }
  }
  return (before: before, after: after);
}

/// Pull-to-refresh over any shell page that owns a vertical scrollable.
class _RefreshableBody extends ConsumerWidget {
  final Widget child;
  const _RefreshableBody({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () {
        final account = GoRouterState.of(context)
            .uri
            .queryParameters['account'];
        return refreshFireflyData(
          ProviderScope.containerOf(context),
          focusAccount: account,
        );
      },
      child: child,
    );
  }
}

class AppShell extends ConsumerStatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late ConfettiController _confettiController;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(transactionsWarmupProvider);
    ref.watch(writeAheadRunnerProvider);
    ref.watch(fireflyLiveRefreshProvider);
    final isExpanded = ref.watch(sidebarExpandedProvider);

    ref.listen(themeProvider, (prev, next) {
      final wasInactive = prev == null || prev.effectiveFunMode == FunMode.none;
      final isActive = next.effectiveFunMode != FunMode.none;
      if (wasInactive && isActive && next.funModeDefinition.celebrateOnEnable) {
        _confettiController.play();
      }
    });

    final confettiColors = ref
        .watch(themeProvider)
        .funModeDefinition
        .confettiColors;

    final isMobile = MediaQuery.sizeOf(context).width < kSidebarBreakpoint;

    return Stack(
      children: [
        Scaffold(
          key: _scaffoldKey,
          drawer: isMobile
              ? Drawer(width: 246, child: _Sidebar(inDrawer: true))
              : null,
          bottomNavigationBar: isMobile
              ? _PhoneTabBar(onMore: () => context.go(MoreScreen.path))
              : null,
          // The shell draws its own header instead of an AppBar, and a Scaffold
          // body fills the window: on a phone that put the menu, the search and
          // the people selector underneath the status bar, where the system
          // takes the taps. Desktop and web report no inset, so this costs them
          // nothing.
          body: SafeArea(
            child: isMobile
                ? Column(
                    children: [
                      const _Header(isMobile: true),
                      Expanded(child: _RefreshableBody(child: widget.child)),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        width: isExpanded ? 246 : 80,
                        child: const _Sidebar(),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const _Header(),
                            Expanded(
                              child: _RefreshableBody(child: widget.child),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: confettiColors.isEmpty
                ? const [Color(0xFFFFD700), Color(0xFF3B82F6)]
                : confettiColors,
            numberOfParticles: 60,
          ),
        ),
      ],
    );
  }
}

/// On a phone the four places used most sit under the thumb, with adding a
/// transaction in the middle; More opens the full menu.
class _PhoneTabBar extends ConsumerWidget {
  const _PhoneTabBar({required this.onMore});

  final VoidCallback onMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final path = GoRouterState.of(context).uri.path;
    final primary = Theme.of(context).colorScheme.primary;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final pinned = phoneDestinationById(ref.watch(phoneTabPinProvider))!;

    Widget tab(String label, IconData icon, VoidCallback onTap, bool active) {
      final fg = active
          ? (colors.isDark ? colors.text : colors.accent.deep)
          : colors.text2;
      return Expanded(
        child: Semantics(
          selected: active,
          button: true,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: active ? colors.iconBg : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Icon(icon, size: 22, color: fg),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.bodyFont,
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    bool on(String route) =>
        route == '/' ? path == '/' : path.startsWith(route);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border, width: 1.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              tab(
                l10n.navTabHome,
                LucideIcons.house,
                () => context.go('/'),
                on('/'),
              ),
              tab(
                l10n.navTabActivity,
                LucideIcons.list,
                () => context.go('/transactions'),
                on('/transactions'),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Tooltip(
                  message: l10n.navTabAdd,
                  child: Material(
                    color: primary,
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => openNewTransactionFlow(
                        context,
                        ref,
                        type: 'withdrawal',
                        lockType: false,
                        invalidateTransactions: true,
                      ),
                      child: const SizedBox(
                        width: 56,
                        height: 56,
                        child: Icon(
                          LucideIcons.plus,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              tab(
                pinned.title(fun),
                getLucideIcon(pinned.iconName),
                () => context.go(pinned.route),
                on(pinned.route),
              ),
              tab(
                l10n.navTabMore,
                LucideIcons.menu,
                onMore,
                on(MoreScreen.path),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({this.inDrawer = false});

  /// When rendered inside the mobile drawer the rail is always expanded and
  /// tapping a destination closes the drawer.
  final bool inDrawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    // A light sidebar: the current page is marked by an accent wash and dark
    // accent text, which reads at every accent instead of white on a mid tone.
    final activeFg = colors.isDark ? colors.text : colors.accent.deep;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final String path = GoRouterState.of(context).uri.path;
    final isExpanded = inDrawer || ref.watch(sidebarExpandedProvider);
    final connectionStatus = ref.watch(fireflyConnectionProvider);
    final connectionLabel = switch (connectionStatus) {
      FireflyConnectionStatus.connected => l10n.fireflyConnected,
      FireflyConnectionStatus.checking => l10n.fireflyConnectionChecking,
      _ => l10n.fireflyDisconnected,
    };
    final serverUrl = ref.watch(authProvider).serverUrl;
    final connectionColor = switch (connectionStatus) {
      FireflyConnectionStatus.connected => colors.text3,
      FireflyConnectionStatus.checking => colors.text3,
      _ => colors.danger,
    };
    final accountsAsync = ref.watch(accountsProvider);
    final currencyAsync = ref.watch(primaryCurrencyProvider);
    final userAsync = ref.watch(currentUserProvider);
    final expandedGroups = ref.watch(expandedSidebarGroupsProvider);

    final sideMenuConfig = ref.watch(sideMenuConfigProvider);

    String getItemTitle(SideMenuItem item) {
      switch (item.defaultTitleKey) {
        case 'navDashboard':
          return fun.navDashboard;
        case 'navAccounts':
          return fun.navAccounts;
        case 'navLiabilities':
          return fun.navLiabilities;
        case 'navTransactions':
          return fun.navTransactions;
        case 'navBudgets':
          return fun.navBudgets;
        case 'navPiggyBanks':
          return fun.navPiggyBanks;
        case 'navSubscriptions':
          return fun.navSubscriptions;
        case 'navStats':
          return fun.navStats;
        case 'payees':
          return 'Payees';
        case 'categoriesTags':
          return 'Categories & Tags';
        case 'navProjection':
          return fun.navProjection;
        case 'navHistory':
          return fun.navHistory;
        default:
          return item.defaultTitle;
      }
    }

    // The default sections are named in the reader's language; a title the
    // user typed in Settings is shown as typed.
    String groupTitle(SideMenuGroup group) => switch ((group.id, group.title)) {
      ('group_money', 'Your money') => l10n.navGroupMoney,
      ('group_places', 'Where it lives') => l10n.navGroupPlaces,
      ('group_tidy', 'Keep it tidy') => l10n.navGroupTidy,
      _ => group.title,
    };

    Widget navItem(
      String title,
      IconData icon,
      String routePath, {
      String? tooltip,
      bool isChild = false,
      void Function(Offset at)? onMenu,
    }) {
      final isActive =
          path == routePath || (routePath != '/' && path.startsWith(routePath));
      final child = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        child: InkWell(
          onTap: () {
            // Re-selecting the current section re-fetches Firefly data so
            // edits made outside the app show up without a full restart.
            if (isActive) {
              final account = GoRouterState.of(context)
                  .uri
                  .queryParameters['account'];
              unawaited(
                refreshFireflyData(
                  ProviderScope.containerOf(context),
                  focusAccount: account,
                ),
              );
            } else {
              context.go(
                routePath == StatsRoute.path
                    ? ref.read(statsLastLocationProvider).location
                    : routePath,
              );
            }
            if (inDrawer) Navigator.of(context).maybePop();
          },
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: EdgeInsets.only(
              left: isChild && isExpanded ? 24 : 10,
              right: 10,
              top: 10,
              bottom: 10,
            ),
            decoration: BoxDecoration(
              color: isActive ? colors.iconBg : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: isChild ? 18 : 20,
                  color: isActive ? activeFg : colors.text2,
                ),
                if (isExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTypography.headingFont,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: isChild ? 13 : 14,
                        color: isActive ? activeFg : colors.text2,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      return Tooltip(
        message: tooltip ?? l10n.tooltipOpenSection(title),
        child: onMenu == null
            ? child
            : GestureDetector(
                onSecondaryTapUp: (d) => onMenu(d.globalPosition),
                onLongPressStart: (d) => onMenu(d.globalPosition),
                child: child,
              ),
      );
    }

    final menuConfig = ref.read(sideMenuConfigProvider.notifier);

    /// Right click or long press on a sidebar entry: move it, hide it, or go
    /// to the full editor in Settings. Hiding offers an undo, since the way
    /// back is otherwise a trip to Settings.
    Future<void> openEntryMenu(
      Offset at, {
      required String name,
      VoidCallback? moveUp,
      VoidCallback? moveDown,
      required VoidCallback toggleHidden,
    }) async {
      final overlay =
          Overlay.of(context).context.findRenderObject()! as RenderBox;
      final choice = await showMenu<String>(
        context: context,
        position: RelativeRect.fromRect(
          at & Size.zero,
          Offset.zero & overlay.size,
        ),
        items: [
          PopupMenuItem(
            value: 'up',
            enabled: moveUp != null,
            child: Text(l10n.sidebarMoveUp),
          ),
          PopupMenuItem(
            value: 'down',
            enabled: moveDown != null,
            child: Text(l10n.sidebarMoveDown),
          ),
          PopupMenuItem(value: 'hide', child: Text(l10n.sidebarHide)),
          PopupMenuItem(value: 'customize', child: Text(l10n.sidebarCustomize)),
        ],
      );
      switch (choice) {
        case 'up':
          moveUp?.call();
        case 'down':
          moveDown?.call();
        case 'hide':
          toggleHidden();
          if (!context.mounted) return;
          showCardToast(
            context,
            (context, close) => Row(
              children: [
                Expanded(child: Text(l10n.sidebarHidden(name))),
                TextButton(
                  onPressed: () {
                    toggleHidden();
                    close();
                  },
                  child: Text(l10n.undo),
                ),
              ],
            ),
          );
        case 'customize':
          if (context.mounted) context.go('/settings');
      }
    }

    /// Menu for a top-level entry: an item standing alone or a whole section.
    void Function(Offset) topLevelMenu(SideMenuNode node, String name) {
      final nodes = sideMenuConfig.nodes;
      final index = nodes.indexOf(node);
      final n = visibleNeighbours([for (final x in nodes) x.isHidden], index);
      return (at) => openEntryMenu(
        at,
        name: name,
        moveUp: n.before == null
            ? null
            : () => menuConfig.reorderNodes(index, n.before!),
        moveDown: n.after == null
            ? null
            : () => menuConfig.reorderNodes(index, n.after! + 1),
        toggleHidden: () => menuConfig.toggleNodeVisibility(node.id),
      );
    }

    Widget navGroup({
      required String groupId,
      required String title,
      required IconData icon,
      required List<Widget> children,
      required List<String> childRoutes,
    }) {
      final isGroupExpanded = expandedGroups.contains(groupId);
      final hasActiveChild = childRoutes.any(
        (r) => path == r || (r != '/' && path.startsWith(r)),
      );

      if (!isExpanded) {
        // In collapsed rail mode (80px), render child items directly
        return Column(children: children);
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
            child: InkWell(
              onTap: () {
                ref
                    .read(expandedSidebarGroupsProvider.notifier)
                    .toggleGroup(groupId);
              },
              borderRadius: BorderRadius.circular(11),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: !isGroupExpanded && hasActiveChild
                      ? colors.iconBg
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 20,
                      color: hasActiveChild ? activeFg : colors.text2,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontFamily: AppTypography.headingFont,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: hasActiveChild ? activeFg : colors.text2,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      isGroupExpanded
                          ? LucideIcons.chevronDown
                          : LucideIcons.chevronRight,
                      size: 16,
                      color: colors.text2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isGroupExpanded) ...children,
        ],
      );
    }

    Widget buildNode(SideMenuNode node) {
      if (node.isHidden) return const SizedBox.shrink();

      if (node.type == SideMenuNodeType.item) {
        final item = node.item!;
        return navItem(
          getItemTitle(item),
          getLucideIcon(item.iconName),
          item.routePath,
          onMenu: topLevelMenu(node, getItemTitle(item)),
        );
      } else {
        final group = node.group!;
        final visibleItems = group.items.where((i) => !i.isHidden).toList();
        if (visibleItems.isEmpty) return const SizedBox.shrink();

        final childRoutes = visibleItems.map((i) => i.routePath).toList();
        final hiddenItems = [for (final i in group.items) i.isHidden];
        final childrenWidgets = visibleItems.map((i) {
          final index = group.items.indexOf(i);
          final n = visibleNeighbours(hiddenItems, index);
          return navItem(
            getItemTitle(i),
            getLucideIcon(i.iconName),
            i.routePath,
            isChild: true,
            onMenu: (at) => openEntryMenu(
              at,
              name: getItemTitle(i),
              moveUp: n.before == null
                  ? null
                  : () => menuConfig.reorderGroupItems(
                      group.id,
                      index,
                      n.before!,
                    ),
              moveDown: n.after == null
                  ? null
                  : () => menuConfig.reorderGroupItems(
                      group.id,
                      index,
                      n.after! + 1,
                    ),
              toggleHidden: () =>
                  menuConfig.toggleGroupItemVisibility(group.id, i.id),
            ),
          );
        }).toList();

        if (group.isCollapsible) {
          return navGroup(
            groupId: group.id,
            title: groupTitle(group),
            icon: getLucideIcon(group.iconName),
            childRoutes: childRoutes,
            children: childrenWidgets,
          );
        } else {
          if (!isExpanded) {
            return Column(children: childrenWidgets);
          }
          final folded = ref.watch(foldedSidebarSectionsProvider);
          final isFolded = folded.contains(group.id);
          final hasActiveChild = childRoutes.any(
            (r) => path == r || (r != '/' && path.startsWith(r)),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: isFolded
                    ? l10n.sidebarUnfoldSection(groupTitle(group))
                    : l10n.sidebarFoldSection(groupTitle(group)),
                child: GestureDetector(
                  onSecondaryTapUp: (d) =>
                      topLevelMenu(node, groupTitle(group))(d.globalPosition),
                  onLongPressStart: (d) =>
                      topLevelMenu(node, groupTitle(group))(d.globalPosition),
                  child: InkWell(
                    onTap: () => ref
                        .read(foldedSidebarSectionsProvider.notifier)
                        .toggle(group.id),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 14, 22, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              groupTitle(group),
                              style: TextStyle(
                                fontFamily: AppTypography.bodyFont,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: isFolded && hasActiveChild
                                    ? activeFg
                                    : colors.text3,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            isFolded
                                ? LucideIcons.chevronRight
                                : LucideIcons.chevronDown,
                            size: 14,
                            color: colors.text3,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (!isFolded) ...childrenWidgets,
            ],
          );
        }
      }
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.border, width: 1.5)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 26),
          // Logo Tile
          Tooltip(
            message: l10n.tooltipToggleSidebar,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isExpanded ? 16 : 0),
              child: InkWell(
                onTap: () =>
                    ref.read(sidebarExpandedProvider.notifier).toggle(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FunLogo(
                      width: isExpanded ? 52 : 44,
                      height: isExpanded ? 52 : 44,
                    ),
                    if (isExpanded) ...[
                      const SizedBox(height: 10),
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(
                            fontFamily: AppTypography.headingFont,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colors.text,
                          ),
                          text: l10n.appTitle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.appTagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.headingFont,
                          fontSize: 10,
                          color: colors.text2,
                          height: 1.2,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: sideMenuConfig.nodes.map(buildNode).toList(),
              ),
            ),
          ),
          // Net worth mini-card
          if (isExpanded)
            accountsAsync.when(
              data: (accounts) {
                final netWorth = ref.watch(netWorthBreakdownProvider);
                final currency = currencyAsync.value?.symbol ?? '€';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FunDecoratedSurface(
                    decorationKey: 'sidebar-net-worth',
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surface2,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fun.netWorth,
                            style: TextStyle(
                              fontFamily: AppTypography.headingFont,
                              fontSize: 12,
                              color: colors.text2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            format.formatMoney(netWorth.netWorth, currency),
                            style: TextStyle(
                              fontFamily: AppTypography.figureFont,
                              fontSize: 16,
                              color: colors.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _SidebarNetWorthLine(
                            label: l10n.filterAssetsShort,
                            value: format.formatMoney(
                              netWorth.assets,
                              currency,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _SidebarNetWorthLine(
                            label: l10n.filterLiabilitiesShort,
                            value: format.formatMoney(
                              netWorth.liabilities,
                              currency,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox(),
              error: (e, st) => const SizedBox(),
            ),
          const SizedBox(height: 12),
          // Profile row button (Settings)
          Tooltip(
            message: l10n.tooltipOpenSettings,
            child: InkWell(
              onTap: () => context.go('/settings'),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isExpanded ? 16 : 0,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: isExpanded
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          userAsync.value?.displayName.isNotEmpty == true
                              ? userAsync.value!.displayName[0].toUpperCase()
                              : 'F',
                          style: TextStyle(
                            fontFamily: AppTypography.headingFont,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    if (isExpanded) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            userAsync.when(
                              loading: () => Text(
                                l10n.loading,
                                style: TextStyle(
                                  fontFamily: AppTypography.headingFont,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: colors.text,
                                ),
                              ),
                              error: (e, st) => Text(
                                l10n.fireflyUser,
                                style: TextStyle(
                                  fontFamily: AppTypography.headingFont,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: colors.text,
                                ),
                              ),
                              data: (user) => Text(
                                user.displayName,
                                style: TextStyle(
                                  fontFamily: AppTypography.headingFont,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: colors.text,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Flexible so a long status never pushes the
                                // lock off the edge: the lock is the part that
                                // has to stay visible.
                                Flexible(
                                  child: Text(
                                    connectionLabel,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTypography.headingFont,
                                      fontSize: 11,
                                      color: connectionColor,
                                    ),
                                  ),
                                ),
                                // Only once there is a server to describe.
                                // Before that the lock would be answering a
                                // question nobody has asked yet.
                                if (serverUrl.isNotEmpty) ...[
                                  const SizedBox(width: 5),
                                  TransportLockIcon(url: serverUrl),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        LucideIcons.settings,
                        size: 18,
                        color: path == '/settings' ? activeFg : colors.text2,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _Header extends ConsumerStatefulWidget {
  const _Header({this.isMobile = false});

  /// When set (mobile layout), a hamburger button is shown that opens the
  /// navigation drawer.
  /// On a phone the bottom bar holds navigation, so the header keeps only
  /// the page's own controls.
  final bool isMobile;

  @override
  ConsumerState<_Header> createState() => _HeaderState();
}

/// The routes whose views depend on the period, so the selector shows there.
const _periodRoutes = {
  DashboardRoute.path,
  TransactionsRoute.path,
  BudgetsRoute.path,
  StatsRoute.path,
  WealthRoute.path,
};

class _SidebarNetWorthLine extends StatelessWidget {
  final String label;
  final String value;

  const _SidebarNetWorthLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.headingFont,
              fontSize: 10,
              color: colors.text2,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTypography.figureFont,
            fontSize: 11,
            color: colors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _HeaderState extends ConsumerState<_Header> {
  late final TextEditingController _searchController;
  Timer? _debounce;
  bool _searchOpen = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _applySearch(String value) {
    final uri = GoRouterState.of(context).uri;
    final next = RouteQuery.withSearch(uri, value);
    if (next != uri.toString()) {
      context.go(next);
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _applySearch(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final uri = GoRouterState.of(context).uri;
    final String location = uri.toString();
    final showPeriod = _periodRoutes.contains(uri.path);
    final wideHeader = MediaQuery.sizeOf(context).width >= 1100;
    final query = RouteQuery.searchFrom(uri) ?? '';
    final searchSuggestions = ref.watch(
      contextualSearchTermsProvider(location),
    );

    String contextualHintSubtitle = l10n.searchHintSubtitle;
    if (location.startsWith('/accounts') ||
        location.startsWith('/liabilities')) {
      contextualHintSubtitle =
          'Search by account name, type, role, IBAN, or number.';
    } else if (location.startsWith('/transactions') ||
        location.startsWith('/stats')) {
      contextualHintSubtitle =
          'Search by description, account, category, tag, or note.';
    } else if (location.startsWith('/budgets')) {
      contextualHintSubtitle = 'Search by budget name or category.';
    } else if (location.startsWith('/subscriptions')) {
      contextualHintSubtitle = 'Search by subscription name or category.';
    } else if (location.startsWith('/piggy-banks')) {
      contextualHintSubtitle = 'Search by piggy bank name.';
    }

    if (_searchController.text != query) {
      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }

    String title = fun.navDashboard;
    if (location.startsWith('/accounts')) title = fun.navAccounts;
    if (location.startsWith('/transactions')) title = fun.navTransactions;
    if (location.startsWith('/categories-tags')) title = 'Categories & Tags';
    if (location.startsWith('/payees')) title = 'Payees';
    if (location.startsWith('/budgets')) title = fun.navBudgets;
    if (location.startsWith('/subscriptions')) title = fun.navSubscriptions;
    if (location.startsWith('/piggy-banks')) title = fun.navPiggyBanks;
    if (location.startsWith('/stats')) title = fun.navStats;
    if (location.startsWith(WealthRoute.path)) title = fun.navWealth;
    if (location.startsWith('/liabilities')) title = fun.navLiabilities;
    if (location.startsWith('/projection')) title = fun.navProjection;
    if (location.startsWith('/history')) title = fun.navHistory;
    if (location.startsWith('/review')) title = l10n.navReview;
    if (location.startsWith('/settings')) title = fun.navSettings;
    if (location.startsWith(MoreScreen.path)) title = l10n.navTabMore;

    final isMobile = widget.isMobile;

    final Widget search = Tooltip(
      message: l10n.tooltipSearchTransactions,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.search, size: 16, color: colors.text3),
            const SizedBox(width: 8),
            Expanded(
              child: AutocompleteTextField(
                controller: _searchController,
                suggestions: searchSuggestions,
                onChanged: _onSearchChanged,
                onSubmitted: _applySearch,
                onSelected: _applySearch,
                style: TextStyle(color: colors.text, fontSize: 13),
                emptyBuilder: (context) {
                  final currentQuery = _searchController.text.trim();
                  if (currentQuery.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                LucideIcons.sparkles,
                                size: 14,
                                color: colors.accent.acc,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.searchHintTitle,
                                style: TextStyle(
                                  color: colors.text,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            contextualHintSubtitle,
                            style: TextStyle(
                              color: colors.text3,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      l10n.noSuggestions,
                      style: TextStyle(color: colors.text3, fontSize: 13),
                    ),
                  );
                },
                decoration: InputDecoration(
                  hintText: fun.search,
                  hintStyle: TextStyle(color: colors.text3, fontSize: 13),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            if (query.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  _applySearch('');
                },
                child: Icon(LucideIcons.x, size: 14, color: colors.text3),
              ),
          ],
        ),
      ),
    );

    if (isMobile) {
      // A phone has no room for search beside the controls, so it gets a
      // full-width row of its own under them.
      return Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        color: colors.headerBg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // The selector gives way first when large text or a long
                // name leaves too little room for the controls beside it.
                const Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: PersonSelectorWidget(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: l10n.tooltipUndo,
                  child: IconButton(
                    onPressed: ref.watch(undoHistoryProvider).canUndo
                        ? () => ref.read(undoHistoryProvider.notifier).undo()
                        : null,
                    icon: Icon(
                      LucideIcons.undo2,
                      size: 20,
                      color: colors.text2,
                    ),
                    splashRadius: 20,
                  ),
                ),
                Tooltip(
                  message: l10n.tooltipRedo,
                  child: IconButton(
                    onPressed: ref.watch(undoHistoryProvider).canRedo
                        ? () => ref.read(undoHistoryProvider.notifier).redo()
                        : null,
                    icon: Icon(
                      LucideIcons.redo2,
                      size: 20,
                      color: colors.text2,
                    ),
                    splashRadius: 20,
                  ),
                ),
                // The same account _RefreshableBody pulls off the route, so the
                // header button and pull-to-refresh reach the same paginated
                // instance on a view filtered to one account.
                FireflyRefreshButton(
                  focusAccount: GoRouterState.of(context)
                      .uri
                      .queryParameters['account'],
                ),
                if (pageHonoursViewMode(GoRouterState.of(context).uri.path))
                  ViewModeSwitcher(showLabel: wideHeader),
              ],
            ),
            const SizedBox(height: 8),
            if (showPeriod) ...[
              const Center(child: PeriodSelector()),
              const SizedBox(height: 8),
            ],
            search,
          ],
        ),
      );
    }

    // The header is laid out against its own width, not the window's: the
    // sidebar takes part of the window. Too narrow for the selector beside the
    // search and controls, it gets a row of its own under them, as on a phone.
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final selectorInRow = width >= 1100;
        // Below this the title, search and controls cannot share a row, so
        // search folds into an icon and the person selector into its dot.
        final compact = width < 900;
        final searchShown = !compact || _searchOpen || query.isNotEmpty;
        final headerRow = Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 30),
          color: colors.headerBg,
          child: Row(
            children: [
              if (!(compact && searchShown))
                // Search is the part that gives way, so the title is never
                // handed a share of the free room it might not fill.
                () {
                  final titleText = Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleLarge,
                  );
                  return compact ? Expanded(child: titleText) : titleText;
                }(),
              if (!(compact && !searchShown)) ...[
                const SizedBox(width: 24),
                Expanded(child: search),
                if (compact)
                  IconButton(
                    onPressed: () {
                      _searchController.clear();
                      _applySearch('');
                      setState(() => _searchOpen = false);
                    },
                    icon: Icon(LucideIcons.x, size: 20, color: colors.text2),
                  ),
              ],
              if (compact && !searchShown)
                Tooltip(
                  message: l10n.tooltipSearchTransactions,
                  child: IconButton(
                    onPressed: () => setState(() => _searchOpen = true),
                    icon: Icon(
                      LucideIcons.search,
                      size: 20,
                      color: colors.text2,
                    ),
                  ),
                ),
              const SizedBox(width: 16),
              if (showPeriod && selectorInRow) ...[
                const PeriodSelector(),
                const SizedBox(width: 12),
              ],
              PersonSelectorWidget(compact: compact),
              const SizedBox(width: 12),
              Tooltip(
                message: l10n.tooltipUndo,
                child: IconButton(
                  onPressed: ref.watch(undoHistoryProvider).canUndo
                      ? () => ref.read(undoHistoryProvider.notifier).undo()
                      : null,
                  icon: Icon(LucideIcons.undo2, size: 20, color: colors.text2),
                  splashRadius: 20,
                ),
              ),
              Tooltip(
                message: l10n.tooltipRedo,
                child: IconButton(
                  onPressed: ref.watch(undoHistoryProvider).canRedo
                      ? () => ref.read(undoHistoryProvider.notifier).redo()
                      : null,
                  icon: Icon(LucideIcons.redo2, size: 20, color: colors.text2),
                  splashRadius: 20,
                ),
              ),
              // The same account _RefreshableBody pulls off the route, so the
              // header button and pull-to-refresh reach the same paginated
              // instance on a view filtered to one account.
              FireflyRefreshButton(
                focusAccount: GoRouterState.of(context)
                    .uri
                    .queryParameters['account'],
              ),
              if (pageHonoursViewMode(GoRouterState.of(context).uri.path))
                ViewModeSwitcher(showLabel: width >= 1300),
            ],
          ),
        );
        if (!showPeriod || selectorInRow) return headerRow;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            headerRow,
            Container(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 12),
              color: colors.headerBg,
              child: const Center(child: PeriodSelector()),
            ),
          ],
        );
      },
    );
  }
}
