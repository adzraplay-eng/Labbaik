import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/services/backend/account_cloud.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/features/authentication/presentation/auth_providers.dart';
import 'package:labbaik/features/daily_prayers/application/saved_doa_provider.dart';
import 'package:labbaik/features/islamic_knowledge/application/hadith_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_account_cloud.dart';
import 'fake_auth_repository.dart';

late FakeAccountCloud cloud;
late FakeAuthRepository auth;

Future<ProviderContainer> start() async {
  final c = ProviderContainer(
    overrides: [
      accountCloudProvider.overrideWithValue(cloud),
      authRepositoryProvider.overrideWithValue(auth),
    ],
  );
  addTearDown(c.dispose);
  addTearDown(c.listen(savedDoaProvider, (_, _) {}).close);
  addTearDown(c.listen(savedHadithProvider, (_, _) {}).close);
  await pumpEventQueue();
  return c;
}

Future<List<String>?> onPhone(String key) async =>
    (await SharedPreferences.getInstance()).getStringList(key);

Future<void> signIn(String email) async {
  await auth.signIn(email: email, password: 'rahasia123');
  await pumpEventQueue();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cloud = FakeAccountCloud();
    auth = FakeAuthRepository()
      ..addAccount('A', 'a@x.id', 'rahasia123')
      ..addAccount('B', 'b@x.id', 'rahasia123');
    addTearDown(auth.dispose);
  });

  test('a guest keeps bookmarks on the phone', () async {
    final c = await start();
    await c.read(savedDoaProvider.notifier).toggle('doa1');
    expect(c.read(savedDoaProvider), {'doa1'});
    expect(await onPhone('saved_doa_ids'), ['doa1']);
    expect(cloud.lists, isEmpty);
  });

  test('signing in moves them to the account once', () async {
    SharedPreferences.setMockInitialValues({
      'saved_doa_ids': ['doa1', 'doa2'],
      'saved_hadith_ids': ['7'],
    });
    final c = await start();
    cloud.lists['a@x.id'] = {
      'savedDoa': ['doa2', 'doa3'],
    };
    await signIn('a@x.id');

    expect(c.read(savedDoaProvider), {'doa1', 'doa2', 'doa3'});
    expect(c.read(savedHadithProvider), ['7']);
    expect(cloud.lists['a@x.id']!['savedDoa'], hasLength(3));
    expect(await onPhone('saved_doa_ids'), isNull);
  });

  test('the next account on this phone sees none of them', () async {
    final c = await start();
    await c.read(savedDoaProvider.notifier).toggle('doa1');
    await signIn('a@x.id');
    await auth.signOut();
    await pumpEventQueue();
    expect(c.read(savedDoaProvider), isEmpty);
    await signIn('b@x.id');
    expect(c.read(savedDoaProvider), isEmpty);
  });

  test('a refused move is kept for that account and sent again', () async {
    SharedPreferences.setMockInitialValues({
      'saved_doa_ids': ['doa1'],
    });
    cloud.reject = true;
    await start();
    await signIn('a@x.id');
    await auth.signOut();
    await pumpEventQueue();

    cloud.reject = false;
    await signIn('b@x.id');
    expect(cloud.lists['b@x.id']?['savedDoa'] ?? [], isEmpty);
    await auth.signOut();
    await signIn('a@x.id');
    expect(cloud.lists['a@x.id']!['savedDoa'], ['doa1']);
  });

  testWidgets('bookmarks move at sign-in without opening their screens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'saved_hadith_ids': ['7'],
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          useGoogleFontsProvider.overrideWithValue(false),
          accountCloudProvider.overrideWithValue(cloud),
          authRepositoryProvider.overrideWithValue(auth),
        ],
        child: const LabbaikApp(),
      ),
    );
    await tester.pumpAndSettle();
    await auth.signIn(email: 'a@x.id', password: 'rahasia123');
    await tester.pumpAndSettle();
    expect(cloud.lists['a@x.id']!['savedHadith'], ['7']);
  });

  test('saving and removing offline shows at once', () async {
    cloud.offline = true;
    final c = await start();
    await signIn('a@x.id');
    final saved = c.read(savedDoaProvider.notifier);
    await saved.toggle('doa1').timeout(const Duration(seconds: 2));
    expect(c.read(savedDoaProvider), {'doa1'});
    await saved.toggle('doa1').timeout(const Duration(seconds: 2));
    expect(c.read(savedDoaProvider), isEmpty);
    expect(cloud.lists['a@x.id']!['savedDoa'], isEmpty);
  });
}
