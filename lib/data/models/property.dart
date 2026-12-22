import '../../core/localization/app_localizations.dart';
import 'model_utils.dart';

enum PropertyCategory {
  room('room'),
  pg('pg'),
  flat('flat'),
  hostel('hostel');

  const PropertyCategory(this.value);

  final String value;

  static PropertyCategory? tryParse(Object? raw) {
    if (raw is PropertyCategory) return raw;
    if (raw is! String) return null;
    for (final category in PropertyCategory.values) {
      if (category.value == raw.trim().toLowerCase()) return category;
    }
    return null;
  }

  static PropertyCategory parse(Object? raw) =>
      tryParse(raw) ?? PropertyCategory.room;
}

enum FurnishingStatus {
  unfurnished('unfurnished'),
  semiFurnished('semiFurnished'),
  furnished('furnished');

  const FurnishingStatus(this.value);

  final String value;

  static FurnishingStatus parse(Object? raw) {
    if (raw is FurnishingStatus) return raw;
    if (raw is String) {
      for (final status in FurnishingStatus.values) {
        if (status.value == raw) return status;
      }
    }
    return FurnishingStatus.unfurnished;
  }
}

/// Moderation lifecycle for a listing. Only `approved` properties are shown in
/// public discovery.
enum PropertyStatus {
  draft('draft'),
  pendingApproval('pendingApproval'),
  approved('approved'),
  rejected('rejected'),
  archived('archived'),
  rented('rented');

  const PropertyStatus(this.value);

  final String value;

  static PropertyStatus parse(Object? raw) {
    if (raw is PropertyStatus) return raw;
    if (raw is String) {
      for (final status in PropertyStatus.values) {
        if (status.value == raw) return status;
      }
    }
    return PropertyStatus.draft;
  }

  bool get isPubliclyVisible => this == PropertyStatus.approved;
}

/// Phase 1 property foundation compatible with the Phase 2 listing workflow.
/// No fabricated listings are created anywhere in the application.
class Property {
  const Property({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.category,
    required this.city,
    required this.state,
    required this.locality,
    this.addressLine,
    this.landmark,
    this.pinCode,
    this.latitude,
    this.longitude,
    required this.monthlyRent,
    this.deposit = 0,
    this.furnishing = FurnishingStatus.unfurnished,
    this.imageUrls = const <String>[],
    this.status = PropertyStatus.draft,
    this.isFeatured = false,
    this.ownerVerified = false,
    this.availableFrom,
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
    this.rejectionReason,
  });

  final String id;
  final String ownerId;
  final String title;
  final String description;
  final PropertyCategory category;
  final String city;
  final String state;
  final String locality;
  final String? addressLine;
  final String? landmark;
  final String? pinCode;
  final double? latitude;
  final double? longitude;
  final int monthlyRent;
  final int deposit;
  final FurnishingStatus furnishing;
  final List<String> imageUrls;
  final PropertyStatus status;
  final bool isFeatured;
  final bool ownerVerified;
  final DateTime? availableFrom;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? publishedAt;
  final String? rejectionReason;

  bool get hasLocation => latitude != null && longitude != null;

  String get displayLocation {
    final parts = <String>[
      if (locality.isNotEmpty) locality,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
    ];
    return parts.join(', ');
  }

  factory Property.fromMap(String id, Map<String, dynamic> map) {
    return Property(
      id: id,
      ownerId: parseNullableString(map['ownerId']) ?? '',
      title: parseNullableString(map['title']) ?? '',
      description: parseNullableString(map['description']) ?? '',
      category: PropertyCategory.parse(map['category']),
      city: parseNullableString(map['city']) ?? '',
      state: parseNullableString(map['state']) ?? '',
      locality: parseNullableString(map['locality']) ?? '',
      addressLine: parseNullableString(map['addressLine']),
      landmark: parseNullableString(map['landmark']),
      pinCode: parseNullableString(map['pinCode']),
      latitude: parseNullableDouble(map['latitude']),
      longitude: parseNullableDouble(map['longitude']),
      monthlyRent: parseInt(map['monthlyRent']),
      deposit: parseInt(map['deposit']),
      furnishing: FurnishingStatus.parse(map['furnishing']),
      imageUrls: parseStringList(map['imageUrls']),
      status: PropertyStatus.parse(map['status']),
      isFeatured: parseBool(map['isFeatured']),
      ownerVerified: parseBool(map['ownerVerified']),
      availableFrom: parseFirestoreDate(map['availableFrom']),
      createdAt: parseFirestoreDate(map['createdAt']),
      updatedAt: parseFirestoreDate(map['updatedAt']),
      publishedAt: parseFirestoreDate(map['publishedAt']),
      rejectionReason: parseNullableString(map['rejectionReason']),
    );
  }

  /// Used by Phase 2 tooling; documented here so the contract is stable.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'ownerId': ownerId,
      'title': title.trim(),
      'description': description.trim(),
      'category': category.value,
      'city': city.trim(),
      'state': state.trim(),
      'locality': locality.trim(),
      'addressLine': addressLine,
      'landmark': landmark,
      'pinCode': pinCode,
      'latitude': latitude,
      'longitude': longitude,
      'monthlyRent': monthlyRent,
      'deposit': deposit,
      'furnishing': furnishing.value,
      'imageUrls': imageUrls,
      'status': status.value,
      'isFeatured': isFeatured,
      'ownerVerified': ownerVerified,
      'availableFrom': availableFrom,
    };
  }
}

