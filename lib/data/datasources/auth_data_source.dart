import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/errors/app_exception.dart';
import '../models/auth_models.dart';

/// Immutable snapshot of the Firebase Auth user. Keeping the model here means
/// repositories never pass `User` objects to the UI.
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
    return AuthUserSnapshot(
      uid: user.uid,
      email: user.email,
      phoneNumber: user.phoneNumber,
      displayName: user.displayName,
      emailVerified: user.emailVerified,
      creationTime: user.metadata.creationTime,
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

class FirebaseAuthDataSource implements AuthDataSource {
  FirebaseAuthDataSource(this._auth);

  final FirebaseAuth _auth;

  ConfirmationResult? _webConfirmation;
  String? _verificationId;
  bool _phoneCredentialPrepared = false;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Stream<String?> authUidChanges() =>
      _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<AuthUserSnapshot?> currentUserSnapshot() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AuthUserSnapshot.fromUser(user);
  }

  @override
  Future<AuthUserSnapshot> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AppException(
        AppErrorCode.authInvalidCredentials,
        debugMessage: 'signInWithEmailAndPassword returned no user',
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
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw const AppException(
        AppErrorCode.unknown,
        debugMessage: 'createUserWithEmailAndPassword returned no user',
      );
    }
    await user.updateDisplayName(displayName.trim());
    await user.reload();
    return AuthUserSnapshot.fromUser(_auth.currentUser ?? user);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    await user.updateDisplayName(name.trim());
  }

  @override
  Future<bool> hasAdminClaim({bool forceRefresh = true}) async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      final token = await user.getIdTokenResult(forceRefresh);
      return token.claims?['admin'] == true;
    } catch (error) {
      // A stale token should not turn into a false admin grant.
      return false;
    }
  }

  @override
  Future<void> deleteCurrentAccount() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    await user.delete();
  }

  @override
  Future<void> reloadCurrentUser() async {
    await _auth.currentUser?.reload();
  }

  @override
  Future<PhoneAuthChallenge> startPhoneVerification({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    int? forceResendingToken,
    void Function()? onCodeSent,
  }) async {
    _phoneCredentialPrepared = false;
    _verificationId = null;

    if (kIsWeb) {
      if (purpose == PhoneOtpPurpose.linkToCurrentUser) {
        throw const AppException(
          AppErrorCode.authPhoneVerificationFailed,
          debugMessage: 'Phone linking is Android-only in Phase 1',
        );
      }
      final result = await _auth.signInWithPhoneNumber(phoneNumber);
      _webConfirmation = result;
      _verificationId = result.verificationId;
      onCodeSent?.call();
      return PhoneAuthChallenge(
        phoneNumber: phoneNumber,
        purpose: purpose,
        verificationId: result.verificationId,
      );
    }

    final completer = Completer<PhoneAuthChallenge>();
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        forceResendingToken: forceResendingToken,
        verificationCompleted: (credential) async {
          try {
            await _applyPhoneCredential(credential, purpose);
            _phoneCredentialPrepared = true;
            if (!completer.isCompleted) {
              completer.complete(
                PhoneAuthChallenge(
                  phoneNumber: phoneNumber,
                  purpose: purpose,
                  completedAutomatically: true,
                ),
              );
            }
          } catch (error, stackTrace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stackTrace);
            }
          }
        },
        verificationFailed: (error) {
          if (!completer.isCompleted) completer.completeError(error);
        },
        codeSent: (verificationId, resendToken) {
          _verificationId = verificationId;
          _webConfirmation = null;
          onCodeSent?.call();
          if (!completer.isCompleted) {
            completer.complete(
              PhoneAuthChallenge(
                phoneNumber: phoneNumber,
                purpose: purpose,
                verificationId: verificationId,
                resendToken: resendToken,
              ),
            );
          }
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId ??= verificationId;
        },
      );
    } catch (error) {
      // Some platform channels surface an immediate error before callbacks.
      if (!completer.isCompleted) rethrow;
    }
    return completer.future;
  }

  Future<void> _applyPhoneCredential(
    PhoneAuthCredential credential,
    PhoneOtpPurpose purpose,
  ) async {
    if (purpose == PhoneOtpPurpose.signIn) {
      await _auth.signInWithCredential(credential);
      return;
    }
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    await user.linkWithCredential(credential);
    await user.reload();
  }

  @override
  Future<AuthUserSnapshot> confirmPhoneCode({
    required String code,
    required PhoneOtpPurpose purpose,
  }) async {
    if (kIsWeb) {
      final confirmation = _webConfirmation;
      if (confirmation == null) {
        throw const AppException(
          AppErrorCode.authPhoneVerificationFailed,
          debugMessage: 'No pending web phone verification',
        );
      }
      final credential = await confirmation.confirm(code.trim());
      final user = credential.user;
      if (user == null) {
        throw const AppException(AppErrorCode.authPhoneVerificationFailed);
      }
      _webConfirmation = null;
      return AuthUserSnapshot.fromUser(user);
    }

    if (_phoneCredentialPrepared) {
      final snapshot = await currentUserSnapshot();
      if (snapshot == null) {
        throw const AppException(AppErrorCode.authPhoneVerificationFailed);
      }
      return snapshot;
    }

    final verificationId = _verificationId;
    if (verificationId == null) {
      throw const AppException(
        AppErrorCode.authPhoneVerificationFailed,
        debugMessage: 'Missing verification id',
      );
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code.trim(),
    );
    await _applyPhoneCredential(credential, purpose);
    final snapshot = await currentUserSnapshot();
    if (snapshot == null) {
      throw const AppException(AppErrorCode.authPhoneVerificationFailed);
    }
    return snapshot;
  }

  @override
  Future<void> unlinkPhoneNumber() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException(AppErrorCode.authSessionExpired);
    }
    await user.unlink(PhoneAuthProvider.PROVIDER_ID);
    await user.reload();
  }
}
