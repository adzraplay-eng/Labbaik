/// Names of the Cloud Firestore collections Labbaik will use
/// (CLAUDE.md, Phase 6 "suggested data organization").
///
/// Code must use these constants, never type collection names by hand.
/// A typo would otherwise create a second, empty collection without any
/// error, and the database security rules would not cover it.
abstract final class BackendCollections {
  static const String users = 'users';
  static const String roles = 'roles';
  static const String donations = 'donations';
  static const String donationPrograms = 'donation_programs';
  static const String donationVerifications = 'donation_verifications';
  static const String mosqueAssistance = 'mosque_assistance';
  static const String consultations = 'consultations';
  static const String consultationAnswers = 'consultation_answers';
  static const String faq = 'frequently_asked_questions';
  static const String quranDaily = 'quran_daily';
  static const String hadithDaily = 'hadith_daily';
  static const String prophetStories = 'prophet_stories';
  static const String paiMaterials = 'pai_materials';
  static const String paiFiles = 'pai_files';
  static const String dailyPrayers = 'daily_prayers';
  static const String worshipGuides = 'worship_guides';
  static const String prayerPreferences = 'prayer_preferences';
  static const String dhikrRecords = 'dhikr_records';
  static const String worshipJournals = 'worship_journals';
  static const String notifications = 'notifications';
  static const String announcements = 'announcements';
}
