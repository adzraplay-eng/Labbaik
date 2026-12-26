import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/authentication/presentation/auth_providers.dart';
import '../../features/authentication/presentation/forgot_password_page.dart';
import '../../features/authentication/presentation/login_page.dart';
import '../../features/authentication/presentation/register_page.dart';
import '../../features/consultation/presentation/ask_page.dart';
import '../../features/consultation/presentation/consultation_page.dart';
import '../../features/consultation/presentation/faq_page.dart';
import '../../features/consultation/presentation/thread_page.dart';
import '../../features/daily_prayers/data/doa_sections.dart';
import '../../features/daily_prayers/domain/doa.dart';
import '../../features/daily_prayers/presentation/doa_category_page.dart';
import '../../features/daily_prayers/presentation/doa_detail_page.dart';
import '../../features/daily_prayers/presentation/doa_home_page.dart';
import '../../features/dhikr/presentation/tasbih_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/ibadah/presentation/ibadah_page.dart';
import '../../features/islamic_knowledge/data/hadith_index.dart';
import '../../features/islamic_knowledge/domain/ayah.dart';
import '../../features/islamic_knowledge/presentation/hadith_page.dart';
import '../../features/islamic_knowledge/presentation/saved_hadith_page.dart';
import '../../features/islamic_knowledge/presentation/ayah_page.dart';
import '../../features/islamic_knowledge/presentation/saved_ayat_page.dart';
import '../../features/islamic_knowledge/presentation/knowledge_page.dart';
import '../../features/pai_materials/domain/pai_material.dart';
import '../../features/pai_materials/presentation/pai_pages.dart';
import '../../features/pai_materials/presentation/section_page.dart';
import '../../features/prayer_schedule/presentation/prayer_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/prophet_stories/data/prophet_index.dart';
import '../../features/prophet_stories/presentation/prophet_pages.dart';
import '../../features/sedekah/presentation/sedekah_page.dart';
import '../../features/worship_guides/presentation/guide_page.dart';
import '../../features/worship_guides/presentation/guides_page.dart';
import '../../features/worship_journal/presentation/journal_page.dart';
import '../../shared/models/feature_link.dart';
import '../../shared/widgets/feature_placeholder_page.dart';
import '../../shared/widgets/state_views.dart';
import '../constants/app_features.dart';
import '../constants/app_strings.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';
import 'main_shell.dart';

