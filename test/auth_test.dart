import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:labbaik/core/services/backend/account_cloud.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/constants/app_strings.dart';
import 'package:labbaik/core/routing/app_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/core/routing/auth_redirect.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/authentication/domain/auth_failure.dart';
import 'package:labbaik/features/authentication/domain/validators.dart';
import 'package:labbaik/features/authentication/presentation/auth_providers.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_account_cloud.dart';
import 'fake_auth_repository.dart';

Future<GoRouter> pumpApp(
  WidgetTester tester,
  FakeAuthRepository auth, {
  FakeAccountCloud? cloud,
}) async {
  addTearDown(auth.dispose);
  final container = ProviderContainer(
    overrides: [
      useGoogleFontsProvider.overrideWithValue(false),
      authRepositoryProvider.overrideWithValue(auth),
      if (cloud != null) accountCloudProvider.overrideWithValue(cloud),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const LabbaikApp()),
  );
  await tester.pumpAndSettle();
  return container.read(appRouterProvider);
}

/// Taps the Profil tab in the bottom bar (the label also appears on the
/// Profil page itself once signed in).
Future<void> openProfile(WidgetTester tester) => press(
  tester,
  find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(AppStrings.profile),
  ),
);

Future<void> fill(WidgetTester tester, String label, String value) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

