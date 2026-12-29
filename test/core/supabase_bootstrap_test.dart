import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/core/services/supabase_bootstrap.dart';

const _validUrl = 'https://abcdefghijklmnop.supabase.co';
const _validJwtKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.'
    'eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFiY2RlZmdoaWprbG1ub3AiLCJyb2xlIjoiYW5vbiJ9.'
    'abcdefghijklmnopqrstuvwxyz0123456789ABCDEFG';

void main() {
  group('SupabaseConfigValidator.placeholderReason', () {
    test('accepts a fully configured project with a JWT anon key', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: _validJwtKey,
        ),
        isNull,
      );
    });

    test('accepts a project with a publishable key', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: 'sb_publishable_abcdef123456',
        ),
        isNull,
      );
    });

    test('rejects empty values', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: '',
          anonKey: _validJwtKey,
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(url: _validUrl, anonKey: ''),
        isNotNull,
      );
    });

    test('rejects REPLACE placeholders', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: 'REPLACE_WITH_ANON_KEY',
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: 'https://REPLACE.supabase.co',
          anonKey: _validJwtKey,
        ),
        isNotNull,
      );
    });

    test('rejects malformed URLs', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: 'http://abcdefghijklmnop.supabase.co',
          anonKey: _validJwtKey,
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: 'https://example.com',
          anonKey: _validJwtKey,
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: 'not a url',
          anonKey: _validJwtKey,
        ),
        isNotNull,
      );
    });

    test('rejects malformed keys', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: 'not-a-key',
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: 'sb_publishable_',
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: 'a.b',
        ),
        isNotNull,
      );
    });

    test('rejects documentation placeholders and secret keys', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: 'https://YOUR_PROJECT_REF.supabase.co',
          anonKey: _validJwtKey,
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: 'sb_publishable_YOUR_SUPABASE_PUBLISHABLE_KEY',
        ),
        isNotNull,
      );
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: _validUrl,
          anonKey: 'sb_secret_abcdef123456',
        ),
        isNotNull,
      );
    });

    test('trims surrounding whitespace from valid values', () {
      expect(
        SupabaseConfigValidator.placeholderReason(
          url: '  $_validUrl  ',
          anonKey: '  $_validJwtKey  ',
        ),
        isNull,
      );
    });
  });

  test('not-configured bootstrap result never reports ready', () {
    const result = SupabaseBootstrapResult(
      availability: SupabaseAvailability.notConfigured,
      debugMessage: 'placeholder',
    );
    expect(result.isReady, isFalse);
    expect(result.isNotConfigured, isTrue);
    expect(result.isFailed, isFalse);
  });

  test('failed bootstrap result reports failed only', () {
    const result = SupabaseBootstrapResult(
      availability: SupabaseAvailability.failed,
      debugMessage: 'boom',
    );
    expect(result.isReady, isFalse);
    expect(result.isNotConfigured, isFalse);
    expect(result.isFailed, isTrue);
  });
}
