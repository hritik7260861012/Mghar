import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/core/errors/app_exception.dart';
import 'package:mgarh/core/errors/error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('ErrorMapper maps Supabase Auth errors', () {
    test('invalid credentials become authInvalidCredentials', () {
      expect(
        ErrorMapper.map(
          const AuthException('bad creds', code: 'invalid_credentials'),
        ).code,
        AppErrorCode.authInvalidCredentials,
      );
    });

    test('email not confirmed maps to email not verified', () {
      expect(
        ErrorMapper.map(
          const AuthException('confirm', code: 'email_not_confirmed'),
        ).code,
        AppErrorCode.authEmailNotVerified,
      );
    });

    test('email existence errors become authEmailInUse', () {
      expect(
        ErrorMapper.map(
          const AuthException('taken', code: 'user_already_exists'),
        ).code,
        AppErrorCode.authEmailInUse,
      );
    });

    test('rate limit errors become authTooManyRequests', () {
      expect(
        ErrorMapper.map(
          const AuthException('slow down', code: 'over_request_rate_limit'),
        ).code,
        AppErrorCode.authTooManyRequests,
      );
    });

    test('session errors become authSessionExpired', () {
      expect(
        ErrorMapper.map(const AuthException('expired', code: 'session_expired'))
            .code,
        AppErrorCode.authSessionExpired,
      );
    });

    test('unknown auth codes fall back to unknown', () {
      expect(
        ErrorMapper.map(const AuthException('mystery', code: 'mystery')).code,
        AppErrorCode.unknown,
      );
    });

    test('retryable auth fetch failures become networkUnavailable', () {
      expect(
        ErrorMapper.map(
          AuthRetryableFetchException(message: 'SocketException: offline'),
        ).code,
        AppErrorCode.networkUnavailable,
      );
      expect(
        ErrorMapper.map(
          AuthRetryableFetchException(
            message: 'server error',
            statusCode: '503',
          ),
        ).code,
        AppErrorCode.serviceUnavailable,
      );
    });

    test('email delivery auth failures become authEmailSendFailed', () {
      expect(
        ErrorMapper.map(const AuthException('Error sending recovery email'))
            .code,
        AppErrorCode.authEmailSendFailed,
      );
      expect(
        ErrorMapper.map(
          const AuthException('smtp failed', code: 'email_send_failed'),
        ).code,
        AppErrorCode.authEmailSendFailed,
      );
    });

    test('unexpected auth failure becomes serviceUnavailable', () {
      expect(
        ErrorMapper.map(const AuthException('boom', code: 'unexpected_failure'))
            .code,
        AppErrorCode.serviceUnavailable,
      );
    });
  });

  group('ErrorMapper maps Postgrest RPC errors', () {
    test('MG SQLSTATE codes map to stable app codes', () {
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG429'))
            .code,
        AppErrorCode.rateLimited,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG412'))
            .code,
        AppErrorCode.preconditionFailed,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG410'))
            .code,
        AppErrorCode.authRequiresRecentLogin,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG409'))
            .code,
        AppErrorCode.conflict,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG404'))
            .code,
        AppErrorCode.documentNotFound,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG403'))
            .code,
        AppErrorCode.permissionDenied,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG400'))
            .code,
        AppErrorCode.invalidInput,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'MG401'))
            .code,
        AppErrorCode.authSessionExpired,
      );
    });

    test('standard Postgres codes map sensibly', () {
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: '42501'))
            .code,
        AppErrorCode.permissionDenied,
      );
      expect(
        ErrorMapper.map(
          const PostgrestException(message: 'x', code: 'PGRST116'),
        ).code,
        AppErrorCode.documentNotFound,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: '23505'))
            .code,
        AppErrorCode.conflict,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: '22P02'))
            .code,
        AppErrorCode.invalidInput,
      );
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: '57014'))
            .code,
        AppErrorCode.serviceUnavailable,
      );
    });

    test('unknown codes fall back to unknown', () {
      expect(
        ErrorMapper.map(const PostgrestException(message: 'x', code: 'XXXXX'))
            .code,
        AppErrorCode.unknown,
      );
    });
  });

  group('ErrorMapper maps Storage errors', () {
    test('status codes map to storage/app codes', () {
      expect(
        ErrorMapper.map(const StorageException('missing', statusCode: '404'))
            .code,
        AppErrorCode.documentNotFound,
      );
      expect(
        ErrorMapper.map(const StorageException('denied', statusCode: '403'))
            .code,
        AppErrorCode.permissionDenied,
      );
      expect(
        ErrorMapper.map(const StorageException('too big', statusCode: '413'))
            .code,
        AppErrorCode.storageTooLarge,
      );
      expect(
        ErrorMapper.map(const StorageException('slow down', statusCode: '429'))
            .code,
        AppErrorCode.rateLimited,
      );
      expect(
        ErrorMapper.map(const StorageException('boom', statusCode: '500')).code,
        AppErrorCode.storageUploadFailed,
      );
    });
  });

  group('ErrorMapper maps transport and misc errors', () {
    test('timeouts become networkUnavailable', () {
      expect(
        ErrorMapper.map(TimeoutException('slow')).code,
        AppErrorCode.networkUnavailable,
      );
    });

    test('network-looking errors become networkUnavailable', () {
      expect(
        ErrorMapper.map(Exception('SocketException: failed host lookup')).code,
        AppErrorCode.networkUnavailable,
      );
    });

    test('AppException passes through untouched', () {
      const original = AppException(
        AppErrorCode.invalidInput,
        debugMessage: 'original',
      );
      expect(identical(ErrorMapper.map(original), original), isTrue);
    });

    test('unrecognised errors fall back to unknown', () {
      expect(ErrorMapper.map(StateError('???')).code, AppErrorCode.unknown);
    });
  });
}
