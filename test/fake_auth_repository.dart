import 'dart:async';

import 'package:labbaik/features/authentication/domain/app_user.dart';
import 'package:labbaik/features/authentication/domain/auth_failure.dart';
import 'package:labbaik/features/authentication/domain/auth_repository.dart';

/// An in-memory stand-in for Firebase, used only by tests.
class FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<AppUser?>.broadcast();
  final Map<String, (String password, AppUser user)> _accounts = {};
  final List<String> resetEmails = [];
  int registerCalls = 0;
  AppUser? currentUser;

  void addAccount(
    String name,
    String email,
    String password, {
    bool signedIn = false,
  }) {
    final user = AppUser(id: email, email: email, name: name);
    _accounts[email] = (password, user);
    if (signedIn) currentUser = user;
  }

  void _emit(AppUser? user) {
    currentUser = user;
    _changes.add(user);
  }

  void dispose() => _changes.close();

  @override
  bool get isAvailable => true;

  @override
  Stream<AppUser?> userChanges() async* {
    yield currentUser;
    yield* _changes.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final account = _accounts[email];
    if (account == null || account.$1 != password) {
      throw AuthFailure.fromCode('invalid-credential');
    }
    _emit(account.$2);
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    registerCalls++;
    addAccount(name, email, password);
    _emit(_accounts[email]!.$2);
  }

  @override
  Future<void> sendPasswordReset(String email) async => resetEmails.add(email);

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> reloadUser() async {}

  @override
  Future<void> signOut() async => _emit(null);

  @override
  Future<void> deleteAccount(
    String password, {
    Future<void> Function()? beforeDelete,
  }) async {
    final email = currentUser!.email;
    if (_accounts[email]!.$1 != password) {
      throw const AuthFailure('Kata sandi salah. Akun tidak dihapus.');
    }
    await beforeDelete?.call();
    _accounts.remove(email);
    _emit(null);
  }
}
