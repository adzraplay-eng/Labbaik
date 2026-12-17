/// The signed-in person, as the rest of the app sees them.
///
/// Screens use this instead of Firebase's own `User`, so only the data layer
/// depends on Firebase.
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    this.name,
    this.emailVerified = false,
  });

  final String id;
  final String email;
  final String? name;
  final bool emailVerified;
}
