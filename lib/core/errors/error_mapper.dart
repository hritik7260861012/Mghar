import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

/// Converts platform/Firebase errors into stable [AppException]s.
class ErrorMapper {
  const ErrorMapper._();

  static AppException map(Object error) {
    if (error is AppException) return error;
    if (error is FirebaseAuthException) return _auth(error);
    if (error is FirebaseFunctionsException) return _functions(error);
    if (error is FirebaseException) return _firebase(error);
    if (error is TimeoutException) {
      return AppException(
        AppErrorCode.networkUnavailable,
        debugMessage: error.toString(),
        cause: error,
      );
    }
    if (error is FormatException) {
      return AppException(
        AppErrorCode.invalidData,
        debugMessage: error.message,
        cause: error,
      );
    }
    final text = error.toString().toLowerCase();
    if (text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('network is unreachable') ||
        text.contains('connection refused') ||
        text.contains('internet')) {
      return AppException(
        AppErrorCode.networkUnavailable,
        debugMessage: error.toString(),
        cause: error,
      );
    }
    return AppException(
      AppErrorCode.unknown,
      debugMessage: error.toString(),
      cause: error,
    );
  }

  static AppException _auth(FirebaseAuthException e) {
    final code = switch (e.code) {
      'invalid-email' => AppErrorCode.invalidEmail,
      'user-disabled' => AppErrorCode.authAccountDisabled,
      'user-not-found' => AppErrorCode.authUserNotFound,
      'wrong-password' => AppErrorCode.authWrongPassword,
      'invalid-credential' => AppErrorCode.authInvalidCredentials,
      'email-already-in-use' => AppErrorCode.authEmailInUse,
      'weak-password' => AppErrorCode.authWeakPassword,
      'operation-not-allowed' => AppErrorCode.authOperationNotAllowed,
      'too-many-requests' => AppErrorCode.authTooManyRequests,
      'invalid-verification-code' ||
      'invalid-verification-id' => AppErrorCode.authInvalidVerificationCode,
      'phone-number-already-in-use' => AppErrorCode.authPhoneInUse,
      'requires-recent-login' => AppErrorCode.authRequiresRecentLogin,
      'missing-verification-code' ||
      'missing-verification-id' => AppErrorCode.authPhoneVerificationFailed,
      'quota-exceeded' ||
      'captcha-check-failed' ||
      'invalid-app-credential' => AppErrorCode.authRecaptchaFailed,
      'network-request-failed' => AppErrorCode.networkUnavailable,
      'user-mismatch' ||
      'invalid-user-token' ||
      'user-token-expired' => AppErrorCode.authSessionExpired,
      _ => AppErrorCode.unknown,
    };
    return AppException(
      code,
      debugMessage: '${e.code}: ${e.message}',
      cause: e,
    );
  }

  static AppException _functions(FirebaseFunctionsException e) {
    final details = e.details;
    final reason = details is Map ? details['reason'] : null;
    final code = switch (e.code) {
      'unauthenticated' => AppErrorCode.authSessionExpired,
      'permission-denied' => AppErrorCode.permissionDenied,
      'invalid-argument' || 'out-of-range' => AppErrorCode.invalidInput,
      'not-found' || 'unimplemented' => AppErrorCode.documentNotFound,
      'already-exists' || 'aborted' => AppErrorCode.conflict,
      'failed-precondition' =>
        reason == 'requires-recent-login'
            ? AppErrorCode.authRequiresRecentLogin
            : AppErrorCode.preconditionFailed,
      'resource-exhausted' => AppErrorCode.rateLimited,
      'unavailable' || 'deadline-exceeded' => AppErrorCode.networkUnavailable,
      'internal' => AppErrorCode.serviceUnavailable,
      'data-loss' => AppErrorCode.invalidData,
      _ => AppErrorCode.unknown,
    };
    return AppException(
      code,
      debugMessage: '${e.code}: ${e.message}',
      cause: e,
    );
  }

  static AppException _firebase(FirebaseException e) {
    if (e.plugin == 'firebase_storage') {
      return switch (e.code) {
        'unauthorized' || 'permission-denied' => AppException(
          AppErrorCode.permissionDenied,
          debugMessage: e.message,
          cause: e,
        ),
        'object-not-found' => AppException(
          AppErrorCode.documentNotFound,
          debugMessage: e.message,
          cause: e,
        ),
        'retry-limit-exceeded' || 'canceled' => AppException(
          AppErrorCode.storageUploadFailed,
          debugMessage: e.message,
          cause: e,
        ),
        _ => AppException(
          AppErrorCode.storageUploadFailed,
          debugMessage: e.message,
          cause: e,
        ),
      };
    }
    return switch (e.code) {
      'permission-denied' => AppException(
        AppErrorCode.permissionDenied,
        debugMessage: e.message,
        cause: e,
      ),
      'unavailable' || 'deadline-exceeded' => AppException(
        AppErrorCode.networkUnavailable,
        debugMessage: e.message,
        cause: e,
      ),
      'not-found' => AppException(
        AppErrorCode.documentNotFound,
        debugMessage: e.message,
        cause: e,
      ),
      'already-exists' => AppException(
        AppErrorCode.conflict,
        debugMessage: e.message,
        cause: e,
      ),
      'failed-precondition' => AppException(
        AppErrorCode.serviceUnavailable,
        debugMessage: e.message,
        cause: e,
      ),
      _ => AppException(
        AppErrorCode.unknown,
        debugMessage: '${e.plugin}/${e.code}: ${e.message}',
        cause: e,
      ),
    };
  }
}
