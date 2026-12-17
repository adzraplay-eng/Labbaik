import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the app is connected to Firebase.
enum BackendStatus {
  /// No Firebase project is connected yet (true until Phase 3).
  notConfigured,

  /// Firebase started successfully.
  connected,

  /// Firebase was configured but failed to start.
  failed,
}

/// The current backend status. Screens read this to explain honestly when
/// online features are unavailable, instead of pretending they work.
///
/// This is the default; `main.dart` overrides it when Firebase starts.
final backendStatusProvider = Provider<BackendStatus>(
  (ref) => BackendStatus.notConfigured,
);
