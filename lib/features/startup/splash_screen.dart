import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/mg_logo.dart';

/// Shown only while the auth stream resolves. The router leaves this screen as
/// soon as a session is known.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const MgLogo(size: 64),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.appTagline,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.6),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays the resolved bootstrap state for diagnostics without exposing any
/// credentials. Useful on web when the placeholder configuration is active.
class StartupDiagnosticsScreen extends StatelessWidget {
  const StartupDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bootstrap = context.deps.bootstrap;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const MgLogo(size: 48),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  bootstrap.isFailed
                      ? l10n.firebaseInitFailedTitle
                      : l10n.firebaseNotConfiguredTitle,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  bootstrap.isFailed
                      ? l10n.firebaseNotConfiguredBody
                      : l10n.firebaseNotConfiguredBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.firebaseNotConfiguredHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
