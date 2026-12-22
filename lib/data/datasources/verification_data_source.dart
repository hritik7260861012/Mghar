import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';

/// Firestore read access for the signed-in owner's own verification record.
/// Submission and review are trusted Cloud Function workflows.
abstract interface class VerificationDataSource {
  Future<Map<String, dynamic>?> getVerification(String uid);
}

class FirebaseVerificationDataSource implements VerificationDataSource {
  FirebaseVerificationDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<Map<String, dynamic>?> getVerification(String uid) async {
    final snapshot = await _firestore
        .collection(FirestorePaths.ownerVerifications)
        .doc(uid)
        .get();
    final data = snapshot.data();
    if (data == null) return null;
    return <String, dynamic>{'id': snapshot.id, ...data};
  }
}
