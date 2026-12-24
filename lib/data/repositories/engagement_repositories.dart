import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../datasources/callable_data_source.dart';
import '../datasources/engagement_data_source.dart';
import '../models/app_notification.dart';
import '../models/verification_models.dart';
import '../models/support_request.dart';
import 'user_repository.dart';

abstract interface class NotificationRepository {
  Stream<List<AppNotification>> watchForUser(String uid);
  Future<void> markRead({required String uid, required String id});
  Future<void> markAllRead(String uid);
}

class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this._dataSource);

  final NotificationDataSource _dataSource;

  @override
  Stream<List<AppNotification>> watchForUser(String uid) {
    return _dataSource
        .watchUserNotifications(uid)
        .map(
          (maps) => maps
              .map(
                (map) =>
                    AppNotification.fromMap((map['id'] ?? '').toString(), map),
              )
              .toList(growable: false),
        );
  }

  @override
  Future<void> markRead({required String uid, required String id}) async {
    try {
      await _dataSource.markRead(uid: uid, id: id);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> markAllRead(String uid) async {
    try {
      await _dataSource.markAllRead(uid);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}

class UnavailableNotificationRepository implements NotificationRepository {
  const UnavailableNotificationRepository();

  @override
  Stream<List<AppNotification>> watchForUser(String uid) =>
      Stream<List<AppNotification>>.value(const <AppNotification>[]);

  @override
  Future<void> markRead({required String uid, required String id}) async {}

  @override
  Future<void> markAllRead(String uid) async {}
}

abstract interface class SupportRepository {
  Future<String> submit({
    required String uid,
    required String subject,
    required String message,
  });
}

class SupabaseSupportRepository implements SupportRepository {
  SupabaseSupportRepository(this._dataSource);

  final SupportDataSource _dataSource;

  @override
  Future<String> submit({
    required String uid,
    required String subject,
    required String message,
  }) async {
    final trimmedSubject = subject.trim();
    final trimmedMessage = message.trim();
    try {
      if (trimmedSubject.length < 4 || trimmedSubject.length > 120) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      if (trimmedMessage.length < 10 || trimmedMessage.length > 2000) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      final id = await _dataSource.createSupportRequest(
        SupportRequest(
          id: '',
          uid: uid,
          subject: trimmedSubject,
          message: trimmedMessage,
        ),
      );
      return id;
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}

class UnavailableSupportRepository implements SupportRepository {
  const UnavailableSupportRepository();

  @override
  Future<String> submit({
    required String uid,
    required String subject,
    required String message,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);
}

class AdminMetrics {
  const AdminMetrics({
    required this.users,
    required this.pendingProperties,
    required this.pendingVerifications,
    required this.openReports,
  });

  final int users;
  final int pendingProperties;
  final int pendingVerifications;
  final int openReports;
}

class AdminSnapshot {
  const AdminSnapshot({
    required this.metrics,
    required this.pendingProperties,
    required this.pendingVerifications,
    required this.openReports,
    required this.auditLogs,
  });

  final AdminMetrics metrics;
  final List<Map<String, dynamic>> pendingProperties;
  final List<OwnerVerification> pendingVerifications;
  final List<PropertyReport> openReports;
  final List<AdminAuditLog> auditLogs;
}

class BroadcastResult {
  const BroadcastResult({
    required this.recipients,
    required this.delivered,
    required this.failed,
  });

  final int recipients;
  final int delivered;
  final int failed;
}

abstract interface class AdminRepository {
  Future<AdminMetrics> loadMetrics();
  Future<AdminSnapshot> loadSnapshot();
  Future<List<UserSummary>> listUsers({int limit = 50});
  Future<void> moderateProperty({
    required String propertyId,
    required bool approve,
    String? reason,
  });
  Future<BroadcastResult> broadcastNotification({
    required String title,
    required String body,
  });
}

class UserSummary {
  const UserSummary({
    required this.uid,
    required this.name,
    required this.email,
  });

  final String uid;
  final String name;
  final String email;
}

class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._dataSource, this._users, this._callables);

  final AdminDataSource _dataSource;
  final UserRepository _users;
  final CallableDataSource _callables;

  @override
  Future<AdminMetrics> loadMetrics() async {
    try {
      final results = await Future.wait<int>(<Future<int>>[
        _dataSource.countUsers(),
        _dataSource.countPendingProperties(),
        _dataSource.countPendingVerifications(),
        _dataSource.countOpenReports(),
      ]);
      return AdminMetrics(
        users: results[0],
        pendingProperties: results[1],
        pendingVerifications: results[2],
        openReports: results[3],
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<AdminSnapshot> loadSnapshot() async {
    try {
      final metrics = await loadMetrics();
      final results = await Future.wait<List<Map<String, dynamic>>>(
        <Future<List<Map<String, dynamic>>>>[
          _dataSource.fetchPendingProperties(),
          _dataSource.fetchOpenReports(),
          _dataSource.fetchAuditLogs(),
          _dataSource.fetchPendingVerifications(),
        ],
      );
      return AdminSnapshot(
        metrics: metrics,
        pendingProperties: results[0],
        pendingVerifications: results[3]
            .map(
              (map) =>
                  OwnerVerification.fromMap((map['id'] ?? '').toString(), map),
            )
            .toList(growable: false),
        openReports: results[1]
            .map(
              (map) =>
                  PropertyReport.fromMap((map['id'] ?? '').toString(), map),
            )
            .toList(growable: false),
        auditLogs: results[2]
            .map(
              (map) => AdminAuditLog.fromMap((map['id'] ?? '').toString(), map),
            )
            .toList(growable: false),
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<List<UserSummary>> listUsers({int limit = 50}) async {
    try {
      final users = await _users.listUsers(limit: limit);
      return users
          .map(
            (user) => UserSummary(
              uid: user.uid,
              name: user.fullName,
              email: user.email,
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> moderateProperty({
    required String propertyId,
    required bool approve,
    String? reason,
  }) async {
    try {
      final trimmedId = propertyId.trim();
      final trimmedReason = reason?.trim() ?? '';
      if (trimmedId.isEmpty) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      if (!approve && trimmedReason.length < 3) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      if (trimmedReason.length > 500) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      await _callables.call('moderateProperty', <String, dynamic>{
        'propertyId': trimmedId,
        'decision': approve ? 'approve' : 'reject',
        if (trimmedReason.isNotEmpty) 'reason': trimmedReason,
      });
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<BroadcastResult> broadcastNotification({
    required String title,
    required String body,
  }) async {
    try {
      final trimmedTitle = title.trim();
      final trimmedBody = body.trim();
      if (trimmedTitle.length < 3 || trimmedTitle.length > 100) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      if (trimmedBody.length < 3 || trimmedBody.length > 500) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      final result = await _callables.call(
        'broadcastNotification',
        <String, dynamic>{'title': trimmedTitle, 'body': trimmedBody},
      );
      int readInt(Object? value) => value is int
          ? value
          : value is num
          ? value.round()
          : int.tryParse('$value') ?? 0;
      return BroadcastResult(
        recipients: readInt(result['recipients']),
        delivered: readInt(result['delivered']),
        failed: readInt(result['failed']),
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}

class UnavailableAdminRepository implements AdminRepository {
  const UnavailableAdminRepository();

  @override
  Future<AdminMetrics> loadMetrics() async =>
      throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<AdminSnapshot> loadSnapshot() async =>
      throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<List<UserSummary>> listUsers({int limit = 50}) async =>
      throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<void> moderateProperty({
    required String propertyId,
    required bool approve,
    String? reason,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<BroadcastResult> broadcastNotification({
    required String title,
    required String body,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);
}
