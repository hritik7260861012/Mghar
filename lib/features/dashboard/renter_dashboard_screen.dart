import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/dashboard_tile.dart';
import '../../shared/widgets/mg_page_body.dart';

class RenterDashboardScreen extends StatelessWidget {
  const RenterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.deps.auth;
    final user = auth.session?.user;
    final firstName = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.split(' ').first
        : '';

    final isWide = MediaQuery.sizeOf(context).width >= 1024;

    return DashboardScaffold(
      title: l10n.renterDashboardTitle,
      subtitle: l10n.renterDashboardSubtitle,
      currentPath: AppRoutes.renterDashboard,
      navigation: DashboardNavigation.renter(l10n),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.welcomeUser(firstName),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.renterDashboardSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isWide)
                  Icon(
                    Icons.person_search_outlined,
                    color: Colors.white.withValues(alpha: 0.4),
                    size: 64,
                  ),
              ],
            ),
          ),
          if (user != null && !user.emailVerified) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            _EmailVerificationNotice(),
          ],
          const SizedBox(height: AppSpacing.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 2 : 1;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * AppSpacing.md) /
                  columns;
              final tiles = <Widget>[
                DashboardTile(
                  icon: Icons.search,
                  title: l10n.dashboardSearchProperties,
                  subtitle: l10n.heroSubtitle,
                  onTap: () => context.push(AppRoutes.search),
                ),
                DashboardTile(
                  icon: Icons.favorite_border,
                  title: l10n.dashboardFavorites,
                  subtitle: l10n.noFavoritesBody,
                  onTap: () => context.push(AppRoutes.renterFavorites),
                ),
                DashboardTile(
                  icon: Icons.event_note_outlined,
                  title: l10n.dashboardBookings,
                  subtitle: l10n.bookingsComingSoon,
                  onTap: () => context.push(AppRoutes.renterBookings),
                ),
                DashboardTile(
                  icon: Icons.notifications_none,
                  title: l10n.dashboardNotifications,
                  subtitle: l10n.noNotificationsBody,
                  onTap: () => context.push(AppRoutes.notifications),
                ),
                DashboardTile(
                  icon: Icons.person_outline,
                  title: l10n.dashboardMyProfile,
                  subtitle: l10n.profileTitle,
                  onTap: () => context.push(AppRoutes.profile),
                ),
                DashboardTile(
                  icon: Icons.settings_outlined,
                  title: l10n.dashboardSettings,
                  subtitle: l10n.settingsTitle,
                  onTap: () => context.push(AppRoutes.settings),
                ),
              ];
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: tiles
                    .map((tile) => SizedBox(width: itemWidth, child: tile))
                    .toList(growable: false),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          MgComingSoonPanel(
            title: l10n.accountRoleFixedNotice,
            body: l10n.secureOwnershipNotice,
            icon: Icons.lock_outline,
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class _EmailVerificationNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.mark_email_unread_outlined,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.emailVerificationSent,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          TextButton(
            onPressed: () async {
              try {
                await context.deps.auth.sendEmailVerification();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.emailVerificationSent)),
                );
              } catch (_) {
                // The profile screen exposes the same action with full errors.
              }
            },
            child: Text(l10n.actionSend),
          ),
        ],
      ),
    );
  }
}
