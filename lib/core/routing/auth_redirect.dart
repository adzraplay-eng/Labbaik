import 'app_routes.dart';

/// Pages that need an account. Later features (consultation, donation
/// history) are added here.
const Set<String> protectedRoutes = {AppRoutes.profile, AppRoutes.journal};

/// Pages that only make sense for guests.
const Set<String> guestOnlyRoutes = {
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

/// Decides where to send the user. Returns null to stay on [uri].
///
/// [signedIn] is null while the saved session is still loading.
String? authRedirect({required Uri uri, required bool? signedIn}) {
  if (signedIn == null) return null;

  final path = uri.path;
  if (!signedIn && protectedRoutes.contains(path)) {
    return Uri(
      path: AppRoutes.login,
      queryParameters: {AppRoutes.fromParameter: path},
    ).toString();
  }
  if (signedIn && guestOnlyRoutes.contains(path)) {
    return afterLoginLocation(uri.queryParameters[AppRoutes.fromParameter]);
  }
  return null;
}

/// Where to go after signing in. Only known private pages are accepted, so a
/// crafted link cannot send the user somewhere unexpected.
String afterLoginLocation(String? from) =>
    protectedRoutes.contains(from) ? from! : AppRoutes.home;
