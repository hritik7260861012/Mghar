import '../../core/localization/app_localizations.dart';
import 'user_role.dart';

/// Validated input for self-service registration.
///
/// [role] can only be renter or owner: the repository rejects anything else and
/// the `create_my_profile` RPC independently forbids creating an admin profile.
class RegistrationRequest {
  const RegistrationRequest({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.password,
    required this.role,
    required this.preferredLanguage,
    required this.termsAccepted,
  });

  final String fullName;
  final String email;
  final String mobile;
  final String password;
  final UserRole role;
  final AppLanguage preferredLanguage;
  final bool termsAccepted;
}

/// Where the phone verification is being used.
enum PhoneOtpPurpose { signIn, linkToCurrentUser }

/// Result of starting phone verification.
class PhoneAuthChallenge {
  const PhoneAuthChallenge({
    required this.phoneNumber,
    required this.purpose,
    this.verificationId,
    this.resendToken,
    this.completedAutomatically = false,
  });

  final String phoneNumber;
  final PhoneOtpPurpose purpose;
  final String? verificationId;
  final int? resendToken;

  /// Android's automatic SMS retrieval may complete verification without the
  /// user typing a code. The auth stream then signs the user in.
  final bool completedAutomatically;

  PhoneAuthChallenge copyWith({
    String? verificationId,
    int? resendToken,
    bool? completedAutomatically,
  }) {
    return PhoneAuthChallenge(
      phoneNumber: phoneNumber,
      purpose: purpose,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      completedAutomatically:
          completedAutomatically ?? this.completedAutomatically,
    );
  }
}
