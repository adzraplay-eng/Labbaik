import 'package:material_ui/material_ui.dart';

import '../../shared/models/feature_link.dart';
import '../routing/app_routes.dart';
import '../theme/app_colors.dart';

/// The features inside each main section (CLAUDE.md section 4).
/// Their real screens are built in Phase 5; until then each opens a labelled
/// "coming soon" page.

const ibadahFeatures = [
  FeatureLink(
    title: 'Jadwal Salat',
    subtitle: 'Waktu salat sesuai lokasimu',
    icon: Icons.schedule_outlined,
    route: AppRoutes.prayerTimes,
    available: true,
    tone: AppTone.mint,
  ),
  FeatureLink(
    title: 'Doa Harian',
    subtitle: 'Doa sehari-hari beserta artinya',
    icon: Icons.auto_stories_outlined,
    route: AppRoutes.dailyPrayers,
    tone: AppTone.sky,
    available: true,
  ),
  FeatureLink(
    title: 'Dzikir dan Tasbih',
    subtitle: 'Dzikir harian dan tasbih digital',
    icon: Icons.blur_circular_outlined,
    route: AppRoutes.dhikr,
    tone: AppTone.lilac,
    available: true,
  ),
  FeatureLink(
    title: 'Panduan Ibadah',
    subtitle: 'Wudhu, salat, zikir, puasa, dan lainnya',
    icon: Icons.explore_outlined,
    route: AppRoutes.worshipGuides,
    tone: AppTone.sand,
    available: true,
  ),
  FeatureLink(
    title: 'Jurnal Ibadah',
    subtitle: 'Catat dan nilai ibadah harianmu',
    icon: Icons.edit_note_outlined,
    route: AppRoutes.journal,
    tone: AppTone.mint,
    available: true,
  ),
  FeatureLink(
    title: 'Notifikasi Pengingat',
    subtitle: 'Atur pengingat salat dan kebaikan',
    icon: Icons.notifications_none_outlined,
    route: AppRoutes.reminders,
    tone: AppTone.rose,
  ),
];

/// The three donation programs.
const sedekahPrograms = [
  FeatureLink(
    title: 'Sedekah untuk Palestina',
    subtitle: 'Bantuan kemanusiaan lewat mitra terpercaya',
    icon: Icons.favorite_border,
    route: AppRoutes.sedekahPalestine,
    tone: AppTone.rose,
  ),
  FeatureLink(
    title: 'Sedekah Seribu Sehari',
    subtitle: 'Kebiasaan sedekah Rp1.000 setiap hari',
    icon: Icons.event_repeat_outlined,
    route: AppRoutes.sedekahDaily,
    tone: AppTone.mint,
  ),
  FeatureLink(
    title: 'Sedekah untuk Masjid',
    subtitle: 'Bantu masjid yang membutuhkan',
    icon: Icons.mosque_outlined,
    route: AppRoutes.sedekahMosque,
    tone: AppTone.sand,
  ),
];

const helpedMosquesFeature = FeatureLink(
  title: 'Masjid yang Telah Kami Bantu',
  subtitle: 'Dokumentasi bantuan untuk masjid',
  icon: Icons.photo_library_outlined,
  route: AppRoutes.helpedMosques,
  tone: AppTone.sky,
);

const knowledgeFeatures = [
  FeatureLink(
    title: 'Ayat Hari Ini',
    subtitle: "Satu ayat Al-Qur'an setiap hari",
    icon: Icons.auto_stories_outlined,
    route: AppRoutes.ayatOfTheDay,
    tone: AppTone.sand,
    available: true,
  ),
  FeatureLink(
    title: 'Hadis Hari Ini',
    subtitle: 'Satu hadis pilihan setiap hari',
    icon: Icons.format_quote_outlined,
    route: AppRoutes.hadithOfTheDay,
    tone: AppTone.lilac,
    available: true,
  ),
  FeatureLink(
    title: 'Kisah Nabi dan Rasul',
    subtitle: 'Perjalanan dan pelajaran hidup para nabi',
    icon: Icons.history_edu_outlined,
    route: AppRoutes.prophetStories,
    tone: AppTone.mint,
    available: true,
  ),
  FeatureLink(
    title: 'Materi PAI',
    subtitle: 'Kelas X, XI, dan XII',
    icon: Icons.school_outlined,
    route: AppRoutes.paiMaterials,
    tone: AppTone.sky,
    available: true,
  ),
  FeatureLink(
    title: 'Konsultasi Islami',
    subtitle: 'Tanya seputar Islam kepada tim Rohis',
    icon: Icons.forum_outlined,
    route: AppRoutes.consultation,
    tone: AppTone.rose,
    available: true,
  ),
  FeatureLink(
    title: 'Pertanyaan Umum',
    subtitle: 'Pertanyaan yang sering diajukan',
    icon: Icons.help_outline,
    route: AppRoutes.faq,
    tone: AppTone.sand,
    available: true,
  ),
];