Future<void> press(WidgetTester tester, Finder finder) async {
  // Lists only build the rows near the screen, so scroll to far-away ones.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 300);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Rules', () {
    test('validators', () {
      expect(Validators.email('bukan-email'), isNotNull);
      expect(Validators.email(' siswa@sekolah.sch.id '), isNull);
      expect(Validators.newPassword('pendek1'), isNotNull);
      expect(Validators.newPassword('tanpaangka'), isNotNull);
      expect(Validators.newPassword('rahasia123'), isNull);
      expect(Validators.name('  '), isNotNull);
      expect(Validators.confirmPassword('a', 'b'), isNotNull);
    });

    test('guests are sent to login for protected pages only', () {
      expect(
        authRedirect(uri: Uri.parse('/profil'), signedIn: false),
        '/masuk?dari=%2Fprofil',
      );
      expect(authRedirect(uri: Uri.parse('/ibadah'), signedIn: false), isNull);
      expect(authRedirect(uri: Uri.parse('/profil'), signedIn: null), isNull);
    });

    test('protection covers the pages under a protected one', () {
      for (final path in [
        '/pengetahuan/konsultasi',
        '/pengetahuan/konsultasi/abc',
      ]) {
        expect(
          authRedirect(uri: Uri.parse(path), signedIn: false),
          startsWith('/masuk?dari='),
        );
        expect(afterLoginLocation(path), path);
      }
      for (final path in [
        '/pengetahuan/tanya-jawab',
        '/pengetahuan/konsultasix',
      ]) {
        expect(authRedirect(uri: Uri.parse(path), signedIn: false), isNull);
      }
    });

    test('signed-in users skip login, and odd targets are ignored', () {
      expect(
        authRedirect(uri: Uri.parse('/masuk?dari=/profil'), signedIn: true),
        AppRoutes.profile,
      );
      expect(afterLoginLocation('https://contoh.invalid'), AppRoutes.home);
      expect(afterLoginLocation(null), AppRoutes.home);
      for (final dots in ['/profil/../sedekah', '/profil/%2e%2e/sedekah']) {
        expect(afterLoginLocation(dots), AppRoutes.home, reason: dots);
      }
    });

    test('wrong password and unknown email give the same message', () {
      expect(
        AuthFailure.fromCode('wrong-password').message,
        AuthFailure.fromCode('user-not-found').message,
      );
    });
  });

  group('Flows (with a fake server)', () {
    testWidgets('login returns to profile, logout returns home', (
      tester,
    ) async {
      final auth = FakeAuthRepository()
        ..addAccount('Aisyah', 'aisyah@contoh.id', 'rahasia123');
      await pumpApp(tester, auth);
      await openProfile(tester);
      expect(find.text('Selamat datang kembali di Labbaik.'), findsOneWidget);

      await fill(tester, 'Email', 'aisyah@contoh.id');
      await fill(tester, 'Kata sandi', 'salah');
      await press(tester, find.widgetWithText(FilledButton, 'Masuk'));
      expect(find.text('Email atau kata sandi salah.'), findsOneWidget);

      await fill(tester, 'Kata sandi', 'rahasia123');
      await press(tester, find.widgetWithText(FilledButton, 'Masuk'));
      expect(find.text('Aisyah'), findsOneWidget);

      await press(tester, find.text('Keluar'));
      await press(tester, find.widgetWithText(FilledButton, 'Keluar'));
      expect(find.text(AppStrings.appName), findsOneWidget);
      expect(auth.currentUser, isNull);
    });

    testWidgets('a guest can leave the login page with back', (tester) async {
      await pumpApp(tester, FakeAuthRepository());
      await openProfile(tester);
      expect(find.text('Selamat datang kembali di Labbaik.'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.appName), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('phone back on a lone login page goes Home, not out', (
      tester,
    ) async {
      final router = await pumpApp(tester, FakeAuthRepository());
      // A guest opening Profil by link is redirected to login with nothing
      // behind it.
      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(find.text('Selamat datang kembali di Labbaik.'), findsOneWidget);

      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(handled, isTrue);
      expect(find.text(AppStrings.appName), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('a signed-in user opens Profil from the bar and sees the '
        'greeting name on Home', (tester) async {
      final auth = FakeAuthRepository()
        ..addAccount(
          'Umar Faruq',
          'umar@contoh.id',
          'rahasia123',
          signedIn: true,
        );
      await pumpApp(tester, auth);
      expect(find.textContaining('Umar'), findsOneWidget);

      await openProfile(tester);
      expect(find.text('Umar Faruq'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Riwayat donasi'), 200);
      expect(find.text('Riwayat donasi'), findsOneWidget);
    });

    testWidgets('register checks fields, then opens the profile', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await pumpApp(tester, auth);
      await openProfile(tester);
      await press(tester, find.text('Belum punya akun? Daftar'));

      await press(tester, find.text('Buat akun'));
      expect(find.text('Nama wajib diisi.'), findsOneWidget);
      expect(auth.registerCalls, 0);

      await fill(tester, 'Nama', 'Bilal');
      await fill(tester, 'Email', 'bilal@contoh.id');
      await fill(tester, 'Kata sandi', 'rahasia123');
      await fill(tester, 'Ulangi kata sandi', 'rahasia123');
      await press(tester, find.text('Buat akun'));

      expect(auth.registerCalls, 1);
      expect(find.text('Bilal'), findsOneWidget);
      expect(find.text('Email belum terverifikasi'), findsOneWidget);
    });

    testWidgets('forgot password sends the request', (tester) async {
      final auth = FakeAuthRepository();
      await pumpApp(tester, auth);
      await openProfile(tester);
      await press(tester, find.text('Lupa kata sandi?'));
      await fill(tester, 'Email', 'siapa@contoh.id');
      await press(tester, find.text('Kirim tautan'));
      expect(auth.resetEmails, ['siapa@contoh.id']);
      expect(find.textContaining('Jika email itu terdaftar'), findsOneWidget);
    });

    testWidgets('delete account needs the right password', (tester) async {
      final auth = FakeAuthRepository()
        ..addAccount('Umar', 'umar@contoh.id', 'rahasia123', signedIn: true);
      await pumpApp(tester, auth);
      await openProfile(tester);

      await press(tester, find.text('Hapus akun'));
      await fill(tester, 'Kata sandi', 'salah');
      await press(tester, find.widgetWithText(FilledButton, 'Hapus'));
      expect(
        find.text('Kata sandi salah. Akun tidak dihapus.'),
        findsOneWidget,
      );
      expect(auth.currentUser, isNotNull);

      // Let the error message disappear so it does not cover the button.
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      await press(tester, find.text('Hapus akun'));
      await fill(tester, 'Kata sandi', 'rahasia123');
      await press(tester, find.widgetWithText(FilledButton, 'Hapus'));
      expect(auth.currentUser, isNull);
      expect(find.text(AppStrings.appName), findsOneWidget);
    });

    Future<(FakeAuthRepository, FakeAccountCloud)> deleteWithData(
      WidgetTester tester, {
      required String password,
      bool offline = false,
    }) async {
      final auth = FakeAuthRepository()
        ..addAccount('Umar', 'umar@contoh.id', 'rahasia123', signedIn: true);
      final cloud = FakeAccountCloud()
        ..offline = offline
        ..journals['umar@contoh.id'] = {'2026-12-24': {}}
        ..threads['1'] = {'uid': 'umar@contoh.id'};
      await pumpApp(tester, auth, cloud: cloud);
      await openProfile(tester);
      await press(tester, find.text('Hapus akun'));
      await fill(tester, 'Kata sandi', password);
      await press(tester, find.widgetWithText(FilledButton, 'Hapus'));
      return (auth, cloud);
    }

    testWidgets('a wrong password deletes no data', (tester) async {
      final (_, cloud) = await deleteWithData(tester, password: 'salah');
      expect(cloud.journals, isNotEmpty);
    });

    testWidgets('deleting the account removes its data first', (tester) async {
      final (auth, cloud) = await deleteWithData(
        tester,
        password: 'rahasia123',
      );
      expect(cloud.journals, isEmpty);
      expect(cloud.threads, isEmpty);
      expect(auth.currentUser, isNull);
    });

    testWidgets('the account stays when its data cannot be deleted', (
      tester,
    ) async {
      final (auth, cloud) = await deleteWithData(
        tester,
        password: 'rahasia123',
        offline: true,
      );
      expect(auth.currentUser, isNotNull);
      expect(cloud.journals, isNotEmpty);
      expect(
        find.text('Data belum bisa dihapus. Periksa internet, lalu coba lagi.'),
        findsOneWidget,
      );
    });

    testWidgets('a saved session opens the profile directly', (tester) async {
      final auth = FakeAuthRepository()
        ..addAccount('Umar', 'umar@contoh.id', 'rahasia123', signedIn: true);
      final router = await pumpApp(tester, auth);
      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(find.text('Umar'), findsOneWidget);
    });
  });

  testWidgets('without Firebase the form says so and cannot be sent', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [useGoogleFontsProvider.overrideWithValue(false)],
        child: const LabbaikApp(),
      ),
    );
    await tester.pumpAndSettle();
    await openProfile(tester);
    expect(find.text(AuthFailure.notConfiguredMessage), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Masuk'),
    );
    expect(button.onPressed, isNull);
  });
}
