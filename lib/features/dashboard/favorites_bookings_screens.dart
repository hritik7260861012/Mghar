import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/favorite_record.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_page_body.dart';
import '../../shared/widgets/mg_state_views.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final uid = auth.session?.user.uid;
    final theme = Theme.of(context);

    return DashboardScaffold(
      title: l10n.dashboardFavorites,
      subtitle: l10n.renterDashboardSubtitle,
      currentPath: AppRoutes.renterFavorites,
      navigation: DashboardNavigation.renter(l10n),
      child: uid == null
          ? MgEmptyView(
              title: l10n.signInRequired,
              body: l10n.signInRequiredBody,
              icon: Icons.lock_outline,
              actionLabel: l10n.goToLogin,
              onAction: () => context.go(AppRoutes.login),
            )
          : StreamBuilder<List<FavoriteRecord>>(
              stream: context.deps.propertyRepository.watchFavorites(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const MgLoadingView();
                }
                if (snapshot.hasError) {
                  return MgErrorView(
                    error: snapshot.error is AppException
                        ? snapshot.error as AppException
                        : null,
                  );
                }
                final favorites = snapshot.data ?? const <FavoriteRecord>[];
                if (favorites.isEmpty) {
                  return MgEmptyView(
                    title: l10n.noFavoritesTitle,
                    body: l10n.noFavoritesBody,
                    icon: Icons.favorite_border,
                    actionLabel: l10n.dashboardSearchProperties,
                    onAction: () => context.push(AppRoutes.search),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      '${favorites.length}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = Breakpoints.gridColumns(
                          constraints.maxWidth,
                        );
                        final itemWidth =
                            (constraints.maxWidth -
                                (columns - 1) * AppSpacing.lg) /
                            columns;
                        return Wrap(
                          spacing: AppSpacing.lg,
                          runSpacing: AppSpacing.lg,
                          children: favorites
                              .map(
                                (favorite) => SizedBox(
                                  width: itemWidth,
                                  child: _FavoriteCard(
                                    favorite: favorite,
                                    onOpen: () => context.push(
                                      '/property/${favorite.propertyId}',
                                    ),
                                    onRemove: () async {
                                      try {
                                        await context.deps.propertyRepository
                                            .removeFavorite(
                                              uid: uid,
                                              propertyId: favorite.propertyId,
                                            );
                                        if (!context.mounted) return;
                                        showSuccessSnackBar(
                                          context,
                                          l10n.actionRemove,
                                        );
                                      } on AppException catch (error) {
                                        if (!context.mounted) return;
                                        showErrorSnackBar(
                                          context,
                                          l10n.errorMessage(error.code),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              )
                              .toList(growable: false),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.favorite,
    required this.onOpen,
    required this.onRemove,
  });

  final FavoriteRecord favorite;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasImage = favorite.coverImageUrl?.trim().isNotEmpty ?? false;
    return Material(
      color: theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 16 / 9,
              child: hasImage
                  ? Image.network(
                      favorite.coverImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _FavoritePlaceholder(),
                    )
                  : const _FavoritePlaceholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    favorite.propertyTitle ?? l10n.notAvailableYet,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    favorite.city ?? '',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      if (favorite.monthlyRent != null)
                        Text(
                          '${Formatters.inr(favorite.monthlyRent!)} ${l10n.propertyPerMonth}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      const Spacer(),
                      IconButton(
                        tooltip: l10n.actionRemove,
                        onPressed: onRemove,
                        icon: const Icon(
                          Icons.favorite,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritePlaceholder extends StatelessWidget {
  const _FavoritePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: Center(
        child: Icon(Icons.home_work_outlined, color: Colors.white70, size: 36),
      ),
    );
  }
}

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key, required this.isOwner});

  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DashboardScaffold(
      title: l10n.dashboardBookings,
      subtitle: isOwner
          ? l10n.dashboardBookingManagement
          : l10n.renterDashboardSubtitle,
      currentPath: isOwner ? AppRoutes.ownerBookings : AppRoutes.renterBookings,
      navigation: isOwner
          ? DashboardNavigation.owner(l10n)
          : DashboardNavigation.renter(l10n),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          MgComingSoonPanel(
            title: l10n.dashboardBookings,
            body: l10n.bookingsComingSoon,
            icon: Icons.event_available_outlined,
          ),
          const SizedBox(height: AppSpacing.xl),
          MgEmptyView(
            title: l10n.noBookingsTitle,
            body: l10n.noBookingsBody,
            icon: Icons.event_note_outlined,
            compact: true,
          ),
        ],
      ),
    );
  }
}
