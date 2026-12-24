import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/user_role.dart';
import '../widgets/mg_cards.dart';
import '../widgets/mg_feedback.dart';
import '../widgets/mg_logo.dart';
import 'app_header.dart';
import 'public_scaffold.dart';

class DashboardNavItem {
  const DashboardNavItem({
    required this.label,
    required this.path,
    required this.icon,
  });

  final String label;
  final String path;
  final IconData icon;
}

/// Common authenticated layout: header, role badge and responsive sidebar.
class DashboardScaffold extends StatelessWidget {
  const DashboardScaffold({
    super.key,
    required this.title,
    required this.navigation,
    required this.child,
    this.subtitle,
    this.currentPath,
    this.actions = const <Widget>[],
    this.maxWidth = AppSpacing.maxContentWidth,
    this.scrollable = true,
  });

  final String title;
  final String? subtitle;
  final List<DashboardNavItem> navigation;
  final Widget child;
  final String? currentPath;
  final List<Widget> actions;
  final double maxWidth;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = Breakpoints.isMobile(width);
    final showSidebar = width >= Breakpoints.tablet;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final role = auth.role ?? UserRole.renter;

    final roleLabel = switch (role) {
      UserRole.admin => l10n.navAdmin,
      UserRole.owner => l10n.roleOwner,
      UserRole.renter => l10n.roleRenter,
    };

