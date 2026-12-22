import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/validation_message.dart';
import '../../data/models/app_user.dart';
import '../../data/models/user_role.dart';
import '../../shared/layout/dashboard_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_dropdown.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_state_views.dart';
import '../../shared/widgets/mg_text_field.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  AppLanguage? _language;
  bool _busy = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final user = context.deps.auth.session?.user;
    _name.text = user?.fullName ?? '';
    _email.text = user?.email ?? '';
    _language = user?.preferredLanguage ?? context.deps.settings.language;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.deps.auth;
    final user = auth.session?.user;
    final role = auth.role ?? UserRole.renter;

    return DashboardScaffold(
      title: l10n.profileEditTitle,
      subtitle: l10n.profileAccountInformation,
      currentPath: AppRoutes.profileEdit,
      navigation: DashboardNavigation.forRole(l10n, role),
      child: user == null
          ? MgEmptyView(
              title: l10n.signInRequired,
              body: l10n.signInRequiredBody,
              actionLabel: l10n.goToLogin,
              onAction: () => context.go(AppRoutes.login),
            )
          : Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  MgTextField(
                    controller: _name,
                    label: l10n.fullNameLabel,
                    hint: l10n.fullNameHint,
                    prefixIcon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) =>
                        validationMessage(context, Validators.fullName(value)),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  MgTextField(
                    controller: _email,
                    label: l10n.emailLabel,
                    prefixIcon: Icons.mail_outline,
                    readOnly: true,
                    helperText: l10n.profileEmailManaged,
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
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Text(
                      l10n.accountRoleFixedNotice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: <Widget>[
                      MgButton(
                        label: l10n.actionCancel,
                        variant: MgButtonVariant.ghost,
                        onPressed: () => context.pop(),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      MgButton(
                        label: l10n.actionSave,
                        icon: Icons.save_outlined,
                        isLoading: _busy,
                        onPressed: () => _save(user),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _save(AppUser user) async {
    if (_busy) return;
    final l10n = context.l10n;
    final userRepository = context.deps.userRepository;
    final auth = context.deps.auth;
    final settings = context.deps.settings;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await userRepository.updateProfile(
        currentUser: user,
        fullName: _name.text,
        preferredLanguage: _language ?? AppLanguage.english,
      );
      await auth.updateDisplayName(_name.text);
      await settings.setLanguage(_language ?? AppLanguage.english);
      auth.refreshSession();
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.profileUpdatedSuccess);
      context.pop();
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
