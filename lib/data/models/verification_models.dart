import 'model_utils.dart';

enum VerificationStatus {
  notSubmitted('notSubmitted'),
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const VerificationStatus(this.value);

  final String value;

  static VerificationStatus parse(Object? raw) {
    if (raw is VerificationStatus) return raw;
    if (raw is String) {
      for (final status in VerificationStatus.values) {
        if (status.value == raw) return status;
      }
    }
    return VerificationStatus.notSubmitted;
  }
}

/// Owner identity verification foundation. Documents are stored privately in
/// the verification-documents bucket and are never readable publicly.
class OwnerVerification {
  const OwnerVerification({
    required this.uid,
    this.status = VerificationStatus.notSubmitted,
    this.documentPaths = const <String>[],
    this.reviewerUid,
    this.reviewNotes,
    this.submittedAt,
    this.reviewedAt,
  });

  final String uid;
  final VerificationStatus status;
  final List<String> documentPaths;
  final String? reviewerUid;
  final String? reviewNotes;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;

  factory OwnerVerification.fromMap(String uid, Map<String, dynamic> map) {
    return OwnerVerification(
      uid: uid,
      status: VerificationStatus.parse(map['status']),
      documentPaths: parseStringList(map['documentPaths']),
      reviewerUid: parseNullableString(map['reviewerUid']),
      reviewNotes: parseNullableString(map['reviewNotes']),
      submittedAt: parseFirestoreDate(map['submittedAt']),
      reviewedAt: parseFirestoreDate(map['reviewedAt']),
    );
  }
}

enum ReportStatus {
  open('open'),
  inReview('inReview'),
  resolved('resolved'),
  dismissed('dismissed');

  const ReportStatus(this.value);

  final String value;

  static ReportStatus parse(Object? raw) {
    if (raw is ReportStatus) return raw;
    if (raw is String) {
      for (final status in ReportStatus.values) {
        if (status.value == raw) return status;
      }
    }
    return ReportStatus.open;
  }
}

class PropertyReport {
  const PropertyReport({
    required this.id,
    required this.propertyId,
    required this.reporterUid,
    required this.reason,
    this.details,
    this.status = ReportStatus.open,
    this.createdAt,
  });

  final String id;
  final String propertyId;
  final String reporterUid;
  final String reason;
  final String? details;
  final ReportStatus status;
  final DateTime? createdAt;

  factory PropertyReport.fromMap(String id, Map<String, dynamic> map) {
    return PropertyReport(
      id: id,
      propertyId: parseNullableString(map['propertyId']) ?? '',
      reporterUid: parseNullableString(map['reporterUid']) ?? '',
      reason: parseNullableString(map['reason']) ?? '',
      details: parseNullableString(map['details']),
      status: ReportStatus.parse(map['status']),
      createdAt: parseFirestoreDate(map['createdAt']),
    );
  }
}

/// Audit records are written only by trusted RPC workflows; the Flutter client
/// is read-only for this table.
class AdminAuditLog {
  const AdminAuditLog({
    required this.id,
    required this.actorUid,
    required this.action,
    this.targetType,
    this.targetId,
    this.summary,
    this.createdAt,
  });

  final String id;
  final String actorUid;
  final String action;
  final String? targetType;
  final String? targetId;
  final String? summary;
  final DateTime? createdAt;

  factory AdminAuditLog.fromMap(String id, Map<String, dynamic> map) {
    return AdminAuditLog(
      id: id,
      actorUid: parseNullableString(map['actorUid']) ?? '',
      action: parseNullableString(map['action']) ?? '',
      targetType: parseNullableString(map['targetType']),
      targetId: parseNullableString(map['targetId']),
      summary: parseNullableString(map['summary']),
      createdAt: parseFirestoreDate(map['createdAt']),
    );
  }
}
