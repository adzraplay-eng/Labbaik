/// Every route path in one place. Screens navigate with these names
/// (for example `context.go(AppRoutes.sedekah)`) instead of typing paths,
/// so a typo becomes a compile error instead of a broken link.
abstract final class AppRoutes {
  // The five tabs of the bottom navigation bar.
  static const String home = '/';
  static const String ibadah = '/ibadah';
  static const String sedekah = '/sedekah';
  static const String knowledge = '/pengetahuan';
  static const String profile = '/profil';

  // Sign-in pages (full screen, without the bottom bar).
  static const String login = '/masuk';
  static const String register = '/daftar';
  static const String forgotPassword = '/lupa-password';

  /// Query parameter that remembers the page a guest wanted to open.
  static const String fromParameter = 'dari';

  // Inside Ibadah (real screens in Phase 5).
  static const String prayerTimes = '/ibadah/jadwal-salat';
  static const String dailyPrayers = '/ibadah/doa-harian';

  /// A Doa Harian category page, for example `/ibadah/doa-harian/kategori/tidur`.
  static String dailyPrayerCategory(String id) => '$dailyPrayers/kategori/$id';

  /// One doa's detail page, for example `/ibadah/doa-harian/doa/doa-3`.
  static String dailyPrayerDetail(String id) => '$dailyPrayers/doa/$id';
  static const String dhikr = '/ibadah/dzikir';
  static const String worshipGuides = '/ibadah/panduan';
  static const String journal = '/ibadah/jurnal';
  static const String reminders = '/ibadah/pengingat';

  // Inside Sedekah.
  static const String sedekahPalestine = '/sedekah/palestina';
  static const String sedekahDaily = '/sedekah/seribu-sehari';
  static const String sedekahMosque = '/sedekah/masjid';
  static const String helpedMosques = '/sedekah/masjid-dibantu';

  // Inside Pengetahuan Islami.
  static const String ayatOfTheDay = '/pengetahuan/ayat-hari-ini';
  static const String hadithOfTheDay = '/pengetahuan/hadis-hari-ini';
  static const String prophetStories = '/pengetahuan/kisah-nabi';
  static const String paiMaterials = '/pengetahuan/materi-pai';
  static const String consultation = '/pengetahuan/konsultasi';
  static const String faq = '/pengetahuan/tanya-jawab';

  // Phase 6: /admin
}
