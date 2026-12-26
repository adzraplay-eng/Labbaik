import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/core/services/backend/account_cloud.dart';
import 'package:labbaik/features/authentication/presentation/auth_providers.dart';
import 'package:labbaik/features/consultation/application/consultation_providers.dart';
import 'package:labbaik/features/consultation/domain/consultation.dart';

import 'fake_account_cloud.dart';
import 'fake_auth_repository.dart';

late FakeAccountCloud cloud;
late FakeAuthRepository auth;

Day thread(String uid, String question, int day, {Object? status}) => {
  'uid': uid,
  'category': consultationCategories.first,
  'question': question,
  'status': status ?? 'waiting',
  'createdAt': DateTime(2026, 12, day),
  'updatedAt': DateTime(2026, 12, day),
};

Future<ProviderContainer> start() async {
  final c = ProviderContainer(
    overrides: [
      accountCloudProvider.overrideWithValue(cloud),
      authRepositoryProvider.overrideWithValue(auth),
    ],
  );
  addTearDown(c.dispose);
  addTearDown(c.listen(consultationsProvider, (_, _) {}).close);
  await pumpEventQueue();
  return c;
}

Future<void> signIn(String email) async {
  await auth.signIn(email: email, password: 'rahasia123');
  await pumpEventQueue();
}

List<String>? questions(ProviderContainer c) =>
    c.read(consultationsProvider).value?.map((q) => q.question).toList();

