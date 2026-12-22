import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_scope.dart';
import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/layout/public_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_page_body.dart';
import '../../shared/widgets/mg_text_field.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.deps.auth;
    final faqs = <(String, String)>[
      (l10n.helpFaqOneQuestion, l10n.helpFaqOneAnswer),
      (l10n.helpFaqTwoQuestion, l10n.helpFaqTwoAnswer),
      (l10n.helpFaqThreeQuestion, l10n.helpFaqThreeAnswer),
    ];

    return PublicScaffold(
      currentPath: AppRoutes.help,
      maxWidth: 920,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.helpTitle, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.helpSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.helpFaqTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          ...faqs.map(
            (faq) => Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                title: Text(faq.$1, style: theme.textTheme.titleSmall),
                childrenPadding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    faq.$2,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.helpContactTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.helpContactBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          MgButton(
            label: l10n.helpEmailSupport,
            icon: Icons.mail_outline,
            variant: MgButtonVariant.secondary,
            onPressed: _emailSupport,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(l10n.helpFormTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (!auth.isSignedIn)
            MgComingSoonPanel(
              title: l10n.supportLoginRequired,
              body: l10n.signInRequiredBody,
              icon: Icons.lock_outline,
            )
          else if (_sent)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.supportSuccessTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.supportSuccessBody),
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed: () => setState(() => _sent = false),
                    child: Text(l10n.actionSend),
                  ),
                ],
              ),
            )
          else
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  MgTextField(
                    controller: _subject,
                    label: l10n.supportSubjectLabel,
                    hint: l10n.supportSubjectHint,
                    maxLength: 120,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.length < 4) return l10n.fieldRequired;
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  MgTextField(
                    controller: _message,
                    label: l10n.supportMessageLabel,
                    hint: l10n.supportMessageHint,
                    maxLines: 5,
                    minLines: 4,
                    maxLength: 2000,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.length < 10) return l10n.fieldRequired;
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: MgButton(
                      label: l10n.supportSendButton,
                      icon: Icons.send_outlined,
                      isLoading: _busy,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Future<void> _emailSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      queryParameters: <String, String>{'subject': 'MGARH support'},
    );
    final opened = await launchUrl(uri);
    if (!mounted) return;
    if (!opened) {
      showErrorSnackBar(context, context.l10n.somethingWentWrong);
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = context.l10n;
    final uid = context.deps.auth.session?.user.uid;
    if (uid == null) {
      showErrorSnackBar(context, l10n.supportLoginRequired);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await context.deps.supportRepository.submit(
        uid: uid,
        subject: _subject.text,
        message: _message.text,
      );
      if (!mounted) return;
      setState(() => _sent = true);
      _subject.clear();
      _message.clear();
      showSuccessSnackBar(context, l10n.supportSuccessTitle);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
