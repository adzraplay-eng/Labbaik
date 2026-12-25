import '../domain/app_user.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';

/// Used while no Firebase project is connected. Everyone is a guest and every
/// account action says so honestly; nothing is faked.
class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository();

  @override
  bool get isAvailable => false;

  @override
  Stream<AppUser?> userChanges() => Stream.value(null);

  @override
  Future<void> signIn({required String email, required String password}) =>
      _fail();

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _fail();

  @override
  Future<void> sendPasswordReset(String email) => _fail();

  @override
  Future<void> sendEmailVerification() => _fail();

  @override
  Future<void> reloadUser() => _fail();

  @override
  Future<void> signOut() => _fail();

  @override
  Future<void> deleteAccount(
    String password, {
    Future<void> Function()? beforeDelete,
  }) => _fail();

  Future<void> _fail() => Future.error(AuthFailure.fromCode('not-configured'));
}
