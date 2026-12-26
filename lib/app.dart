import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_strings.dart';
import 'core/routing/app_router.dart';
import 'core/services/backend/presence_beat.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_providers.dart';
import 'features/daily_prayers/application/saved_doa_provider.dart';
import 'features/islamic_knowledge/application/ayah_provider.dart';
import 'features/islamic_knowledge/application/hadith_provider.dart';
import 'features/prayer_schedule/presentation/location_intro.dart';
import 'features/profile/presentation/gender_gate.dart';

/// The root widget. It connects the theme and the router, both read from
/// Riverpod providers.
class LabbaikApp extends ConsumerWidget {
  const LabbaikApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useGoogleFonts = ref.watch(useGoogleFontsProvider);
    // Kept alive so guest bookmarks move to the account right at sign-in,
    // not only once their screen is opened.
    ref
      ..listen(savedDoaProvider, (_, _) {})
      ..listen(savedAyahProvider, (_, _) {})
      ..listen(savedHadithProvider, (_, _) {});
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(useGoogleFonts: useGoogleFonts),
      darkTheme: AppTheme.dark(useGoogleFonts: useGoogleFonts),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(appRouterProvider),
      // The gender question comes first; the location screen waits below it.
      builder: (context, child) => PresenceBeat(
        child: GenderGate(child: LocationIntroGate(child: child!)),
      ),
    );
  }
}
