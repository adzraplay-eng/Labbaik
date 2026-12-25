import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/routing/app_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/prayer_schedule/domain/prayer.dart';
import 'package:labbaik/features/profile/application/gender_provider.dart';
import 'package:labbaik/features/authentication/presentation/auth_providers.dart';
import 'package:labbaik/features/worship_journal/application/journal_provider.dart';
import 'package:labbaik/features/worship_journal/data/journal_store.dart';
import 'package:labbaik/features/worship_journal/domain/journal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth_repository.dart';

const email = 'siswa@sekolah.sch.id';

/// Thursday.
var now = DateTime(2026, 12, 24, 10);

Future<GoRouter> pump(
  WidgetTester tester, {
  bool signedIn = true,
  bool ask = false,
}) async {
  final auth = FakeAuthRepository()
    ..addAccount('Siswa', email, 'rahasia123', signedIn: signedIn);
  addTearDown(auth.dispose);
  final container = ProviderContainer(
    overrides: [
      useGoogleFontsProvider.overrideWithValue(false),
      authRepositoryProvider.overrideWithValue(auth),
      journalClockProvider.overrideWithValue(() => now),
      genderQuestionProvider.overrideWithValue(ask),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const LabbaikApp()),
  );
  await tester.pumpAndSettle();
  return container.read(appRouterProvider);
}

