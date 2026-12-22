import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/core/errors/app_exception.dart';
import 'package:mgarh/core/errors/error_mapper.dart';

class _TestFunctionsException extends FirebaseFunctionsException {
  // `code` is a named required parameter on the super constructor, so it
  // cannot be forwarded as a positional super parameter.
  // ignore: use_super_parameters
  _TestFunctionsException(
    String code, {
    String message = 'failure',
    Object? details,
  }) : super(code: code, message: message, details: details);
}

void main() {
  group('ErrorMapper maps Cloud Functions errors', () {
    test('unauthenticated becomes session expired', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('unauthenticated')).code,
        AppErrorCode.authSessionExpired,
      );
    });

    test('permission-denied becomes permissionDenied', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('permission-denied')).code,
        AppErrorCode.permissionDenied,
      );
    });

    test('invalid-argument becomes invalidInput', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('invalid-argument')).code,
        AppErrorCode.invalidInput,
      );
    });

    test('not-found becomes documentNotFound', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('not-found')).code,
        AppErrorCode.documentNotFound,
      );
    });

    test('already-exists becomes conflict', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('already-exists')).code,
        AppErrorCode.conflict,
      );
    });

    test('failed-precondition maps to preconditionFailed', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('failed-precondition')).code,
        AppErrorCode.preconditionFailed,
      );
    });

    test('requires-recent-login details map to recent login code', () {
      expect(
        ErrorMapper.map(
          _TestFunctionsException(
            'failed-precondition',
            details: <String, dynamic>{'reason': 'requires-recent-login'},
          ),
        ).code,
        AppErrorCode.authRequiresRecentLogin,
      );
    });

    test('resource-exhausted becomes rateLimited', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('resource-exhausted')).code,
        AppErrorCode.rateLimited,
      );
    });

    test('unavailable and deadline-exceeded become networkUnavailable', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('unavailable')).code,
        AppErrorCode.networkUnavailable,
      );
      expect(
        ErrorMapper.map(_TestFunctionsException('deadline-exceeded')).code,
        AppErrorCode.networkUnavailable,
      );
    });

    test('internal becomes serviceUnavailable and data-loss invalidData', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('internal')).code,
        AppErrorCode.serviceUnavailable,
      );
      expect(
        ErrorMapper.map(_TestFunctionsException('data-loss')).code,
        AppErrorCode.invalidData,
      );
    });

    test('unknown codes fall back to unknown', () {
      expect(
        ErrorMapper.map(_TestFunctionsException('cancelled')).code,
        AppErrorCode.unknown,
      );
    });
  });
}
