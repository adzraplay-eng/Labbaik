import 'package:flutter_test/flutter_test.dart';

import 'auth_test.dart' show pumpApp;
import 'fake_account_cloud.dart';
import 'fake_auth_repository.dart';

void main() {
  testWidgets('a signed-in user is reported now and every four minutes', (
    tester,
  ) async {
    final cloud = FakeAccountCloud();
    final auth = FakeAuthRepository()
      ..addAccount('A', 'a@x.id', 'rahasia123', signedIn: true);
    await pumpApp(tester, auth, cloud: cloud);
    await tester.pumpAndSettle();
    expect(cloud.beats, ['a@x.id']);

    await tester.pump(const Duration(minutes: 4));
    expect(cloud.beats, ['a@x.id', 'a@x.id']);
  });

  testWidgets('a guest is not reported', (tester) async {
    final cloud = FakeAccountCloud();
    await pumpApp(tester, FakeAuthRepository(), cloud: cloud);
    await tester.pump(const Duration(minutes: 8));
    expect(cloud.beats, isEmpty);
  });
}
