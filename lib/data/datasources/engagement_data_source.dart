import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/db_tables.dart';
import '../models/support_request.dart';
import 'supabase_mappers.dart';

abstract interface class NotificationDataSource {
  Stream<List<Map<String, dynamic>>> watchUserNotifications(String uid);
  Future<void> markRead({required String uid, required String id});
  Future<void> markAllRead(String uid);
}

class SupabaseNotificationDataSource implements NotificationDataSource {
  SupabaseNotificationDataSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<List<Map<String, dynamic>>> watchUserNotifications(String uid) {
    return _client
        .from(DbTables.notifications)
        .stream(primaryKey: const <String>['id'])
        .eq('user_id', uid)
        .order('created_at', ascending: false)
        .limit(50)
        .map(rowsToCamel);
  }

  @override
  Future<void> markRead({required String uid, required String id}) async {
    await _client
        .from(DbTables.notifications)
        .update(<String, dynamic>{
          'is_read': true,
          'read_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .eq('user_id', uid);
  }

  @override
  Future<void> markAllRead(String uid) async {
    await _client
        .from(DbTables.notifications)
        .update(<String, dynamic>{
          'is_read': true,
          'read_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('user_id', uid)
        .eq('is_read', false);
  }
}

abstract interface class SupportDataSource {
  Future<String> createSupportRequest(SupportRequest request);
}

class SupabaseSupportDataSource implements SupportDataSource {
  SupabaseSupportDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<String> createSupportRequest(SupportRequest request) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final row = await _client
        .from(DbTables.supportRequests)
        .insert(<String, dynamic>{
          'uid': request.uid,
          'subject': request.subject.trim(),
          'message': request.message.trim(),
          'status': 'open',
          'created_at': now,
          'updated_at': now,
        })
        .select('id')
        .single();
    return '${row['id']}';
  }
}

/// Admin-facing reads permitted by RLS only when the caller's private profile
/// has `role = 'admin'`.
abstract interface class AdminDataSource {
  Future<int> countUsers();
  Future<int> countPendingProperties();
  Future<int> countPendingVerifications();
  Future<int> countOpenReports();
  Future<List<Map<String, dynamic>>> fetchPendingProperties({int limit = 25});
  Future<List<Map<String, dynamic>>> fetchPendingVerifications({
    int limit = 25,
  });
  Future<List<Map<String, dynamic>>> fetchOpenReports({int limit = 25});
  Future<List<Map<String, dynamic>>> fetchAuditLogs({int limit = 25});
}

class SupabaseAdminDataSource implements AdminDataSource {
  SupabaseAdminDataSource(this._client);

  final SupabaseClient _client;

  Future<int> _count(String table, {String? column, String? equals}) async {
    var query = _client.from(table).select('id');
    if (column != null && equals != null) {
      query = query.eq(column, equals);
    }
    final response = await query.count(CountOption.exact);
    return response.count;
  }

  @override
  Future<int> countUsers() => _count(DbTables.profiles);

  @override
  Future<int> countPendingProperties() =>
      _count(DbTables.properties, column: 'status', equals: 'pendingApproval');

  @override
  Future<int> countPendingVerifications() =>
      _count(DbTables.ownerVerifications, column: 'status', equals: 'pending');

  @override
  Future<int> countOpenReports() =>
      _count(DbTables.propertyReports, column: 'status', equals: 'open');

  @override
  Future<List<Map<String, dynamic>>> fetchPendingProperties({
    int limit = 25,
  }) async {
    final rows = await _client
        .from(DbTables.properties)
        .select()
        .eq('status', 'pendingApproval')
        .order('created_at', ascending: false)
        .limit(limit);
    return rowsToCamel(rows);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPendingVerifications({
    int limit = 25,
  }) async {
    final rows = await _client
        .from(DbTables.ownerVerifications)
        .select()
        .eq('status', 'pending')
        .order('submitted_at', ascending: false)
        .limit(limit);
    return rowsToCamel(rows);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchOpenReports({int limit = 25}) async {
    final rows = await _client
        .from(DbTables.propertyReports)
        .select()
        .eq('status', 'open')
        .order('created_at', ascending: false)
        .limit(limit);
    return rowsToCamel(rows);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAuditLogs({int limit = 25}) async {
    final rows = await _client
        .from(DbTables.adminAuditLogs)
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return rowsToCamel(rows);
  }
}
