import 'validator_errors.dart';

/// Editable listing fields, used to attach validation errors to the right
/// input in the owner property form.
enum PropertyFormField {
  title,
  description,
  city,
  state,
  locality,
  addressLine,
  landmark,
  pinCode,
  monthlyRent,
  deposit,
  latitude,
  longitude,
  images,
}

/// Pure Dart listing validation mirroring the trusted `saveProperty` callable
/// and `functions/src/properties.ts`. The backend remains the source of truth.
class PropertyDraftValidator {
  const PropertyDraftValidator._();

  static const int minTitleLength = 5;
  static const int maxTitleLength = 120;
  static const int minDescriptionLength = 20;
  static const int maxDescriptionLength = 4000;
  static const int minCityLength = 2;
  static const int maxCityLength = 80;
  static const int maxLocalityLength = 100;
  static const int maxAddressLength = 200;
  static const int maxLandmarkLength = 120;
  static const int minMonthlyRent = 100;
  static const int maxMonthlyRent = 10000000;
  static const int maxDeposit = 100000000;
  static const int maxImages = 8;

  static Map<PropertyFormField, FieldValidationError> validate({
    required String title,
    required String description,
    required String city,
    required String state,
    required String locality,
    String? addressLine,
    String? landmark,
    String? pinCode,
    String? monthlyRent,
    String? deposit,
    String? latitude,
    String? longitude,
    int imageCount = 0,
    bool requireImage = false,
  }) {
    final errors = <PropertyFormField, FieldValidationError>{};

    _text(
      errors,
      PropertyFormField.title,
      title,
      minTitleLength,
      maxTitleLength,
    );
    _text(
      errors,
      PropertyFormField.description,
      description,
      minDescriptionLength,
      maxDescriptionLength,
    );
    _text(errors, PropertyFormField.city, city, minCityLength, maxCityLength);
    _text(errors, PropertyFormField.state, state, minCityLength, maxCityLength);
    _text(
      errors,
      PropertyFormField.locality,
      locality,
      minCityLength,
      maxLocalityLength,
    );
    _optionalText(
      errors,
      PropertyFormField.addressLine,
      addressLine,
      maxAddressLength,
    );
    _optionalText(
      errors,
      PropertyFormField.landmark,
      landmark,
      maxLandmarkLength,
    );

    final pin = pinCode?.trim() ?? '';
    if (pin.isNotEmpty) {
      final pinError = ValidatorsBridge.pinCode(pin);
      if (pinError != null) errors[PropertyFormField.pinCode] = pinError;
    }

    final rentText = monthlyRent?.trim() ?? '';
    if (rentText.isEmpty) {
      errors[PropertyFormField.monthlyRent] = FieldValidationError.required;
    } else {
      final rent = int.tryParse(rentText);
      if (rent == null || rent < minMonthlyRent || rent > maxMonthlyRent) {
        errors[PropertyFormField.monthlyRent] =
            FieldValidationError.invalidValue;
      }
    }

    final depositText = deposit?.trim() ?? '';
    if (depositText.isNotEmpty) {
      final amount = int.tryParse(depositText);
      if (amount == null || amount < 0 || amount > maxDeposit) {
        errors[PropertyFormField.deposit] = FieldValidationError.invalidValue;
      }
    }

    final latText = latitude?.trim() ?? '';
    final lonText = longitude?.trim() ?? '';
    if (latText.isNotEmpty || lonText.isNotEmpty) {
      final lat = double.tryParse(latText);
      final lon = double.tryParse(lonText);
      if (lat == null || lon == null) {
        if (latText.isEmpty || lonText.isEmpty) {
          errors[PropertyFormField.latitude] =
              FieldValidationError.invalidValue;
          errors[PropertyFormField.longitude] =
              FieldValidationError.invalidValue;
        } else {
          errors[PropertyFormField.latitude] =
              FieldValidationError.invalidValue;
          errors[PropertyFormField.longitude] =
              FieldValidationError.invalidValue;
        }
      } else {
        if (lat < -90 || lat > 90) {
          errors[PropertyFormField.latitude] =
              FieldValidationError.invalidValue;
        }
        if (lon < -180 || lon > 180) {
          errors[PropertyFormField.longitude] =
              FieldValidationError.invalidValue;
        }
      }
    }

    if (imageCount > maxImages) {
      errors[PropertyFormField.images] = FieldValidationError.invalidValue;
    } else if (requireImage && imageCount == 0) {
      errors[PropertyFormField.images] = FieldValidationError.required;
    }

    return errors;
  }

  static void _text(
    Map<PropertyFormField, FieldValidationError> errors,
    PropertyFormField field,
    String value,
    int min,
    int max,
  ) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      errors[field] = FieldValidationError.required;
    } else if (trimmed.length < min || trimmed.length > max) {
      errors[field] = FieldValidationError.invalidValue;
    }
  }

  static void _optionalText(
    Map<PropertyFormField, FieldValidationError> errors,
    PropertyFormField field,
    String? value,
    int max,
  ) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > max) {
      errors[field] = FieldValidationError.invalidValue;
    }
  }
}

/// Thin bridge so this file stays pure Dart without importing Flutter-facing
/// helpers; PIN validation mirrors `Validators.pinCode`.
class ValidatorsBridge {
  const ValidatorsBridge._();

  static FieldValidationError? pinCode(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return FieldValidationError.required;
    if (trimmed.length != 6 ||
        !RegExp(r'^\d{6}$').hasMatch(trimmed) ||
        trimmed.startsWith('0')) {
      return FieldValidationError.invalidPinCode;
    }
    return null;
  }
}
