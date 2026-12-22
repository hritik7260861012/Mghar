/// Validation results are expressed as stable enum values so that the same
/// validator can be unit-tested without a widget tree and localized by the UI.
enum FieldValidationError {
  required,
  invalidEmail,
  invalidPhone,
  weakPassword,
  passwordMismatch,
  invalidName,
  invalidPinCode,
  invalidOtp,
  termsNotAccepted,
  invalidRole,
  invalidValue,
}
