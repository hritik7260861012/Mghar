import 'model_utils.dart';

enum SupportRequestStatus {
  open('open'),
  inProgress('inProgress'),
  resolved('resolved'),
  closed('closed');

  const SupportRequestStatus(this.value);

  final String value;

  static SupportRequestStatus parse(Object? raw) {
    if (raw is SupportRequestStatus) return raw;
    if (raw is String) {
      for (final status in SupportRequestStatus.values) {
        if (status.value == raw) return status;
      }
    }
    return SupportRequestStatus.open;
  }
}

class SupportRequest {
  const SupportRequest({
    required this.id,
    required this.uid,
    required this.subject,
    required this.message,
    this.status = SupportRequestStatus.open,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String uid;
  final String subject;
  final String message;
  final SupportRequestStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory SupportRequest.fromMap(String id, Map<String, dynamic> map) {
    return SupportRequest(
      id: id,
      uid: parseNullableString(map['uid']) ?? '',
      subject: parseNullableString(map['subject']) ?? '',
      message: parseNullableString(map['message']) ?? '',
      status: SupportRequestStatus.parse(map['status']),
      createdAt: parseFirestoreDate(map['createdAt']),
      updatedAt: parseFirestoreDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateMap() => <String, dynamic>{
    'uid': uid,
    'subject': subject.trim(),
    'message': message.trim(),
    'status': SupportRequestStatus.open.value,
  };
}
