import 'model_utils.dart';

enum NotificationType {
  system('system'),
  account('account'),
  property('property'),
  booking('booking'),
  verification('verification'),
  support('support');

  const NotificationType(this.value);

  final String value;

  static NotificationType parse(Object? raw) {
    if (raw is NotificationType) return raw;
    if (raw is String) {
      for (final type in NotificationType.values) {
        if (type.value == raw) return type;
      }
    }
    return NotificationType.system;
  }
}

/// Private, per-user notification stored at
/// `users/{uid}/notifications/{notificationId}`.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.type = NotificationType.system,
    this.isRead = false,
    this.createdAt,
    this.data = const <String, dynamic>{},
  });

  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final DateTime? createdAt;
  final Map<String, dynamic> data;

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      title: parseNullableString(map['title']) ?? '',
      body: parseNullableString(map['body']) ?? '',
      type: NotificationType.parse(map['type']),
      isRead: parseBool(map['isRead']),
      createdAt: parseFirestoreDate(map['createdAt']),
      data: parseMap(map['data']),
    );
  }
}
