/// Fixed interface text. Keeping it in one place makes later translation
/// easier and stops typos from spreading across screens.
abstract final class AppStrings {
  static const String appName = 'Labbaik';

  /// The word "labbaik" written in Arabic.
  static const String appNameArabic = 'لَبَّيْكَ';
  static const String tagline = 'Teman ibadah dan kebaikan harianmu';
  static const String greeting = "Assalamu'alaikum";
  static const String mainSections = 'Bagian utama';

  // Main sections (bottom navigation is built in Phase 4)
  static const String home = 'Beranda';
  static const String ibadah = 'Ibadah';
  static const String sedekah = 'Sedekah';
  static const String knowledge = 'Pengetahuan Islami';
  static const String profile = 'Profil';

  /// Short label for the bottom bar, where the full name would not fit.
  static const String knowledgeShort = 'Ilmu';

  /// Small badge on features whose real screen is not built yet.
  static const String comingSoonBadge = 'Segera';

  // Shared states
  static const String loading = 'Memuat...';
  static const String retry = 'Coba lagi';
  static const String emptyTitle = 'Belum ada data';
  static const String errorTitle = 'Terjadi kesalahan';
  static const String comingSoon = 'Fitur ini sedang dikembangkan';
  static const String notFoundTitle = 'Halaman tidak ditemukan';
  static const String backToHome = 'Kembali ke Beranda';
  // Doa Harian
  static const String doaTitle = 'Doa Harian';
  static const String dzikirTitle = 'Dzikir dan Tasbih';
  static const String tasbihTitle = 'Tasbih Digital';
  static const String tasbihSubtitle = 'Penghitung dzikir';
  static const String doaSearchHint = 'Cari doa (judul, Latin, arti)';
  static const String doaTabAll = 'Semua';
  static const String doaTabSaved = 'Tersimpan';
  static const String doaNotFound = 'Doa tidak ditemukan';
  static const String doaNotFoundHint = 'Coba kata lain.';
  static const String doaNoSaved = 'Belum ada doa tersimpan';
  static const String doaNoSavedHint =
      'Ketuk ikon penanda pada sebuah doa untuk menyimpannya di sini.';
  static const String doaSave = 'Simpan doa';
  static const String doaUnsave = 'Hapus dari tersimpan';
  static const String doaLatin = 'Latin';
  static const String doaMeaning = 'Artinya';
  static const String doaSourceLabel = 'Sumber';
  static const String doaNoteLabel = 'Keterangan';
  static const String doaSeeFull = 'Lihat lengkap';
  static const String doaCategoryMissing = 'Kategori tidak ditemukan';
  static const String doaMissing = 'Doa tidak ditemukan';
}
