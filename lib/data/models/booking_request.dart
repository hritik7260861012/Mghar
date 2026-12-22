import 'model_utils.dart';

enum BookingStatus {
  pending('pending'),
  accepted('accepted'),
  declined('declined'),
  cancelled('cancelled'),
  completed('completed');

  const BookingStatus(this.value);

  final String value;

  static BookingStatus parse(Object? raw) {
    if (raw is BookingStatus) return raw;
    if (raw is String) {
      for (final status in BookingStatus.values) {
        if (status.value == raw) return status;
      }
    }
    return BookingStatus.pending;
  }
}

/// Phase 3 foundation only. MGARH never collects rent, deposits or booking
/// payments; a booking request is simply a structured introduction.
class BookingRequest {
  const BookingRequest({
    required this.id,
    required this.propertyId,
    required this.renterId,
    required this.ownerId,
    this.propertyTitle,
    this.message,
    this.status = BookingStatus.pending,
    this.preferredMoveInDate,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String propertyId;
  final String renterId;
  final String ownerId;
  final String? propertyTitle;
  final String? message;
  final BookingStatus status;
  final DateTime? preferredMoveInDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory BookingRequest.fromMap(String id, Map<String, dynamic> map) {
    return BookingRequest(
      id: id,
      propertyId: parseNullableString(map['propertyId']) ?? '',
      renterId: parseNullableString(map['renterId']) ?? '',
      ownerId: parseNullableString(map['ownerId']) ?? '',
      propertyTitle: parseNullableString(map['propertyTitle']),
      message: parseNullableString(map['message']),
      status: BookingStatus.parse(map['status']),
      preferredMoveInDate: parseFirestoreDate(map['preferredMoveInDate']),
      createdAt: parseFirestoreDate(map['createdAt']),
      updatedAt: parseFirestoreDate(map['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateMap() => <String, dynamic>{
    'propertyId': propertyId,
    'renterId': renterId,
    'ownerId': ownerId,
    'propertyTitle': propertyTitle,
    'message': message,
    'status': BookingStatus.pending.value,
    'preferredMoveInDate': preferredMoveInDate,
  };
}
