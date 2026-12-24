import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_exception.dart';

/// Converts platform/Supabase errors into stable [AppException]s.
class ErrorMapper {
  const ErrorMapper._();

  static AppException map(Object error) {
    if (error is AppException) return error;
    if (error is AuthException) return _auth(error);
    if (error is PostgrestException) return _postgrest(error);
    if (error is StorageException) return _storage(error);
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
        text.contains('connection closed') ||
        text.contains('clientexception') ||
        text.contains('xmlhttprequest error') ||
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

  static AppException _auth(AuthException e) {
    final code = switch (e.code) {
      'invalid_credentials' => AppErrorCode.authInvalidCredentials,
      'user_not_found' => AppErrorCode.authUserNotFound,
      'email_exists' ||
      'user_already_exists' ||
      'identity_already_exists' => AppErrorCode.authEmailInUse,
      'weak_password' || 'same_password' => AppErrorCode.authWeakPassword,
      'email_not_confirmed' => AppErrorCode.authEmailNotVerified,
      'over_request_rate_limit' ||
      'over_email_send_rate_limit' ||
      'over_sms_send_rate_limit' => AppErrorCode.authTooManyRequests,
      'reauthentication_needed' => AppErrorCode.authRequiresRecentLogin,
      'phone_exists' => AppErrorCode.authPhoneInUse,
      'invalid_email' => AppErrorCode.invalidEmail,
      'signup_disabled' ||
      'email_provider_disabled' ||
      'provider_disabled' => AppErrorCode.authOperationNotAllowed,
      'user_banned' => AppErrorCode.authAccountDisabled,
      'otp_expired' ||
      'otp_disabled' => AppErrorCode.authInvalidVerificationCode,
      'phone_provider_disabled' => AppErrorCode.authOperationNotAllowed,
      'captcha_failed' => AppErrorCode.authRecaptchaFailed,
      'session_expired' ||
      'bad_jwt' ||
      'refresh_token_not_found' ||
      'refresh_token_already_used' ||
      'no_authorization' => AppErrorCode.authSessionExpired,
      _ => AppErrorCode.unknown,
    };
    return AppException(
      code,
      debugMessage: '${e.code ?? 'auth'}: ${e.message}',
      cause: e,
    );
  }

  static AppException _postgrest(PostgrestException e) {
    final code = switch (e.code) {
      'MG429' => AppErrorCode.rateLimited,
      'MG412' => AppErrorCode.preconditionFailed,
      'MG410' => AppErrorCode.authRequiresRecentLogin,
      'MG409' => AppErrorCode.conflict,
      'MG404' => AppErrorCode.documentNotFound,
      'MG403' => AppErrorCode.permissionDenied,
      'MG400' => AppErrorCode.invalidInput,
      'MG401' => AppErrorCode.authSessionExpired,
      '42501' => AppErrorCode.permissionDenied,
      'PGRST116' || 'P0002' => AppErrorCode.documentNotFound,
      '23505' || '23503' => AppErrorCode.conflict,
      '23514' || '22P02' || 'P0001' => AppErrorCode.invalidInput,
      'PGRST301' || 'PGRST302' || 'PGRST303' => AppErrorCode.authSessionExpired,
      '57014' => AppErrorCode.serviceUnavailable,
      final other when other != null && other.startsWith('PGRST') =>
        AppErrorCode.unknown,
      _ => AppErrorCode.unknown,
    };
    return AppException(
      code,
      debugMessage: '${e.code ?? 'postgrest'}: ${e.message}',
      cause: e,
    );
  }

  static AppException _storage(StorageException e) {
    final code = switch (e.statusCode) {
      '404' => AppErrorCode.documentNotFound,
      '401' || '403' => AppErrorCode.permissionDenied,
      '413' => AppErrorCode.storageTooLarge,
      '429' => AppErrorCode.rateLimited,
      _ => AppErrorCode.storageUploadFailed,
    };
    return AppException(
      code,
      debugMessage: '${e.statusCode ?? 'storage'}: ${e.message}',
      cause: e,
    );
  }
}
