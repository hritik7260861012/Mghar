import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/db_tables.dart';
import 'supabase_mappers.dart';

/// Postgres read access for the signed-in owner's own verification record.
/// Submission and review are trusted SECURITY DEFINER RPC workflows.
abstract interface class VerificationDataSource {
  Future<Map<String, dynamic>?> getVerification(String uid);
}

class SupabaseVerificationDataSource implements VerificationDataSource {
  SupabaseVerificationDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<Map<String, dynamic>?> getVerification(String uid) async {
    final row = await _client
        .from(DbTables.ownerVerifications)
        .select()
        .eq('id', uid)
        .maybeSingle();
    if (row == null) return null;
    return rowToCamel(row);
  }
}