    final sidebar = Container(
      width: 250,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: MgLogo(size: 28, onTap: () => context.go(AppRoutes.home)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            child: MgBadge(
              label: roleLabel,
              tone: MgBadgeTone.brand,
              icon: Icons.verified_user_outlined,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...navigation.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _SidebarTile(
                item: item,
                selected: currentPath == item.path,
              ),
            ),
          ),
          const Divider(height: AppSpacing.xxl),
          _SidebarAction(
            icon: Icons.settings_outlined,
            label: l10n.navSettings,
            onTap: () => context.push(AppRoutes.settings),
          ),
          _SidebarAction(
            icon: Icons.person_outline,
            label: l10n.navProfile,
            onTap: () => context.push(AppRoutes.profile),
          ),
          _SidebarAction(
            icon: Icons.logout,
            label: l10n.navLogout,
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: isMobile ? Drawer(child: SafeArea(child: sidebar)) : null,
      appBar: isMobile
          ? AppBar(
              title: Text(title),
              actions: <Widget>[
                const LanguageMenuButton(compact: true),
                const ThemeToggleButton(),
                const SizedBox(width: 4),
              ],
            )
          : null,
      body: SafeArea(
        top: !isMobile,
        bottom: false,
        child: Column(
          children: <Widget>[
            const SupabaseConfigBanner(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (showSidebar) sidebar,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (!isMobile)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                              vertical: AppSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              border: Border(
                                bottom: BorderSide(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        title,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      if (subtitle != null)
                                        Text(
                                          subtitle!,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                                ...actions,
                                const SizedBox(width: AppSpacing.sm),
                                const LanguageMenuButton(),
                                const ThemeToggleButton(),
                                const SizedBox(width: AppSpacing.sm),
                                const AuthMenuButton(),
                              ],
                            ),
                          )
                        else if (actions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.lg,
                              0,
                            ),
                            child: Row(children: actions),
                          ),
                        Expanded(
                          child: scrollable
                              ? SingleChildScrollView(
                                  padding: EdgeInsets.zero,
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        maxWidth: maxWidth,
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: isMobile
                                              ? AppSpacing.lg
                                              : AppSpacing.xl,
                                          vertical: AppSpacing.xl,
                                        ),
                                        child: child,
                                      ),
                                    ),
                                  ),
                                )
                              : child,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final confirmed = await showMgConfirmationDialog(
      context,
      title: l10n.logoutConfirmTitle,
      body: l10n.logoutConfirmBody,
      confirmLabel: l10n.navLogout,
      destructive: true,
    );
    if (!confirmed) return;
    await auth.signOut();
    if (context.mounted) context.go(AppRoutes.home);
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({required this.item, required this.selected});

  final DashboardNavItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primary.withValues(alpha: 0.1)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: () => context.go(item.path),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 10,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                item.icon,
                size: 20,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  item.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (selected)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.brandOrange,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarAction extends StatelessWidget {
  const _SidebarAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Standard navigation sets so role switch logic stays in one place.
class DashboardNavigation {
  const DashboardNavigation._();

  static List<DashboardNavItem> renter(AppLocalizations l10n) =>
      <DashboardNavItem>[
        DashboardNavItem(
          label: l10n.navDashboard,
          path: AppRoutes.renterDashboard,
          icon: Icons.dashboard_outlined,
        ),
        DashboardNavItem(
          label: l10n.dashboardSearchProperties,
          path: AppRoutes.search,
          icon: Icons.search,
        ),
        DashboardNavItem(
          label: l10n.dashboardFavorites,
          path: AppRoutes.renterFavorites,
          icon: Icons.favorite_border,
        ),
        DashboardNavItem(
          label: l10n.dashboardBookings,
          path: AppRoutes.renterBookings,
          icon: Icons.event_note_outlined,
        ),
        DashboardNavItem(
          label: l10n.dashboardNotifications,
          path: AppRoutes.notifications,
          icon: Icons.notifications_none,
        ),
      ];

  static List<DashboardNavItem> owner(AppLocalizations l10n) =>
      <DashboardNavItem>[
        DashboardNavItem(
          label: l10n.navDashboard,
          path: AppRoutes.ownerDashboard,
          icon: Icons.dashboard_outlined,
        ),
        DashboardNavItem(
          label: l10n.dashboardMyProperties,
          path: AppRoutes.ownerProperties,
          icon: Icons.home_work_outlined,
        ),
        DashboardNavItem(
          label: l10n.dashboardBookingManagement,
          path: AppRoutes.ownerBookings,
          icon: Icons.event_note_outlined,
        ),
        DashboardNavItem(
          label: l10n.dashboardVerification,
          path: AppRoutes.ownerVerification,
          icon: Icons.verified_user_outlined,
        ),
        DashboardNavItem(
          label: l10n.dashboardNotifications,
          path: AppRoutes.notifications,
          icon: Icons.notifications_none,
        ),
      ];

  static List<DashboardNavItem> forRole(AppLocalizations l10n, UserRole role) =>
      switch (role) {
        UserRole.admin => admin(l10n),
        UserRole.owner => owner(l10n),
        UserRole.renter => renter(l10n),
      };

  static List<DashboardNavItem> admin(AppLocalizations l10n) =>
      <DashboardNavItem>[
        DashboardNavItem(
          label: l10n.adminSidebarDashboard,
          path: AppRoutes.adminDashboard,
          icon: Icons.space_dashboard_outlined,
        ),
        DashboardNavItem(
          label: l10n.adminSidebarUsers,
          path: AppRoutes.adminUsers,
          icon: Icons.people_outline,
        ),
        DashboardNavItem(
          label: l10n.adminSidebarProperties,
          path: AppRoutes.adminProperties,
          icon: Icons.home_work_outlined,
        ),
        DashboardNavItem(
          label: l10n.adminSidebarVerifications,
          path: AppRoutes.adminVerifications,
          icon: Icons.verified_outlined,
        ),
        DashboardNavItem(
          label: l10n.adminSidebarReports,
          path: AppRoutes.adminReports,
          icon: Icons.flag_outlined,
        ),
        DashboardNavItem(
          label: l10n.adminSidebarNotifications,
          path: AppRoutes.adminNotifications,
          icon: Icons.notifications_none,
        ),
        DashboardNavItem(
          label: l10n.adminSidebarAuditLogs,
          path: AppRoutes.adminAuditLogs,
          icon: Icons.history,
        ),
        DashboardNavItem(
          label: l10n.adminSidebarSettings,
          path: AppRoutes.adminSettings,
          icon: Icons.tune,
        ),
      ];
}
