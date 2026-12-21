import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/features/daily_prayers/application/saved_doa_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProviderContainer makeContainer() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container;
}

/// Lets the provider finish loading from storage.
Future<void> settle(ProviderContainer c) async {
  c.read(savedDoaProvider);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('starts empty', () async {
    final c = makeContainer();
    await settle(c);
    expect(c.read(savedDoaProvider), isEmpty);
  });

  test('toggle saves, then removes', () async {
    final c = makeContainer();
    await settle(c);
    await c.read(savedDoaProvider.notifier).toggle('doa-1');
    expect(c.read(savedDoaProvider), {'doa-1'});
    await c.read(savedDoaProvider.notifier).toggle('doa-1');
    expect(c.read(savedDoaProvider), isEmpty);
  });

  test('saved doa survive a restart', () async {
    final first = makeContainer();
    await settle(first);
    await first.read(savedDoaProvider.notifier).toggle('doa-7');
    await first.read(savedDoaProvider.notifier).toggle('pagi-2');

    final second = makeContainer();
    await settle(second);
    expect(second.read(savedDoaProvider), {'doa-7', 'pagi-2'});
  });

  test('wrong stored data starts empty and does not crash', () async {
    SharedPreferences.setMockInitialValues({'saved_doa_ids': 'not a list'});
    final c = makeContainer();
    await settle(c);
    expect(c.read(savedDoaProvider), isEmpty);
  });

  test('a toggle before loading finishes keeps the stored ones', () async {
    SharedPreferences.setMockInitialValues({
      'saved_doa_ids': ['doa-2'],
    });
    final c = makeContainer();
    await c.read(savedDoaProvider.notifier).toggle('doa-9');
    expect(c.read(savedDoaProvider), {'doa-2', 'doa-9'});
  });
}
