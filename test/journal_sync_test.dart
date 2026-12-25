import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/core/services/backend/account_cloud.dart';
import 'package:labbaik/features/worship_journal/application/journal_provider.dart';
import 'package:labbaik/features/worship_journal/data/journal_store.dart';
import 'package:labbaik/features/worship_journal/domain/journal.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_account_cloud.dart';

final today = DateTime(2026, 12, 24);
Map<String, dynamic> day(int pages) => DayRecord(pages: pages).toJson();

late FakeAccountCloud cloud;

ProviderContainer container() {
  final c = ProviderContainer(
    overrides: [
      accountCloudProvider.overrideWithValue(cloud),
      journalClockProvider.overrideWithValue(() => today),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

Future<JournalNotifier> loaded(ProviderContainer c) async {
  final sub = c.listen(journalProvider('a'), (_, _) {});
  addTearDown(sub.close);
  final notifier = c.read(journalProvider('a').notifier);
  await notifier.loaded;
  return notifier;
}

Future<void> onPhone(Map<String, DayRecord> records) =>
    JournalStore().save('a', records);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cloud = FakeAccountCloud();
  });

  test('uploads phone days missing on the server, keeps server days', () async {
    await onPhone({
      '2026-12-22': const DayRecord(pages: 1),
      '2026-12-23': const DayRecord(pages: 2),
    });
    cloud.journals['a'] = {'2026-12-23': day(9)};
    final c = container();
    await loaded(c);

    expect(cloud.journals['a']!['2026-12-22']!['pages'], 1);
    expect(cloud.journals['a']!['2026-12-23']!['pages'], 9);
    final records = c.read(journalProvider('a')).records;
    expect(records['2026-12-22']!.pages, 1);
    expect(records['2026-12-23']!.pages, 9);
    expect(await JournalStore().load('a'), isEmpty);
  });

  test('offline first load shows the phone journal and keeps it', () async {
    await onPhone({'2026-12-22': const DayRecord(pages: 1)});
    cloud.offline = true;
    final c = container();
    await loaded(c);

    expect(c.read(journalProvider('a')).records['2026-12-22']!.pages, 1);
    expect(await JournalStore().load('a'), hasLength(1));
  });

  test('a day emptied while waiting for upload does not come back', () async {
    await onPhone({'2026-12-22': const DayRecord(pages: 1)});
    cloud.offline = true;
    final notifier = await loaded(container());
    await notifier.edit(DateTime(2026, 12, 22), (d) => d.copyWith(pages: 0));

    cloud.offline = false;
    final c = container();
    await loaded(c);
    expect(c.read(journalProvider('a')).records, isEmpty);
    expect(cloud.journals['a'] ?? {}, isEmpty);
  });

  test('an edit returns while offline', () async {
    // The journal was opened online before.
    await loaded(container());
    cloud.offline = true;
    final c = container();
    final notifier = await loaded(c);
    await notifier
        .edit(today, (d) => d.copyWith(pages: 3))
        .timeout(const Duration(seconds: 2));
    expect(cloud.journals['a']!['2026-12-24']!['pages'], 3);
    expect(c.read(journalProvider('a')).saveFailed, isFalse);
  });

  test('a new phone offline cannot write over days it has not seen', () async {
    cloud.journals['a'] = {'2026-12-24': day(9)};
    cloud
      ..offline = true
      ..cacheEmpty = true;
    final c = container();
    final notifier = await loaded(c);
    expect(c.read(journalProvider('a')).failed, isTrue);
    await notifier.edit(today, (d) => d.copyWith(pages: 1));
    expect(cloud.journals['a']!['2026-12-24']!['pages'], 9);
  });

  test('an edit made before the first upload wins and is uploaded', () async {
    await onPhone({'2026-12-24': const DayRecord(pages: 1)});
    cloud.journals['a'] = {'2026-12-24': day(9)};
    cloud.offline = true;
    final notifier = await loaded(container());
    await notifier.edit(today, (d) => d.copyWith(pages: 5));
    expect(await JournalStore().load('a'), hasLength(1));

    cloud.offline = false;
    await loaded(container());
    expect(cloud.journals['a']!['2026-12-24']!['pages'], 5);
    expect(await JournalStore().load('a'), isEmpty);
  });

  test('a bad server day keeps the phone copy', () async {
    await onPhone({'2026-12-24': const DayRecord(pages: 1)});
    cloud.journals['a'] = {
      '2026-12-24': {'pages': 'many'},
    };
    final c = container();
    await loaded(c);
    expect(c.read(journalProvider('a')).failed, isTrue);
    expect(await JournalStore().load('a'), hasLength(1));
  });

  test('a refused write is reported and retry clears it', () async {
    final c = container();
    final notifier = await loaded(c);
    cloud.reject = true;
    await notifier.edit(today, (d) => d.copyWith(pages: 3));
    await pumpEventQueue();
    expect(c.read(journalProvider('a')).saveFailed, isTrue);

    cloud.reject = false;
    await notifier.retrySave();
    await pumpEventQueue();
    expect(c.read(journalProvider('a')).saveFailed, isFalse);
    expect(cloud.journals['a']!['2026-12-24']!['pages'], 3);
  });

  test('a day it cannot read means failed, and nothing is written', () async {
    cloud.journals['a'] = {
      '2026-12-24': {'pages': 'many'},
    };
    final c = container();
    final notifier = await loaded(c);
    expect(c.read(journalProvider('a')).failed, isTrue);
    await notifier.edit(today, (d) => d.copyWith(pages: 1));
    expect(cloud.journals['a']!['2026-12-24'], {'pages': 'many'});
  });
}
