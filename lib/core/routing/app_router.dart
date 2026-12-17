import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/authentication/presentation/auth_providers.dart';
import '../../features/authentication/presentation/forgot_password_page.dart';
import '../../features/authentication/presentation/login_page.dart';
import '../../features/authentication/presentation/register_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../shared/widgets/feature_placeholder_page.dart';
import '../../shared/widgets/state_views.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';

/// The app's GoRouter. It re-checks [authRedirect] whenever the user signs in
/// or out, which is how protected routes work.
///
/// All pages are children of Home, so they always have a back button.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Listen (not watch), so the router is not rebuilt on login or logout.
  final sessionChanged = ValueNotifier(0);
  ref.listen(authStateProvider, (_, _) => sessionChanged.value++);

  String child(String path) => path.substring(1);

  final router = GoRouter(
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
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
        routes: [
          GoRoute(
            path: child(AppRoutes.ibadah),
            builder: (context, state) => const FeaturePlaceholderPage(
              title: AppStrings.ibadah,
              icon: Icons.mosque_outlined,
              plannedPhase: 'Fase 4',
              tone: AppTone.mint,
            ),
          ),
          GoRoute(
            path: child(AppRoutes.sedekah),
            builder: (context, state) => const FeaturePlaceholderPage(
              title: AppStrings.sedekah,
              icon: Icons.volunteer_activism_outlined,
              plannedPhase: 'Fase 4',
              tone: AppTone.rose,
            ),
          ),
          GoRoute(
            path: child(AppRoutes.knowledge),
            builder: (context, state) => const FeaturePlaceholderPage(
              title: AppStrings.knowledge,
              icon: Icons.menu_book_outlined,
              plannedPhase: 'Fase 4',
              tone: AppTone.sand,
            ),
          ),
          GoRoute(
            path: child(AppRoutes.profile),
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: child(AppRoutes.login),
            builder: (context, state) => LoginPage(
              from: state.uri.queryParameters[AppRoutes.fromParameter],
            ),
          ),
          GoRoute(
            path: child(AppRoutes.register),
            builder: (context, state) => RegisterPage(
              from: state.uri.queryParameters[AppRoutes.fromParameter],
            ),
          ),
          GoRoute(
            path: child(AppRoutes.forgotPassword),
            builder: (context, state) => const ForgotPasswordPage(),
          ),
        ],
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
