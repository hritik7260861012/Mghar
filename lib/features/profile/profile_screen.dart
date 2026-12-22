import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/user_role.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_cards.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_page_body.dart';
import '../../shared/widgets/mg_state_views.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.deps.auth;
    final user = auth.session?.user;

    if (user == null) {
      return DashboardScaffold(
        title: l10n.profileTitle,
        navigation: DashboardNavigation.renter(l10n),
        child: MgEmptyView(
          title: l10n.signInRequired,
          body: l10n.signInRequiredBody,
          actionLabel: l10n.goToLogin,
          onAction: () => context.go(AppRoutes.login),
        ),
      );
    }

    final role = auth.role ?? UserRole.renter;
    final navigation = switch (role) {
      UserRole.admin => DashboardNavigation.admin(l10n),
      UserRole.owner => DashboardNavigation.owner(l10n),
      UserRole.renter => DashboardNavigation.renter(l10n),
    };
    final statusLabel = switch (user.accountStatus) {
      AccountStatus.active => l10n.accountStatusActive,
      AccountStatus.pendingVerification => l10n.accountStatusPending,
      AccountStatus.suspended => l10n.accountStatusSuspended,
      AccountStatus.deactivated => l10n.accountStatusDeactivated,
    };

    return DashboardScaffold(
      title: l10n.profileTitle,
      subtitle: l10n.profileAccountInformation,
      currentPath: AppRoutes.profile,
      navigation: navigation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 640;
                final avatar = Column(
                  children: <Widget>[
                    MgAvatar(
                      name: user.fullName,
                      imageUrl: user.profileImageUrl,
                      radius: 42,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: _busy ? null : _changePhoto,
                      child: Text(l10n.profileChangePhoto),
                    ),
                    if (user.profileImageUrl != null)
                      TextButton(
                        onPressed: _busy ? null : _removePhoto,
                        child: Text(
                          l10n.profileRemovePhoto,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                  ],
                );
                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(user.fullName, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        MgBadge(
                          label: role.label(l10n),
                          tone: MgBadgeTone.brand,
                        ),
                        MgBadge(
                          label: statusLabel,
                          tone: user.accountStatus == AccountStatus.active
                              ? MgBadgeTone.success
                              : MgBadgeTone.warning,
                        ),
                        MgBadge(
                          label: user.emailVerified
                              ? l10n.profileEmailVerified
                              : l10n.profileNotVerified,
                          tone: user.emailVerified
                              ? MgBadgeTone.success
                              : MgBadgeTone.warning,
                          icon: user.emailVerified
                              ? Icons.mark_email_read_outlined
                              : Icons.mark_email_unread_outlined,
                        ),
                        MgBadge(
                          label: user.phoneVerified
                              ? l10n.profilePhoneVerified
                              : l10n.profileNotVerified,
                          tone: user.phoneVerified
                              ? MgBadgeTone.success
                              : MgBadgeTone.warning,
                          icon: Icons.phone_iphone,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _InfoRow(
                      icon: Icons.phone_outlined,
                      label: l10n.mobileLabel,
                      value: user.phone == null
                          ? l10n.notAvailableYet
                          : '+91 ${Formatters.indianMobileDisplay(user.phone!)}',
                    ),
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: l10n.profileMemberSince,
                      value: user.createdAt == null
                          ? l10n.notAvailableYet
                          : Formatters.date(user.createdAt!),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        MgButton(
                          label: l10n.actionEdit,
                          icon: Icons.edit_outlined,
                          size: MgButtonSize.compact,
                          onPressed: () => context.push(AppRoutes.profileEdit),
                        ),
                        if (!user.emailVerified)
                          MgButton(
                            label: l10n.actionSend,
                            icon: Icons.mark_email_unread_outlined,
                            variant: MgButtonVariant.secondary,
                            size: MgButtonSize.compact,
                            onPressed: _verifyEmail,
                          ),
                        if (!user.phoneVerified)
                          MgButton(
                            label: l10n.linkPhoneTitle,
                            icon: Icons.phone_iphone,
                            variant: MgButtonVariant.secondary,
                            size: MgButtonSize.compact,
                            onPressed: () => context.push('/link-phone'),
                          ),
                        MgButton(
                          label: l10n.navSettings,
                          icon: Icons.settings_outlined,
                          variant: MgButtonVariant.ghost,
                          size: MgButtonSize.compact,
                          onPressed: () => context.push(AppRoutes.settings),
                        ),
                      ],
                    ),
                  ],
                );
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      avatar,
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(child: details),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(child: avatar),
                    const SizedBox(height: AppSpacing.lg),
                    details,
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.accountInfoNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          MgComingSoonPanel(
            title: l10n.profileAccountInformation,
            body: l10n.accountRoleFixedNotice,
            icon: Icons.security_outlined,
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Future<void> _changePhoto() async {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final settings = context.deps.settings;
    final userRepository = context.deps.userRepository;
    final mediaStorage = context.deps.mediaStorage;
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      final mime = picked.mimeType ?? 'image/jpeg';
      final user = auth.session?.user;
      if (user == null || !mounted) return;
      setState(() => _busy = true);
      final url = await mediaStorage.uploadProfileImage(
        uid: user.uid,
        bytes: bytes,
        mimeType: mime,
      );
      await userRepository.updateProfile(
        currentUser: user,
        fullName: user.fullName,
        preferredLanguage: settings.language,
        profileImageUrl: url,
      );
      auth.refreshSession();
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.profilePhotoUpdated);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } catch (_) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.unexpectedError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removePhoto() async {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final settings = context.deps.settings;
    final userRepository = context.deps.userRepository;
    final user = auth.session?.user;
    if (user == null) return;
    setState(() => _busy = true);
    try {
      await userRepository.updateProfile(
        currentUser: user,
        fullName: user.fullName,
        preferredLanguage: settings.language,
        clearProfileImage: true,
      );
      auth.refreshSession();
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.profileUpdatedSuccess);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyEmail() async {
    final l10n = context.l10n;
    try {
      await context.deps.auth.sendEmailVerification();
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.emailVerificationSent);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 17, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
