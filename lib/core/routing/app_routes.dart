/// Every route path in one place. Screens navigate with these names
/// (for example `context.go(AppRoutes.sedekah)`) instead of typing paths,
/// so a typo becomes a compile error instead of a broken link.
abstract final class AppRoutes {
  static const String home = '/';
  static const String ibadah = '/ibadah';
  static const String sedekah = '/sedekah';
  static const String knowledge = '/pengetahuan';
  static const String profile = '/profil';
  static const String login = '/masuk';
  static const String register = '/daftar';
  static const String forgotPassword = '/lupa-password';

  /// Query parameter that remembers the page a guest wanted to open.
  static const String fromParameter = 'dari';

  // Added in later phases:
  // Phase 5: feature detail pages (doa, dzikir, jadwal salat, ...)
  // Phase 6: /admin
}
