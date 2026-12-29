import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../widgets/mg_logo.dart';
import 'app_header.dart';

/// Standard public page frame: responsive header, content area and footer.
class PublicScaffold extends StatelessWidget {
  const PublicScaffold({
    super.key,
    required this.child,
    this.currentPath,
    this.showFooter = true,
    this.showHeader = true,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padded = true,
    this.scrollable = true,
  });

  final Widget child;
  final String? currentPath;
  final bool showFooter;
  final bool showHeader;
  final double maxWidth;
  final bool padded;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = Breakpoints.isMobile(width);
    // The full desktop navigation only fits comfortably above the tablet
    // breakpoint. Tablets use the compact app bar + drawer instead.
    final useCompactHeader = width < Breakpoints.tablet;

    Widget content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padded
              ? Breakpoints.horizontalPadding(width)
              : EdgeInsets.zero,
          child: child,
        ),
      ),
    );

    if (showFooter) {
      content = Column(
        children: <Widget>[
          content,
          const SizedBox(height: AppSpacing.xxl),
          const _PublicFooter(),
        ],
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: useCompactHeader && showHeader
          ? _MobileDrawer(path: currentPath)
          : null,
      appBar: showHeader && useCompactHeader
          ? AppBar(
              title: MgLogo(size: 28, onTap: () => context.go(AppRoutes.home)),
              actions: const <Widget>[
                LanguageMenuButton(compact: true),
                ThemeToggleButton(),
                SizedBox(width: 4),
              ],
            )
          : null,
      body: SafeArea(
        top: !isMobile,
        bottom: false,
        child: Column(
          children: <Widget>[
            if (showHeader && !useCompactHeader)
              _DesktopHeader(path: currentPath),
            const SupabaseConfigBanner(),
            Expanded(
              child: scrollable
                  ? SingleChildScrollView(
                      padding: EdgeInsets.zero,
                      child: content,
                    )
                  : content,
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader({this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final isAdmin = auth.isAdmin;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                MgLogo(size: 34, onTap: () => context.go(AppRoutes.home)),
                const SizedBox(width: AppSpacing.xxl),
                _NavLink(
                  label: l10n.navHome,
                  path: AppRoutes.home,
                  current: path,
                ),
                _NavLink(
                  label: l10n.footerFindRooms,
                  path: AppRoutes.search,
                  current: path,
                ),
                _NavLink(
                  label: l10n.navHelpSupport,
                  path: AppRoutes.help,
                  current: path,
                ),
                if (isAdmin)
                  _NavLink(
                    label: l10n.navAdmin,
                    path: AppRoutes.adminDashboard,
                    current: path,
                  ),
                const Spacer(),
                const LanguageMenuButton(),
                const ThemeToggleButton(),
                const SizedBox(width: AppSpacing.sm),
                const AuthMenuButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.path, this.current});

  final String label;
  final String path;
  final String? current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = current == path;
    return TextButton(
      onPressed: () => context.go(path),
      style: TextButton.styleFrom(
        foregroundColor: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer({this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: MgLogo(
                onTap: () {
                  Navigator.of(context).pop();
                  context.go(AppRoutes.home);
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: Text(l10n.navHome),
              onTap: () => _go(context, AppRoutes.home),
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: Text(l10n.footerFindRooms),
              onTap: () => _go(context, AppRoutes.search),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(l10n.navHelpSupport),
              onTap: () => _go(context, AppRoutes.help),
            ),
            if (auth.isAdmin)
              ListTile(
                leading: const Icon(Icons.admin_panel_settings_outlined),
                title: Text(l10n.navAdmin),
                onTap: () => _go(context, AppRoutes.adminDashboard),
              ),
            const Divider(height: AppSpacing.xxl),
            if (!auth.isSignedIn) ...<Widget>[
              ListTile(
                leading: const Icon(Icons.login),
                title: Text(l10n.navLogin),
                onTap: () => _go(context, AppRoutes.login),
              ),
              ListTile(
                leading: const Icon(Icons.person_add_alt_1_outlined),
                title: Text(l10n.navRegister),
                onTap: () => _go(context, AppRoutes.register),
              ),
            ] else ...<Widget>[
              ListTile(
                leading: const Icon(Icons.dashboard_outlined),
                title: Text(l10n.navDashboard),
                onTap: () => _go(context, AppRoutes.homeForRole(auth.role!)),
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(l10n.navProfile),
                onTap: () => _go(context, AppRoutes.profile),
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(l10n.navSettings),
                onTap: () => _go(context, AppRoutes.settings),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(l10n.navLogout),
                onTap: () async {
                  Navigator.of(context).pop();
                  await auth.signOut();
                  if (context.mounted) context.go(AppRoutes.home);
                },
              ),
            ],
            const Divider(height: AppSpacing.xxl),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: LanguageMenuButton(),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ThemeToggleButton(),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String path) {
    Navigator.of(context).pop();
    context.go(path);
  }
}

class _PublicFooter extends StatelessWidget {
  const _PublicFooter();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isMobile = Breakpoints.isMobile(MediaQuery.sizeOf(context).width);

    final columns = <Widget>[
      _FooterColumn(
        title: l10n.footerQuickLinks,
        links: <_FooterLink>[
          _FooterLink(l10n.footerFindRooms, AppRoutes.search),
          _FooterLink(l10n.navHelpSupport, AppRoutes.help),
          _FooterLink(l10n.footerRenterDashboard, AppRoutes.renterDashboard),
          _FooterLink(l10n.footerOwnerDashboard, AppRoutes.ownerDashboard),
        ],
      ),
      _FooterColumn(
        title: l10n.footerLegal,
        links: <_FooterLink>[
          _FooterLink(l10n.privacyTitle, AppRoutes.privacy),
          _FooterLink(l10n.termsTitle, AppRoutes.terms),
        ],
      ),
    ];

    return Container(
      width: double.infinity,
      color: theme.colorScheme.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (isMobile)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      MgLogo(size: 30),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.footerTagline,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Wrap(
                        spacing: AppSpacing.xxl,
                        runSpacing: AppSpacing.xl,
                        children: columns,
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            MgLogo(size: 32),
                            const SizedBox(height: AppSpacing.md),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Text(
                                l10n.footerTagline,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l10n.footerMadeForIndia,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(child: columns[0]),
                            Expanded(child: columns[1]),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: AppSpacing.xl),
                Divider(color: theme.colorScheme.outlineVariant),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.footerCopyright,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<_FooterLink> links;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        ...links.map(
          (link) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: InkWell(
              onTap: () => context.go(link.path),
              child: Text(
                link.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterLink {
  const _FooterLink(this.label, this.path);

  final String label;
  final String path;
}

/// Visible, localized reminder that Supabase credentials are placeholders.
/// It never blocks browsing; it only explains why sign-in is unavailable.
class SupabaseConfigBanner extends StatelessWidget {
  const SupabaseConfigBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final bootstrap = context.deps.bootstrap;
    if (bootstrap.isReady) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final failed = bootstrap.isFailed;
    final color = failed ? theme.colorScheme.error : AppColors.warning;
    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            failed ? Icons.error_outline : Icons.info_outline,
            size: 18,
            color: color,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  failed
                      ? l10n.firebaseInitFailedTitle
                      : l10n.firebaseAuthDisabledBanner,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (failed &&
                    bootstrap.debugMessage != null &&
                    bootstrap.debugMessage!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    bootstrap.debugMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
