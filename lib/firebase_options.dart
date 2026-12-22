import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Placeholder Firebase options.
///
/// These values intentionally do NOT point at a real project. Replace this file
/// with the output of `flutterfire configure` before enabling authentication,
/// Firestore or Storage. The application validates these values at startup and
/// stays in a clearly labelled, fail-closed configuration state while they are
/// placeholders. See `docs/FIREBASE_SETUP.md`.
class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static const String _projectId = 'mgarh-placeholder';
  static const String _senderId = '000000000000';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'MGARH Phase 1 targets Android and web. '
          'Run `flutterfire configure` for additional platforms.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_WITH_WEB_API_KEY',
    appId: '1:000000000000:web:replace_with_real_app_id',
    messagingSenderId: _senderId,
    projectId: _projectId,
    authDomain: '$_projectId.firebaseapp.com',
    storageBucket: '$_projectId.appspot.com',
    measurementId: 'G-REPLACE',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_ANDROID_API_KEY',
    appId: '1:000000000000:android:replace_with_real_app_id',
    messagingSenderId: _senderId,
    projectId: _projectId,
    storageBucket: '$_projectId.appspot.com',
  );
}
