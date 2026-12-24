import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/db_tables.dart';
import '../models/favorite_record.dart';
import '../models/property.dart';
import 'supabase_mappers.dart';

/// Supabase/Postgres access for public property discovery and per-user
/// favorites. All queries are constrained to approved listings for public pages.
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

class SupabasePropertyDataSource implements PropertyDataSource {
  SupabasePropertyDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, dynamic>>> fetchApproved({
    int limit = 12,
    PropertySearchCriteria criteria = const PropertySearchCriteria(),
  }) async {
    var query = _client
        .from(DbTables.properties)
        .select()
        .eq('status', PropertyStatus.approved.value);

    final city = criteria.city?.trim();
    if (city != null && city.isNotEmpty) {
      query = query.eq('city', city);
    }
    if (criteria.category != null) {
      query = query.eq('category', criteria.category!.value);
    }
    final maxRent = criteria.maxMonthlyRent;
    final rows = maxRent != null
        ? await query
              .lte('monthly_rent', maxRent)
              .order('monthly_rent', ascending: true)
              .limit(limit)
        : await query.order('created_at', ascending: false).limit(limit);
    final results = rowsToCamel(rows);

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
    final rows = await _client
        .from(DbTables.properties)
        .select()
        .eq('status', PropertyStatus.approved.value)
        .eq('is_featured', true)
        .order('created_at', ascending: false)
        .limit(limit);
    return rowsToCamel(rows);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchLatest({int limit = 6}) async {
    final rows = await _client
        .from(DbTables.properties)
        .select()
        .eq('status', PropertyStatus.approved.value)
        .order('created_at', ascending: false)
        .limit(limit);
    return rowsToCamel(rows);
  }

  @override
  Future<Map<String, dynamic>?> getProperty(String propertyId) async {
    final row = await _client
        .from(DbTables.properties)
        .select()
        .eq('id', propertyId)
        .maybeSingle();
    if (row == null) return null;
    return rowToCamel(row);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchOwnerProperties(
    String ownerId, {
    int limit = 50,
  }) async {
    final rows = await _client
        .from(DbTables.properties)
        .select()
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false)
        .limit(limit);
    return rowsToCamel(rows);
  }

  @override
  Future<int> countOwnerProperties(String ownerId) async {
    final response = await _client
        .from(DbTables.properties)
        .select('id')
        .eq('owner_id', ownerId)
        .count(CountOption.exact);
    return response.count;
  }

  @override
  Stream<List<Map<String, dynamic>>> watchFavorites(String uid) {
    return _client
        .from(DbTables.favorites)
        .stream(primaryKey: const <String>['user_id', 'property_id'])
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .map(
          (rows) => rows
              .map((row) {
                final camel = rowToCamel(row);
                return <String, dynamic>{'id': camel['propertyId'], ...camel};
              })
              .toList(growable: false),
        );
  }

  @override
  Future<void> addFavorite({
    required String uid,
    required FavoriteRecord favorite,
  }) async {
    final row = mapToRow(<String, dynamic>{...favorite.toMap(), 'userId': uid});
    row['created_at'] = DateTime.now().toUtc().toIso8601String();
    await _client
        .from(DbTables.favorites)
        .upsert(row, onConflict: 'user_id,property_id');
  }

  @override
  Future<void> removeFavorite({
    required String uid,
    required String propertyId,
  }) async {
    await _client
        .from(DbTables.favorites)
        .delete()
        .eq('user_id', uid)
        .eq('property_id', propertyId);
  }
}
