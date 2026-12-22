// unawaited(): de stem mag praten terwijl het spelletje verder gaat.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';

// Wat het scherm van "Waar is dat?" moet tonen.
class WaarIsDatState {
  final List<WaarIsDatQuestion> questions; // de vragen van deze ronde
  final QuizRound round;
  final List<String> options; // de plaatjes van deze vraag, door elkaar
  final List<String> wrongTapped; // plaatjes waar het kind fout op tikte

  const WaarIsDatState({
    required this.questions,
    required this.round,
    required this.options,
    required this.wrongTapped,
  });

  WaarIsDatQuestion get current => questions[round.index];

  WaarIsDatState copyWith({QuizRound? round, List<String>? wrongTapped}) {
    return WaarIsDatState(
      questions: questions,
      round: round ?? this.round,
      options: options,
      wrongTapped: wrongTapped ?? this.wrongTapped,
    );
  }
}

// De logica van "Waar is dat?" (US10): 5 vragen, telkens 2 of 3 plaatjes.
// Een "family"-provider: elke lijst met vragen (kat of hond) krijgt
// zijn eigen controller.
class WaarIsDatController extends Notifier<WaarIsDatState> {
  static const int questionsPerRound = 5;

  final List<WaarIsDatQuestion> allQuestions;

  WaarIsDatController(this.allQuestions);

  SpeakerService get speaker => ref.read(speakerServiceProvider);

  @override
  WaarIsDatState build() {
    List<WaarIsDatQuestion> picked = pickRandom(
      allQuestions,
      questionsPerRound,
    );
    return stateFor(picked, QuizRound.start(picked.length));
  }

  // De plaatjes van de vraag op deze plek, door elkaar.
  static WaarIsDatState stateFor(
    List<WaarIsDatQuestion> questions,
    QuizRound round,
  ) {
    WaarIsDatQuestion question = questions[round.index];
    List<String> options = [question.rightPath(), ...question.wrongPaths()];
    options.shuffle();
    return WaarIsDatState(
      questions: questions,
      round: round,
      options: options,
      wrongTapped: const [],
    );
  }

  void speakQuestion() {
    unawaited(speaker.speak(state.current.question));
  }

  Future<AnswerResult> pick(String path) async {
    if (state.round.isSolved) {
      return AnswerResult.ignored;
    }
    if (path != state.current.rightPath()) {
      state = state.copyWith(
        round: state.round.mistake(),
        wrongTapped: [...state.wrongTapped, path],
      );
      unawaited(speaker.speak(Texts.wrong));
      return AnswerResult.wrong;
    }

    bool earnsStar = state.round.earnsStar;
    state = state.copyWith(round: state.round.solved());
    unawaited(speaker.speak(Texts.correct));
    if (earnsStar) {
      await ref.read(progressProvider.notifier).addStar(Game.waarIsDat);
      return AnswerResult.correctWithStar;
    }
    return AnswerResult.correct;
  }

  void next() {
    state = stateFor(state.questions, state.round.nextQuestion());
    speakQuestion();
  }
}

final waarIsDatControllerProvider = NotifierProvider.autoDispose
    .family<WaarIsDatController, WaarIsDatState, List<WaarIsDatQuestion>>(
      WaarIsDatController.new,
    );
