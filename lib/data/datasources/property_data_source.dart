import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../models/favorite_record.dart';
import '../models/property.dart';

/// Firestore access for public property discovery and per-user favorites.
/// All queries are constrained to approved listings for public pages.
abstract interface class PropertyDataSource {
  Future<List<Map<String, dynamic>>> fetchApproved({
    int limit = 12,
    PropertySearchCriteria criteria = const PropertySearchCriteria(),
  });
  Future<List<Map<String, dynamic>>> fetchFeatured({int limit = 6});
  Future<List<Map<String, dynamic>>> fetchLatest({int limit = 6});
  Future<Map<String, dynamic>?> getProperty(String propertyId);
  Future<List<Map<String, dynamic>>> fetchOwnerProperties(
    String ownerId, {
    int limit = 50,
  });
  Future<int> countOwnerProperties(String ownerId);
  Stream<List<Map<String, dynamic>>> watchFavorites(String uid);
  Future<void> addFavorite({
    required String uid,
    required FavoriteRecord favorite,
  });
  Future<void> removeFavorite({
    required String uid,
    required String propertyId,
  });
}

class FirebasePropertyDataSource implements PropertyDataSource {
  FirebasePropertyDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _properties =>
      _firestore.collection(FirestorePaths.properties);

  @override
  Future<List<Map<String, dynamic>>> fetchApproved({
    int limit = 12,
    PropertySearchCriteria criteria = const PropertySearchCriteria(),
  }) async {
    Query<Map<String, dynamic>> query = _properties.where(
      'status',
      isEqualTo: PropertyStatus.approved.value,
    );

    final city = criteria.city?.trim();
    if (city != null && city.isNotEmpty) {
      query = query.where('city', isEqualTo: city);
    }
    if (criteria.category != null) {
      query = query.where('category', isEqualTo: criteria.category!.value);
    }
    if (criteria.maxMonthlyRent != null) {
      query = query.where(
        'monthlyRent',
        isLessThanOrEqualTo: criteria.maxMonthlyRent,
      );
      query = query.orderBy('monthlyRent', descending: false);
    } else {
      query = query.orderBy('createdAt', descending: true);
    }

    final snapshot = await query.limit(limit).get();
    final results = snapshot.docs
        .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
        .toList(growable: false);

    final freeText = criteria.query?.trim().toLowerCase();
    if (freeText == null || freeText.isEmpty) return results;
    return results
        .where((map) {
          final title = (map['title'] ?? '').toString().toLowerCase();
          final locality = (map['locality'] ?? '').toString().toLowerCase();
          return title.contains(freeText) || locality.contains(freeText);
        })
        .toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchFeatured({int limit = 6}) async {
    final snapshot = await _properties
        .where('status', isEqualTo: PropertyStatus.approved.value)
        .where('isFeatured', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return _toMaps(snapshot);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchLatest({int limit = 6}) async {
    final snapshot = await _properties
        .where('status', isEqualTo: PropertyStatus.approved.value)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return _toMaps(snapshot);
  }

  @override
  Future<Map<String, dynamic>?> getProperty(String propertyId) async {
    final snapshot = await _properties.doc(propertyId).get();
    final data = snapshot.data();
    if (data == null) return null;
    return <String, dynamic>{'id': snapshot.id, ...data};
  }

  @override
  Future<List<Map<String, dynamic>>> fetchOwnerProperties(
    String ownerId, {
    int limit = 50,
  }) async {
    final snapshot = await _properties
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return _toMaps(snapshot);
  }

  @override
  Future<int> countOwnerProperties(String ownerId) async {
    final snapshot = await _properties
        .where('ownerId', isEqualTo: ownerId)
        .count()
        .get();
    return snapshot.count ?? 0;
  }

  @override
  Stream<List<Map<String, dynamic>>> watchFavorites(String uid) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('favorites')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
              .toList(growable: false),
        );
  }

  @override
  Future<void> addFavorite({
    required String uid,
    required FavoriteRecord favorite,
  }) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('favorites')
        .doc(favorite.propertyId)
        .set(<String, dynamic>{
          ...favorite.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
  }

  @override
  Future<void> removeFavorite({
    required String uid,
    required String propertyId,
  }) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('favorites')
        .doc(propertyId)
        .delete();
  }

  List<Map<String, dynamic>> _toMaps(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
        .toList(growable: false);
  }
}
