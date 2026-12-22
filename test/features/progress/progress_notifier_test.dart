// Tests voor ProgressNotifier (met een ProviderContainer, zonder UI).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klankie/features/progress/domain/progress_repository.dart';
import 'package:klankie/features/progress/data/shared_prefs_progress_repository.dart';
import 'package:mocktail/mocktail.dart';

import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';

import '../../helpers/test_app.dart';

// Een nep-opslag van mocktail: we kiezen wat hij teruggeeft en kijken
// achteraf na welke methodes de notifier opriep.
class MockProgressRepository extends Mock implements ProgressRepository {}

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

  group('ProgressNotifier', () {
    test('leest de naam bij het starten', () {
      expect(container.read(progressProvider).name, 'Eyad');
    });

    test('een ster komt in de state en in de opslag', () async {
      await container.read(progressProvider.notifier).addStar(Game.woorden);
      expect(container.read(progressProvider).starsFor(Game.woorden), 1);
      expect(deps.progress.readStars(Game.woorden), 1);
    });

    test('een letter telt maar één keer', () async {
      ProgressNotifier notifier = container.read(progressProvider.notifier);
      await notifier.addDoneLetter('m');
      await notifier.addDoneLetter('m');
      expect(container.read(progressProvider).doneLetters, ['m']);
    });

    test('alles wissen maakt de state leeg', () async {
      ProgressNotifier notifier = container.read(progressProvider.notifier);
      await notifier.addStar(Game.letters);
      await notifier.clearAll();
      expect(container.read(progressProvider).hasName, false);
      expect(container.read(progressProvider).totalStars, 0);
      expect(deps.progress.readName(), '');
    });
  });

  group('ProgressNotifier met een mock-opslag', () {
    late MockProgressRepository repository;
    late ProviderContainer mockContainer;

    setUpAll(() {
      // any() heeft een voorbeeldwaarde nodig voor een eigen type (Game).
      registerFallbackValue(Game.letters);
    });

    setUp(() {
      repository = MockProgressRepository();
      when(() => repository.readName()).thenReturn('Lina');
      when(() => repository.readStars(any())).thenReturn(0);
      when(() => repository.readDoneLetters()).thenReturn(['m']);
      mockContainer = ProviderContainer(
        overrides: [progressRepositoryProvider.overrideWithValue(repository)],
      );
    });

    tearDown(() {
      mockContainer.dispose();
    });

    test('een naam wordt één keer bewaard', () async {
      when(() => repository.saveName(any())).thenAnswer((_) async {});

      await mockContainer.read(progressProvider.notifier).saveName('Noor');

      verify(() => repository.saveName('Noor')).called(1);
      expect(mockContainer.read(progressProvider).name, 'Noor');
    });

    test('mislukt het bewaren, dan blijft de ster weg', () async {
      when(() => repository.addStars(any(), any()))
          .thenThrow(Exception('opslag vol'));

      ProgressNotifier notifier = mockContainer.read(progressProvider.notifier);
      await expectLater(notifier.addStar(Game.lezen), throwsException);

      // De state verandert pas als het bewaren gelukt is.
      expect(mockContainer.read(progressProvider).starsFor(Game.lezen), 0);
    });

    test('een letter die er al is, wordt niet opnieuw bewaard', () async {
      await mockContainer.read(progressProvider.notifier).addDoneLetter('m');

      verifyNever(() => repository.addDoneLetter(any()));
    });

    test('alles wissen roept clearAll op en maakt de state leeg', () async {
      when(() => repository.clearAll()).thenAnswer((_) async {});

      await mockContainer.read(progressProvider.notifier).clearAll();

      verify(() => repository.clearAll()).called(1);
      expect(mockContainer.read(progressProvider).hasName, false);
      expect(mockContainer.read(progressProvider).totalStars, 0);
    });
  });
}
