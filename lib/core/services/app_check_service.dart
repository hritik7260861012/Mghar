import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

class AppCheckActivation {
  const AppCheckActivation({required this.activated, this.note});

  final bool activated;
  final String? note;
}

/// App Check foundation.
///
/// Enforcement is deliberately NOT enabled here: it can only be switched on in
/// the Firebase Console after verified production traffic is observed. Debug
/// providers are used only in debug builds and never in release builds.
class AppCheckService {
  const AppCheckService();

  Future<AppCheckActivation> activate() async {
    try {
      if (kIsWeb) {
        if (AppConfig.appCheckWebSiteKey.isEmpty) {
          return const AppCheckActivation(
            activated: false,
            note: 'MGARH_APPCHECK_WEB_SITE_KEY not configured',
          );
        }
        await FirebaseAppCheck.instance.activate(
          providerWeb: ReCaptchaV3Provider(AppConfig.appCheckWebSiteKey),
        );
        return const AppCheckActivation(activated: true);
      }

      if (kDebugMode) {
        await FirebaseAppCheck.instance.activate(
          providerAndroid: const AndroidDebugProvider(),
        );
        return const AppCheckActivation(
          activated: true,
          note: 'Android debug provider active (debug builds only)',
        );
      }

      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidPlayIntegrityProvider(),
      );
      return const AppCheckActivation(activated: true);
    } catch (error) {
      return AppCheckActivation(
        activated: false,
        note: 'App Check activation failed: $error',
      );
    }
  }
}
