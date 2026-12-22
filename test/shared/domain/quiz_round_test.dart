// Tests voor QuizRound: de stand van één spelletje.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

  group('QuizRound', () {
    test('meteen juist geeft een ster', () {
      QuizRound round = const QuizRound.start(5).solved();
      expect(round.isSolved, true);
      expect(round.correctCount, 1);
    });

    test('juist na een fout geeft geen ster', () {
      QuizRound round = const QuizRound.start(5).mistake().solved();
      expect(round.correctCount, 0);
    });

    test('volgende vraag begint opnieuw zonder fout', () {
      QuizRound round = const QuizRound.start(2).mistake().nextQuestion();
      expect(round.index, 1);
      expect(round.madeMistake, false);
      expect(round.isLastQuestion, true);
    });

    test('twee rondes met dezelfde waarden zijn gelijk', () {
      expect(const QuizRound.start(5), const QuizRound.start(5));
    });
  });
}
