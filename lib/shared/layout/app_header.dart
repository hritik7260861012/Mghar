import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/user_role.dart';
import '../widgets/mg_button.dart';
import '../widgets/mg_cards.dart';
import '../widgets/mg_feedback.dart';

/// Language switcher that persists the choice through AppSettingsController.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final settings = context.deps.settings;
    final l10n = context.l10n;
    return PopupMenuButton<AppLanguage>(
      tooltip: l10n.navLanguage,
      initialValue: settings.language,
      onSelected: settings.setLanguage,
      itemBuilder: (context) => AppLanguage.values
          .map(
            (language) => PopupMenuItem<AppLanguage>(
              value: language,
              child: Row(
                children: <Widget>[
                  if (settings.language == language)
                    Icon(
                      Icons.check,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  else
                    const SizedBox(width: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Text(language.nativeName),
                ],
              ),
            ),
          )
          .toList(growable: false),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.translate, size: 18),
            if (!compact) ...<Widget>[
              const SizedBox(width: 6),
              Text(settings.language.nativeName),
            ],
          ],
        ),
      ),
    );
  }
}

/// Theme switcher between light, dark and system.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final settings = context.deps.settings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return IconButton(
      tooltip: isDark ? l10n.settingsThemeLight : l10n.settingsThemeDark,
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () =>
          settings.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
    );
  }
}

class AuthMenuButton extends StatelessWidget {
  const AuthMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        if (!auth.isSignedIn) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              MgButton(
                label: l10n.navLogin,
                variant: MgButtonVariant.ghost,
                size: MgButtonSize.compact,
                onPressed: () => context.push(AppRoutes.login),
              ),
              const SizedBox(width: 4),
              MgButton(
                label: l10n.navRegister,
                size: MgButtonSize.compact,
                onPressed: () => context.push(AppRoutes.register),
              ),
            ],
          );
        }
        final user = auth.session!.user;
        return PopupMenuButton<String>(
          tooltip: user.fullName,
          onSelected: (value) => _handle(context, value),
          itemBuilder: (context) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              enabled: false,
              child: Text(
                user.fullName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: 'dashboard',
              child: Text(l10n.navDashboard),
            ),
            PopupMenuItem<String>(
              value: 'profile',
              child: Text(l10n.navProfile),
            ),
            PopupMenuItem<String>(
              value: 'settings',
              child: Text(l10n.navSettings),
            ),
            PopupMenuDivider(),
            PopupMenuItem<String>(value: 'logout', child: Text(l10n.navLogout)),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                MgAvatar(
                  name: user.fullName,
                  imageUrl: user.profileImageUrl,
                  radius: 16,
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    user.fullName.split(' ').first,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handle(BuildContext context, String value) async {
    final auth = context.deps.auth;
    final l10n = context.l10n;
    switch (value) {
      case 'dashboard':
        context.go(AppRoutes.homeForRole(auth.role ?? UserRole.renter));
      case 'profile':
        context.push(AppRoutes.profile);
      case 'settings':
        context.push(AppRoutes.settings);
      case 'logout':
        final confirmed = await showMgConfirmationDialog(
          context,
          title: l10n.logoutConfirmTitle,
          body: l10n.logoutConfirmBody,
          confirmLabel: l10n.navLogout,
          destructive: true,
        );
        if (!confirmed || !context.mounted) return;
        await auth.signOut();
        if (!context.mounted) return;
        context.go(AppRoutes.home);
        showSuccessSnackBar(context, l10n.signedOutSuccess);
    }
  }
}
