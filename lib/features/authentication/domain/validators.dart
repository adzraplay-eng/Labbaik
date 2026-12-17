/// Form validation rules. Each returns an error message, or null when valid.
/// Firebase checks again on the server; these just give faster feedback.
abstract final class Validators {
  static const int minPasswordLength = 8;

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Nama wajib diisi.';
    if (text.length < 3) return 'Nama minimal 3 huruf.';
    if (text.length > 50) return 'Nama maksimal 50 huruf.';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi.';
    if (!_email.hasMatch(text)) return 'Format email tidak valid.';
    return null;
  }

  /// For login: only require something, so older passwords still work.
  static String? loginPassword(String? value) =>
      (value ?? '').isEmpty ? 'Kata sandi wajib diisi.' : null;

  /// For registration: at least 8 characters with a letter and a number.
  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Kata sandi wajib diisi.';
    if (text.length < minPasswordLength) {
      return 'Kata sandi minimal $minPasswordLength karakter.';
    }
    if (!text.contains(RegExp('[A-Za-z]')) || !text.contains(RegExp('[0-9]'))) {
      return 'Gunakan huruf dan angka.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) =>
      value == password ? null : 'Konfirmasi kata sandi tidak sama.';
}
