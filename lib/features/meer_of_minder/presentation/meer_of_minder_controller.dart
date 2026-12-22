// unawaited(): de stem mag praten terwijl het spelletje verder gaat.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/meer_of_minder/domain/meer_of_minder_question.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';

// Wat het scherm van "Meer of minder" moet tonen.
class MeerOfMinderState {
  final MeerOfMinderQuestion question;
  final QuizRound round;
  final List<int> wrongChoices; // cijfers waar het kind fout op tikte

  const MeerOfMinderState({
    required this.question,
    required this.round,
    required this.wrongChoices,
  });

  MeerOfMinderState copyWith({
    MeerOfMinderQuestion? question,
    QuizRound? round,
    List<int>? wrongChoices,
  }) {
    return MeerOfMinderState(
      question: question ?? this.question,
      round: round ?? this.round,
      wrongChoices: wrongChoices ?? this.wrongChoices,
    );
  }
}

// De vraag als tekst: "Wat is 1 meer dan 3?".
String meerOfMinderText(MeerOfMinderQuestion question) {
  if (question.isMore) {
    return Texts.moreQuestion(question.number);
  }
  return Texts.lessQuestion(question.number);
}

// De logica van "Meer of minder" (US9), los van het scherm.
// Het scherm toont alleen de state en roept pick() en next() op.
class MeerOfMinderController extends Notifier<MeerOfMinderState> {
  static const int questionsPerRound = 5;

  SpeakerService get speaker => ref.read(speakerServiceProvider);

  @override
  MeerOfMinderState build() {
    return MeerOfMinderState(
      question: MeerOfMinderQuestion.random(),
      round: const QuizRound.start(questionsPerRound),
      wrongChoices: const [],
    );
  }

  void speakQuestion() {
    unawaited(speaker.speak(meerOfMinderText(state.question)));
  }

  Future<AnswerResult> pick(int choice) async {
    if (state.round.isSolved) {
      return AnswerResult.ignored;
    }
    if (state.question.isCorrect(choice) == false) {
      state = state.copyWith(
        round: state.round.mistake(),
        wrongChoices: [...state.wrongChoices, choice],
      );
      unawaited(speaker.speak(Texts.wrong));
      return AnswerResult.wrong;
    }

    bool earnsStar = state.round.earnsStar;
    // Eerst de state aanpassen: een tweede tik telt dan niet meer mee.
    state = state.copyWith(round: state.round.solved());
    unawaited(speaker.speak(Texts.correct));
    if (earnsStar) {
      await ref.read(progressProvider.notifier).addStar(Game.meerOfMinder);
      return AnswerResult.correctWithStar;
    }
    return AnswerResult.correct;
  }

  void next() {
    state = MeerOfMinderState(
      question: MeerOfMinderQuestion.random(),
      round: state.round.nextQuestion(),
      wrongChoices: const [],
    );
    speakQuestion();
  }
}

// autoDispose: als het scherm sluit, verdwijnt ook de state.
// Zo begint "Nog eens" altijd met een nieuwe ronde.
final meerOfMinderProvider =
    NotifierProvider.autoDispose<MeerOfMinderController, MeerOfMinderState>(
      MeerOfMinderController.new,
    );
