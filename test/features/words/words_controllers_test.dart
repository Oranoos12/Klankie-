// Tests voor de logica van "Woorden schrijven" en "Lezen", zonder UI.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/features/words/presentation/reading_controller.dart';
import 'package:klankie/features/words/presentation/words_controller.dart';
import 'package:klankie/shared/domain/quiz_round.dart';

import '../../helpers/test_app.dart';

const WordKern kern = WordKern(
  name: 'Kern 1',
  letters: 'm aa n r',
  words: ['maan', 'raam', 'aan'],
);

const WordsData words = WordsData(
  kernen: [kern],
  wordsWithPicture: [],
  emoji: {},
);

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

  group('WordsController', () {
    const WordsGameArgs args = (data: words, kernIndex: 0);

    setUp(() {
      container.listen(wordsControllerProvider(args), (previous, next) {});
    });

    WordsController controller() {
      return container.read(wordsControllerProvider(args).notifier);
    }

    WordsState state() {
      return container.read(wordsControllerProvider(args));
    }

    // Tik de juiste tegels in de juiste volgorde.
    void typeWord() {
      List<int> used = [];
      for (final String part in state().parts) {
        int tile = -1;
        for (int i = 0; i < state().tiles.length; i++) {
          if (state().tiles[i] == part && !used.contains(i)) {
            tile = i;
            break;
          }
        }
        used.add(tile);
        controller().tapTile(tile);
      }
    }

    test('de tegels bevatten alle klanken van het woord', () {
      for (final String part in state().parts) {
        expect(state().tiles, contains(part));
      }
    });

    test('een tegel terugleggen', () {
      controller().tapTile(0);
      expect(state().slots, [0]);
      controller().tapSlot(0);
      expect(state().slots, isEmpty);
    });

    test('het juiste woord leggen geeft een ster', () async {
      typeWord();
      expect(state().typedWord, state().currentWord);
      AnswerResult result = await controller().check();
      expect(result, AnswerResult.correctWithStar);
      expect(deps.progress.readStars(Game.woorden), 1);
    });
  });

  group('ReadingController', () {
    setUp(() {
      container.listen(readingControllerProvider(kern), (previous, next) {});
    });

    test('3 plaatjes, waarvan één het juiste woord', () {
      ReadingState state = container.read(readingControllerProvider(kern));
      expect(state.options.length, 3);
      expect(state.options, contains(state.currentWord));
    });

    test('het juiste plaatje geeft een ster en leest het woord', () async {
      ReadingController controller = container.read(
        readingControllerProvider(kern).notifier,
      );
      String word = container.read(readingControllerProvider(kern)).currentWord;
      AnswerResult result = await controller.pick(word);
      expect(result, AnswerResult.correctWithStar);
      expect(deps.speaker.lastText, '${Texts.correct} $word');
      expect(deps.progress.readStars(Game.lezen), 1);
    });
  });
}
