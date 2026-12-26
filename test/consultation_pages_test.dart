import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:labbaik/core/routing/app_routes.dart';
import 'package:labbaik/core/utils/date_format.dart';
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

const consent =
    'Saya memahami bahwa pertanyaan akan diproses oleh anggota Rohis dan '
    'dikonsultasikan kepada guru PAI.';

/// Opens the form with a category chosen, [text] typed and, unless [agree] is
/// false, the consent box ticked.
Future<void> writeQuestion(
  WidgetTester tester,
  String text, {
  bool agree = true,
}) async {
  await open(tester, '${AppRoutes.consultation}/tanya');
  await press(tester, find.text('Kategori'));
  await tester.tap(find.text(category).last);
  await tester.pumpAndSettle();
  await fill(tester, 'Pertanyaan', text);
  if (agree) await press(tester, find.text(consent));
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
        'Silakan sampaikan pertanyaanmu seputar ajaran Islam. Pertanyaan akan '
        'ditinjau oleh anggota Rohis dan dikonsultasikan terlebih dahulu '
        'kepada guru PAI sebelum dijawab. Riwayat konsultasi bersifat pribadi '
        'dan hanya dapat dilihat oleh pengguna yang bersangkutan.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Jelaskan pertanyaan atau permasalahan yang ingin dikonsultasikan '
        'secara lengkap.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('bisa dibicarakan'), findsNothing);
    final ys = [
      for (final text in ['Nama (opsional)', 'Kategori', 'Pertanyaan', consent])
        tester.getTopLeft(find.text(text).last).dy,
    ];
    expect(ys, [...ys]..sort());
  });

  testWidgets('without consent nothing is sent', (tester) async {
    await writeQuestion(tester, 'Belum setuju', agree: false);
    await pressSend(tester);
    expect(find.text('Centang persetujuan dulu.'), findsOneWidget);
    expect(cloud.threads, isEmpty);
    await press(tester, find.text(consent));
    await pressSend(tester);
    expect(cloud.threads, hasLength(1));
  });

  testWidgets('a name is optional and at most 60 characters', (tester) async {
    await writeQuestion(tester, 'Dengan nama');
    await fill(tester, 'Nama (opsional)', 'a' * 61);
    await pressSend(tester);
    expect(find.text('Maksimal 60 karakter.'), findsOneWidget);
    expect(cloud.threads, isEmpty);
    await fill(tester, 'Nama (opsional)', ' Aisyah ');
    await pressSend(tester);
    expect(cloud.threads.values.single['name'], 'Aisyah');
  });

  testWidgets('history shows category, date and status', (tester) async {
    addThread();
    await open(tester, AppRoutes.consultation);
    expect(find.text('Riwayat Konsultasi'), findsOneWidget);
    expect(find.text('Sudah Dijawab'), findsOneWidget);
    expect(
      find.text('$category · ${AppDateFormat.fullDate(DateTime(2026, 12, 1))}'),
      findsOneWidget,
    );
  });

  testWidgets('empty or too long questions are not sent', (tester) async {
    await writeQuestion(tester, '   \n ');
    await pressSend(tester);
    expect(find.text('Tulis dulu pesanmu.'), findsOneWidget);
    await fill(tester, 'Pertanyaan', 'a' * 2001);
    await pressSend(tester);
    expect(find.text('Maksimal 2000 karakter.'), findsOneWidget);
    expect(cloud.threads, isEmpty);
  });

  testWidgets('a sent question appears as waiting', (tester) async {
    await writeQuestion(tester, '  Bolehkah?  ');
    await pressSend(tester);
    expect(find.text('Bolehkah?'), findsOneWidget);
    expect(find.text('Menunggu Diproses'), findsOneWidget);
    expect(cloud.threads.values.single.containsKey('name'), isFalse);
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

  testWidgets('FAQ search looks in questions and answers', (tester) async {
    cloud.faqEntries
      ..['1'] = {
        'category': category,
        'question': 'Niat puasa',
        'answer': 'Di dalam hati',
      }
      ..['2'] = {
        'category': consultationCategories[1],
        'question': 'Tayamum',
        'answer': 'Saat tidak ada AIR',
      };
    await open(tester, AppRoutes.faq, signedIn: false);
    expect(find.text('Pertanyaan Umum'), findsOneWidget);

    final search = find.byType(TextField);
    await tester.enterText(search, ' air ');
    await tester.pumpAndSettle();
    expect(find.text('Tayamum'), findsOneWidget);
    expect(find.text('Niat puasa'), findsNothing);
    expect(find.text(category), findsNothing); // its heading goes too

    await tester.enterText(search, 'NIAT');
    await tester.pumpAndSettle();
    expect(find.text('Niat puasa'), findsOneWidget);
    expect(find.text('Tayamum'), findsNothing);

    await tester.enterText(search, 'zakat');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada yang cocok'), findsOneWidget);
  });

  testWidgets('an empty FAQ shows an empty state', (tester) async {
    await open(tester, AppRoutes.faq, signedIn: false);
    expect(find.text('Belum ada tanya jawab'), findsOneWidget);
  });
}
