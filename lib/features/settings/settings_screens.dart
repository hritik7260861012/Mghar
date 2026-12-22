import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/datasources/user_data_source.dart';
import '../../data/models/user_role.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_feedback.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busyNotifications = false;
  bool _busyDelete = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = context.deps.settings;
    final auth = context.deps.auth;
    final role = auth.role ?? UserRole.renter;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return DashboardScaffold(
          title: l10n.settingsTitle,
          subtitle: l10n.dashboardSettings,
          currentPath: AppRoutes.settings,
          navigation: DashboardNavigation.forRole(l10n, role),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Section(
                title: l10n.settingsAppearance,
                child: RadioGroup<ThemeMode>(
                  groupValue: settings.themeMode,
                  onChanged: (value) {
                    if (value != null) settings.setThemeMode(value);
                  },
                  child: Column(
                    children: <Widget>[
                      RadioListTile<ThemeMode>(
                        value: ThemeMode.system,
                        title: Text(l10n.settingsThemeSystem),
                        secondary: const Icon(Icons.brightness_auto_outlined),
                      ),
                      RadioListTile<ThemeMode>(
                        value: ThemeMode.light,
                        title: Text(l10n.settingsThemeLight),
                        secondary: const Icon(Icons.light_mode_outlined),
                      ),
                      RadioListTile<ThemeMode>(
                        value: ThemeMode.dark,
                        title: Text(l10n.settingsThemeDark),
                        secondary: const Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Section(
                title: l10n.settingsLanguage,
                child: ListTile(
                  leading: const Icon(Icons.translate),
                  title: Text(settings.language.nativeName),
                  subtitle: Text(l10n.settingsLanguage),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.language),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Section(
                title: l10n.settingsNotifications,
                child: SwitchListTile(
                  value: settings.notificationsEnabled,
                  onChanged: _busyNotifications ? null : _toggleNotifications,
                  title: Text(l10n.settingsNotifications),
                  subtitle: Text(l10n.settingsNotificationsDescription),
                  secondary: const Icon(Icons.notifications_none),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Section(
                title: l10n.settingsAccount,
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(l10n.dashboardMyProfile),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.profile),
                    ),
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: Text(l10n.profileEditTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.profileEdit),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: Text(l10n.navLogout),
                      onTap: () => _logout(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      enabled: !_busyDelete,
                      leading: Icon(
                        Icons.delete_forever_outlined,
                        color: theme.colorScheme.error,
                      ),
                      title: Text(
                        l10n.settingsDeleteAccount,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                      subtitle: Text(l10n.settingsDeleteAccountDescription),
                      trailing: _busyDelete
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : null,
                      onTap: () => _deleteAccount(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Section(
                title: l10n.settingsLegal,
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(l10n.privacyTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.privacy),
                    ),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(l10n.termsTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.terms),
                    ),
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: Text(l10n.navHelpSupport),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(AppRoutes.help),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  '${l10n.settingsVersion}: 1.0.0 (Phase 2)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleNotifications(bool enabled) async {
    final l10n = context.l10n;
    final deps = context.deps;
    final settings = deps.settings;
    final messaging = deps.messaging;
    final userRepository = deps.userRepository;
    final uid = deps.auth.session?.user.uid;
    final platform = devicePlatformName();
    setState(() => _busyNotifications = true);
    try {
      if (!enabled) {
        await settings.setNotificationsEnabled(false);
        if (uid != null) {
          final token = await messaging.getToken();
          if (token != null) {
            await userRepository.removeDeviceToken(uid: uid, token: token);
          }
          await messaging.deleteToken();
        }
        return;
      }
      final granted = await messaging.requestPermission();
      if (!granted) {
        if (!mounted) return;
        showErrorSnackBar(context, l10n.settingsNotificationPermissionDenied);
        return;
      }
      await settings.setNotificationsEnabled(true);
      if (uid != null) {
        final token = await messaging.getToken();
        if (token != null) {
          await userRepository.saveDeviceToken(
            uid: uid,
            token: token,
            platform: platform,
          );
        }
      }
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.settingsNotificationPermissionGranted);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busyNotifications = false);
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    if (_busyDelete) return;
    final l10n = context.l10n;
    final auth = context.deps.auth;
    final confirmed = await showMgConfirmationDialog(
      context,
      title: l10n.settingsDeleteAccountConfirmTitle,
      body: l10n.settingsDeleteAccountConfirmBody,
      confirmLabel: l10n.settingsDeleteAccountConfirmLabel,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    setState(() => _busyDelete = true);
    try {
      await auth.deleteAccount();
      if (context.mounted) context.go(AppRoutes.home);
    } on AppException catch (error) {
      if (!context.mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busyDelete = false);
    }
  }

  Future<void> _logout(BuildContext context) async {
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

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.deps.settings;
    final auth = context.deps.auth;
    final role = auth.role ?? UserRole.renter;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => DashboardScaffold(
        title: l10n.navLanguage,
        subtitle: l10n.settingsLanguage,
        currentPath: AppRoutes.language,
        navigation: DashboardNavigation.forRole(l10n, role),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.settingsLanguageUpdated),
            const SizedBox(height: AppSpacing.lg),
            RadioGroup<AppLanguage>(
              groupValue: settings.language,
              onChanged: (value) async {
                if (value == null) return;
                await settings.setLanguage(value);
                if (!context.mounted) return;
                showSuccessSnackBar(context, l10n.settingsLanguageUpdated);
              },
              child: Column(
                children: AppLanguage.values
                    .map(
                      (language) => Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: RadioListTile<AppLanguage>(
                          value: language,
                          title: Text(language.nativeName),
                          subtitle: Text(language.englishName),
                          secondary: Icon(
                            language == settings.language
                                ? Icons.check_circle
                                : Icons.translate,
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            MgButton(
              label: l10n.actionBack,
              icon: Icons.arrow_back,
              variant: MgButtonVariant.secondary,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
