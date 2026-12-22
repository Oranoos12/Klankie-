// Tests voor de berichten aan het hamstertje.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klankie/shared/widgets/mascot.dart';

import '../../helpers/test_app.dart';

void main() {
  late TestDeps deps;
  late ProviderContainer container;

  setUp(() async {
    deps = TestDeps();
    container = await testContainer(deps);
  });

  tearDown(() {
    container.dispose();
  });

  group('MascotEvents', () {
    test('cheer en oops tellen op', () {
      MascotEvents events = container.read(mascotEventsProvider.notifier);
      events.cheer();
      events.cheer();
      expect(container.read(mascotEventsProvider).count, 2);
      events.oops();
      expect(container.read(mascotEventsProvider).mood, MascotMood.sad);
    });
  });
}
