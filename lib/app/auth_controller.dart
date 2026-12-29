import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/errors/error_mapper.dart';
import '../core/navigation/route_guard.dart';
import '../data/models/auth_models.dart';
import '../data/models/auth_session.dart';
import '../data/models/user_role.dart';
import '../data/repositories/auth_repository.dart';

/// Global authentication state: session restoration, sign-in/out and phone
/// verification orchestration. Screens never talk to Supabase directly.
class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AuthGateStatus _status = AuthGateStatus.initializing;
  AuthSession? _session;
  AppException? _lastError;
  StreamSubscription<AuthSession?>? _subscription;
  bool _started = false;

  AuthGateStatus get status => _status;
  AuthSession? get session => _session;
  AppException? get lastError => _lastError;
  bool get isSignedIn => _status == AuthGateStatus.signedIn;
  bool get isAdmin => _session?.isAdmin ?? false;
  UserRole? get role => _session?.effectiveRole;
  bool get isAvailable => _repository.isAvailable;

  void start() {
    if (_started) return;
    _started = true;
    _subscription = _repository.authStateChanges().listen(
      _onSession,
      onError: _onStreamError,
    );
  }

  void _onSession(AuthSession? session) {
    if (session != null && !session.canAccessApp) {
      _lastError = AppException(
        session.user.accountStatus == AccountStatus.suspended
            ? AppErrorCode.authAccountSuspended
            : AppErrorCode.authAccountDisabled,
      );
      _session = null;
      _status = AuthGateStatus.signedOut;
      _repository.signOut().catchError((_) {});
      notifyListeners();
      return;
    }
    _session = session;
    _status = session == null
        ? AuthGateStatus.signedOut
        : AuthGateStatus.signedIn;
    _lastError = null;
    notifyListeners();
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    _lastError = ErrorMapper.map(error);
    _session = null;
    _status = AuthGateStatus.signedOut;
    notifyListeners();
  }

  Future<AuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final session = await _repository.signInWithEmail(
      email: email,
      password: password,
    );
    _adopt(session);
    return session;
  }

  Future<AuthSession> register(RegistrationRequest request) async {
    final session = await _repository.register(request);
    _adopt(session);
    return session;
  }

  Future<void> sendPasswordResetEmail(String email) =>
      _repository.sendPasswordResetEmail(email);

  /// Applies a new password for the active password-recovery session. Callers
  /// should sign out afterwards so the user signs in again with the new
  /// password.
  Future<void> updatePassword(String newPassword) =>
      _repository.updatePassword(newPassword);

  Future<void> sendEmailVerification() => _repository.sendEmailVerification();

  Future<void> updateDisplayName(String name) =>
      _repository.updateDisplayName(name);

  Future<PhoneAuthChallenge> startPhoneOtp({
    required String phoneNumber,
    required PhoneOtpPurpose purpose,
    void Function()? onCodeSent,
  }) {
    return _repository.startPhoneOtp(
      phoneNumber: phoneNumber,
      purpose: purpose,
      onCodeSent: onCodeSent,
    );
  }

  Future<AuthSession?> verifyPhoneOtp({
    required String code,
    required PhoneOtpPurpose purpose,
  }) async {
    final session = await _repository.verifyPhoneOtp(
      code: code,
      purpose: purpose,
    );
    if (session != null) _adopt(session);
    return session;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _session = null;
    _status = AuthGateStatus.signedOut;
    _lastError = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await _repository.deleteAccount();
    _session = null;
    _status = AuthGateStatus.signedOut;
    _lastError = null;
    notifyListeners();
  }

  void refreshSession() {
    _repository
        .currentSession()
        .then((session) {
          if (session != null) _adopt(session);
        })
        .catchError((Object error) {
          _lastError = ErrorMapper.map(error);
          notifyListeners();
        });
  }

  void _adopt(AuthSession session) {
    _session = session;
    _status = AuthGateStatus.signedIn;
    _lastError = null;
    notifyListeners();
  }

  void clearError() {
    if (_lastError == null) return;
    _lastError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
