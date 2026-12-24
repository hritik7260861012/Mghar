import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../datasources/callable_data_source.dart';
import '../datasources/verification_data_source.dart';
import '../models/verification_models.dart';

/// Owner verification workflow: owners read/submit their own record; trusted
/// SECURITY DEFINER RPCs persist submissions and reviews.
abstract interface class VerificationRepository {
  Future<OwnerVerification?> getForOwner(String uid);
  Future<void> submit({required List<String> documentPaths});
  Future<void> review({
    required String uid,
    required bool approve,
    String? notes,
  });
}

class SupabaseVerificationRepository implements VerificationRepository {
  SupabaseVerificationRepository(this._dataSource, this._callables);

  final VerificationDataSource _dataSource;
  final CallableDataSource _callables;

  @override
  Future<OwnerVerification?> getForOwner(String uid) async {
    try {
      final map = await _dataSource.getVerification(uid);
      if (map == null) return null;
      return OwnerVerification.fromMap(uid, map);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> submit({required List<String> documentPaths}) async {
    try {
      if (documentPaths.isEmpty || documentPaths.length > 5) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      if (documentPaths.any((path) => path.trim().isEmpty)) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      await _callables.call('submitOwnerVerification', <String, dynamic>{
        'documentPaths': documentPaths,
      });
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> review({
    required String uid,
    required bool approve,
    String? notes,
  }) async {
    try {
      final trimmedUid = uid.trim();
      final trimmedNotes = notes?.trim() ?? '';
      if (trimmedUid.isEmpty) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      if (!approve && trimmedNotes.length < 3) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      if (trimmedNotes.length > 500) {
        throw const AppException(AppErrorCode.invalidInput);
      }
      await _callables.call('reviewOwnerVerification', <String, dynamic>{
        'uid': trimmedUid,
        'decision': approve ? 'approve' : 'reject',
        if (trimmedNotes.isNotEmpty) 'notes': trimmedNotes,
      });
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}

class UnavailableVerificationRepository implements VerificationRepository {
  const UnavailableVerificationRepository();

  @override
  Future<OwnerVerification?> getForOwner(String uid) async => null;

  @override
  Future<void> submit({required List<String> documentPaths}) async =>
      throw const AppException(AppErrorCode.authNotConfigured);

  @override
  Future<void> review({
    required String uid,
    required bool approve,
    String? notes,
  }) async => throw const AppException(AppErrorCode.authNotConfigured);
}