/// Client-writable listing payload sent to the trusted `saveProperty`
/// callable. Server-managed fields (status, ownerId, isFeatured, ownerVerified,
/// publishedAt, moderation metadata) are intentionally absent.
class PropertyDraft {
  const PropertyDraft({
    required this.title,
    required this.description,
    required this.category,
    required this.city,
    required this.state,
    required this.locality,
    this.addressLine,
    this.landmark,
    this.pinCode,
    this.latitude,
    this.longitude,
    required this.monthlyRent,
    this.deposit = 0,
    this.furnishing = FurnishingStatus.unfurnished,
    this.imageUrls = const <String>[],
    this.availableFrom,
  });

  factory PropertyDraft.fromProperty(Property property) {
    return PropertyDraft(
      title: property.title,
      description: property.description,
      category: property.category,
      city: property.city,
      state: property.state,
      locality: property.locality,
      addressLine: property.addressLine,
      landmark: property.landmark,
      pinCode: property.pinCode,
      latitude: property.latitude,
      longitude: property.longitude,
      monthlyRent: property.monthlyRent,
      deposit: property.deposit,
      furnishing: property.furnishing,
      imageUrls: property.imageUrls,
      availableFrom: property.availableFrom,
    );
  }

  final String title;
  final String description;
  final PropertyCategory category;
  final String city;
  final String state;
  final String locality;
  final String? addressLine;
  final String? landmark;
  final String? pinCode;
  final double? latitude;
  final double? longitude;
  final int monthlyRent;
  final int deposit;
  final FurnishingStatus furnishing;
  final List<String> imageUrls;
  final DateTime? availableFrom;

  Map<String, dynamic> toCallableMap() {
    return <String, dynamic>{
      'title': title.trim(),
      'description': description.trim(),
      'category': category.value,
      'city': city.trim(),
      'state': state.trim(),
      'locality': locality.trim(),
      'addressLine': _nullableTrim(addressLine),
      'landmark': _nullableTrim(landmark),
      'pinCode': _nullableTrim(pinCode),
      'latitude': latitude,
      'longitude': longitude,
      'monthlyRent': monthlyRent,
      'deposit': deposit,
      'furnishing': furnishing.value,
      'imageUrls': imageUrls,
      'availableFrom': availableFrom?.toUtc().toIso8601String(),
    };
  }

  static String? _nullableTrim(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

/// Result of a trusted listing save (create or update).
class PropertySaveResult {
  const PropertySaveResult({required this.propertyId, required this.status});

  final String propertyId;
  final PropertyStatus status;
}

/// Search criteria for public discovery. Empty values mean "any".
class PropertySearchCriteria {
  const PropertySearchCriteria({
    this.city,
    this.category,
    this.maxMonthlyRent,
    this.query,
  });

  final String? city;
  final PropertyCategory? category;
  final int? maxMonthlyRent;
  final String? query;

  PropertySearchCriteria copyWith({
    String? city,
    PropertyCategory? category,
    int? maxMonthlyRent,
    String? query,
    bool clearCity = false,
    bool clearCategory = false,
    bool clearBudget = false,
  }) {
    return PropertySearchCriteria(
      city: clearCity ? null : (city ?? this.city),
      category: clearCategory ? null : (category ?? this.category),
      maxMonthlyRent: clearBudget
          ? null
          : (maxMonthlyRent ?? this.maxMonthlyRent),
      query: query ?? this.query,
    );
  }

  Map<String, String> toQueryParameters() => <String, String>{
    if (city != null && city!.trim().isNotEmpty) 'city': city!.trim(),
    if (category != null) 'category': category!.value,
    if (maxMonthlyRent != null) 'maxRent': maxMonthlyRent.toString(),
    if (query != null && query!.trim().isNotEmpty) 'q': query!.trim(),
  };

  static PropertySearchCriteria fromQueryParameters(
    Map<String, String> params,
  ) {
    return PropertySearchCriteria(
      city: params['city'],
      category: PropertyCategory.tryParse(params['category']),
      maxMonthlyRent: int.tryParse(params['maxRent'] ?? ''),
      query: params['q'],
    );
  }
}

extension PropertyCategoryL10n on PropertyCategory {
  String label(AppLocalizations l10n) => switch (this) {
    PropertyCategory.room => l10n.categoryRoom,
    PropertyCategory.pg => l10n.categoryPg,
    PropertyCategory.flat => l10n.categoryFlat,
    PropertyCategory.hostel => l10n.categoryHostel,
  };

  String pluralLabel(AppLocalizations l10n) => switch (this) {
    PropertyCategory.room => l10n.categoryRoomPlural,
    PropertyCategory.pg => l10n.categoryPgPlural,
    PropertyCategory.flat => l10n.categoryFlatPlural,
    PropertyCategory.hostel => l10n.categoryHostelPlural,
  };
}
