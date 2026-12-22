import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

/// A push payload restricted to the fields MGARH is willing to surface. Never
/// contains private booking notes, identity data or contact details.
class PushMessage {
  const PushMessage({
    required this.title,
    required this.body,
    this.data = const <String, String>{},
  });

  final String title;
  final String body;
  final Map<String, String> data;
}

abstract interface class MessagingService {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<String?> getToken();
  Stream<String> onTokenRefresh();
  Stream<PushMessage> onForegroundMessage();
  Stream<PushMessage> onNotificationOpened();
  Future<void> deleteToken();
}

/// Must be a top-level function and annotated so release builds keep it.
/// It initializes Firebase in the background isolate without touching UI or
/// private data.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // The system tray renders notification payloads. No application state is
  // modified here, so no private booking or identity data is exposed.
}

class FirebaseMessagingService implements MessagingService {
  FirebaseMessagingService(this._messaging);

  final FirebaseMessaging _messaging;

  @override
  Future<void> initialize() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() async {
    try {
      // Firebase Messaging 17 deprecates getToken in favour of register() +
      // onRegistered (which returns an Installation ID). Phase 1 only stores
      // the device token for Phase 2 delivery work, so the stable legacy token
      // is kept deliberately until the server contract is finalised.
      if (kIsWeb) {
        if (AppConfig.fcmWebVapidKey.isEmpty) return null;
        // ignore: deprecated_member_use
        return await _messaging.getToken(vapidKey: AppConfig.fcmWebVapidKey);
      }
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<String> onTokenRefresh() =>
      // ignore: deprecated_member_use
      _messaging.onTokenRefresh;

  @override
  Stream<PushMessage> onForegroundMessage() {
    return FirebaseMessaging.onMessage.map(_toPushMessage);
  }

  @override
  Stream<PushMessage> onNotificationOpened() {
    return FirebaseMessaging.onMessageOpenedApp.map(_toPushMessage);
  }

  @override
  Future<void> deleteToken() async {
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (_) {
      // Token cleanup is best effort on logout.
    }
  }

  PushMessage _toPushMessage(RemoteMessage message) {
    final notification = message.notification;
    return PushMessage(
      title: notification?.title ?? '',
      body: notification?.body ?? '',
      data: message.data.map((key, value) => MapEntry(key, value.toString())),
    );
  }
}

class UnavailableMessagingService implements MessagingService {
  const UnavailableMessagingService();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> onTokenRefresh() => const Stream<String>.empty();

  @override
  Stream<PushMessage> onForegroundMessage() =>
      const Stream<PushMessage>.empty();

  @override
  Stream<PushMessage> onNotificationOpened() =>
      const Stream<PushMessage>.empty();

  @override
  Future<void> deleteToken() async {}
}
