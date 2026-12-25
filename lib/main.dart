import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/backend/account_cloud.dart';
import 'core/services/backend/backend_status.dart';
import 'core/services/backend/firestore_account_cloud.dart';
import 'features/authentication/data/firebase_auth_repository.dart';
import 'features/authentication/presentation/auth_providers.dart';
import 'features/prayer_schedule/presentation/location_intro.dart';
import 'features/profile/application/gender_provider.dart';

/// Entry point of Labbaik.
///
/// Firebase reads its settings from `android/app/google-services.json`. Until
/// that file exists the app still runs, with accounts switched off.
///
/// ProviderScope is where Riverpod stores the state of every provider.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var connected = false;
  try {
    await Firebase.initializeApp();
    connected = true;
  } catch (error) {
    debugPrint('Firebase is not configured: $error');
  }

  runApp(
    ProviderScope(
      overrides: [
        locationIntroProvider.overrideWithValue(true),
        genderQuestionProvider.overrideWithValue(true),
        if (connected) ...[
          backendStatusProvider.overrideWithValue(BackendStatus.connected),
          authRepositoryProvider.overrideWithValue(FirebaseAuthRepository()),
          accountCloudProvider.overrideWithValue(FirestoreAccountCloud()),
        ],
      ],
      child: const LabbaikApp(),
    ),
  );
}
