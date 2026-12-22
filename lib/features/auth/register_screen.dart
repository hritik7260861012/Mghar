import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/validation_message.dart';
import '../../data/models/auth_models.dart';
import '../../data/models/user_role.dart';
import '../../shared/layout/auth_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_dropdown.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserRole _role = UserRole.renter;
  AppLanguage _language = AppLanguage.english;
  bool _terms = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _language = context.deps.settings.language;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.deps.auth;

    return AuthScaffold(
      title: l10n.registerTitle,
      subtitle: l10n.registerSubtitle,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(l10n.haveAccountPrompt),
          TextButton(
            onPressed: () => context.push(AppRoutes.login),
            child: Text(l10n.navLogin),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!auth.isAvailable)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Text(
                  l10n.firebaseNotConfiguredHint,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            Text(l10n.userRoleLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: _RoleOption(
                    role: UserRole.renter,
                    selected: _role == UserRole.renter,
                    title: l10n.roleRenter,
                    description: l10n.roleRenterDescription,
                    icon: Icons.person_search_outlined,
                    onTap: () => setState(() => _role = UserRole.renter),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _RoleOption(
                    role: UserRole.owner,
                    selected: _role == UserRole.owner,
                    title: l10n.roleOwner,
                    description: l10n.roleOwnerDescription,
                    icon: Icons.real_estate_agent_outlined,
                    onTap: () => setState(() => _role = UserRole.owner),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            MgTextField(
              controller: _name,
              label: l10n.fullNameLabel,
              hint: l10n.fullNameHint,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              autofillHints: const <String>[AutofillHints.name],
              validator: (value) =>
                  validationMessage(context, Validators.fullName(value)),
            ),
            const SizedBox(height: AppSpacing.lg),
            MgTextField(
              controller: _email,
              label: l10n.emailLabel,
              hint: l10n.emailHint,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              validator: (value) =>
                  validationMessage(context, Validators.email(value)),
            ),
            const SizedBox(height: AppSpacing.lg),
            MgTextField(
              controller: _mobile,
              label: l10n.mobileLabel,
              hint: l10n.mobileHint,
              prefixIcon: Icons.phone_iphone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.telephoneNumber],
              validator: (value) =>
                  validationMessage(context, Validators.indianMobile(value)),
            ),
            const SizedBox(height: AppSpacing.lg),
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
              textInputAction: TextInputAction.next,
              validator: (value) => validationMessage(
                context,
                Validators.confirmPassword(value, _password.text),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            MgDropdown<AppLanguage>(
              label: l10n.preferredLanguageLabel,
              value: _language,
              items: AppLanguage.values
                  .map(
                    (language) => MgDropdownItem<AppLanguage>(
                      value: language,
                      label: language.nativeName,
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) {
                if (value != null) setState(() => _language = value);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            InkWell(
              onTap: () => setState(() => _terms = !_terms),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Checkbox(
                      value: _terms,
                      onChanged: (value) =>
                          setState(() => _terms = value ?? false),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(l10n.termsPrefix),
                            InkWell(
                              onTap: () => context.push(AppRoutes.terms),
                              child: Text(
                                l10n.termsLink,
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                            Text(' ${l10n.andWord} '),
                            InkWell(
                              onTap: () => context.push(AppRoutes.privacy),
                              child: Text(
                                l10n.privacyLink,
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_terms)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Text(
                  l10n.termsNotAccepted,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            MgButton(
              label: l10n.registerButton,
              icon: Icons.person_add_alt_1_outlined,
              expand: true,
              isLoading: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_terms) {
      showErrorSnackBar(context, l10n.termsNotAccepted);
      return;
    }
    setState(() => _busy = true);
    try {
      final session = await context.deps.auth.register(
        RegistrationRequest(
          fullName: _name.text,
          email: _email.text,
          mobile: _mobile.text,
          password: _password.text,
          role: _role,
          preferredLanguage: _language,
          termsAccepted: _terms,
        ),
      );
      if (!mounted) return;
      await context.deps.settings.setLanguage(_language);
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.emailVerificationSent);
      context.go(AppRoutes.homeForRole(session.user.role));
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.role,
    required this.selected,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final UserRole role;
  final bool selected;
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primary.withValues(alpha: 0.08)
          : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    icon,
                    size: 20,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: selected ? theme.colorScheme.primary : null,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
