import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';

/// Narrow boundary over trusted RPC workflows so repositories can be
/// unit-tested and screens never import the Supabase SDK.
///
/// Repositories call the historical camelCase workflow names; this adapter
/// maps them to snake_case Postgres functions and their `p_`-prefixed
/// parameter names (see supabase/migrations/0001_init.sql).
abstract interface class CallableDataSource {
  Future<Map<String, dynamic>> call(String name, Map<String, dynamic> data);
}

class SupabaseRpcDataSource implements CallableDataSource {
  SupabaseRpcDataSource(this._client);

  final SupabaseClient _client;

  static const Map<String, String> _rpcNames = <String, String>{
    'saveProperty': 'save_property',
    'deleteProperty': 'delete_property',
    'moderateProperty': 'moderate_property',
    'submitOwnerVerification': 'submit_owner_verification',
    'reviewOwnerVerification': 'review_owner_verification',
    'broadcastNotification': 'broadcast_notification',
    'deleteMyAccount': 'delete_my_account',
  };

  static const Map<String, Map<String, String>> _paramNames =
      <String, Map<String, String>>{
        'saveProperty': <String, String>{
          'propertyId': 'p_property_id',
          'property': 'p_property_data',
          'submitForReview': 'p_submit_for_review',
        },
        'deleteProperty': <String, String>{'propertyId': 'p_property_id'},
        'moderateProperty': <String, String>{
          'propertyId': 'p_property_id',
          'decision': 'p_decision',
          'reason': 'p_reason',
        },
        'submitOwnerVerification': <String, String>{
          'documentPaths': 'p_document_paths',
        },
        'reviewOwnerVerification': <String, String>{
          'uid': 'p_target_uid',
          'decision': 'p_decision',
          'notes': 'p_notes',
        },
        'broadcastNotification': <String, String>{
          'title': 'p_title',
          'body': 'p_body',
        },
        'deleteMyAccount': <String, String>{},
      };

  @override
  Future<Map<String, dynamic>> call(
    String name,
    Map<String, dynamic> data,
  ) async {
    final rpcName = _rpcNames[name];
    if (rpcName == null) {
      throw AppException(
        AppErrorCode.unknown,
        debugMessage: 'Unknown RPC workflow: $name',
      );
    }
    final mapping = _paramNames[name] ?? const <String, String>{};
    final params = <String, dynamic>{
      for (final entry in data.entries)
        if (entry.value != null) (mapping[entry.key] ?? entry.key): entry.value,
    };
    final raw = await _client.rpc(rpcName, params: params);
    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry<String, dynamic>(key.toString(), value),
      );
    }
    return <String, dynamic>{};
  }
}
