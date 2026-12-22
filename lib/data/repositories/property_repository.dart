import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/utils/property_validator.dart';
import '../../core/utils/validators.dart';
import '../datasources/callable_data_source.dart';
import '../datasources/property_data_source.dart';
import '../models/favorite_record.dart';
import '../models/property.dart';

abstract interface class PropertyRepository {
  Future<List<Property>> featured({int limit = 6});
  Future<List<Property>> latest({int limit = 6});
  Future<List<Property>> search(
    PropertySearchCriteria criteria, {
    int limit = 12,
  });
  Future<Property?> getById(String propertyId);
  Future<List<Property>> ownerProperties(String ownerId, {int limit = 50});
  Future<int> countOwnerProperties(String ownerId);
  Future<PropertySaveResult> saveProperty({
    String? propertyId,
    required PropertyDraft draft,
    required bool submitForReview,
  });
  Future<void> deleteProperty(String propertyId);
  Stream<List<FavoriteRecord>> watchFavorites(String uid);
  Future<void> addFavorite({required String uid, required Property property});
  Future<void> removeFavorite({
    required String uid,
    required String propertyId,
  });
}

class FirebasePropertyRepository implements PropertyRepository {
  FirebasePropertyRepository(this._dataSource, this._callables);

  final PropertyDataSource _dataSource;
  final CallableDataSource _callables;

  @override
  Future<List<Property>> featured({int limit = 6}) async {
    try {
      final maps = await _dataSource.fetchFeatured(limit: limit);
      return _map(maps);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<List<Property>> latest({int limit = 6}) async {
    try {
      final maps = await _dataSource.fetchLatest(limit: limit);
      return _map(maps);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<List<Property>> search(
    PropertySearchCriteria criteria, {
    int limit = 12,
  }) async {
    try {
      final maps = await _dataSource.fetchApproved(
        limit: limit,
        criteria: criteria,
      );
      return _map(maps);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<Property?> getById(String propertyId) async {
    try {
      final map = await _dataSource.getProperty(propertyId);
      if (map == null) return null;
      final id = (map['id'] ?? propertyId).toString();
      return Property.fromMap(id, map);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<List<Property>> ownerProperties(
    String ownerId, {
    int limit = 50,
  }) async {
    try {
      final maps = await _dataSource.fetchOwnerProperties(
        ownerId,
        limit: limit,
      );
      return _map(maps);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<int> countOwnerProperties(String ownerId) async {
    try {
      return await _dataSource.countOwnerProperties(ownerId);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<PropertySaveResult> saveProperty({
    String? propertyId,
    required PropertyDraft draft,
    required bool submitForReview,
  }) async {
    try {
      if (propertyId != null && !isValidPropertyId(propertyId)) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      final errors = PropertyDraftValidator.validate(
        title: draft.title,
        description: draft.description,
        city: draft.city,
        state: draft.state,
        locality: draft.locality,
        addressLine: draft.addressLine,
        landmark: draft.landmark,
        pinCode: draft.pinCode,
        monthlyRent: draft.monthlyRent.toString(),
        deposit: draft.deposit.toString(),
        latitude: draft.latitude?.toString(),
        longitude: draft.longitude?.toString(),
        imageCount: draft.imageUrls.length,
        requireImage: submitForReview,
      );
      if (errors.isNotEmpty) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      final result = await _callables.call('saveProperty', <String, dynamic>{
        'propertyId': ?propertyId,
        'property': draft.toCallableMap(),
        'submitForReview': submitForReview,
      });
      return PropertySaveResult(
        propertyId: (result['propertyId'] ?? propertyId ?? '').toString(),
        status: PropertyStatus.parse(result['status']),
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> deleteProperty(String propertyId) async {
    try {
      if (!isValidPropertyId(propertyId)) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      await _callables.call('deleteProperty', <String, dynamic>{
        'propertyId': propertyId,
      });
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Stream<List<FavoriteRecord>> watchFavorites(String uid) {
    return _dataSource
        .watchFavorites(uid)
        .map(
          (maps) => maps
              .map(
                (map) =>
                    FavoriteRecord.fromMap((map['id'] ?? '').toString(), map),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<void> addFavorite({
    required String uid,
    required Property property,
  }) async {
    try {
      await _dataSource.addFavorite(
        uid: uid,
        favorite: FavoriteRecord(
          propertyId: property.id,
          propertyTitle: property.title,
          city: property.city,
          coverImageUrl: property.imageUrls.isEmpty
              ? null
              : property.imageUrls.first,
          monthlyRent: property.monthlyRent,
        ),
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> removeFavorite({
    required String uid,
    required String propertyId,
  }) async {
    try {
      await _dataSource.removeFavorite(uid: uid, propertyId: propertyId);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  List<Property> _map(List<Map<String, dynamic>> maps) {
    return maps
        .map((map) => Property.fromMap((map['id'] ?? '').toString(), map))
        .toList(growable: false);
  }
}

class UnavailablePropertyRepository implements PropertyRepository {
  const UnavailablePropertyRepository();

  Future<List<Property>> _empty() async => const <Property>[];

  @override
  Future<List<Property>> featured({int limit = 6}) => _empty();

  @override
  Future<List<Property>> latest({int limit = 6}) => _empty();

  @override
  Future<List<Property>> search(
    PropertySearchCriteria criteria, {
    int limit = 12,
  }) async => const <Property>[];

  @override
  Future<Property?> getById(String propertyId) async => null;

  @override
  Future<List<Property>> ownerProperties(String ownerId, {int limit = 50}) =>
      _empty();

  @override
  Future<int> countOwnerProperties(String ownerId) async => 0;

  @override
  Future<PropertySaveResult> saveProperty({
    String? propertyId,
    required PropertyDraft draft,
    required bool submitForReview,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<void> deleteProperty(String propertyId) async =>
      throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Stream<List<FavoriteRecord>> watchFavorites(String uid) =>
      Stream<List<FavoriteRecord>>.value(const <FavoriteRecord>[]);

  @override
  Future<void> addFavorite({
    required String uid,
    required Property property,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<void> removeFavorite({
    required String uid,
    required String propertyId,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);
}

/// Shared helper so controllers can validate search input consistently.
bool isValidRentFilter(String? raw) {
  if (raw == null || raw.trim().isEmpty) return true;
  final value = int.tryParse(raw.trim());
  return value != null && value >= 0 && value <= 10000000;
}

/// Keeps the repository from accepting obviously malformed ids.
bool isValidPropertyId(String id) => Validators.maxLength(id, 128) == null;
