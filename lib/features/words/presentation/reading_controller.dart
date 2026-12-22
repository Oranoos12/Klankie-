// unawaited(): de stem mag praten terwijl het spelletje verder gaat.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';

// Wat het scherm van "Lezen" moet tonen.
class ReadingState {
  final List<String> words; // de woorden van deze ronde
  final QuizRound round;
  final List<String> options; // de woorden achter de 3 plaatjes
  final List<String> wrongTapped;

  const ReadingState({
    required this.words,
    required this.round,
    required this.options,
    required this.wrongTapped,
  });

  String get currentWord => words[round.index];

  ReadingState copyWith({QuizRound? round, List<String>? wrongTapped}) {
    return ReadingState(
      words: words,
      round: round ?? this.round,
      options: options,
      wrongTapped: wrongTapped ?? this.wrongTapped,
    );
  }
}

// De logica van "Lezen": lees het woord en kies het juiste plaatje uit 3.
class ReadingController extends Notifier<ReadingState> {
  static const int wordsPerRound = 5;
  static const int pictureCount = 3;

  final WordKern kern;

  ReadingController(this.kern);

  SpeakerService get speaker => ref.read(speakerServiceProvider);

  @override
  ReadingState build() {
    List<String> picked = pickRandom(kern.words, wordsPerRound);
    return stateFor(picked, QuizRound.start(picked.length));
  }

  // Het juiste woord + 2 andere woorden uit dezelfde kern.
  ReadingState stateFor(List<String> words, QuizRound round) {
    String word = words[round.index];
    List<String> others = List.of(kern.words)
      ..remove(word)
      ..shuffle();
    List<String> options = [word, ...others.take(pictureCount - 1)];
    options.shuffle();
    return ReadingState(
      words: words,
      round: round,
      options: options,
      wrongTapped: const [],
    );
  }

  Future<AnswerResult> pick(String word) async {
    if (state.round.isSolved) {
      return AnswerResult.ignored;
    }
    if (word != state.currentWord) {
      state = state.copyWith(
        round: state.round.mistake(),
        wrongTapped: [...state.wrongTapped, word],
      );
      unawaited(speaker.speak(Texts.wrong));
      return AnswerResult.wrong;
    }

    bool earnsStar = state.round.earnsStar;
    state = state.copyWith(round: state.round.solved());
    // Pas na het juiste antwoord lezen we het woord voor.
    unawaited(speaker.speak('${Texts.correct} $word'));
    if (earnsStar) {
      await ref.read(progressProvider.notifier).addStar(Game.lezen);
      return AnswerResult.correctWithStar;
    }
    return AnswerResult.correct;
  }

  void next() {
    state = stateFor(state.words, state.round.nextQuestion());
  }
}

final readingControllerProvider = NotifierProvider.autoDispose
    .family<ReadingController, ReadingState, WordKern>(ReadingController.new);
