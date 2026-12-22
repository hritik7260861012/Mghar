import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../models/support_request.dart';

abstract interface class NotificationDataSource {
  Stream<List<Map<String, dynamic>>> watchUserNotifications(String uid);
  Future<void> markRead({required String uid, required String id});
  Future<void> markAllRead(String uid);
}

class FirebaseNotificationDataSource implements NotificationDataSource {
  FirebaseNotificationDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore
          .collection(FirestorePaths.users)
          .doc(uid)
          .collection('notifications');

  @override
  Stream<List<Map<String, dynamic>>> watchUserNotifications(String uid) {
    return _collection(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
              .toList(growable: false),
        );
  }

  @override
  Future<void> markRead({required String uid, required String id}) async {
    await _collection(uid).doc(id).update(<String, dynamic>{
      'isRead': true,
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markAllRead(String uid) async {
    final snapshot = await _collection(uid)
        .where('isRead', isEqualTo: false)
        .get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, <String, dynamic>{
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}

abstract interface class SupportDataSource {
  Future<String> createSupportRequest(SupportRequest request);
}

class FirebaseSupportDataSource implements SupportDataSource {
  FirebaseSupportDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<String> createSupportRequest(SupportRequest request) async {
    final reference = _firestore
        .collection(FirestorePaths.supportRequests)
        .doc();
    await reference.set(<String, dynamic>{
      ...request.toCreateMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }
}

/// Admin-facing reads that are only permitted by Firestore rules when the
/// caller's trusted `admin` custom claim is present.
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

class FirebaseAdminDataSource implements AdminDataSource {
  FirebaseAdminDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<int> countUsers() async =>
      (await _firestore.collection(FirestorePaths.users).count().get()).count ??
      0;

  @override
  Future<int> countPendingProperties() async =>
      (await _firestore
              .collection(FirestorePaths.properties)
              .where('status', isEqualTo: 'pendingApproval')
              .count()
              .get())
          .count ??
      0;

  @override
  Future<int> countPendingVerifications() async =>
      (await _firestore
              .collection(FirestorePaths.ownerVerifications)
              .where('status', isEqualTo: 'pending')
              .count()
              .get())
          .count ??
      0;

  @override
  Future<int> countOpenReports() async =>
      (await _firestore
              .collection(FirestorePaths.propertyReports)
              .where('status', isEqualTo: 'open')
              .count()
              .get())
          .count ??
      0;

  @override
  Future<List<Map<String, dynamic>>> fetchPendingProperties({
    int limit = 25,
  }) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.properties)
        .where('status', isEqualTo: 'pendingApproval')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
        .toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchPendingVerifications({
    int limit = 25,
  }) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.ownerVerifications)
        .where('status', isEqualTo: 'pending')
        .orderBy('submittedAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
        .toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchOpenReports({int limit = 25}) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.propertyReports)
        .where('status', isEqualTo: 'open')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
        .toList(growable: false);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchAuditLogs({int limit = 25}) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.adminAuditLogs)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
        .toList(growable: false);
  }
}
