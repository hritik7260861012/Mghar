import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/errors/app_exception.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/auth_models.dart';
import '../../shared/layout/auth_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_feedback.dart';
import '../../shared/widgets/mg_otp_input.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.challenge});

  final PhoneAuthChallenge? challenge;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final GlobalKey<MgOtpInputState> _otpKey = GlobalKey<MgOtpInputState>();
  Timer? _timer;
  int _seconds = 30;
  bool _busy = false;
  bool _hasError = false;

  PhoneAuthChallenge? get _challenge => widget.challenge;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_seconds <= 1) {
        timer.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds -= 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final challenge = _challenge;
    if (challenge == null) {
      return AuthScaffold(
        title: l10n.otpTitle,
        subtitle: l10n.somethingWentWrong,
        child: MgButton(
          label: l10n.backToLogin,
          onPressed: () => context.go(AppRoutes.login),
        ),
      );
    }

    final isSignIn = challenge.purpose == PhoneOtpPurpose.signIn;
    final auto = challenge.completedAutomatically;

    return AuthScaffold(
      title: isSignIn ? l10n.otpTitle : l10n.linkPhoneTitle,
      subtitle: isSignIn
          ? l10n.otpSubtitle(challenge.phoneNumber)
          : l10n.linkPhoneSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (auto)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(
                l10n.otpAutoVerificationHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          MgOtpInput(
            key: _otpKey,
            length: 6,
            hasError: _hasError,
            enabled: !_busy,
            onCompleted: (code) => _verify(code),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                l10n.invalidOtp,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          MgButton(
            label: l10n.otpVerifyButton,
            icon: Icons.verified_outlined,
            expand: true,
            isLoading: _busy,
            onPressed: auto
                ? () => _verify('000000')
                : () {
                    final code = _otpKey.currentState?.code ?? '';
                    if (code.length == 6) {
                      _verify(code);
                    } else {
                      setState(() => _hasError = true);
                    }
                  },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (_seconds > 0)
                Text(
                  l10n.otpResendIn(_seconds),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                TextButton(
                  onPressed: _busy ? null : _resend,
                  child: Text(l10n.otpResendButton),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l10n.otpChangeNumber),
          ),
        ],
      ),
    );
  }

  Future<void> _verify(String code) async {
    final challenge = _challenge;
    if (challenge == null || _busy) return;
    setState(() {
      _busy = true;
      _hasError = false;
    });
    try {
      final session = await context.deps.auth.verifyPhoneOtp(
        code: code,
        purpose: challenge.purpose,
      );
      if (!mounted) return;
      if (challenge.purpose == PhoneOtpPurpose.linkToCurrentUser) {
        showSuccessSnackBar(context, context.l10n.otpVerifiedMessage);
        context.pop(true);
        return;
      }
      if (session != null) {
        showSuccessSnackBar(context, context.l10n.otpVerifiedMessage);
        context.go(AppRoutes.homeForRole(session.user.role));
      }
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _hasError = true);
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final challenge = _challenge;
    if (challenge == null) return;
    setState(() => _busy = true);
    try {
      await context.deps.auth.startPhoneOtp(
        phoneNumber: challenge.phoneNumber,
        purpose: challenge.purpose,
      );
      if (!mounted) return;
      _startTimer();
      showSuccessSnackBar(context, context.l10n.otpSentMessage);
    } on AppException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, context.l10n.errorMessage(error.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
