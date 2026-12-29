import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';
import '../models/auth_models.dart';

/// Immutable snapshot of the Supabase Auth user. Keeping the model here means
/// repositories never pass SDK `User` objects to the UI.
class AuthUserSnapshot {
  const AuthUserSnapshot({
    required this.uid,
    this.email,
    this.phoneNumber,
    this.displayName,
    this.emailVerified = false,
    this.creationTime,
  });

  final String uid;
  final String? email;
  final String? phoneNumber;
  final String? displayName;
  final bool emailVerified;
  final DateTime? creationTime;

  factory AuthUserSnapshot.fromUser(User user) {
    final metadata = user.userMetadata;
    final displayName =
        metadata?['display_name']?.toString() ??
        metadata?['full_name']?.toString();
    return AuthUserSnapshot(
      uid: user.id,
      email: user.email,
      phoneNumber: user.phone,
      displayName: displayName,
      emailVerified: user.emailConfirmedAt != null,
      creationTime: DateTime.tryParse(user.createdAt),
    );
  }
}

abstract interface class AuthDataSource {
  Stream<String?> authUidChanges();
  String? get currentUid;
  Future<AuthUserSnapshot?> currentUserSnapshot();
  Future<AuthUserSnapshot> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthUserSnapshot> createAccountWithEmail({
    required String email,
    required String password,
    required String displayName,
  });
  Future<void> signOut();
  Future<void> sendPasswordResetEmail(String email);
  Future<void> updatePassword(String newPassword);
  Future<void> sendEmailVerification();
  Future<void> updateDisplayName(String name);
  Future<bool> hasAdminClaim({bool forceRefresh = true});
  Future<void> deleteCurrentAccount();
  Future<void> reloadCurrentUser();

  Future<PhoneAuthChallenge> startPhoneVerification({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    int? forceResendingToken,
    void Function()? onCodeSent,
  });

  Future<AuthUserSnapshot> confirmPhoneCode({
    required String code,
    required PhoneOtpPurpose purpose,
  });

  Future<void> unlinkPhoneNumber();
}

class SupabaseAuthDataSource implements AuthDataSource {
  SupabaseAuthDataSource(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUid => _client.auth.currentUser?.id;

  @override
  Stream<String?> authUidChanges() =>
      _client.auth.onAuthStateChange.map((state) => state.session?.user.id);

  @override
  Future<AuthUserSnapshot?> currentUserSnapshot() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return AuthUserSnapshot.fromUser(user);
  }

  @override
  Future<AuthUserSnapshot> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null || response.session == null) {
      throw const AppException(
        AppErrorCode.authInvalidCredentials,
        debugMessage: 'signInWithPassword returned no session',
      );
    }
    return AuthUserSnapshot.fromUser(user);
  }

  @override
  Future<AuthUserSnapshot> createAccountWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: <String, dynamic>{'display_name': displayName.trim()},
    );
    final user = response.user;
    if (response.session == null || user == null) {
      // Supabase's default "Confirm email" setting returns a user without a
      // session. The free seamless registration flow expects it to be disabled
      // in Authentication > Providers > Email; see docs/SUPABASE_SETUP.md.
      throw const AppException(
        AppErrorCode.authEmailNotVerified,
        debugMessage: 'Supabase email confirmation is enabled; disable "Confirm email" in Auth settings so sign-up returns a session.',
      );
    }
    return AuthUserSnapshot.fromUser(user);
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _client.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: _passwordResetRedirect(),
      );

  /// Returns the client URL that completes the reset. Must be on the Supabase
  /// Auth redirect allow-list (see docs/SUPABASE_SETUP.md).
  String? _passwordResetRedirect() {
    if (kIsWeb) {
      // Flutter web uses hash routing by default (no SPA server rewrites
      // needed), so the recovery route must live in the fragment while
      // Supabase appends its `code` query parameter to the root URL.
      return '${Uri.base.origin}/#/reset-password';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      // The path segment lets GoRouter match /reset-password when Android
      // launches the app from the recovery link.
      return 'mgarh://auth/reset-password';
    }
    return null;
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AppException(
        AppErrorCode.authSessionExpired,
        debugMessage: 'Password reset requires an active recovery session',
      );
    }
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    if (user.emailConfirmedAt != null) return;
    final email = user.email;
    if (email == null || email.trim().isEmpty) return;
    await _client.auth.resend(email: email.trim(), type: OtpType.signup);
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    await _client.auth.updateUser(
      UserAttributes(data: <String, dynamic>{'display_name': name.trim()}),
    );
  }

  @override
  Future<bool> hasAdminClaim({bool forceRefresh = true}) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return false;
    try {
      final row = await _client
          .from('profiles')
          .select('role')
          .eq('id', uid)
          .maybeSingle();
      return row?['role'] == 'admin';
    } catch (_) {
      // A stale or failed lookup should never turn into a false admin grant.
      return false;
    }
  }

  @override
  Future<void> deleteCurrentAccount() async {
    if (_client.auth.currentUser == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    try {
      await _client.rpc('delete_my_account');
    } catch (_) {
      // Best effort during registration rollback; profile rows may not exist.
    }
    await _client.auth.signOut();
  }

  @override
  Future<void> reloadCurrentUser() async {
    if (_client.auth.currentSession == null) return;
    await _client.auth.getUser();
  }

  @override
  Future<PhoneAuthChallenge> startPhoneVerification({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    int? forceResendingToken,
    void Function()? onCodeSent,
  }) async {
    throw const AppException(
      AppErrorCode.authPhoneVerificationFailed,
      debugMessage: 'Phone OTP is not available on the Supabase free tier; use email sign-in.',
    );
  }

  @override
  Future<AuthUserSnapshot> confirmPhoneCode({
    required String code,
    required PhoneOtpPurpose purpose,
  }) async {
    throw const AppException(
      AppErrorCode.authPhoneVerificationFailed,
      debugMessage: 'Phone OTP is not available on the Supabase free tier; use email sign-in.',
    );
  }

  @override
  Future<void> unlinkPhoneNumber() async {
    throw const AppException(
      AppErrorCode.authOperationNotAllowed,
      debugMessage:
          'Phone unlinking is not available on the Supabase free tier.',
    );
  }
}
