import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/status_l10n.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/property.dart';
import '../../data/models/verification_models.dart';
import '../../data/repositories/engagement_repositories.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/dashboard_tile.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_cards.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_page_body.dart';
import '../../shared/widgets/mg_state_views.dart';
import '../../shared/widgets/mg_text_field.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Future<AdminSnapshot>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= context.deps.adminRepository.loadSnapshot();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DashboardScaffold(
      title: l10n.adminDashboardTitle,
      subtitle: l10n.adminDashboardSubtitle,
      currentPath: AppRoutes.adminDashboard,
      navigation: DashboardNavigation.admin(l10n),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.adminModerationNotice,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FutureBuilder<AdminSnapshot>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 320, child: MgLoadingView());
              }
              if (snapshot.hasError || snapshot.data == null) {
                return _AdminError(
                  error: snapshot.error is AppException
                      ? snapshot.error as AppException
                      : null,
                  onRetry: () => setState(
                    () => _future = context.deps.adminRepository.loadSnapshot(),
                  ),
                );
              }
              final data = snapshot.data!;
              final isWide = MediaQuery.sizeOf(context).width >= 900;
              final metrics = <Widget>[
                MgStatTile(
                  label: l10n.adminMetricUsers,
                  value: '${data.metrics.users}',
                  icon: Icons.people_outline,
                ),
                MgStatTile(
                  label: l10n.adminMetricPendingProperties,
                  value: '${data.metrics.pendingProperties}',
                  icon: Icons.home_work_outlined,
                ),
                MgStatTile(
                  label: l10n.adminMetricPendingVerifications,
                  value: '${data.metrics.pendingVerifications}',
                  icon: Icons.verified_outlined,
                ),
                MgStatTile(
                  label: l10n.adminMetricOpenReports,
                  value: '${data.metrics.openReports}',
                  icon: Icons.flag_outlined,
                ),
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: metrics
                        .map(
                          (metric) => SizedBox(
                            width: isWide
                                ? (MediaQuery.sizeOf(context).width -
                                          260 -
                                          48 -
                                          3 * 12) /
                                      4
                                : (MediaQuery.sizeOf(context).width -
                                          AppSpacing.lg * 2 -
                                          12) /
                                      2,
                            child: metric,
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  MgSectionHeader(
                    title: l10n.adminSidebarProperties,
                    actionLabel: l10n.actionViewAll,
                    onAction: () => context.go(AppRoutes.adminProperties),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (data.pendingProperties.isEmpty)
                    Text(
                      l10n.adminPropertiesEmpty,
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    ...data.pendingProperties
                        .take(3)
                        .map(
                          (map) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _PropertyRow(
                              property: Property.fromMap(
                                (map['id'] ?? '').toString(),
                                map,
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: AppSpacing.xl),
                  MgSectionHeader(
                    title: l10n.adminSidebarAuditLogs,
                    actionLabel: l10n.actionViewAll,
                    onAction: () => context.go(AppRoutes.adminAuditLogs),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (data.auditLogs.isEmpty)
                    Text(
                      l10n.adminAuditLogsEmpty,
                      style: theme.textTheme.bodySmall,
                    )
                  else
                    ...data.auditLogs
                        .take(4)
                        .map(
                          (log) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _AuditRow(log: log),
                          ),
                        ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  Future<List<UserSummary>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= context.deps.adminRepository.listUsers();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DashboardScaffold(
      title: l10n.adminUsersTitle,
      subtitle: l10n.adminDashboardSubtitle,
      currentPath: AppRoutes.adminUsers,
      navigation: DashboardNavigation.admin(l10n),
      child: FutureBuilder<List<UserSummary>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const MgLoadingView();
          }
          if (snapshot.hasError) {
            return _AdminError(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: () => setState(
                () => _future = context.deps.adminRepository.listUsers(),
              ),
            );
          }
          final users = snapshot.data ?? const <UserSummary>[];
          if (users.isEmpty) {
            return MgEmptyView(
              title: l10n.adminUsersTitle,
              body: l10n.adminUsersEmpty,
            );
          }
          return Column(
            children: users
                .map(
                  (user) => Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      leading: MgAvatar(name: user.name),
                      title: Text(user.name),
                      subtitle: Text(user.email),
                    ),
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }
}

class AdminPropertiesScreen extends StatefulWidget {
  const AdminPropertiesScreen({super.key});

  @override
  State<AdminPropertiesScreen> createState() => _AdminPropertiesScreenState();
}

class _AdminPropertiesScreenState extends State<AdminPropertiesScreen> {
  Future<AdminSnapshot>? _future;
  String? _busyId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load();
  }

  Future<AdminSnapshot> _load() => context.deps.adminRepository.loadSnapshot();

  void _reload() {
    if (mounted) setState(() => _future = _load());
  }

  Future<void> _approve(Property property) async {
    if (_busyId != null) return;
    final l10n = context.l10n;
    final confirmed = await showMgConfirmationDialog(
      context,
      title: l10n.adminApprove,
      body: property.title.isEmpty ? property.id : property.title,
      confirmLabel: l10n.adminApprove,
    );
    if (!confirmed || !mounted) return;
    await _run(
      property.id,
      approve: true,
      successMessage: l10n.adminPropertyApproved,
    );
  }

  Future<void> _reject(Property property) async {
    if (_busyId != null) return;
    final l10n = context.l10n;
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: l10n.adminRejectTitle,
        label: l10n.adminRejectReasonLabel,
        hint: l10n.adminRejectReasonHint,
        errorText: l10n.adminRejectReasonRequired,
      ),
    );
    if (reason == null || !mounted) return;
    await _run(
      property.id,
      approve: false,
      reason: reason,
      successMessage: l10n.adminPropertyRejected,
    );
  }

  Future<void> _run(
    String propertyId, {
    required bool approve,
    String? reason,
    required String successMessage,
  }) async {
    final l10n = context.l10n;
    setState(() => _busyId = propertyId);
    try {
      await context.deps.adminRepository.moderateProperty(
        propertyId: propertyId,
        approve: approve,
        reason: reason,
      );
      if (!mounted) return;
      showSuccessSnackBar(context, successMessage);
      _reload();
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DashboardScaffold(
      title: l10n.adminPropertiesTitle,
      subtitle: l10n.adminDashboardSubtitle,
      currentPath: AppRoutes.adminProperties,
      navigation: DashboardNavigation.admin(l10n),
      child: FutureBuilder<AdminSnapshot>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const MgLoadingView();
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _AdminError(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: _reload,
            );
          }
          final pending = snapshot.data!.pendingProperties;
          if (pending.isEmpty) {
            return MgEmptyView(
              title: l10n.adminPropertiesTitle,
              body: l10n.adminPropertiesEmpty,
              icon: Icons.home_work_outlined,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ...pending.map((map) {
                final property = Property.fromMap(
                  (map['id'] ?? '').toString(),
                  map,
                );
                final busy = _busyId == property.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _PropertyRow(property: property),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          MgButton(
                            label: l10n.adminApprove,
                            icon: Icons.check_circle_outline,
                            size: MgButtonSize.compact,
                            isLoading: busy,
                            onPressed: _busyId == null
                                ? () => _approve(property)
                                : null,
                          ),
                          MgButton(
                            label: l10n.adminReject,
                            icon: Icons.block_outlined,
                            variant: MgButtonVariant.secondary,
                            size: MgButtonSize.compact,
                            onPressed: _busyId == null
                                ? () => _reject(property)
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.adminModerationNotice,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class AdminVerificationsScreen extends StatefulWidget {
  const AdminVerificationsScreen({super.key});

  @override
  State<AdminVerificationsScreen> createState() =>
      _AdminVerificationsScreenState();
}

class _AdminVerificationsScreenState extends State<AdminVerificationsScreen> {
  Future<AdminSnapshot>? _future;
  String? _busyUid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load();
  }

  Future<AdminSnapshot> _load() => context.deps.adminRepository.loadSnapshot();

  void _reload() {
    if (mounted) setState(() => _future = _load());
  }

  Future<void> _approve(OwnerVerification verification) async {
    if (_busyUid != null) return;
    final l10n = context.l10n;
    final confirmed = await showMgConfirmationDialog(
      context,
      title: l10n.adminApprove,
      body: verification.uid,
      confirmLabel: l10n.adminApprove,
    );
    if (!confirmed || !mounted) return;
    await _review(
      verification.uid,
      approve: true,
      successMessage: l10n.adminVerificationApproved,
    );
  }

  Future<void> _reject(OwnerVerification verification) async {
    if (_busyUid != null) return;
    final l10n = context.l10n;
    final notes = await showDialog<String>(
      context: context,
      builder: (_) => _ReasonDialog(
        title: l10n.adminRejectTitle,
        label: l10n.adminRejectReasonLabel,
        hint: l10n.adminRejectReasonHint,
        errorText: l10n.adminRejectReasonRequired,
      ),
    );
    if (notes == null || !mounted) return;
    await _review(
      verification.uid,
      approve: false,
      notes: notes,
      successMessage: l10n.adminVerificationRejected,
    );
  }

  Future<void> _review(
    String uid, {
    required bool approve,
    String? notes,
    required String successMessage,
  }) async {
    final l10n = context.l10n;
    setState(() => _busyUid = uid);
    try {
      await context.deps.verificationRepository.review(
        uid: uid,
        approve: approve,
        notes: notes,
      );
      if (!mounted) return;
      showSuccessSnackBar(context, successMessage);
      _reload();
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busyUid = null);
    }
  }

  Future<void> _openDocument(String path) async {
    final l10n = context.l10n;
    try {
      final url = await context.deps.mediaStorage.getDownloadUrl(path);
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        showErrorSnackBar(context, l10n.adminDocumentOpenFailed);
      }
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } catch (_) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.adminDocumentOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DashboardScaffold(
      title: l10n.adminVerificationsTitle,
      subtitle: l10n.adminDashboardSubtitle,
      currentPath: AppRoutes.adminVerifications,
      navigation: DashboardNavigation.admin(l10n),
      child: FutureBuilder<AdminSnapshot>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const MgLoadingView();
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _AdminError(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: _reload,
            );
          }
          final verifications = snapshot.data!.pendingVerifications;
          if (verifications.isEmpty) {
            return MgEmptyView(
              title: l10n.adminVerificationsTitle,
              body: l10n.adminVerificationsEmpty,
              icon: Icons.verified_outlined,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ...verifications.map((verification) {
                final busy = _busyUid == verification.uid;
                return Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Icon(Icons.verified_user_outlined),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                verification.uid,
                                style: theme.textTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            MgBadge(
                              label: verification.status.label(l10n),
                              tone: MgBadgeTone.warning,
                            ),
                          ],
                        ),
                        if (verification.submittedAt != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${l10n.adminVerificationSubmittedAt}: '
                            '${Formatters.dateTime(verification.submittedAt!)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.adminVerificationDocumentsTitle,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (verification.documentPaths.isEmpty)
                          Text(
                            l10n.adminVerificationNoDocuments,
                            style: theme.textTheme.bodySmall,
                          )
                        else
                          ...verification.documentPaths.map(
                            (path) => Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.description_outlined,
                                  size: 18,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    path.split('/').last,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => _openDocument(path),
                                  child: Text(l10n.adminViewDocument),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: <Widget>[
                            MgButton(
                              label: l10n.adminApprove,
                              icon: Icons.check_circle_outline,
                              size: MgButtonSize.compact,
                              isLoading: busy,
                              onPressed: _busyUid == null
                                  ? () => _approve(verification)
                                  : null,
                            ),
                            MgButton(
                              label: l10n.adminReject,
                              icon: Icons.block_outlined,
                              variant: MgButtonVariant.secondary,
                              size: MgButtonSize.compact,
                              onPressed: _busyUid == null
                                  ? () => _reject(verification)
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.adminModerationNotice,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  Future<AdminSnapshot>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= context.deps.adminRepository.loadSnapshot();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DashboardScaffold(
      title: l10n.adminReportsTitle,
      subtitle: l10n.adminDashboardSubtitle,
      currentPath: AppRoutes.adminReports,
      navigation: DashboardNavigation.admin(l10n),
      child: FutureBuilder<AdminSnapshot>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const MgLoadingView();
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _AdminError(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: () => setState(
                () => _future = context.deps.adminRepository.loadSnapshot(),
              ),
            );
          }
          final reports = snapshot.data!.openReports;
          if (reports.isEmpty) {
            return MgEmptyView(
              title: l10n.adminReportsTitle,
              body: l10n.adminReportsEmpty,
              icon: Icons.flag_outlined,
            );
          }
          return Column(
            children: reports
                .map(
                  (report) => Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(report.reason),
                      subtitle: Text(report.details ?? report.propertyId),
                    ),
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }
}

class AdminAuditLogsScreen extends StatefulWidget {
  const AdminAuditLogsScreen({super.key});

  @override
  State<AdminAuditLogsScreen> createState() => _AdminAuditLogsScreenState();
}

class _AdminAuditLogsScreenState extends State<AdminAuditLogsScreen> {
  Future<AdminSnapshot>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= context.deps.adminRepository.loadSnapshot();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DashboardScaffold(
      title: l10n.adminAuditLogsTitle,
      subtitle: l10n.adminDashboardSubtitle,
      currentPath: AppRoutes.adminAuditLogs,
      navigation: DashboardNavigation.admin(l10n),
      child: FutureBuilder<AdminSnapshot>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const MgLoadingView();
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _AdminError(
              error: snapshot.error is AppException
                  ? snapshot.error as AppException
                  : null,
              onRetry: () => setState(
                () => _future = context.deps.adminRepository.loadSnapshot(),
              ),
            );
          }
          final logs = snapshot.data!.auditLogs;
          if (logs.isEmpty) {
            return MgEmptyView(
              title: l10n.adminAuditLogsTitle,
              body: l10n.adminAuditLogsEmpty,
              icon: Icons.history,
            );
          }
          return Column(
            children: logs
                .map(
                  (log) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _AuditRow(log: log),
                  ),
                )
                .toList(growable: false),
          );
        },
      ),
    );
  }
}

class AdminBroadcastScreen extends StatefulWidget {
  const AdminBroadcastScreen({super.key});

  @override
  State<AdminBroadcastScreen> createState() => _AdminBroadcastScreenState();
}

class _AdminBroadcastScreenState extends State<AdminBroadcastScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String? _titleError;
  String? _bodyError;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final l10n = context.l10n;
    final title = _title.text.trim();
    final body = _body.text.trim();
    final titleError = (title.length < 3 || title.length > 100)
        ? l10n.adminBroadcastTitleHint
        : null;
    final bodyError = (body.length < 3 || body.length > 500)
        ? l10n.adminBroadcastBodyHint
        : null;
    setState(() {
      _titleError = titleError;
      _bodyError = bodyError;
    });
    if (titleError != null || bodyError != null) return;

    final confirmed = await showMgConfirmationDialog(
      context,
      title: l10n.adminBroadcastConfirmTitle,
      body: l10n.adminBroadcastConfirmBody,
      confirmLabel: l10n.adminBroadcastSend,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    try {
      final result = await context.deps.adminRepository.broadcastNotification(
        title: title,
        body: body,
      );
      if (!mounted) return;
      _title.clear();
      _body.clear();
      showSuccessSnackBar(
        context,
        l10n.adminBroadcastSent(result.recipients, result.delivered),
      );
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return DashboardScaffold(
      title: l10n.adminNotificationsTitle,
      subtitle: l10n.adminBroadcastSubtitle,
      currentPath: AppRoutes.adminNotifications,
      navigation: DashboardNavigation.admin(l10n),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MgTextField(
              controller: _title,
              label: l10n.adminBroadcastTitleLabel,
              hint: l10n.adminBroadcastTitleHint,
              maxLength: 100,
              errorText: _titleError,
              enabled: !_busy,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: AppSpacing.lg),
            MgTextField(
              controller: _body,
              label: l10n.adminBroadcastBodyLabel,
              hint: l10n.adminBroadcastBodyHint,
              maxLength: 500,
              maxLines: 5,
              minLines: 3,
              errorText: _bodyError,
              enabled: !_busy,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: MgButton(
                label: l10n.adminBroadcastSend,
                icon: Icons.campaign_outlined,
                isLoading: _busy,
                onPressed: _busy ? null : _send,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.adminModerationNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminPlaceholderScreen extends StatelessWidget {
  const AdminPlaceholderScreen({super.key, required this.isNotifications});

  final bool isNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DashboardScaffold(
      title: isNotifications
          ? l10n.adminNotificationsTitle
          : l10n.adminSettingsTitle,
      subtitle: l10n.adminDashboardSubtitle,
      currentPath: isNotifications
          ? AppRoutes.adminNotifications
          : AppRoutes.adminSettings,
      navigation: DashboardNavigation.admin(l10n),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          MgComingSoonPanel(
            title: isNotifications
                ? l10n.adminNotificationsTitle
                : l10n.adminSettingsTitle,
            body: isNotifications
                ? l10n.adminNotificationsBody
                : l10n.adminSettingsBody,
            icon: isNotifications ? Icons.campaign_outlined : Icons.tune,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.phase2ComingSoon,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.label,
    required this.hint,
    required this.errorText,
  });

  final String title;
  final String label;
  final String hint;
  final String errorText;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.length < 3 || value.length > 500) {
      setState(() => _error = widget.errorText);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: MgTextField(
          controller: _controller,
          label: widget.label,
          hint: widget.hint,
          errorText: _error,
          maxLength: 500,
          maxLines: 4,
          minLines: 3,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.adminReject)),
      ],
    );
  }
}

class _PropertyRow extends StatelessWidget {
  const _PropertyRow({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(
              Icons.home_work_outlined,
              size: 20,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  property.title.isEmpty ? property.id : property.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  property.displayLocation,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            Formatters.inr(property.monthlyRent),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          MgBadge(label: property.status.value, tone: MgBadgeTone.warning),
        ],
      ),
    );
  }
}

class _AuditRow extends StatelessWidget {
  const _AuditRow({required this.log});

  final AdminAuditLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.history, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(log.action, style: theme.textTheme.titleSmall),
                if (log.summary != null)
                  Text(
                    log.summary!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (log.createdAt != null)
            Text(
              Formatters.dateTime(log.createdAt!),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _AdminError extends StatelessWidget {
  const _AdminError({this.error, this.onRetry});

  final AppException? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (error?.code == AppErrorCode.adminClaimRequired ||
        error?.code == AppErrorCode.permissionDenied) {
      return Column(
        children: <Widget>[
          Icon(Icons.lock_outline, size: 40, color: theme.colorScheme.error),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.adminAccessDeniedTitle,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.adminClaimMissingBody,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return Column(
      children: <Widget>[
        MgErrorView(error: error, onRetry: onRetry, compact: true),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.adminMetricsUnavailable,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
