import 'validator_errors.dart';

/// Centralized, reusable validators. Pure Dart so they can be unit-tested
/// without Flutter or Supabase. Never rely on these alone for authorization;
/// RLS policies and RPCs re-validate every privileged write.
class Validators {
  const Validators._();

  static const int minNameLength = 2;
  static const int maxNameLength = 80;
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int pinCodeLength = 6;
  static const int otpLength = 6;

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$',
  );
  static final RegExp _namePattern = RegExp(
    r"^[\p{L}\p{M}][\p{L}\p{M} .'-]*$",
    unicode: true,
  );
  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  static FieldValidationError? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return FieldValidationError.required;
    }
    return null;
  }

  static FieldValidationError? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return FieldValidationError.required;
    if (trimmed.length < minNameLength ||
        trimmed.length > maxNameLength ||
        !_namePattern.hasMatch(trimmed) ||
        trimmed.contains(RegExp(r'\s{2,}'))) {
      return FieldValidationError.invalidName;
    }
    return null;
  }

  static FieldValidationError? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return FieldValidationError.required;
    if (trimmed.length > 254 || !_emailPattern.hasMatch(trimmed)) {
      return FieldValidationError.invalidEmail;
    }
    return null;
  }

  /// Accepts Indian mobile numbers with an optional `+91`, `91` or leading `0`
  /// prefix. Returns the canonical 10-digit value via [normalizeIndianMobile].
  static FieldValidationError? indianMobile(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return FieldValidationError.required;
    final normalized = normalizeIndianMobile(raw);
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(normalized)) {
      return FieldValidationError.invalidPhone;
    }
    return null;
  }

  /// Normalizes to a 10-digit Indian mobile number when possible; otherwise
  /// returns digits only (so validation can report the failure).
  static String normalizeIndianMobile(String value) {
    var digits = value.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.startsWith('0091')) digits = digits.substring(4);
    if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  /// Builds the E.164 representation used by phone-auth screens.
  static String toE164IndianMobile(String value) =>
      '+91${normalizeIndianMobile(value)}';

  static FieldValidationError? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return FieldValidationError.required;
    if (password.length < minPasswordLength ||
        password.length > maxPasswordLength) {
      return FieldValidationError.weakPassword;
    }
    final hasLetter = password.contains(RegExp(r'[A-Za-z]'));
    final hasDigit = password.contains(RegExp(r'\d'));
    final hasSpace = password.contains(RegExp(r'\s'));
    if (!hasLetter || !hasDigit || hasSpace) {
      return FieldValidationError.weakPassword;
    }
    return null;
  }

  static FieldValidationError? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return FieldValidationError.required;
    if (value != original) return FieldValidationError.passwordMismatch;
    return null;
  }

  static FieldValidationError? pinCode(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return FieldValidationError.required;
    if (trimmed.length != pinCodeLength ||
        !_digitsOnly.hasMatch(trimmed) ||
        trimmed.startsWith('0')) {
      return FieldValidationError.invalidPinCode;
    }
    return null;
  }

  static FieldValidationError? otp(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return FieldValidationError.required;
    if (trimmed.length != otpLength || !_digitsOnly.hasMatch(trimmed)) {
      return FieldValidationError.invalidOtp;
    }
    return null;
  }

  static FieldValidationError? maxLength(String? value, int max) {
    if (value == null) return null;
    if (value.trim().length > max) return FieldValidationError.invalidValue;
    return null;
  }

  /// Public self-service registration may only choose renter or owner.
  static FieldValidationError? publicRole(String? roleValue) {
    if (roleValue == null || roleValue.trim().isEmpty) {
      return FieldValidationError.required;
    }
    if (roleValue != 'renter' && roleValue != 'owner') {
      return FieldValidationError.invalidRole;
    }
    return null;
  }

  static FieldValidationError? termsAccepted(bool accepted) =>
      accepted ? null : FieldValidationError.termsNotAccepted;
}
