/// Machine-readable error surface shared by every repository and screen.
///
/// User-facing text is produced from [code] through localization, never from
/// raw platform/Supabase messages, so no internal detail is leaked to end users.
enum AppErrorCode {
  unknown,
  invalidInput,
  requiredField,
  invalidEmail,
  invalidPhone,
  weakPassword,
  passwordMismatch,
  invalidName,
  invalidPinCode,
  invalidOtp,
  termsNotAccepted,
  invalidRole,

  // Authentication
  authNotConfigured,
  authInvalidCredentials,
  authEmailInUse,
  authUserNotFound,
  authWrongPassword,
  authWeakPassword,
  authTooManyRequests,
  authInvalidVerificationCode,
  authPhoneInUse,
  authAdminRegistrationBlocked,
  authAccountSuspended,
  authAccountDisabled,
  authProfileMissing,
  authOperationNotAllowed,
  authRequiresRecentLogin,
  authPhoneVerificationFailed,
  authSessionExpired,
  authEmailNotVerified,
  authRecaptchaFailed,
  authEmailSendFailed,
  authPasswordResetFailed,
  registrationIncomplete,

  // Data / network
  networkUnavailable,
  permissionDenied,
  documentNotFound,
  conflict,
  serviceUnavailable,
  invalidData,
  rateLimited,
  preconditionFailed,

  // Storage
  storageInvalidType,
  storageTooLarge,
  storageUploadFailed,
  storageDeleteFailed,

  // Admin
  adminClaimRequired,
  adminActionFailed,
}

/// Typed application exception. [debugMessage] is for logs only and must never
/// be rendered directly in the UI.
class AppException implements Exception {
  const AppException(this.code, {this.debugMessage, this.cause});

  final AppErrorCode code;
  final String? debugMessage;
  final Object? cause;

  AppException withDebug(String message) =>
      AppException(code, debugMessage: message, cause: cause ?? this);

  @override
  String toString() =>
      'AppException($code${debugMessage == null ? '' : ': $debugMessage'})';
}
