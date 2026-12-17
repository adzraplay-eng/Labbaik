/// An authentication error with a message that is safe to show to users.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  /// Turns a Firebase Auth error code into a clear Indonesian message.
  factory AuthFailure.fromCode(String code) => AuthFailure(switch (code) {
    'invalid-email' => 'Format email tidak valid.',
    // One message for "no such account" and "wrong password", so nobody can
    // use the login form to find out which emails are registered.
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'Email atau kata sandi salah.',
    'user-disabled' => 'Akun ini dinonaktifkan. Hubungi admin.',
    'email-already-in-use' => 'Email ini sudah terdaftar. Silakan masuk.',
    'weak-password' => 'Kata sandi terlalu lemah.',
    'password-does-not-meet-requirements' =>
      'Kata sandi belum memenuhi syarat keamanan.',
    'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
    'network-request-failed' => 'Tidak ada koneksi internet.',
    'operation-not-allowed' => 'Masuk dengan email belum diaktifkan di server.',
    'not-configured' => notConfiguredMessage,
    _ => 'Terjadi kesalahan. Silakan coba lagi.',
  });

  static const String notConfiguredMessage =
      'Server belum terhubung, jadi akun belum bisa digunakan.';

  final String message;

  @override
  String toString() => message;
}
