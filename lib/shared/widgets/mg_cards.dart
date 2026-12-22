import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/property.dart';

class MgAvatar extends StatelessWidget {
  const MgAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 22,
    this.backgroundColor,
  });

  final String name;
  final String? imageUrl;
  final double radius;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor:
          backgroundColor ?? theme.colorScheme.primary.withValues(alpha: 0.12),
      foregroundImage: hasImage ? NetworkImage(imageUrl!) : null,
      onForegroundImageError: hasImage ? (_, _) {} : null,
      child: Text(
        Formatters.initials(name),
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

enum MgBadgeTone { neutral, info, success, warning, danger, brand }

class MgBadge extends StatelessWidget {
  const MgBadge({
    super.key,
    required this.label,
    this.tone = MgBadgeTone.neutral,
    this.icon,
  });

  final String label;
  final MgBadgeTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (background, foreground) = switch (tone) {
      MgBadgeTone.brand => (
        AppColors.brandBlue.withValues(alpha: 0.12),
        isDark ? const Color(0xFF9DB8FF) : AppColors.brandBlue,
      ),
      MgBadgeTone.info => (
        AppColors.info.withValues(alpha: 0.12),
        isDark ? const Color(0xFF7DD3FC) : AppColors.info,
      ),
      MgBadgeTone.success => (
        AppColors.success.withValues(alpha: 0.12),
        isDark ? const Color(0xFF86EFAC) : AppColors.success,
      ),
      MgBadgeTone.warning => (
        AppColors.warning.withValues(alpha: 0.14),
        isDark ? const Color(0xFFFCD34D) : AppColors.warning,
      ),
      MgBadgeTone.danger => (
        AppColors.danger.withValues(alpha: 0.12),
        isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
      ),
      MgBadgeTone.neutral => (
        Theme.of(context).colorScheme.surfaceContainerHighest,
        Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class PropertyCard extends StatelessWidget {
  const PropertyCard({
    super.key,
    required this.property,
    this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.compact = false,
  });

  final Property property;
  final VoidCallback? onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final cover = property.imageUrls.isEmpty ? null : property.imageUrls.first;

    return Material(
      color: theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: compact ? 16 / 10 : 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (cover == null)
                    _ImagePlaceholder(category: property.category)
                  else
                    Image.network(
                      cover,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                          ? child
                          : _ImagePlaceholder(category: property.category),
                      errorBuilder: (_, _, _) =>
                          _ImagePlaceholder(category: property.category),
                    ),
                  Positioned(
                    left: AppSpacing.md,
                    top: AppSpacing.md,
                    child: MgBadge(
                      label: property.category.label(l10n),
                      tone: MgBadgeTone.brand,
                    ),
                  ),
                  if (onFavoriteToggle != null)
                    Positioned(
                      right: AppSpacing.sm,
                      top: AppSpacing.sm,
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: l10n.dashboardFavorites,
                          onPressed: onFavoriteToggle,
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 20,
                            color: isFavorite
                                ? AppColors.danger
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    property.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.place_outlined,
                        size: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          property.displayLocation,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        Formatters.inr(property.monthlyRent),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          l10n.propertyPerMonth,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const Spacer(),
                      if (property.ownerVerified)
                        MgBadge(
                          label: l10n.profileVerified,
                          tone: MgBadgeTone.success,
                          icon: Icons.verified_outlined,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      MgBadge(
                        label: _furnishingLabel(property.furnishing, l10n),
                        tone: MgBadgeTone.neutral,
                      ),
                      if (property.deposit > 0)
                        MgBadge(
                          label:
                              '${l10n.propertyDeposit}: ${Formatters.inr(property.deposit)}',
                          tone: MgBadgeTone.neutral,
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

  String _furnishingLabel(FurnishingStatus status, AppLocalizations l10n) {
    return switch (status) {
      FurnishingStatus.furnished => l10n.propertyFurnished,
      FurnishingStatus.semiFurnished => l10n.propertySemiFurnished,
      FurnishingStatus.unfurnished => l10n.propertyUnfurnished,
    };
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.category});

  final PropertyCategory category;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      PropertyCategory.room => Icons.bed_outlined,
      PropertyCategory.pg => Icons.apartment_outlined,
      PropertyCategory.flat => Icons.home_work_outlined,
      PropertyCategory.hostel => Icons.holiday_village_outlined,
    };
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppColors.heroGradient),
      child: Center(
        child: Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 40),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.category, required this.onTap});

  final PropertyCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final icon = switch (category) {
      PropertyCategory.room => Icons.bed_outlined,
      PropertyCategory.pg => Icons.apartment_outlined,
      PropertyCategory.flat => Icons.home_work_outlined,
      PropertyCategory.hostel => Icons.holiday_village_outlined,
    };
    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.lg,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: theme.colorScheme.primary, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  category.pluralLabel(l10n),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
