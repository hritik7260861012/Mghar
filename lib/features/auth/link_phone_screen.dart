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
import '../../shared/layout/auth_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_text_field.dart';

/// Starts phone verification for an already signed-in account. The OTP screen
/// is reused; on success the session is refreshed from Firestore.
class LinkPhoneScreen extends StatefulWidget {
  const LinkPhoneScreen({super.key});

  @override
  State<LinkPhoneScreen> createState() => _LinkPhoneScreenState();
}

class _LinkPhoneScreenState extends State<LinkPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthScaffold(
      title: l10n.linkPhoneTitle,
      subtitle: l10n.linkPhoneSubtitle,
      child: Form(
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
              validator: (value) =>
                  validationMessage(context, Validators.indianMobile(value)),
              onFieldSubmitted: (_) => _start(),
            ),
            const SizedBox(height: AppSpacing.lg),
            MgButton(
              label: l10n.otpVerifyButton,
              icon: Icons.sms_outlined,
              expand: true,
              isLoading: _busy,
              onPressed: _start,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _start() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final challenge = await context.deps.auth.startPhoneOtp(
        phoneNumber: _phone.text,
        purpose: PhoneOtpPurpose.linkToCurrentUser,
      );
      if (!mounted) return;
      final verified = await context.push<bool>(
        AppRoutes.otp,
        extra: challenge,
      );
      if (!mounted) return;
      if (verified == true) {
        context.deps.auth.refreshSession();
        context.go(AppRoutes.profile);
        showSuccessSnackBar(context, context.l10n.phoneVerifiedBadge);
      }
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
