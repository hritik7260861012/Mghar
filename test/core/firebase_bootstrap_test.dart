import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/core/services/firebase_bootstrap.dart';

FirebaseOptions _options({
  String apiKey = 'AIzaSyExampleKeyForTests',
  String appId = '1:1234567890:android:abcdef123456',
  String messagingSenderId = '1234567890',
  String projectId = 'mgarh-production',
  String? storageBucket = 'mgarh-production.firebasestorage.app',
}) {
  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: storageBucket,
  );
}

void main() {
  group('FirebaseConfigValidator.placeholderReason', () {
    test('accepts a fully configured project', () {
      expect(FirebaseConfigValidator.placeholderReason(_options()), isNull);
    });

    test('rejects empty values', () {
      expect(
        FirebaseConfigValidator.placeholderReason(_options(apiKey: '')),
        isNotNull,
      );
      expect(
        FirebaseConfigValidator.placeholderReason(_options(storageBucket: '')),
        isNotNull,
      );
    });

    test('rejects REPLACE placeholders', () {
      expect(
        FirebaseConfigValidator.placeholderReason(
          _options(apiKey: 'REPLACE_WITH_API_KEY'),
        ),
        isNotNull,
      );
    });

    test('rejects placeholder project ids', () {
      expect(
        FirebaseConfigValidator.placeholderReason(
          _options(projectId: 'mgarh-placeholder'),
        ),
        isNotNull,
      );
      expect(
        FirebaseConfigValidator.placeholderReason(
          _options(projectId: 'demo-test'),
        ),
        isNotNull,
      );
    });

    test('rejects malformed app ids', () {
      expect(
        FirebaseConfigValidator.placeholderReason(
          _options(appId: 'not-an-app-id'),
        ),
        isNotNull,
      );
    });
  });

  test('not-configured bootstrap result never reports ready', () {
    const result = FirebaseBootstrapResult(
      availability: FirebaseAvailability.notConfigured,
      debugMessage: 'placeholder',
    );
    expect(result.isReady, isFalse);
    expect(result.isNotConfigured, isTrue);
    expect(result.isFailed, isFalse);
  });
}
