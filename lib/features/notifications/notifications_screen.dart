import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/app_notification.dart';
import '../../data/models/user_role.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_state_views.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _markingAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final uid = auth.session?.user.uid;
    final role = auth.role ?? UserRole.renter;

    return DashboardScaffold(
      title: l10n.notificationsTitle,
      subtitle: l10n.dashboardNotifications,
      currentPath: AppRoutes.notifications,
      navigation: DashboardNavigation.forRole(l10n, role),
      actions: <Widget>[
        if (uid != null)
          OutlinedButton.icon(
            onPressed: _markingAll ? null : () => _markAllRead(uid),
            icon: const Icon(Icons.done_all, size: 18),
            label: Text(l10n.notificationMarkRead),
          ),
      ],
      child: uid == null
          ? MgEmptyView(
              title: l10n.signInRequired,
              body: l10n.signInRequiredBody,
              actionLabel: l10n.goToLogin,
              onAction: () => context.go(AppRoutes.login),
            )
          : StreamBuilder<List<AppNotification>>(
              stream: context.deps.notificationRepository.watchForUser(uid),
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
                final notifications =
                    snapshot.data ?? const <AppNotification>[];
                if (notifications.isEmpty) {
                  return MgEmptyView(
                    title: l10n.noNotificationsTitle,
                    body: l10n.noNotificationsBody,
                    icon: Icons.notifications_none,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: notifications
                      .map(
                        (notification) => _NotificationCard(
                          notification: notification,
                          onTap: () => _markRead(uid, notification),
                        ),
                      )
                      .toList(growable: false),
                );
              },
            ),
    );
  }

  Future<void> _markRead(String uid, AppNotification notification) async {
    if (notification.isRead) return;
    try {
      await context.deps.notificationRepository.markRead(
        uid: uid,
        id: notification.id,
      );
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    }
  }

  Future<void> _markAllRead(String uid) async {
    setState(() => _markingAll = true);
    try {
      await context.deps.notificationRepository.markAllRead(uid);
      if (!mounted) return;
      showSuccessSnackBar(context, context.l10n.notificationsAllRead);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unread = !notification.isRead;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: unread
            ? theme.colorScheme.primary.withValues(alpha: 0.05)
            : theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(
            color: unread
                ? theme.colorScheme.primary.withValues(alpha: 0.3)
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  switch (notification.type) {
                    NotificationType.account => Icons.person_outline,
                    NotificationType.property => Icons.home_work_outlined,
                    NotificationType.booking => Icons.event_note_outlined,
                    NotificationType.verification =>
                      Icons.verified_user_outlined,
                    NotificationType.support => Icons.support_agent_outlined,
                    NotificationType.system => Icons.notifications_none,
                  },
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              notification.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: unread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (unread)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        notification.body,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (notification.createdAt != null) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          Formatters.dateTime(notification.createdAt!),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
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
