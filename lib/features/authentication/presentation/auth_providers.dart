import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/unconfigured_auth_repository.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

/// `main.dart` replaces this with the Firebase repository once Firebase starts.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const UnconfiguredAuthRepository(),
);

/// The session: loading, a signed-in [AppUser], or null for a guest.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).userChanges(),
);