Future<void> openJournal(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.text('Progres ibadah hari ini'), 200);
  await tester.ensureVisible(find.text('Progres ibadah hari ini'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Progres ibadah hari ini'));
  await tester.pumpAndSettle();
}

Future<void> press(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<DayRecord?> saved(String date) async =>
    (await JournalStore().load(email))![date];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'user_gender': 'female'});
    now = DateTime(2026, 12, 24, 10);
  });

  testWidgets('a guest is sent to login', (tester) async {
    final router = await pump(tester, signedIn: false);
    expect(find.text('Masuk untuk mencatat ibadahmu'), findsNothing);
    router.go(AppRoutes.journal);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    expect(router.state.uri.queryParameters['dari'], AppRoutes.journal);
  });

  testWidgets('marking a salat saves it and Home shows it', (tester) async {
    final router = await pump(tester);
    await openJournal(tester);
    await press(tester, find.byKey(const Key('subuh-onTime')));
    await press(tester, find.byKey(const Key('subuh-jamaah')));
    expect(find.text('Salat 1/5'), findsOneWidget);
    final day = await saved('2026-12-24');
    expect(day!.salatDone, 1);
    expect(day.salat.values.single.jamaah, isTrue);

    router.go(AppRoutes.home);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Salat tercatat 1 dari 5'), 200);
  });

  testWidgets('a second tap takes the mark away', (tester) async {
    await pump(tester);
    await openJournal(tester);
    await press(tester, find.byKey(const Key('subuh-late')));
    await press(tester, find.byKey(const Key('subuh-late')));
    expect(await saved('2026-12-24'), isNull);
  });

  testWidgets('past days are editable, the future is not', (tester) async {
    await pump(tester);
    await openJournal(tester);
    final forward = find.byTooltip('Hari berikutnya');
    IconButton button() => tester.widget<IconButton>(
      find.ancestor(of: forward, matching: find.byType(IconButton)).first,
    );
    expect(button().onPressed, isNull);
    await press(tester, find.byTooltip('Hari sebelumnya'));
    expect(find.text('Rabu, 23 Desember 2026'), findsOneWidget);
    await press(tester, find.byKey(const Key('isya-onTime')));
    expect((await saved('2026-12-23'))!.salatDone, 1);
    expect(await saved('2026-12-24'), isNull);
  });

  testWidgets('excused hides salat, and notes stay with their day', (
    tester,
  ) async {
    await pump(tester);
    await openJournal(tester);
    await press(tester, find.text('Sedang berhalangan'));
    expect(find.byKey(const Key('subuh-onTime')), findsNothing);
    await tester.scrollUntilVisible(
      find.byType(TextFormField),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.enterText(find.byType(TextFormField), 'catatan kamis');
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, 2000));
    await tester.pumpAndSettle();
    await press(tester, find.byTooltip('Hari sebelumnya'));
    await tester.scrollUntilVisible(
      find.byType(TextFormField),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('catatan kamis'), findsNothing);
    expect((await saved('2026-12-24'))!.note, 'catatan kamis');
  });

  testWidgets('Friday shows Jumat', (tester) async {
    now = DateTime(2026, 12, 25, 10);
    await pump(tester);
    await openJournal(tester);
    await tester.scrollUntilVisible(
      find.text('Jumat'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
  });

  testWidgets('the summary counts, and a calendar day opens', (tester) async {
    await JournalStore().save(email, {
      '2026-12-23': const DayRecord().withSalat(
        Prayer.values.first,
        SalatStatus.onTime,
      ),
    });
    await pump(tester);
    await openJournal(tester);
    await press(tester, find.text('Ringkasan'));
    expect(
      tester.widget<Text>(find.byKey(const Key('journal-percent'))).data,
      '10%',
    );
    await press(tester, find.byKey(const Key('day-2026-12-23')));
    expect(find.text('Rabu, 23 Desember 2026'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = await pump(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    router.go(AppRoutes.journal);
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
    }
    await press(tester, find.text('Ringkasan'));
    await press(tester, find.text('Bulan'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('deleting the account removes the journal', (tester) async {
    await JournalStore().save(email, {'2026-12-23': const DayRecord(pages: 1)});
    final router = await pump(tester);
    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await press(tester, find.text('Hapus akun'));
    await tester.enterText(find.byType(TextFormField).last, 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(await JournalStore().load(email), isEmpty);
  });

  testWidgets('midnight does not move the page while writing', (tester) async {
    now = DateTime(2026, 12, 24, 23, 59);
    await pump(tester);
    await openJournal(tester);
    now = DateTime(2026, 12, 25, 0, 1);
    await press(tester, find.byKey(const Key('isya-onTime')));
    await tester.drag(find.byType(ListView).last, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Kamis, 24 Desember 2026'), findsOneWidget);
    expect((await saved('2026-12-24'))!.salatDone, 1);

    // Coming back to the app shows the new day.
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(s);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Jumat, 25 Desember 2026'), findsOneWidget);
  });

  testWidgets('another account does not get the chosen day', (tester) async {
    final router = await pump(tester);
    await openJournal(tester);
    await press(tester, find.byTooltip('Hari sebelumnya'));
    final auth = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(authRepositoryProvider);
    await auth.signOut();
    await tester.pumpAndSettle();
    // A guest's Ibadah tab is the list again, not the login page.
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();
    await press(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Ibadah'),
      ),
    );
    expect(router.state.uri.path, AppRoutes.ibadah);

    await auth.register(
      name: 'Lain',
      email: 'lain@sekolah.sch.id',
      password: 'rahasia123',
    );
    await tester.pumpAndSettle();
    router.go(AppRoutes.journal);
    await tester.pumpAndSettle();
    expect(find.text('Kamis, 24 Desember 2026'), findsOneWidget);
  });

  testWidgets('first opening asks the gender, only once', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pump(tester, ask: true);
    expect(find.text('Laki-laki'), findsOneWidget);
    await tester.tap(find.text('Laki-laki'));
    await tester.pumpAndSettle();
    expect(find.text('Perempuan'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('user_gender'), 'male');

    await tester.pumpWidget(const SizedBox());
    await pump(tester, ask: true);
    expect(find.text('Perempuan'), findsNothing);
  });

  testWidgets('berhalangan is offered to perempuan only', (tester) async {
    SharedPreferences.setMockInitialValues({'user_gender': 'male'});
    final router = await pump(tester);
    await openJournal(tester);
    expect(find.text('Sedang berhalangan'), findsNothing);
    expect(find.text('Salat 0/5'), findsOneWidget);

    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await press(tester, find.text('Perempuan'));
    await press(tester, find.text('Ubah'));
    router.go(AppRoutes.journal);
    await tester.pumpAndSettle();
    expect(find.text('Sedang berhalangan'), findsOneWidget);
  });

  testWidgets('the gender can be changed once, after a warning', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'user_gender': 'male'});
    final router = await pump(tester);
    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();

    await press(tester, find.text('Perempuan'));
    expect(
      find.textContaining('hanya bisa dilakukan satu kali'),
      findsOneWidget,
    );
    await press(tester, find.text('Batal'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('user_gender'), 'male');

    await press(tester, find.text('Perempuan'));
    await press(tester, find.text('Ubah'));
    expect(prefs.getString('user_gender'), 'female');
    expect(find.textContaining('tidak bisa diubah lagi'), findsOneWidget);

    await press(tester, find.text('Laki-laki'));
    expect(find.text('Ubah'), findsNothing);
    expect(prefs.getString('user_gender'), 'female');

    // Still locked after a restart.
    await tester.pumpWidget(const SizedBox());
    final again = await pump(tester);
    again.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await press(tester, find.text('Laki-laki'));
    expect(find.text('Ubah'), findsNothing);
    expect(prefs.getString('user_gender'), 'female');
  });

  testWidgets('a day already marked can still be unmarked', (tester) async {
    SharedPreferences.setMockInitialValues({'user_gender': 'male'});
    await JournalStore().save(email, {
      '2026-12-24': const DayRecord(excused: true),
    });
    await pump(tester);
    await openJournal(tester);
    await press(tester, find.text('Sedang berhalangan'));
    expect(find.text('Sedang berhalangan'), findsNothing);
    expect(find.text('Salat 0/5'), findsOneWidget);
  });
}
