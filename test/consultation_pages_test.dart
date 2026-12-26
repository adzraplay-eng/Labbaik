import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/features/consultation/domain/consultation.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_test.dart' show fill, press, pumpApp;
import 'fake_account_cloud.dart';
import 'fake_auth_repository.dart';

const uid = 'a@x.id';
final category = consultationCategories.first;
final send = find.widgetWithText(FilledButton, 'Kirim');

late FakeAccountCloud cloud;

Future<GoRouter> open(
  WidgetTester tester,
  String path, {
  bool signedIn = true,
}) async {
  final auth = FakeAuthRepository()
    ..addAccount('A', uid, 'rahasia123', signedIn: signedIn);
  final router = await pumpApp(tester, auth, cloud: cloud);
  router.go(path);
  await tester.pumpAndSettle();
  return router;
}

void addThread() {
  cloud.threads['1'] = {
    'uid': uid,
    'category': category,
    'question': 'Bagaimana niat puasa?',
    'status': 'answered',
    'createdAt': DateTime(2026, 12, 1),
    'updatedAt': DateTime(2026, 12, 2),
  };
  cloud.threadMessages['1'] = {
    'm': {
      'from': 'staff',
      'text': 'Niat di dalam hati.',
      'reference': 'HR. Bukhari no. 1',
      'createdAt': DateTime(2026, 12, 2),
    },
  };
}

/// Taps "Kirim" with the keyboard closed, so a focused long text does not
/// scroll the button away again.
Future<void> pressSend(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await press(tester, send);
}

/// Opens the form with a category chosen and [text] typed.
Future<void> writeQuestion(WidgetTester tester, String text) async {
  await open(tester, '${AppRoutes.consultation}/tanya');
  await press(tester, find.text('Kategori'));
  await tester.tap(find.text(category).last);
  await tester.pumpAndSettle();
  await fill(tester, 'Pertanyaanmu', text);
}

