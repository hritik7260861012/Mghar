import 'model_utils.dart';

/// A saved property stored in `public.favorites` with per-user RLS isolation.
class FavoriteRecord {
  const FavoriteRecord({
    required this.propertyId,
    this.propertyTitle,
    this.city,
    this.coverImageUrl,
    this.monthlyRent,
    this.createdAt,
  });

  final String propertyId;
  final String? propertyTitle;
  final String? city;
  final String? coverImageUrl;
  final int? monthlyRent;
  final DateTime? createdAt;

  factory FavoriteRecord.fromMap(String propertyId, Map<String, dynamic> map) {
    return FavoriteRecord(
      propertyId: propertyId,
      propertyTitle: parseNullableString(map['propertyTitle']),
      city: parseNullableString(map['city']),
      coverImageUrl: parseNullableString(map['coverImageUrl']),
      monthlyRent: map['monthlyRent'] == null
          ? null
          : parseInt(map['monthlyRent']),
      createdAt: parseFirestoreDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
    'propertyId': propertyId,
    'propertyTitle': propertyTitle,
    'city': city,
    'coverImageUrl': coverImageUrl,
    'monthlyRent': monthlyRent,
  };
}
