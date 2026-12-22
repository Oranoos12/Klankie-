// Tests voor de logica van "Meer of minder", zonder UI.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/meer_of_minder/presentation/meer_of_minder_controller.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/shared/domain/quiz_round.dart';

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

  group('MeerOfMinderController', () {
    // Houdt de autoDispose-provider in leven tijdens de test.
    setUp(() {
      container.listen(meerOfMinderProvider, (previous, next) {});
    });

    MeerOfMinderController controller() {
      return container.read(meerOfMinderProvider.notifier);
    }

    int answer() {
      return container.read(meerOfMinderProvider).question.answer();
    }

    test('meteen juist geeft een ster', () async {
      AnswerResult result = await controller().pick(answer());
      expect(result, AnswerResult.correctWithStar);
      expect(container.read(meerOfMinderProvider).round.correctCount, 1);
      expect(deps.progress.readStars(Game.meerOfMinder), 1);
      expect(deps.speaker.lastText, Texts.correct);
    });

    test('eerst fout, dan juist: geen ster', () async {
      AnswerResult wrong = await controller().pick(answer() + 10);
      AnswerResult right = await controller().pick(answer());
      expect(wrong, AnswerResult.wrong);
      expect(right, AnswerResult.correct);
      expect(deps.progress.readStars(Game.meerOfMinder), 0);
      expect(container.read(meerOfMinderProvider).wrongChoices, [
        answer() + 10,
      ]);
    });

    test('na het juiste antwoord telt een tik niet meer', () async {
      await controller().pick(answer());
      AnswerResult again = await controller().pick(answer());
      expect(again, AnswerResult.ignored);
      expect(deps.progress.readStars(Game.meerOfMinder), 1);
    });

    test('volgende vraag', () async {
      await controller().pick(answer());
      controller().next();
      MeerOfMinderState state = container.read(meerOfMinderProvider);
      expect(state.round.index, 1);
      expect(state.round.isSolved, false);
      expect(state.wrongChoices, isEmpty);
    });
  });
}
