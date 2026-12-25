import 'app_user.dart';

/// Everything the app can do with accounts. Methods throw [AuthFailure].
///
/// The app talks to this interface; tests swap in a fake implementation.
abstract interface class AuthRepository {
  /// False when no Firebase project is connected.
  bool get isAvailable;

  /// Emits the current user now and on every change (login, logout, profile
  /// or verification updates). Null means signed out.
  Stream<AppUser?> userChanges();

  Future<void> signIn({required String email, required String password});

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> sendEmailVerification();

  /// Asks the server again, for example after the user verified their email.
  Future<void> reloadUser();

  Future<void> signOut();

  /// Permanently deletes the signed-in account. The password is asked again so
  /// that nobody else holding an unlocked phone can do this. [beforeDelete]
  /// runs once the password is accepted; if it throws, the account stays.
  Future<void> deleteAccount(
    String password, {
    Future<void> Function()? beforeDelete,
  });
}
