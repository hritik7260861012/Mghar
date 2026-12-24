import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/validators.dart';
import '../datasources/user_data_source.dart';
import '../models/app_user.dart';

/// Profile read/write operations. Only fields a user may legitimately change
/// are updatable; role and verification state are excluded by model design and
/// by RLS/trigger protections.
abstract interface class UserRepository {
  Future<AppUser?> getUser(String uid);
  Stream<AppUser?> watchUser(String uid);
  Future<AppUser> updateProfile({
    required AppUser currentUser,
    required String fullName,
    required AppLanguage preferredLanguage,
    String? profileImageUrl,
    bool clearProfileImage = false,
  });
  Future<List<AppUser>> listUsers({int limit = 50});
  Future<void> saveDeviceToken({
    required String uid,
    required String token,
    required String platform,
  });
  Future<void> removeDeviceToken({required String uid, required String token});
}

class SupabaseUserRepository implements UserRepository {
  SupabaseUserRepository(this._dataSource);

  final UserDataSource _dataSource;

  @override
  Future<AppUser?> getUser(String uid) async {
    try {
      final map = await _dataSource.getUser(uid);
      if (map == null) return null;
      return AppUser.fromMap(uid, map);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Stream<AppUser?> watchUser(String uid) {
    return _dataSource
        .watchUser(uid)
        .map((map) => map == null ? null : AppUser.fromMap(uid, map));
  }

  @override
  Future<AppUser> updateProfile({
    required AppUser currentUser,
    required String fullName,
    required AppLanguage preferredLanguage,
    String? profileImageUrl,
    bool clearProfileImage = false,
  }) async {
    try {
      if (Validators.fullName(fullName) != null) {
        throw const AppException(AppErrorCode.invalidName);
      }
      final updated = currentUser.copyWith(
        fullName: fullName.trim(),
        preferredLanguage: preferredLanguage,
        profileImageUrl: profileImageUrl,
        clearProfileImage: clearProfileImage,
        updatedAt: DateTime.now(),
      );
      await _dataSource.updateSelfFields(
        currentUser.uid,
        updated.toSelfEditableMap(),
      );
      return updated;
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<List<AppUser>> listUsers({int limit = 50}) async {
    try {
      return await _dataSource.listUsers(limit: limit);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> saveDeviceToken({
    required String uid,
    required String token,
    required String platform,
  }) async {
    try {
      await _dataSource.saveDeviceToken(
        uid: uid,
        tokenId: deviceDocumentId(token),
        token: token,
        platform: platform,
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> removeDeviceToken({
    required String uid,
    required String token,
  }) async {
    try {
      await _dataSource.deleteDeviceToken(
        uid: uid,
        tokenId: deviceDocumentId(token),
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }
}

class UnavailableUserRepository implements UserRepository {
  const UnavailableUserRepository();

  Future<Never> _fail() async => throw const AppException(
    AppErrorCode.authNotConfigured,
    debugMessage: 'Supabase is not configured',
  );

  @override
  Future<AppUser?> getUser(String uid) => _fail();

  @override
  Stream<AppUser?> watchUser(String uid) => Stream<AppUser?>.error(
    const AppException(AppErrorCode.authNotConfigured),
  );

  @override
  Future<AppUser> updateProfile({
    required AppUser currentUser,
    required String fullName,
    required AppLanguage preferredLanguage,
    String? profileImageUrl,
    bool clearProfileImage = false,
  }) => _fail();

  @override
  Future<List<AppUser>> listUsers({int limit = 50}) => _fail();

  @override
  Future<void> saveDeviceToken({
    required String uid,
    required String token,
    required String platform,
  }) => _fail();

  @override
  Future<void> removeDeviceToken({
    required String uid,
    required String token,
  }) => _fail();
}
