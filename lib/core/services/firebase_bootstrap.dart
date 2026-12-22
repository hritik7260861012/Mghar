import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../firebase_options.dart';
import '../config/app_config.dart';
import 'app_check_service.dart';
import 'messaging_service.dart';

enum FirebaseAvailability { ready, notConfigured, failed }

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.availability,
    this.debugMessage,
    this.appCheckNote,
  });

  final FirebaseAvailability availability;
  final String? debugMessage;
  final String? appCheckNote;

  bool get isReady => availability == FirebaseAvailability.ready;
  bool get isNotConfigured =>
      availability == FirebaseAvailability.notConfigured;
  bool get isFailed => availability == FirebaseAvailability.failed;
}

/// Pure validation so tests can prove the placeholder configuration fails
/// closed without initializing Firebase.
class FirebaseConfigValidator {
  const FirebaseConfigValidator._();

  static String? placeholderReason(FirebaseOptions options) {
    final values = <String>[
      options.apiKey,
      options.appId,
      options.projectId,
      options.messagingSenderId,
      options.storageBucket ?? '',
    ];
    if (values.any((value) => value.trim().isEmpty)) {
      return 'One or more Firebase options are empty';
    }
    if (values.any((value) => value.toUpperCase().contains('REPLACE'))) {
      return 'Firebase options still contain REPLACE placeholders';
    }
    if (options.projectId.contains('placeholder') ||
        options.projectId.startsWith('demo-')) {
      return 'Firebase project id is a placeholder';
    }
    if (!options.appId.contains(':')) {
      return 'Firebase app id is malformed';
    }
    return null;
  }
}

class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static Future<FirebaseBootstrapResult> initialize({
    required AppCheckService appCheck,
  }) async {
    final options = DefaultFirebaseOptions.currentPlatform;
    final placeholder = FirebaseConfigValidator.placeholderReason(options);
    if (placeholder != null) {
      return FirebaseBootstrapResult(
        availability: FirebaseAvailability.notConfigured,
        debugMessage: placeholder,
      );
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: options);
      }

      if (AppConfig.useFirebaseEmulator) {
        await FirebaseAuth.instance.useAuthEmulator(
          AppConfig.emulatorHost,
          AppConfig.authEmulatorPort,
        );
        FirebaseFirestore.instance.useFirestoreEmulator(
          AppConfig.emulatorHost,
          AppConfig.firestoreEmulatorPort,
        );
        await FirebaseStorage.instance.useStorageEmulator(
          AppConfig.emulatorHost,
          AppConfig.storageEmulatorPort,
        );
        FirebaseFunctions.instanceFor(region: AppConfig.functionsRegion)
            .useFunctionsEmulator(
              AppConfig.emulatorHost,
              AppConfig.functionsEmulatorPort,
            );
      }

      final activation = await appCheck.activate();
      await FirebaseMessagingService(FirebaseMessaging.instance).initialize();

      return FirebaseBootstrapResult(
        availability: FirebaseAvailability.ready,
        appCheckNote: activation.note,
      );
    } catch (error) {
      return FirebaseBootstrapResult(
        availability: FirebaseAvailability.failed,
        debugMessage: error.toString(),
      );
    }
  }
}
