import '../../core/errors/app_exception.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/utils/validators.dart';
import '../datasources/auth_data_source.dart';
import '../datasources/callable_data_source.dart';
import '../datasources/user_data_source.dart';
import '../models/app_user.dart';
import '../models/auth_models.dart';
import '../models/auth_session.dart';
import '../models/public_profile.dart';
import '../models/user_role.dart';

/// Authentication boundary used by the app. Widget tests inject a fake
/// implementation, while production always talks to Supabase.
abstract interface class AuthRepository {
  bool get isAvailable;

  Stream<AuthSession?> authStateChanges();
  Future<AuthSession?> currentSession();
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthSession> register(RegistrationRequest request);
  Future<void> signOut();
  Future<void> deleteAccount();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> updatePassword(String newPassword);
  Future<void> sendEmailVerification();
  Future<void> updateDisplayName(String name);
  Future<PhoneAuthChallenge> startPhoneOtp({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    void Function()? onCodeSent,
  });
  Future<AuthSession?> verifyPhoneOtp({
    required String code,
    required PhoneOtpPurpose purpose,
  });
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth, this._users, this._callables);

  final AuthDataSource _auth;
  final UserDataSource _users;
  final CallableDataSource _callables;

  @override
  bool get isAvailable => true;

  /// True while [register] is creating the auth user and its profile rows.
  ///
  /// `signUp` emits a signed-in auth state event before the profile RPC has run.
  /// Loading that event would find no `profiles` row, sign the new user out and
  /// abort registration. Events are skipped during this short window; the
  /// successful registration is adopted by the controller directly.
  bool _isRegistering = false;

  @override
  Stream<AuthSession?> authStateChanges() async* {
    await for (final uid in _auth.authUidChanges()) {
      if (uid == null) {
        yield null;
        continue;
      }
      if (_isRegistering) continue;
      yield await _loadSession(uid);
    }
  }

  @override
  Future<AuthSession?> currentSession() async {
    final uid = _auth.currentUid;
    if (uid == null) return null;
    return _loadSession(uid);
  }

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      if (Validators.email(email) != null) {
        throw const AppException(AppErrorCode.invalidEmail);
      }
      final snapshot = await _auth.signInWithEmail(
        email: email,
        password: password,
      );
      final session = await _loadSession(snapshot.uid);
      if (!session.canAccessApp) {
        await _auth.signOut();
        throw AppException(
          session.user.accountStatus == AccountStatus.suspended
              ? AppErrorCode.authAccountSuspended
              : AppErrorCode.authAccountDisabled,
        );
      }
      return session;
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<AuthSession> register(RegistrationRequest request) async {
    final validationError = _validateRegistration(request);
    if (validationError != null) {
      throw AppException(
        AppErrorCode.invalidInput,
        debugMessage: validationError.name,
      );
    }
    _isRegistering = true;
    try {
      final snapshot = await _auth.createAccountWithEmail(
        email: request.email,
        password: request.password,
        displayName: request.fullName,
      );

      final user = AppUser(
        uid: snapshot.uid,
        fullName: request.fullName.trim(),
        email: request.email.trim().toLowerCase(),
        phone: Validators.normalizeIndianMobile(request.mobile),
        role: request.role,
        preferredLanguage: request.preferredLanguage,
        accountStatus: AccountStatus.active,
        emailVerified: snapshot.emailVerified,
        phoneVerified: snapshot.phoneNumber != null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      try {
        await _users.createUserWithPublicProfile(
          user: user,
          publicProfile: PublicProfile(
            uid: user.uid,
            displayName: user.fullName,
            role: user.role,
            profileImageUrl: user.profileImageUrl,
          ),
        );
      } catch (error) {
        // Never leave a half-registered account behind silently.
        await _auth.sendEmailVerification().catchError((_) {});
        await _bestEffortDeleteAccount();
        throw AppException(
          AppErrorCode.registrationIncomplete,
          debugMessage: error.toString(),
          cause: error,
        );
      }

      try {
        await _auth.sendEmailVerification();
      } catch (_) {
        // Email delivery is best effort and is re-triggered from the profile.
      }

      return AuthSession(user: user, hasAdminClaim: false);
    } catch (error) {
      throw ErrorMapper.map(error);
    } finally {
      _isRegistering = false;
    }
  }

  Future<void> _bestEffortDeleteAccount() async {
    try {
      await _auth.deleteCurrentAccount();
    } catch (_) {
      try {
        await _auth.signOut();
      } catch (_) {
        // Nothing else can be done from the client.
      }
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _callables.call('deleteMyAccount', <String, dynamic>{});
      // The RPC removed all profile data; clear the local session so the router
      // returns to the public home.
      try {
        await _auth.signOut();
      } catch (_) {
        // Auth state change will still clear the session on the next refresh.
      }
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      if (Validators.email(email) != null) {
        throw const AppException(AppErrorCode.invalidEmail);
      }
      await _auth.sendPasswordResetEmail(email);
    } catch (error) {
      throw _mapPasswordResetError(error, sendingEmail: true);
    }
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    try {
      if (Validators.password(newPassword) != null) {
        throw const AppException(AppErrorCode.weakPassword);
      }
      await _auth.updatePassword(newPassword);
    } catch (error) {
      throw _mapPasswordResetError(error, sendingEmail: false);
    }
  }

  AppException _mapPasswordResetError(
    Object error, {
    required bool sendingEmail,
  }) {
    final mapped = ErrorMapper.map(error);
    if (mapped.code != AppErrorCode.unknown) return mapped;
    return AppException(
      sendingEmail
          ? AppErrorCode.authEmailSendFailed
          : AppErrorCode.authPasswordResetFailed,
      debugMessage: mapped.debugMessage,
      cause: mapped.cause,
    );
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _auth.sendEmailVerification();
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    try {
      if (Validators.fullName(name) != null) {
        throw const AppException(AppErrorCode.invalidName);
      }
      await _auth.updateDisplayName(name);
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<PhoneAuthChallenge> startPhoneOtp({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    void Function()? onCodeSent,
  }) async {
    try {
      if (Validators.indianMobile(phoneNumber) != null) {
        throw const AppException(AppErrorCode.invalidPhone);
      }
      return await _auth.startPhoneVerification(
        phoneNumber: Validators.toE164IndianMobile(phoneNumber),
        purpose: purpose,
        onCodeSent: onCodeSent,
      );
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  @override
  Future<AuthSession?> verifyPhoneOtp({
    required String code,
    required PhoneOtpPurpose purpose,
  }) async {
    try {
      if (Validators.otp(code) != null) {
        throw const AppException(AppErrorCode.invalidOtp);
      }
      final snapshot = await _auth.confirmPhoneCode(
        code: code,
        purpose: purpose,
      );

      if (purpose == PhoneOtpPurpose.linkToCurrentUser) {
        final phone = snapshot.phoneNumber;
        if (phone == null || phone.isEmpty) {
          throw const AppException(AppErrorCode.authPhoneVerificationFailed);
        }
        await _users.updatePhone(snapshot.uid, phone);
        return await _loadSession(snapshot.uid);
      }

      final session = await _loadSession(snapshot.uid);
      if (!session.canAccessApp) {
        await _auth.signOut();
        throw AppException(
          session.user.accountStatus == AccountStatus.suspended
              ? AppErrorCode.authAccountSuspended
              : AppErrorCode.authAccountDisabled,
        );
      }
      return session;
    } catch (error) {
      throw ErrorMapper.map(error);
    }
  }

  Future<AuthSession> _loadSession(String uid) async {
    final snapshot = await _auth.currentUserSnapshot();
    final map = await _users.getUser(uid);
    if (map == null) {
      // An auth user without an MGARH profile is not a valid session.
      await _auth.signOut();
      throw const AppException(
        AppErrorCode.authProfileMissing,
        debugMessage: 'No profiles row for authenticated account',
      );
    }
    final stored = AppUser.fromMap(uid, map);
    final hasAdminClaim = await _auth.hasAdminClaim(forceRefresh: true);

    final user = stored.copyWith(
      phone: snapshot?.phoneNumber,
      phoneVerified: snapshot?.phoneNumber != null,
      emailVerified: snapshot?.emailVerified ?? stored.emailVerified,
    );

    return AuthSession(user: user, hasAdminClaim: hasAdminClaim);
  }

  AppErrorCode? _validateRegistration(RegistrationRequest request) {
    if (!request.role.isPublicRole) {
      return AppErrorCode.authAdminRegistrationBlocked;
    }
    if (!request.termsAccepted) return AppErrorCode.termsNotAccepted;
    if (Validators.fullName(request.fullName) != null) {
      return AppErrorCode.invalidName;
    }
    if (Validators.email(request.email) != null) {
      return AppErrorCode.invalidEmail;
    }
    if (Validators.indianMobile(request.mobile) != null) {
      return AppErrorCode.invalidPhone;
    }
    if (Validators.password(request.password) != null) {
      return AppErrorCode.weakPassword;
    }
    return null;
  }
}

/// Used when Supabase credentials have not been supplied. It deliberately
/// fails closed: no demo authentication or fake session is ever produced.
class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();

  AppException get _error => const AppException(
    AppErrorCode.authNotConfigured,
    debugMessage: 'Supabase URL/anon key are missing or placeholders',
  );

  @override
  bool get isAvailable => false;

  @override
  Stream<AuthSession?> authStateChanges() => Stream<AuthSession?>.value(null);

  @override
  Future<AuthSession?> currentSession() async => null;

  @override
  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async => throw _error;

  @override
  Future<AuthSession> register(RegistrationRequest request) async =>
      throw _error;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async => throw _error;

  @override
  Future<void> sendPasswordResetEmail(String email) async => throw _error;

  @override
  Future<void> updatePassword(String newPassword) async => throw _error;

  @override
  Future<void> sendEmailVerification() async => throw _error;

  @override
  Future<void> updateDisplayName(String name) async => throw _error;

  @override
  Future<PhoneAuthChallenge> startPhoneOtp({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    void Function()? onCodeSent,
  }) async => throw _error;

  @override
  Future<AuthSession?> verifyPhoneOtp({
    required String code,
    required PhoneOtpPurpose purpose,
  }) async => throw _error;
}
