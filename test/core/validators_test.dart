import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/core/utils/validator_errors.dart';
import 'package:mgarh/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty input as required', () {
      expect(Validators.email(''), FieldValidationError.required);
      expect(Validators.email(null), FieldValidationError.required);
    });

    test('accepts a normal address', () {
      expect(Validators.email('renter@example.in'), isNull);
      expect(Validators.email(' owner.one+tag@mgarh.co.in '), isNull);
    });

    test('rejects malformed addresses', () {
      expect(
        Validators.email('not-an-email'),
        FieldValidationError.invalidEmail,
      );
      expect(Validators.email('a@b'), FieldValidationError.invalidEmail);
      expect(Validators.email('a@@b.com'), FieldValidationError.invalidEmail);
    });
  });

  group('Validators.indianMobile', () {
    test('accepts 10-digit numbers starting 6-9', () {
      expect(Validators.indianMobile('9876543210'), isNull);
      expect(Validators.indianMobile('+91 98765 43210'), isNull);
      expect(Validators.indianMobile('09876543210'), isNull);
    });

    test('rejects invalid prefixes and lengths', () {
      expect(
        Validators.indianMobile('1234567890'),
        FieldValidationError.invalidPhone,
      );
      expect(
        Validators.indianMobile('987654321'),
        FieldValidationError.invalidPhone,
      );
      expect(Validators.indianMobile(''), FieldValidationError.required);
    });

    test('normalizes to E.164', () {
      expect(Validators.normalizeIndianMobile('+91 98765 43210'), '9876543210');
      expect(Validators.toE164IndianMobile('9876543210'), '+919876543210');
    });
  });

  group('Validators.password', () {
    test('requires at least 8 characters with a letter and digit', () {
      expect(Validators.password('short1'), FieldValidationError.weakPassword);
      expect(
        Validators.password('allletters'),
        FieldValidationError.weakPassword,
      );
      expect(
        Validators.password('12345678'),
        FieldValidationError.weakPassword,
      );
      expect(
        Validators.password('good pass1'),
        FieldValidationError.weakPassword,
      );
      expect(Validators.password('GoodPass1'), isNull);
    });

    test('reports required for empty values', () {
      expect(Validators.password(''), FieldValidationError.required);
    });
  });

  test('confirmPassword detects mismatch', () {
    expect(Validators.confirmPassword('GoodPass1', 'GoodPass1'), isNull);
    expect(
      Validators.confirmPassword('OtherPass1', 'GoodPass1'),
      FieldValidationError.passwordMismatch,
    );
  });

  test('fullName rejects digits and blank names', () {
    expect(Validators.fullName('Priya Sharma'), isNull);
    expect(Validators.fullName(''), FieldValidationError.required);
    expect(Validators.fullName('A'), FieldValidationError.invalidName);
    expect(Validators.fullName('User123'), FieldValidationError.invalidName);
  });

  test('pinCode and otp enforce exact digit counts', () {
    expect(Validators.pinCode('302001'), isNull);
    expect(Validators.pinCode('0302001'), FieldValidationError.invalidPinCode);
    expect(Validators.otp('123456'), isNull);
    expect(Validators.otp('12345'), FieldValidationError.invalidOtp);
  });

  test('publicRole only allows renter and owner', () {
    expect(Validators.publicRole('renter'), isNull);
    expect(Validators.publicRole('owner'), isNull);
    expect(Validators.publicRole('admin'), FieldValidationError.invalidRole);
  });
}