void main() {
  setUp(() => cloud = FakeAccountCloud());

  testWidgets('a guest is sent to login, but may read the FAQ', (tester) async {
    final router = await open(tester, AppRoutes.consultation, signedIn: false);
    expect(router.state.uri.path, AppRoutes.login);
    router.go('${AppRoutes.consultation}/abc');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.login);
    router.go(AppRoutes.faq);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRoutes.faq);
  });

  testWidgets('empty list shows an empty state and the Tanya button', (
    tester,
  ) async {
    await open(tester, AppRoutes.consultation);
    expect(find.text('Belum ada pertanyaan'), findsOneWidget);
    await press(tester, find.widgetWithText(FilledButton, 'Tanya'));
    expect(
      find.text(
        'Pertanyaanmu dibaca oleh tim Rohis dan bisa dibicarakan dengan '
        'guru PAI.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('empty or too long questions are not sent', (tester) async {
    await writeQuestion(tester, '   \n ');
    await pressSend(tester);
    expect(find.text('Tulis dulu pesanmu.'), findsOneWidget);
    await fill(tester, 'Pertanyaanmu', 'a' * 2001);
    await pressSend(tester);
    expect(find.text('Maksimal 2000 karakter.'), findsOneWidget);
    expect(cloud.threads, isEmpty);
  });

  testWidgets('a sent question appears as waiting', (tester) async {
    await writeQuestion(tester, '  Bolehkah?  ');
    await pressSend(tester);
    expect(find.text('Bolehkah?'), findsOneWidget);
    expect(find.text('Menunggu Diproses'), findsOneWidget);
  });

  testWidgets('a double tap sends once', (tester) async {
    final gate = Completer<void>();
    cloud.sendGate = gate.future;
    await writeQuestion(tester, 'Sekali saja');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.tap(send);
    await tester.pump();
    await tester.tap(find.byType(FilledButton).last, warnIfMissed: false);
    gate.complete();
    await tester.pumpAndSettle();
    expect(cloud.threads, hasLength(1));
  });

  testWidgets('offline send shows an error and keeps the text', (tester) async {
    cloud.offline = true;
    await writeQuestion(tester, 'Tetap di sini');
    await pressSend(tester);
    expect(
      find.text('Belum terkirim. Periksa internet, lalu coba lagi.'),
      findsOneWidget,
    );
    expect(find.text('Tetap di sini'), findsOneWidget);
    expect(cloud.threads, isEmpty);
  });

  testWidgets('a send with no answer gives up', (tester) async {
    cloud.sendGate = Completer<void>().future;
    await writeQuestion(tester, 'Lama sekali');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pump(const Duration(seconds: 36));
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada kabar'), findsOneWidget);
    expect(find.text('Lama sekali'), findsOneWidget);
    expect(tester.widget<FilledButton>(send).onPressed, isNotNull);
  });

  testWidgets('a thread shows the answer, and a reply adds one message', (
    tester,
  ) async {
    addThread();
    await open(tester, AppRoutes.consultation);
    await press(tester, find.text('Bagaimana niat puasa?'));
    expect(find.text('Niat di dalam hati.'), findsOneWidget);
    expect(find.textContaining('HR. Bukhari no. 1'), findsOneWidget);
    expect(find.text('Sudah Dijawab'), findsOneWidget);

    await fill(tester, 'Balasan', 'masih bingung');
    await pressSend(tester);
    expect(find.text('masih bingung'), findsOneWidget); // not left in the box
    expect(cloud.threadMessages['1'], hasLength(2));
    expect(find.text('Menunggu Diproses'), findsOneWidget);
  });

  testWidgets('a refused reply shows an error and keeps the text', (
    tester,
  ) async {
    addThread();
    cloud.reject = true;
    await open(tester, '${AppRoutes.consultation}/1');
    await fill(tester, 'Balasan', 'a' * 4001);
    await pressSend(tester);
    expect(find.text('Maksimal 4000 karakter.'), findsOneWidget);
    await fill(tester, 'Balasan', 'ditolak');
    await pressSend(tester);
    expect(find.textContaining('Belum terkirim'), findsOneWidget);
    expect(find.text('ditolak'), findsOneWidget);
  });

  testWidgets('an unknown thread id shows not found', (tester) async {
    await open(tester, '${AppRoutes.consultation}/tidak-ada');
    expect(find.text('Pertanyaan tidak ditemukan'), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });

  testWidgets('Profil opens the consultation history', (tester) async {
    final router = await open(tester, AppRoutes.profile);
    await press(tester, find.text('Riwayat konsultasi'));
    expect(router.state.uri.path, AppRoutes.consultation);
  });

  testWidgets('FAQ is grouped by category, in the fixed order', (tester) async {
    cloud.faqEntries
      ..['1'] = {
        'category': consultationCategories[1],
        'question': 'Tanya fikih',
        'answer': 'Jawab fikih',
      }
      ..['2'] = {
        'category': category,
        'question': 'Tanya akidah',
        'answer': 'Jawab akidah',
        'explanation': 'Penjelasan singkat',
        'reference': 'QS 112:1',
      };
    await open(tester, AppRoutes.faq, signedIn: false);
    expect(
      tester.getTopLeft(find.text(category)).dy,
      lessThan(tester.getTopLeft(find.text(consultationCategories[1])).dy),
    );
    expect(find.text(consultationCategories[2]), findsNothing);
    await press(tester, find.text('Tanya akidah'));
    expect(find.text('Jawab akidah'), findsOneWidget);
    expect(find.text('Penjelasan singkat'), findsOneWidget);
    expect(find.textContaining('QS 112:1'), findsOneWidget);
  });

  testWidgets('an empty FAQ shows an empty state', (tester) async {
    await open(tester, AppRoutes.faq, signedIn: false);
    expect(find.text('Belum ada tanya jawab'), findsOneWidget);
  });
}