void main() {
  setUp(() {
    cloud = FakeAccountCloud();
    auth = FakeAuthRepository()
      ..addAccount('A', 'a@x.id', 'rahasia123')
      ..addAccount('B', 'b@x.id', 'rahasia123');
    addTearDown(auth.dispose);
  });

  test('lists only my questions, newest first', () async {
    cloud.threads
      ..['1'] = thread('a@x.id', 'lama', 1)
      ..['2'] = thread('b@x.id', 'milik B', 2)
      ..['3'] = thread('a@x.id', 'baru', 3);
    final c = await start();
    await signIn('a@x.id');
    expect(questions(c), ['baru', 'lama']);
  });

  test('status labels are the three Indonesian strings', () {
    expect(ConsultationStatus.values.map((s) => s.label), [
      'Menunggu Diproses',
      'Sedang Diproses',
      'Sudah Dijawab',
    ]);
  });

  test('ask and reply trim the text and show up', () async {
    final c = await start();
    await signIn('a@x.id');
    await cloud.ask('a@x.id', consultationCategories.last, '  tanya  ');
    await pumpEventQueue();
    expect(questions(c), ['tanya']);

    final id = c.read(consultationsProvider).value!.single.id;
    addTearDown(c.listen(messagesProvider(id), (_, _) {}).close);
    await cloud.reply('a@x.id', id, ' lagi \n');
    await pumpEventQueue();
    final message = c.read(messagesProvider(id)).value!.single;
    expect((message.text, message.fromStaff), ('lagi', false));
  });

  test('the seven categories, in the order of the form', () {
    expect(consultationCategories, [
      'Akidah dan keimanan',
      'Fikih dan ibadah',
      'Akhlak dan adab',
      'Muamalah dan hubungan sosial',
      'Permasalahan sehari-hari',
      'Keluarga dan hubungan antarmanusia',
      'Lainnya',
    ]);
  });

  test('a name is stored trimmed, and left out when blank', () async {
    await cloud.ask('a@x.id', 'Lainnya', 'q', name: '  Aisyah ');
    await cloud.ask('a@x.id', 'Lainnya', 'q', name: '   ');
    await cloud.ask('a@x.id', 'Lainnya', 'q');
    expect(cloud.threads.values.map((t) => t['name']), ['Aisyah', null, null]);
    expect(cloud.threads.values.where((t) => t.containsKey('name')).length, 1);
  });

  test('reply sets status back to waiting', () async {
    cloud.threads['1'] = thread('a@x.id', 'q', 1, status: 'answered');
    final c = await start();
    await signIn('a@x.id');
    await cloud.reply('a@x.id', '1', 'masih bingung');
    await pumpEventQueue();
    expect(
      c.read(consultationsProvider).value!.single.status,
      ConsultationStatus.waiting,
    );
  });

  test('messages are oldest first', () async {
    cloud.threadMessages['1'] = {
      'b': {
        'from': 'staff',
        'text': 'jawab',
        'reference': 'QS 2:153',
        'createdAt': DateTime(2026, 12, 2),
      },
      'a': {
        'from': 'user',
        'text': 'tanya',
        'createdAt': DateTime(2026, 12, 1),
      },
    };
    final c = await start();
    await signIn('a@x.id');
    addTearDown(c.listen(messagesProvider('1'), (_, _) {}).close);
    await pumpEventQueue();
    final messages = c.read(messagesProvider('1')).value!;
    expect(messages.map((m) => m.text), ['tanya', 'jawab']);
    expect(messages.last.reference, 'QS 2:153');
  });

  test('switching user drops the old list', () async {
    cloud.threads['1'] = thread('a@x.id', 'rahasia A', 1);
    final c = await start();
    await signIn('a@x.id');
    final seen = <List<String>>[];
    c.listen(consultationsProvider, (_, next) {
      final list = next.value;
      if (list != null) seen.add([for (final q in list) q.question]);
    });
    await auth.signOut();
    await pumpEventQueue();
    await signIn('b@x.id');
    expect(questions(c), isEmpty);
    expect(seen.expand((l) => l), isEmpty);
  });

  test('switching user drops the old messages', () async {
    cloud.threadMessages['1'] = {
      'm': {'from': 'user', 'text': 'rahasia A', 'createdAt': DateTime(2026)},
    };
    final c = await start();
    await signIn('a@x.id');
    addTearDown(c.listen(messagesProvider('1'), (_, _) {}).close);
    await pumpEventQueue();
    expect(c.read(messagesProvider('1')).value, hasLength(1));
    cloud.holdMessages = true;
    await signIn('b@x.id');
    expect(c.read(messagesProvider('1')).value, isNull);
  });

  test('bad document is skipped', () async {
    cloud.threads
      ..['1'] = thread('a@x.id', 'baik', 1)
      ..['2'] = thread('a@x.id', 'status', 2, status: 'closed')
      ..['3'] = {...thread('a@x.id', 'kategori', 3), 'category': 'Lain'}
      ..['4'] = ({...thread('a@x.id', 'waktu', 4)}..remove('createdAt'));
    cloud.threadMessages['1'] = {
      'x': {'from': 'bot', 'text': 't', 'createdAt': DateTime(2026)},
      'y': {'from': 'user', 'createdAt': DateTime(2026)},
    };
    cloud.faqEntries
      ..['1'] = {
        'category': consultationCategories.first,
        'question': 'q',
        'answer': 'a',
      }
      ..['2'] = {'category': consultationCategories.first, 'question': 'q'};
    final c = await start();
    await signIn('a@x.id');
    addTearDown(c.listen(messagesProvider('1'), (_, _) {}).close);
    addTearDown(c.listen(faqProvider, (_, _) {}).close);
    await pumpEventQueue();
    expect(questions(c), ['baik']);
    expect(c.read(messagesProvider('1')).value, isEmpty);
    expect(c.read(faqProvider).value!.single.reference, '');
  });

  test('deleteAll removes questions and messages', () async {
    cloud.threads
      ..['1'] = thread('a@x.id', 'A', 1)
      ..['2'] = thread('b@x.id', 'B', 2);
    cloud.threadMessages
      ..['1'] = {'m': {}}
      ..['2'] = {'m': {}};
    await cloud.deleteAll('a@x.id');
    expect(cloud.threads.keys, ['2']);
    expect(cloud.threadMessages.keys, ['2']);
  });

  test('deleteAll offline throws and removes nothing', () async {
    cloud
      ..offline = true
      ..threads['1'] = thread('a@x.id', 'A', 1)
      ..threadMessages['1'] = {'m': {}};
    await expectLater(cloud.deleteAll('a@x.id'), throwsException);
    expect(cloud.threads, isNotEmpty);
    expect(cloud.threadMessages, isNotEmpty);
  });
}
