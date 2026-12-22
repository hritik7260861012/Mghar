import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/map_launcher.dart';
import '../../data/models/property.dart';
import '../../shared/layout/public_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_cards.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_page_body.dart';
import '../../shared/widgets/mg_state_views.dart';

class PropertyDetailsScreen extends StatefulWidget {
  const PropertyDetailsScreen({
    super.key,
    required this.propertyId,
    this.initialProperty,
  });

  final String propertyId;
  final Property? initialProperty;

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  Future<Property?>? _future;
  bool _initialized = false;
  int _imageIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _future = widget.initialProperty != null
        ? Future<Property?>.value(widget.initialProperty)
        : context.deps.propertyRepository.getById(widget.propertyId);
  }

  @override
  Widget build(BuildContext context) {
    return PublicScaffold(
      currentPath: '/property',
      child: FutureBuilder<Property?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(height: 420, child: MgLoadingView());
          }
          if (snapshot.hasError) {
            return MgErrorView(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: () => setState(() {
                _future = context.deps.propertyRepository.getById(
                  widget.propertyId,
                );
              }),
            );
          }
          final property = snapshot.data;
          if (property == null) {
            return MgEmptyView(
              title: context.l10n.notFoundTitle,
              body: context.l10n.notFoundBody,
              icon: Icons.home_work_outlined,
            );
          }
          return _body(context, property);
        },
      ),
    );
  }

  Widget _body(BuildContext context, Property property) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    final gallery = _Gallery(
      property: property,
      index: _imageIndex,
      onChanged: (index) => setState(() => _imageIndex = index),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            MgBadge(
              label: property.category.label(l10n),
              tone: MgBadgeTone.brand,
            ),
            const SizedBox(width: AppSpacing.sm),
            MgBadge(
              label: _furnishing(property.furnishing, l10n),
              tone: MgBadgeTone.neutral,
            ),
            if (property.ownerVerified) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              MgBadge(
                label: l10n.propertyOwnerVerified,
                tone: MgBadgeTone.success,
                icon: Icons.verified_outlined,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(property.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: <Widget>[
            Icon(
              Icons.place_outlined,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                property.displayLocation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              Formatters.inr(property.monthlyRent),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(l10n.propertyPerMonth),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            if (property.deposit > 0)
              MgBadge(
                label:
                    '${l10n.propertyDeposit}: ${Formatters.inr(property.deposit)}',
                tone: MgBadgeTone.neutral,
              ),
            if (property.pinCode != null)
              MgBadge(
                label: '${l10n.pinCodeLabel}: ${property.pinCode}',
                tone: MgBadgeTone.neutral,
              ),
            if (property.availableFrom != null)
              MgBadge(
                label:
                    '${l10n.propertyAvailableFrom}: ${Formatters.date(property.availableFrom!)}',
                tone: MgBadgeTone.info,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(l10n.addressLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          property.addressLine?.trim().isNotEmpty == true
              ? property.addressLine!
              : property.displayLocation,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
        ),
        if (property.landmark != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${l10n.landmarkLabel}: ${property.landmark}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: <Widget>[
            MgButton(
              label: l10n.directions,
              icon: Icons.map_outlined,
              variant: MgButtonVariant.secondary,
              onPressed: () async {
                final opened = await const MapLauncher().open(
                  latitude: property.latitude,
                  longitude: property.longitude,
                  address: property.displayLocation,
                );
                if (!context.mounted || opened) return;
                showErrorSnackBar(context, l10n.locationExternalNotice);
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.locationExternalNotice,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        MgDivider(),
        Text(l10n.propertyCategory, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(
          property.description.isEmpty
              ? l10n.notAvailableYet
              : property.description,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.65),
        ),
      ],
    );

    final contact = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    Icons.shield_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.secureOwnershipNotice,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.phase3ComingSoon,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              MgButton(
                label: l10n.actionContactOwner,
                icon: Icons.chat_bubble_outline,
                expand: true,
                onPressed: null,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        MgComingSoonPanel(
          title: l10n.dashboardBookings,
          body: l10n.bookingsComingSoon,
          icon: Icons.event_available_outlined,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: <Widget>[
            const Icon(
              Icons.timer_outlined,
              size: 16,
              color: AppColors.warning,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.phase3ComingSoon,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppSpacing.lg),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(flex: 7, child: gallery),
              const SizedBox(width: AppSpacing.xl),
              Expanded(flex: 5, child: details),
            ],
          )
        else ...<Widget>[
          gallery,
          const SizedBox(height: AppSpacing.xl),
          details,
        ],
        if (isWide) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          Align(alignment: Alignment.centerRight, child: contact),
        ] else ...<Widget>[const SizedBox(height: AppSpacing.xl), contact],
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  String _furnishing(FurnishingStatus status, AppLocalizations l10n) {
    return switch (status) {
      FurnishingStatus.furnished => l10n.propertyFurnished,
      FurnishingStatus.semiFurnished => l10n.propertySemiFurnished,
      FurnishingStatus.unfurnished => l10n.propertyUnfurnished,
    };
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.property,
    required this.index,
    required this.onChanged,
  });

  final Property property;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final images = property.imageUrls;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: images.isEmpty
            ? DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                ),
                child: Center(
                  child: Icon(
                    Icons.home_work_outlined,
                    size: 56,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  PageView.builder(
                    itemCount: images.length,
                    onPageChanged: onChanged,
                    itemBuilder: (context, position) => Image.network(
                      images[position],
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: AppColors.brandBlueDark,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                  if (images.length > 1)
                    Positioned(
                      bottom: AppSpacing.md,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(
                          images.length,
                          (dot) => Container(
                            width: dot == index ? 18 : 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: dot == index
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
