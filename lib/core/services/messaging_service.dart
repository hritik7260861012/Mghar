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

/// In-app-only messaging used on the Supabase free tier.
///
/// Notifications are delivered through the `notifications` table and watched
/// in real time by the app. Remote push (FCM/APNs) would require a paid push
/// provider, so this implementation keeps the interface working without
/// claiming a device token. `requestPermission` returns true so the in-app
/// notification preference can still be toggled in Settings.
class SupabaseMessagingService implements MessagingService {
  SupabaseMessagingService();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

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
