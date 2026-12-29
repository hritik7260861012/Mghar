import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/app/auth_controller.dart';
import 'package:mgarh/core/localization/app_localizations.dart';
import 'package:mgarh/core/navigation/route_guard.dart';
import 'package:mgarh/data/datasources/auth_data_source.dart';
import 'package:mgarh/data/datasources/callable_data_source.dart';
import 'package:mgarh/data/datasources/user_data_source.dart';
import 'package:mgarh/data/models/app_user.dart';
import 'package:mgarh/data/models/auth_models.dart';
import 'package:mgarh/data/models/public_profile.dart';
import 'package:mgarh/data/models/user_role.dart';
import 'package:mgarh/data/repositories/auth_repository.dart';

class _FakeAuthDataSource implements AuthDataSource {
  _FakeAuthDataSource(this.profiles);

  static const String newUid = 'new-uid-1';

  final Map<String, Map<String, dynamic>> profiles;
  final StreamController<String?> _uidChanges =
      StreamController<String?>.broadcast();
  String? _uid;
  int signOutCalls = 0;

  Future<void> close() => _uidChanges.close();

  @override
  Stream<String?> authUidChanges() => _uidChanges.stream;

  @override
  String? get currentUid => _uid;

  @override
  Future<AuthUserSnapshot?> currentUserSnapshot() async {
    final uid = _uid;
    if (uid == null) return null;
    return AuthUserSnapshot(uid: uid, email: 'new@example.com');
  }

  @override
  Future<AuthUserSnapshot> createAccountWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _uid = newUid;
    // Supabase emits signedIn from signUp before our profile RPC has run.
    _uidChanges.add(newUid);
    await Future<void>.delayed(Duration.zero);
    return AuthUserSnapshot(uid: newUid, email: email);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _uid = null;
    _uidChanges.add(null);
  }

  @override
  Future<bool> hasAdminClaim({bool forceRefresh = true}) async {
    final uid = _uid;
    if (uid == null) return false;
    return profiles[uid]?['role'] == 'admin';
  }

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> deleteCurrentAccount() async {
    await signOut();
  }

  @override
  Future<AuthUserSnapshot> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final emailKey = email.trim().toLowerCase();
    String? uid;
    for (final entry in profiles.entries) {
      if ((entry.value['email'] as String?)?.toLowerCase() == emailKey) {
        uid = entry.key;
        break;
      }
    }
    if (uid == null) throw StateError('No profile for $email');
    _uid = uid;
    _uidChanges.add(uid);
    await Future<void>.delayed(Duration.zero);
    return AuthUserSnapshot(uid: uid, email: email);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> updatePassword(String newPassword) async {}

  @override
  Future<void> updateDisplayName(String name) async {}

  @override
  Future<void> reloadCurrentUser() async {}

  @override
  Future<PhoneAuthChallenge> startPhoneVerification({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    int? forceResendingToken,
    void Function()? onCodeSent,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AuthUserSnapshot> confirmPhoneCode({
    required String code,
    required PhoneOtpPurpose purpose,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> unlinkPhoneNumber() async {}
}

class _FakeUserDataSource implements UserDataSource {
  _FakeUserDataSource(this.profiles);

  final Map<String, Map<String, dynamic>> profiles;

  @override
  Future<Map<String, dynamic>?> getUser(String uid) async => profiles[uid];

  @override
  Future<void> createUserWithPublicProfile({
    required AppUser user,
    required PublicProfile publicProfile,
  }) async {
    // Give the auth-state listener time to observe the pre-profile signedIn
    // event, reproducing the Supabase signUp ordering.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    profiles[user.uid] = <String, dynamic>{
      'id': user.uid,
      'fullName': user.fullName,
      'email': user.email,
      'phone': user.phone,
      'role': user.role.value,
      'preferredLanguage': user.preferredLanguage.code,
      'profileImageUrl': user.profileImageUrl,
      'accountStatus': user.accountStatus.value,
      'emailVerified': user.emailVerified,
      'phoneVerified': user.phoneVerified,
      'createdAt': user.createdAt?.toIso8601String(),
      'updatedAt': user.updatedAt?.toIso8601String(),
    };
  }

  @override
  Stream<Map<String, dynamic>?> watchUser(String uid) =>
      Stream<Map<String, dynamic>?>.value(profiles[uid]);

  @override
  Future<void> updateSelfFields(
    String uid,
    Map<String, dynamic> fields,
  ) async {}

  @override
  Future<void> updatePhone(String uid, String phone) async {}

  @override
  Future<void> saveDeviceToken({
    required String uid,
    required String tokenId,
    required String token,
    required String platform,
  }) async {}

  @override
  Future<void> deleteDeviceToken({
    required String uid,
    required String tokenId,
  }) async {}

  @override
  Future<List<AppUser>> listUsers({int limit = 50}) async => <AppUser>[];
}

class _NoopCallables implements CallableDataSource {
  @override
  Future<Map<String, dynamic>> call(
    String name,
    Map<String, dynamic> data,
  ) async => <String, dynamic>{};
}

void main() {
  test(
    'registration survives Supabase signUp auth event before profile RPC',
    () async {
      final profiles = <String, Map<String, dynamic>>{};
      final auth = _FakeAuthDataSource(profiles);
      final repository = SupabaseAuthRepository(
        auth,
        _FakeUserDataSource(profiles),
        _NoopCallables(),
      );
      final controller = AuthController(repository);
      addTearDown(() async {
        controller.dispose();
        await auth.close();
      });
      controller.start();
      await Future<void>.delayed(Duration.zero);

      final session = await controller.register(
        const RegistrationRequest(
          fullName: 'New Owner',
          email: 'new@example.com',
          mobile: '9876543210',
          password: 'password123',
          role: UserRole.owner,
          preferredLanguage: AppLanguage.english,
          termsAccepted: true,
        ),
      );

      // Let any queued auth-state event settle after registration completes.
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(session.user.uid, _FakeAuthDataSource.newUid);
      expect(session.user.role, UserRole.owner);
      expect(controller.status, AuthGateStatus.signedIn);
      expect(controller.lastError, isNull);
      expect(auth.signOutCalls, 0);
      expect(profiles.containsKey(_FakeAuthDataSource.newUid), isTrue);
    },
  );

  test(
    'sign-in resolves the stored role and sign-out clears the session',
    () async {
      final profiles = <String, Map<String, dynamic>>{
        'owner-uid-1': <String, dynamic>{
          'id': 'owner-uid-1',
          'fullName': 'Existing Owner',
          'email': 'owner@example.com',
          'role': 'owner',
          'preferredLanguage': 'en',
          'accountStatus': 'active',
        },
      };
      final auth = _FakeAuthDataSource(profiles);
      final repository = SupabaseAuthRepository(
        auth,
        _FakeUserDataSource(profiles),
        _NoopCallables(),
      );
      final controller = AuthController(repository);
      addTearDown(() async {
        controller.dispose();
        await auth.close();
      });
      controller.start();
      await Future<void>.delayed(Duration.zero);

      final session = await controller.signInWithEmail(
        email: 'owner@example.com',
        password: 'password123',
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(session.user.uid, 'owner-uid-1');
      expect(controller.status, AuthGateStatus.signedIn);
      expect(controller.role, UserRole.owner);

      await controller.signOut();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(controller.status, AuthGateStatus.signedOut);
      expect(controller.session, isNull);
      expect(auth.signOutCalls, 1);
    },
  );
}
