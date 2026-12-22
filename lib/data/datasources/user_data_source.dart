import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/firestore_paths.dart';
import '../models/app_user.dart';
import '../models/public_profile.dart';
import '../models/user_role.dart';

/// Firestore access for private account documents. Repositories own all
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

class FirebaseUserDataSource implements UserDataSource {
  FirebaseUserDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<Map<String, dynamic>?> getUser(String uid) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .get();
    return snapshot.data();
  }

  @override
  Stream<Map<String, dynamic>?> watchUser(String uid) {
    return _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .snapshots()
        .map((snapshot) => snapshot.data());
  }

  @override
  Future<void> createUserWithPublicProfile({
    required AppUser user,
    required PublicProfile publicProfile,
  }) async {
    final batch = _firestore.batch();
    final userRef = _firestore.collection(FirestorePaths.users).doc(user.uid);
    batch.set(userRef, <String, dynamic>{
      ...user.toCreateMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final publicRef = _firestore
        .collection(FirestorePaths.publicProfiles)
        .doc(user.uid);
    batch.set(publicRef, <String, dynamic>{
      ...publicProfile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  @override
  Future<void> updateSelfFields(String uid, Map<String, dynamic> fields) async {
    await _firestore.collection(FirestorePaths.users).doc(uid).update({
      ...fields,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // Keep the public profile display name in sync without exposing private
    // fields. The rules allow only these fields for the owner.
    final displayName = fields['fullName'];
    if (displayName is String && displayName.trim().isNotEmpty) {
      await _firestore.collection(FirestorePaths.publicProfiles).doc(uid).set(
        <String, dynamic>{
          'displayName': displayName.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
  }

  @override
  Future<void> updatePhone(String uid, String phone) async {
    await _firestore.collection(FirestorePaths.users).doc(uid).update(
      <String, dynamic>{
        'phone': phone,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<void> saveDeviceToken({
    required String uid,
    required String tokenId,
    required String token,
    required String platform,
  }) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('devices')
        .doc(tokenId)
        .set(<String, dynamic>{
          'platform': platform,
          'token': token,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  @override
  Future<void> deleteDeviceToken({
    required String uid,
    required String tokenId,
  }) async {
    await _firestore
        .collection(FirestorePaths.users)
        .doc(uid)
        .collection('devices')
        .doc(tokenId)
        .delete();
  }

  @override
  Future<List<AppUser>> listUsers({int limit = 50}) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.users)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => AppUser.fromMap(doc.id, doc.data()))
        .toList(growable: false);
  }
}

/// Helper used by both repositories and rules documentation. The document id
/// is sanitized/truncated for Firestore safety; the raw FCM token is stored in
/// the `token` field so the backend can deliver push notifications.
String deviceDocumentId(String token) {
  final safe = token.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  return safe.length <= 120 ? safe : safe.substring(0, 120);
}

/// Normalized platform label accepted by `firestore.rules` for device docs.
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
