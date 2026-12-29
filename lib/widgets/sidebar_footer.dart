import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_stats_providers.dart';
import '../providers/data_providers.dart';
import '../providers/firefly_connection_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../utils/locale_formatting.dart';
import 'fun_decorated_surface.dart';
import 'insecure_connection_notice.dart';

/// What sits at the foot of the sidebar, shared with the phone's More page so
/// neither shows something the other lacks.
class SidebarNetWorthCard extends ConsumerWidget {
  const SidebarNetWorthCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final fun = context.funL10n(ref.watch(themeProvider).isRaccoonMode);
    final format = ref.watch(localeFormattingProvider);
    final currencyAsync = ref.watch(primaryCurrencyProvider);
    return ref
        .watch(accountsProvider)
        .when(
          data: (_) {
            final netWorth = ref.watch(netWorthBreakdownProvider);
            final currency = currencyAsync.value?.symbol ?? '€';
            return FunDecoratedSurface(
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
                    _NetWorthLine(
                      label: l10n.filterAssetsShort,
                      value: format.formatMoney(netWorth.assets, currency),
                    ),
                    const SizedBox(height: 4),
                    _NetWorthLine(
                      label: l10n.filterLiabilitiesShort,
                      value: format.formatMoney(netWorth.liabilities, currency),
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const SizedBox(),
          error: (e, st) => const SizedBox(),
        );
  }
}

class _NetWorthLine extends StatelessWidget {
  final String label;
  final String value;

  const _NetWorthLine({required this.label, required this.value});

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

/// Who is signed in to Firefly, whether it answers and whether the line to it
/// is encrypted. Opens Settings.
class SidebarProfileRow extends ConsumerWidget {
  const SidebarProfileRow({super.key, required this.isExpanded});

  /// False on the narrow rail, which has room for the initial alone.
  final bool isExpanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final activeFg = colors.isDark ? colors.text : colors.accent.deep;
    final path = GoRouterState.of(context).uri.path;
    final userAsync = ref.watch(currentUserProvider);
    final serverUrl = ref.watch(authProvider).serverUrl;
    final connectionStatus = ref.watch(fireflyConnectionProvider);
    final connectionLabel = switch (connectionStatus) {
      FireflyConnectionStatus.connected => l10n.fireflyConnected,
      FireflyConnectionStatus.checking => l10n.fireflyConnectionChecking,
      _ => l10n.fireflyDisconnected,
    };
    final connectionColor = switch (connectionStatus) {
      FireflyConnectionStatus.connected => colors.text3,
      FireflyConnectionStatus.checking => colors.text3,
      _ => colors.danger,
    };
    return Tooltip(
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
    );
  }
}
