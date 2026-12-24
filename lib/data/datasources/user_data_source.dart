import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/db_tables.dart';
import '../models/app_user.dart';
import '../models/public_profile.dart';
import '../models/user_role.dart';
import 'supabase_mappers.dart';

/// Supabase/Postgres access for private account profiles. Repositories own all
/// mapping, validation and authorization decisions; this class only performs
/// the raw reads and writes.
abstract interface class UserDataSource {
  Future<Map<String, dynamic>?> getUser(String uid);
  Stream<Map<String, dynamic>?> watchUser(String uid);
  Future<void> createUserWithPublicProfile({
    required AppUser user,
    required PublicProfile publicProfile,
  });
  Future<void> updateSelfFields(String uid, Map<String, dynamic> fields);
  Future<void> updatePhone(String uid, String phone);
  Future<void> saveDeviceToken({
    required String uid,
    required String tokenId,
    required String token,
    required String platform,
  });
  Future<void> deleteDeviceToken({
    required String uid,
    required String tokenId,
  });
  Future<List<AppUser>> listUsers({int limit = 50});
}

class SupabaseUserDataSource implements UserDataSource {
  SupabaseUserDataSource(this._client);

  final SupabaseClient _client;

  static const String _profileColumns =
      'id, full_name, email, phone, role, preferred_language, '
      'profile_image_url, account_status, email_verified, phone_verified, '
      'created_at, updated_at';

  @override
  Future<Map<String, dynamic>?> getUser(String uid) async {
    final row = await _client
        .from(DbTables.profiles)
        .select(_profileColumns)
        .eq('id', uid)
        .maybeSingle();
    if (row == null) return null;
    return rowToCamel(row);
  }

  @override
  Stream<Map<String, dynamic>?> watchUser(String uid) {
    return _client
        .from(DbTables.profiles)
        .stream(primaryKey: const <String>['id'])
        .eq('id', uid)
        .map((rows) => rows.isEmpty ? null : rowToCamel(rows.first));
  }

  @override
  Future<void> createUserWithPublicProfile({
    required AppUser user,
    required PublicProfile publicProfile,
  }) async {
    // Profile creation is a SECURITY DEFINER workflow: it derives email from
    // auth.users, limits roles to renter/owner and creates both rows atomically.
    await _client.rpc(
      'create_my_profile',
      params: <String, dynamic>{
        'p_full_name': user.fullName.trim(),
        'p_role': user.role.value,
        'p_preferred_language': user.preferredLanguage.code,
        'p_phone': user.phone,
        'p_profile_image_url': publicProfile.profileImageUrl,
      },
    );
  }

  @override
  Future<void> updateSelfFields(String uid, Map<String, dynamic> fields) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final row = <String, dynamic>{
      if (fields.containsKey('fullName'))
        'full_name': (fields['fullName'] as String?)?.trim(),
      if (fields.containsKey('preferredLanguage'))
        'preferred_language': fields['preferredLanguage'],
      if (fields.containsKey('profileImageUrl'))
        'profile_image_url': fields['profileImageUrl'],
      if (fields.containsKey('phone')) 'phone': fields['phone'],
      'updated_at': now,
    };
    await _client.from(DbTables.profiles).update(row).eq('id', uid);

    // Keep the public profile display name in sync without exposing private
    // fields. Triggers restrict updates to display-related columns.
    final displayName = fields['fullName'];
    if (displayName is String && displayName.trim().isNotEmpty) {
      await _client
          .from(DbTables.publicProfiles)
          .update(<String, dynamic>{
            'display_name': displayName.trim(),
            'updated_at': now,
          })
          .eq('id', uid);
    }
  }

  @override
  Future<void> updatePhone(String uid, String phone) async {
    await _client
        .from(DbTables.profiles)
        .update(<String, dynamic>{
          'phone': phone,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', uid);
  }

  @override
  Future<void> saveDeviceToken({
    required String uid,
    required String tokenId,
    required String token,
    required String platform,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _client.from(DbTables.devices).upsert(<String, dynamic>{
      'user_id': uid,
      'token_id': tokenId,
      'platform': platform,
      'token': token,
      'created_at': now,
      'updated_at': now,
    }, onConflict: 'user_id,token_id');
  }

  @override
  Future<void> deleteDeviceToken({
    required String uid,
    required String tokenId,
  }) async {
    await _client
        .from(DbTables.devices)
        .delete()
        .eq('user_id', uid)
        .eq('token_id', tokenId);
  }

  @override
  Future<List<AppUser>> listUsers({int limit = 50}) async {
    final rows = await _client
        .from(DbTables.profiles)
        .select(_profileColumns)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows
        .map((row) {
          final camel = rowToCamel(row);
          return AppUser.fromMap('${camel['id']}', camel);
        })
        .toList(growable: false);
  }
}

/// Helper shared with repositories and docs. Device id is sanitized/truncated
/// for Postgres key safety while the raw token is stored in `token`.
String deviceDocumentId(String token) {
  final safe = token.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  return safe.length <= 120 ? safe : safe.substring(0, 120);
}

/// Normalized platform label accepted by the devices table check constraint.
String devicePlatformName() {
  if (kIsWeb) return 'web';
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => 'other',
  };
}

/// Reserved for future server-side mapping of account status values.
AccountStatus accountStatusFromUserMap(Map<String, dynamic> map) =>
    AccountStatus.parse(map['accountStatus']);
