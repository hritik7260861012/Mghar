import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/navigation/route_guard.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/validation_message.dart';
import '../../shared/layout/auth_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_text_field.dart';

/// Completes the password-reset flow after Supabase exchanges the emailed
/// recovery link for a short-lived session.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    return AuthScaffold(
      title: l10n.resetPasswordTitle,
      subtitle: l10n.resetPasswordSubtitle,
      child: ListenableBuilder(
        listenable: auth,
        builder: (context, _) {
          if (auth.status == AuthGateStatus.initializing) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (auth.status != AuthGateStatus.signedIn) {
            return const _InvalidLink();
          }
          return _buildForm(context);
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          MgPasswordField(
            controller: _password,
            label: l10n.passwordLabel,
            hint: l10n.passwordHint,
            textInputAction: TextInputAction.next,
            helperText: l10n.passwordStrengthHint,
            autofillHints: const <String>[AutofillHints.newPassword],
            validator: (value) =>
                validationMessage(context, Validators.password(value)),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgPasswordField(
            controller: _confirm,
            label: l10n.confirmPasswordLabel,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.newPassword],
            validator: (value) => validationMessage(
              context,
              Validators.confirmPassword(value, _password.text),
            ),
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgButton(
            label: l10n.resetPasswordAction,
            icon: Icons.lock_reset,
            expand: true,
            isLoading: _busy,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          if (!context.deps.auth.isAvailable)
            Text(
              l10n.firebaseNotConfiguredHint,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final l10n = context.l10n;
    final auth = context.deps.auth;
    setState(() => _busy = true);
    try {
      await auth.updatePassword(_password.text);
      try {
        await auth.signOut();
      } catch (_) {
        // The password change succeeded; the local controller already cleared
        // the session even if the remote sign-out request failed.
      }
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.resetPasswordSuccess);
      context.go(AppRoutes.login);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _InvalidLink extends StatelessWidget {
  const _InvalidLink();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.resetLinkInvalidTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.resetLinkInvalidBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        MgButton(
          label: l10n.requestNewResetLink,
          icon: Icons.send_outlined,
          expand: true,
          onPressed: () => context.go(AppRoutes.forgotPassword),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: Text(l10n.backToLogin),
        ),
      ],
    );
  }
}
