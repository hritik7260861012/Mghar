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
import '../../data/models/auth_models.dart';
import '../../data/models/user_role.dart';
import '../../shared/layout/auth_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.redirectTo});

  final String? redirectTo;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  bool _emailMode = true;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.deps.auth;
    return AuthScaffold(
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(l10n.noAccountPrompt),
              TextButton(
                onPressed: () => context.push(AppRoutes.register),
                child: Text(l10n.createAccount),
              ),
            ],
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (!auth.isAvailable)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(
                l10n.firebaseNotConfiguredHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          SegmentedButton<bool>(
            segments: <ButtonSegment<bool>>[
              ButtonSegment<bool>(
                value: true,
                label: Text(l10n.loginWithEmailTab),
                icon: const Icon(Icons.mail_outline, size: 16),
              ),
              ButtonSegment<bool>(
                value: false,
                label: Text(l10n.loginWithPhoneTab),
                icon: const Icon(Icons.sms_outlined, size: 16),
              ),
            ],
            selected: <bool>{_emailMode},
            onSelectionChanged: (selection) =>
                setState(() => _emailMode = selection.first),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_emailMode) _emailForm(context) else _phoneForm(context),
        ],
      ),
    );
  }

  Widget _emailForm(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          MgTextField(
            controller: _email,
            label: l10n.emailLabel,
            hint: l10n.emailHint,
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.username],
            validator: (value) =>
                validationMessage(context, Validators.email(value)),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgPasswordField(
            controller: _password,
            label: l10n.passwordLabel,
            hint: l10n.passwordHint,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            validator: (value) =>
                value == null || value.isEmpty ? l10n.fieldRequired : null,
            onFieldSubmitted: (_) => _signIn(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.push(AppRoutes.forgotPassword),
              child: Text(l10n.forgotPassword),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgButton(
            label: l10n.loginButton,
            icon: Icons.login,
            expand: true,
            isLoading: _busy,
            onPressed: _signIn,
          ),
        ],
      ),
    );
  }

  Widget _phoneForm(BuildContext context) {
    final l10n = context.l10n;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          MgTextField(
            controller: _phone,
            label: l10n.mobileLabel,
            hint: l10n.mobileHint,
            prefixIcon: Icons.phone_iphone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            validator: (value) =>
                validationMessage(context, Validators.indianMobile(value)),
            onFieldSubmitted: (_) => _startPhoneLogin(),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgButton(
            label: l10n.loginWithOtpButton,
            icon: Icons.sms_outlined,
            expand: true,
            isLoading: _busy,
            onPressed: _startPhoneLogin,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.otpAutoVerificationHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signIn() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final session = await context.deps.auth.signInWithEmail(
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      _navigateAfterLogin(session.user.role);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startPhoneLogin() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final challenge = await context.deps.auth.startPhoneOtp(
        phoneNumber: _phone.text,
        purpose: PhoneOtpPurpose.signIn,
      );
      if (!mounted) return;
      context.push(AppRoutes.otp, extra: challenge);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _navigateAfterLogin(UserRole role) {
    final from = widget.redirectTo;
    if (from != null &&
        from.isNotEmpty &&
        RouteGuard.canAccess(location: from, role: role)) {
      context.go(from);
      return;
    }
    context.go(AppRoutes.homeForRole(role));
  }
}
