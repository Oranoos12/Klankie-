// Tests voor de logica van "Waar is dat?", zonder UI.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/features/waar_is_dat/presentation/waar_is_dat_controller.dart';
import 'package:klankie/shared/domain/quiz_round.dart';

import '../../helpers/test_app.dart';

const List<WaarIsDatQuestion> catQuestions = [
  WaarIsDatQuestion(
    question: 'Waar is de kat?',
    folder: 'waar',
    rightImage: 'kat.png',
    wrongImages: ['hond.png'],
  ),
];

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

  group('WaarIsDatController', () {
    final provider = waarIsDatControllerProvider(catQuestions);

    setUp(() {
      container.listen(provider, (previous, next) {});
    });

    test('fout plaatje wordt rood onthouden', () async {
      AnswerResult result = await container
          .read(provider.notifier)
          .pick('assets/images/waar/hond.png');
      expect(result, AnswerResult.wrong);
      expect(container.read(provider).wrongTapped, [
        'assets/images/waar/hond.png',
      ]);
    });

    test('juist plaatje geeft een ster', () async {
      String right = container.read(provider).current.rightPath();
      AnswerResult result = await container.read(provider.notifier).pick(right);
      expect(result, AnswerResult.correctWithStar);
      expect(deps.progress.readStars(Game.waarIsDat), 1);
    });
  });
}
