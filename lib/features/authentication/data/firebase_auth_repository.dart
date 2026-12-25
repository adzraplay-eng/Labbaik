import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../domain/app_user.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';

/// Real accounts, stored by Firebase Authentication. Firebase keeps the
/// session on the device, so users stay signed in after closing the app.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository([FirebaseAuth? auth])
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Pushes the user again after a reload, because Firebase does not always
  /// emit a change when only `emailVerified` changed.
  final _refreshed = StreamController<AppUser?>.broadcast();

  /// Codes that mean the saved session is no longer usable.
  static const _deadSession = {
    'user-token-expired',
    'user-not-found',
    'user-disabled',
  };

  @override
  bool get isAvailable => true;

  AppUser? _toAppUser(User? user) => user == null
      ? null
      : AppUser(
          id: user.uid,
          email: user.email ?? '',
          name: user.displayName,
          emailVerified: user.emailVerified,
        );

  @override
  Stream<AppUser?> userChanges() => Stream.multi((controller) {
    final subscriptions = [
      _auth
          .userChanges()
          .map(_toAppUser)
          .listen(controller.add, onError: controller.addError),
      _refreshed.stream.listen(controller.add),
    ];
    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };
  });

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      });

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    // The account exists from here on, so a failure below must not be shown
    // as "registration failed". The user can resend from the profile page.
    try {
      await result.user?.updateDisplayName(name);
      await result.user?.reload();
      _refreshed.add(_toAppUser(_auth.currentUser));
      await _auth.setLanguageCode('id');
      await _auth.currentUser?.sendEmailVerification();
    } catch (error) {
      debugPrint('Profile setup after registration failed: $error');
    }
  });

  @override
  Future<void> sendPasswordReset(String email) => _guard(() async {
    await _auth.setLanguageCode('id');
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      // Same answer for unknown emails, so nobody can test which exist.
      if (error.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<void> sendEmailVerification() => _withSession(() async {
    await _auth.setLanguageCode('id');
    await _auth.currentUser?.sendEmailVerification();
  });

  @override
  Future<void> reloadUser() => _withSession(() async {
    await _auth.currentUser?.reload();
    _refreshed.add(_toAppUser(_auth.currentUser));
  });

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<void> deleteAccount(
    String password, {
    Future<void> Function()? beforeDelete,
  }) => _withSession(() async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthFailure('Sesi berakhir. Silakan masuk lagi.');
    }
    try {
      // Firebase only deletes after a recent sign-in.
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
      await beforeDelete?.call();
      await user.delete();
    } on FirebaseAuthException catch (error) {
      if (error.code == 'invalid-credential' ||
          error.code == 'wrong-password') {
        throw const AuthFailure('Kata sandi salah. Akun tidak dihapus.');
      }
      rethrow;
    }
  });

  /// For actions on the signed-in account: an expired or deleted account is
  /// signed out with a clear message.
  Future<void> _withSession(Future<void> Function() action) => _guard(() async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      if (!_deadSession.contains(error.code)) rethrow;
      await _auth.signOut();
      throw const AuthFailure('Sesi berakhir. Silakan masuk lagi.');
    }
  });

  /// Turns every error into an [AuthFailure], so none goes unnoticed.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AuthFailure {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure.fromCode(error.code);
    } catch (error) {
      debugPrint('Auth error: $error');
      throw AuthFailure.fromCode('unknown');
    }
  }
}
