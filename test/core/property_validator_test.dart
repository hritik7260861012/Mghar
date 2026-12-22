import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/core/utils/property_validator.dart';
import 'package:mgarh/core/utils/validator_errors.dart';

Map<String, Object?> _validArgs({
  String title = 'Sunny room near metro',
  String description =
      'A bright furnished room with attached bathroom and balcony.',
  String city = 'Jaipur',
  String state = 'Rajasthan',
  String locality = 'Malviya Nagar',
  String? addressLine,
  String? landmark,
  String? pinCode = '302017',
  String? monthlyRent = '8500',
  String? deposit = '15000',
  String? latitude,
  String? longitude,
  int imageCount = 2,
  bool requireImage = false,
}) {
  return <String, Object?>{
    'title': title,
    'description': description,
    'city': city,
    'state': state,
    'locality': locality,
    'addressLine': addressLine,
    'landmark': landmark,
    'pinCode': pinCode,
    'monthlyRent': monthlyRent,
    'deposit': deposit,
    'latitude': latitude,
    'longitude': longitude,
    'imageCount': imageCount,
    'requireImage': requireImage,
  };
}

Map<PropertyFormField, FieldValidationError> _run(Map<String, Object?> args) {
  return PropertyDraftValidator.validate(
    title: args['title']! as String,
    description: args['description']! as String,
    city: args['city']! as String,
    state: args['state']! as String,
    locality: args['locality']! as String,
    addressLine: args['addressLine'] as String?,
    landmark: args['landmark'] as String?,
    pinCode: args['pinCode'] as String?,
    monthlyRent: args['monthlyRent'] as String?,
    deposit: args['deposit'] as String?,
    latitude: args['latitude'] as String?,
    longitude: args['longitude'] as String?,
    imageCount: args['imageCount']! as int,
    requireImage: args['requireImage']! as bool,
  );
}

void main() {
  group('PropertyDraftValidator', () {
    test('accepts a complete valid listing', () {
      expect(_run(_validArgs()), isEmpty);
    });

    test('accepts optional fields left blank', () {
      expect(
        _run(
          _validArgs(
            addressLine: '   ',
            landmark: '',
            pinCode: '',
            deposit: '',
            imageCount: 0,
          ),
        ),
        isEmpty,
      );
    });

    test('requires title, description and location fields', () {
      final errors = _run(
        _validArgs(
          title: ' ',
          description: '',
          city: '',
          state: ' ',
          locality: '',
        ),
      );
      expect(errors[PropertyFormField.title], FieldValidationError.required);
      expect(
        errors[PropertyFormField.description],
        FieldValidationError.required,
      );
      expect(errors[PropertyFormField.city], FieldValidationError.required);
      expect(errors[PropertyFormField.state], FieldValidationError.required);
      expect(errors[PropertyFormField.locality], FieldValidationError.required);
    });

    test('enforces title and description length bounds', () {
      expect(
        _run(_validArgs(title: 'abcd'))[PropertyFormField.title],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(_validArgs(title: 'a' * 121))[PropertyFormField.title],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(
          _validArgs(description: 'too short'),
        )[PropertyFormField.description],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(
          _validArgs(description: 'a' * 4001),
        )[PropertyFormField.description],
        FieldValidationError.invalidValue,
      );
    });

    test('rejects invalid PIN codes but allows blank', () {
      expect(
        _run(_validArgs(pinCode: '012345'))[PropertyFormField.pinCode],
        FieldValidationError.invalidPinCode,
      );
      expect(
        _run(_validArgs(pinCode: '12345'))[PropertyFormField.pinCode],
        FieldValidationError.invalidPinCode,
      );
      expect(_run(_validArgs(pinCode: '302017')), isEmpty);
    });

    test('enforces rent and deposit bounds', () {
      expect(
        _run(_validArgs(monthlyRent: ''))[PropertyFormField.monthlyRent],
        FieldValidationError.required,
      );
      expect(
        _run(_validArgs(monthlyRent: '99'))[PropertyFormField.monthlyRent],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(
          _validArgs(monthlyRent: '10000001'),
        )[PropertyFormField.monthlyRent],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(_validArgs(monthlyRent: '100'))[PropertyFormField.monthlyRent],
        isNull,
      );
      expect(
        _run(_validArgs(deposit: '-1'))[PropertyFormField.deposit],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(_validArgs(deposit: 'abc'))[PropertyFormField.deposit],
        FieldValidationError.invalidValue,
      );
      expect(_run(_validArgs(deposit: '0')), isEmpty);
    });

    test('requires latitude and longitude together and within range', () {
      final onlyLat = _run(_validArgs(latitude: '26.9'));
      expect(onlyLat[PropertyFormField.latitude], isNotNull);
      expect(onlyLat[PropertyFormField.longitude], isNotNull);

      expect(
        _run(
          _validArgs(latitude: '95', longitude: '75'),
        )[PropertyFormField.latitude],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(
          _validArgs(latitude: '26.9', longitude: '181'),
        )[PropertyFormField.longitude],
        FieldValidationError.invalidValue,
      );
      expect(_run(_validArgs(latitude: '26.9', longitude: '75.8')), isEmpty);
    });

    test('enforces image count and required image on submit', () {
      expect(
        _run(_validArgs(imageCount: 9))[PropertyFormField.images],
        FieldValidationError.invalidValue,
      );
      expect(
        _run(
          _validArgs(imageCount: 0, requireImage: true),
        )[PropertyFormField.images],
        FieldValidationError.required,
      );
      expect(_run(_validArgs(imageCount: 8)), isEmpty);
    });
  });
}
