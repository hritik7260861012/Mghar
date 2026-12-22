import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/status_l10n.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/property.dart';
import '../../data/models/verification_models.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/dashboard_tile.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_cards.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_page_body.dart';
import '../../shared/widgets/mg_state_views.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  Future<int>? _propertyCount;
  Future<OwnerVerification?>? _verification;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _propertyCount ??= _loadCount();
    _verification ??= _loadVerification();
  }

  Future<int> _loadCount() {
    final uid = context.deps.auth.session?.user.uid;
    if (uid == null) return Future<int>.value(0);
    return context.deps.propertyRepository.countOwnerProperties(uid);
  }

  Future<OwnerVerification?> _loadVerification() {
    final uid = context.deps.auth.session?.user.uid;
    if (uid == null) return Future<OwnerVerification?>.value(null);
    return context.deps.verificationRepository.getForOwner(uid);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = context.deps.auth.session?.user;
    final firstName = (user?.fullName.trim().isNotEmpty ?? false)
        ? user!.fullName.split(' ').first
        : '';

    return DashboardScaffold(
      title: l10n.ownerDashboardTitle,
      subtitle: l10n.ownerDashboardSubtitle,
      currentPath: AppRoutes.ownerDashboard,
      navigation: DashboardNavigation.owner(l10n),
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
                        l10n.ownerDashboardSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.real_estate_agent_outlined,
                  color: Colors.white.withValues(alpha: 0.4),
                  size: 64,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: FutureBuilder<int>(
                  future: _propertyCount,
                  builder: (context, snapshot) => MgStatTile(
                    label: l10n.dashboardMyProperties,
                    value: snapshot.hasData ? '${snapshot.data}' : '—',
                    icon: Icons.home_work_outlined,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FutureBuilder<OwnerVerification?>(
                  future: _verification,
                  builder: (context, snapshot) {
                    final status = snapshot.hasData
                        ? (snapshot.data?.status ??
                              VerificationStatus.notSubmitted)
                        : null;
                    return MgStatTile(
                      label: l10n.dashboardVerification,
                      value: status == null ? '—' : status.label(l10n),
                      icon: Icons.verified_user_outlined,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 2 : 1;
              final itemWidth =
                  (constraints.maxWidth - (columns - 1) * AppSpacing.md) /
                  columns;
              final tiles = <Widget>[
                DashboardTile(
                  icon: Icons.home_work_outlined,
                  title: l10n.dashboardMyProperties,
                  subtitle: l10n.noMyPropertiesBody,
                  onTap: () => context.push(AppRoutes.ownerProperties),
                ),
                DashboardTile(
                  icon: Icons.add_home_outlined,
                  title: l10n.dashboardAddProperty,
                  subtitle: l10n.propertyFormSubtitle,
                  onTap: () => context.push(AppRoutes.ownerAddProperty),
                ),
                DashboardTile(
                  icon: Icons.event_note_outlined,
                  title: l10n.dashboardBookingManagement,
                  subtitle: l10n.bookingsComingSoon,
                  onTap: () => context.push(AppRoutes.ownerBookings),
                ),
                DashboardTile(
                  icon: Icons.verified_user_outlined,
                  title: l10n.dashboardVerification,
                  subtitle: l10n.ownerVerificationSubtitle,
                  onTap: () => context.push(AppRoutes.ownerVerification),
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
            title: l10n.dashboardVerification,
            body: l10n.secureOwnershipNotice,
            icon: Icons.verified_user_outlined,
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}

class OwnerPropertiesScreen extends StatefulWidget {
  const OwnerPropertiesScreen({super.key});

  @override
  State<OwnerPropertiesScreen> createState() => _OwnerPropertiesScreenState();
}

class _OwnerPropertiesScreenState extends State<OwnerPropertiesScreen> {
  Future<List<Property>>? _future;
  String? _busyId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load();
  }

  Future<List<Property>> _load() {
    final uid = context.deps.auth.session?.user.uid;
    if (uid == null) return Future<List<Property>>.value(const <Property>[]);
    return context.deps.propertyRepository.ownerProperties(uid);
  }

  Future<void> _reload() async {
    if (mounted) setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DashboardScaffold(
      title: l10n.dashboardMyProperties,
      subtitle: l10n.ownerDashboardSubtitle,
      currentPath: AppRoutes.ownerProperties,
      navigation: DashboardNavigation.owner(l10n),
      actions: <Widget>[
        OutlinedButton.icon(
          onPressed: () async {
            await context.push(AppRoutes.ownerAddProperty);
            await _reload();
          },
          icon: const Icon(Icons.add, size: 18),
          label: Text(l10n.dashboardAddProperty),
        ),
      ],
      child: FutureBuilder<List<Property>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const MgLoadingView();
          }
          if (snapshot.hasError) {
            return MgErrorView(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: _reload,
            );
          }
          final properties = snapshot.data ?? const <Property>[];
          if (properties.isEmpty) {
            return MgEmptyView(
              title: l10n.noMyPropertiesTitle,
              body: l10n.noMyPropertiesBody,
              icon: Icons.home_work_outlined,
              actionLabel: l10n.dashboardAddProperty,
              onAction: () async {
                await context.push(AppRoutes.ownerAddProperty);
                await _reload();
              },
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = Breakpoints.gridColumns(constraints.maxWidth);
                  final itemWidth =
                      (constraints.maxWidth - (columns - 1) * AppSpacing.lg) /
                      columns;
                  return Wrap(
                    spacing: AppSpacing.lg,
                    runSpacing: AppSpacing.lg,
                    children: properties
                        .map(
                          (property) => SizedBox(
                            width: itemWidth,
                            child: _OwnerPropertyTile(
                              property: property,
                              busy: _busyId == property.id,
                              actionsEnabled: _busyId == null,
                              onOpen: () => context.push(
                                '/property/${property.id}',
                                extra: property,
                              ),
                              onEdit: () => _edit(property),
                              onSubmit: () => _submit(property),
                              onDelete: () => _delete(property),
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

  Future<void> _edit(Property property) async {
    await context.push(
      AppRoutes.ownerEditProperty(property.id),
      extra: property,
    );
    await _reload();
  }

  Future<void> _submit(Property property) async {
    final l10n = context.l10n;
    if (property.imageUrls.isEmpty) {
      showErrorSnackBar(context, l10n.propertyImageRequired);
      return;
    }
    final confirmed = await showMgConfirmationDialog(
      context,
      title: l10n.propertySubmitConfirmTitle,
      body: l10n.propertySubmitConfirmBody,
      confirmLabel: l10n.propertySubmitForReview,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busyId = property.id);
    try {
      await context.deps.propertyRepository.saveProperty(
        propertyId: property.id,
        draft: PropertyDraft.fromProperty(property),
        submitForReview: true,
      );
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.propertySubmittedForReview);
      await _reload();
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _delete(Property property) async {
    final l10n = context.l10n;
    final confirmed = await showMgConfirmationDialog(
      context,
      title: l10n.propertyDeleteConfirmTitle,
      body: l10n.propertyDeleteConfirmBody,
      confirmLabel: l10n.actionDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busyId = property.id);
    try {
      await context.deps.propertyRepository.deleteProperty(property.id);
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.propertyDeleted);
      await _reload();
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }
}

class _OwnerPropertyTile extends StatelessWidget {
  const _OwnerPropertyTile({
    required this.property,
    required this.busy,
    required this.actionsEnabled,
    required this.onOpen,
    required this.onEdit,
    required this.onSubmit,
    required this.onDelete,
  });

  final Property property;
  final bool busy;
  final bool actionsEnabled;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onSubmit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final canSubmit =
        property.status == PropertyStatus.draft ||
        property.status == PropertyStatus.rejected;
    final canEdit = property.status != PropertyStatus.pendingApproval;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PropertyCard(property: property, onTap: onOpen),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  MgBadge(
                    label: property.status.label(l10n),
                    tone: switch (property.status) {
                      PropertyStatus.draft => MgBadgeTone.neutral,
                      PropertyStatus.pendingApproval => MgBadgeTone.warning,
                      PropertyStatus.approved => MgBadgeTone.success,
                      PropertyStatus.rejected => MgBadgeTone.danger,
                      PropertyStatus.archived ||
                      PropertyStatus.rented => MgBadgeTone.info,
                    },
                  ),
                  const Spacer(),
                  if (busy)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              if (property.status == PropertyStatus.rejected &&
                  property.rejectionReason != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${l10n.propertyRejectionReasonLabel}: '
                  '${property.rejectionReason}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  if (canEdit)
                    MgButton(
                      label: l10n.propertyEditAction,
                      icon: Icons.edit_outlined,
                      variant: MgButtonVariant.ghost,
                      size: MgButtonSize.compact,
                      onPressed: actionsEnabled ? onEdit : null,
                    ),
                  if (canSubmit)
                    MgButton(
                      label: l10n.propertySubmitAction,
                      icon: Icons.send_outlined,
                      variant: MgButtonVariant.secondary,
                      size: MgButtonSize.compact,
                      onPressed: actionsEnabled ? onSubmit : null,
                    ),
                  MgButton(
                    label: l10n.actionDelete,
                    icon: Icons.delete_outline,
                    variant: MgButtonVariant.ghost,
                    size: MgButtonSize.compact,
                    onPressed: actionsEnabled ? onDelete : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