/// The app's GoRouter.
///
/// - The five tabs live inside a shell with the bottom navigation bar.
/// - Feature pages are children of their tab, so they keep the bar and have a
///   back button.
/// - Login, register and password reset are full-screen pages on top.
///
/// It re-checks [authRedirect] whenever the user signs in or out, which is
/// how protected routes work.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Listen (not watch), so the router is not rebuilt on login or logout.
  final sessionChanged = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => sessionChanged.value++);

  // Full-screen pages opened from a tab cover the bottom bar through this.
  final rootKey = GlobalKey<NavigatorState>();

  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.home,
    refreshListenable: sessionChanged,
    redirect: (context, state) {
      final session = ref.read(authStateProvider);
      return authRedirect(
        uri: state.uri,
        signedIn: session.isLoading ? null : session.value != null,
      );
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ibadah,
                builder: (context, state) => const IbadahPage(),
                routes: [
                  // Jadwal Salat, Jurnal, Doa Harian and Dzikir dan Tasbih are
                  // built (Phase 5); the rest are still "coming soon" pages.
                  GoRoute(
                    path: 'jadwal-salat',
                    builder: (context, state) => const PrayerPage(),
                  ),
                  GoRoute(
                    path: 'panduan',
                    builder: (context, state) => const GuidesPage(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (context, state) =>
                            GuidePage(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'jurnal',
                    builder: (context, state) => const JournalPage(),
                  ),
                  _doaRoutes(doaSection),
                  _doaRoutes(
                    dzikirSection,
                    extra: [
                      GoRoute(
                        path: 'tasbih',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => const TasbihPage(),
                      ),
                    ],
                  ),
                  ..._featureRoutes(
                    AppRoutes.ibadah,
                    ibadahFeatures
                        .where(
                          (f) =>
                              f.route != AppRoutes.prayerTimes &&
                              f.route != AppRoutes.journal &&
                              f.route != AppRoutes.worshipGuides &&
                              f.route != doaSection.basePath &&
                              f.route != dzikirSection.basePath,
                        )
                        .toList(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.sedekah,
                builder: (context, state) => const SedekahPage(),
                routes: _featureRoutes(AppRoutes.sedekah, [
                  ...sedekahPrograms,
                  helpedMosquesFeature,
                ]),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.knowledge,
                builder: (context, state) => const KnowledgePage(),
                routes: [
                  GoRoute(
                    path: 'ayat-hari-ini',
                    builder: (context, state) => const AyahPage(),
                    routes: [
                      GoRoute(
                        path: 'tersimpan',
                        builder: (context, state) => const SavedAyatPage(),
                        routes: [
                          GoRoute(
                            path: ':surah/:ayah',
                            // An unknown address falls back to today's ayah.
                            builder: (context, state) => AyahPage(
                              at: AyahRef.tryParse(
                                state.pathParameters['surah']!,
                                state.pathParameters['ayah']!,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'hadis-hari-ini',
                    builder: (context, state) => const HadithPage(),
                    routes: [
                      GoRoute(
                        path: 'tersimpan',
                        builder: (context, state) => const SavedHadithPage(),
                        routes: [
                          GoRoute(
                            path: ':id',
                            // An unknown id falls back to today's hadith.
                            builder: (context, state) {
                              final id = int.tryParse(
                                state.pathParameters['id']!,
                              );
                              return HadithPage(
                                id: hadithIds.contains(id) ? id : null,
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'kisah-nabi',
                    builder: (context, state) => const ProphetListPage(),
                    routes: [
                      GoRoute(
                        path: ':number',
                        // An unknown number falls back to the list.
                        builder: (context, state) {
                          final n = int.tryParse(
                            state.pathParameters['number']!,
                          );
                          return n == null || n < 1 || n > prophetNames.length
                              ? const ProphetListPage()
                              : ProphetStoryPage(number: n);
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'materi-pai',
                    builder: (context, state) => const PaiPage(),
                    routes: [
                      GoRoute(
                        path: ':grade',
                        // An unknown class falls back to the class list.
                        builder: (context, state) {
                          final grade = state.pathParameters['grade']!;
                          return paiGrades.contains(grade)
                              ? PaiGradePage(grade: grade)
                              : const PaiPage();
                        },
                        routes: [
                          GoRoute(
                            path: ':section',
                            builder: (context, state) => _sectionPage(
                              state.pathParameters['grade']!,
                              state.pathParameters['section']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'konsultasi',
                    builder: (context, state) => const ConsultationPage(),
                    routes: [
                      // Before ':id', which would otherwise take it.
                      GoRoute(
                        path: 'tanya',
                        builder: (context, state) => const AskPage(),
                      ),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) =>
                            ThreadPage(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'tanya-jawab',
                    builder: (context, state) => const FaqPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            LoginPage(from: state.uri.queryParameters[AppRoutes.fromParameter]),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => RegisterPage(
          from: state.uri.queryParameters[AppRoutes.fromParameter],
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
    ],
    // Shown for any unknown path instead of crashing.
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: ErrorView(
        title: AppStrings.notFoundTitle,
        message: state.uri.toString(),
        onRetry: () => context.go(AppRoutes.home),
      ),
    ),
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanged.dispose();
  });
  return router;
});

/// The list of one section of a class. An unknown class or section falls back
/// to the class list.
Widget _sectionPage(String grade, String slug) {
  final section = PaiSection.bySlug(slug);
  if (section == null || !paiGrades.contains(grade)) return const PaiPage();
  return SectionPage(grade: grade, section: section);
}

/// One "coming soon" page per feature. Phase 5 swaps each for the real screen.
List<GoRoute> _featureRoutes(String base, List<FeatureLink> links) => [
  for (final link in links)
    GoRoute(
      // '/ibadah/doa-harian' inside '/ibadah' becomes 'doa-harian'.
      path: link.route.substring(base.length + 1),
      builder: (context, state) => FeaturePlaceholderPage(
        title: link.title,
        icon: link.icon,
        plannedPhase: link.plannedPhase,
        tone: link.tone,
      ),
    ),
];

/// The pages of one Doa section: its list, its categories and each doa.
GoRoute _doaRoutes(DoaSection section, {List<GoRoute> extra = const []}) =>
    GoRoute(
      // '/ibadah/doa-harian' inside '/ibadah' becomes 'doa-harian'.
      path: section.basePath.substring(AppRoutes.ibadah.length + 1),
      builder: (context, state) => DoaHomePage(section: section),
      routes: [
        ...extra,
        GoRoute(
          path: 'kategori/:id',
          builder: (context, state) => DoaCategoryPage(
            section: section,
            categoryId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: 'doa/:id',
          builder: (context, state) =>
              DoaDetailPage(doaId: state.pathParameters['id'] ?? ''),
        ),
      ],
    );
