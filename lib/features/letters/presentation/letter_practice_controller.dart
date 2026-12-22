// unawaited(): de stem mag praten terwijl het spelletje verder gaat.
import 'dart:async';

import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/letters/data/letter_sound_player.dart';
import 'package:klankie/features/letters/domain/letter_checker.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';

// Wat het oefenscherm moet tonen (naast de lijnen op het schrijfvlak).
class LetterPracticeState {
  final String message; // bv. "Bijna! Probeer nog eens."
  final bool isCorrect;
  final bool isChecking; // de controle loopt nog

  const LetterPracticeState({
    this.message = '',
    this.isCorrect = false,
    this.isChecking = false,
  });
}

// De logica van het oefenscherm (US7, US8, US11), per letter.
// De lijnen zelf blijven in het scherm: dat is pure tekenstate.
class LetterPracticeController extends Notifier<LetterPracticeState> {
  final String letter;

  LetterPracticeController(this.letter);

  SpeakerService get speaker => ref.read(speakerServiceProvider);

  @override
  LetterPracticeState build() {
    return const LetterPracticeState();
  }

  // De letter laten horen (US8). Ingesproken WAV-bestanden in plaats van
  // de voorleesstem: die spreekt losse klanken niet goed uit.
  void speakLetter() {
    speaker.stop();
    ref.read(letterSoundPlayerProvider).play(letter);
  }

  void clearMessage() {
    if (state.message.isNotEmpty) {
      state = const LetterPracticeState();
    }
  }

  // Controleren of de letter juist is (US7).
  Future<AnswerResult> check(Size padSize, List<List<Offset>> strokes) async {
    if (state.isCorrect || state.isChecking) {
      return AnswerResult.ignored;
    }
    if (strokes.isEmpty) {
      state = const LetterPracticeState(message: Texts.writeFirst);
      return AnswerResult.ignored;
    }

    state = const LetterPracticeState(isChecking: true);
    bool isCorrect = await LetterChecker.check(letter, padSize, strokes);
    // Is het scherm intussen gesloten? Dan niets meer doen.
    if (!ref.mounted) {
      return AnswerResult.ignored;
    }

    if (isCorrect == false) {
      state = const LetterPracticeState(message: Texts.tryAgain);
      unawaited(speaker.speak(Texts.wrong));
      return AnswerResult.wrong;
    }

    // Juist: een ster verdienen en een vinkje in het overzicht (US11).
    state = const LetterPracticeState(isCorrect: true);
    unawaited(speaker.speak(Texts.correct));
    ProgressNotifier progress = ref.read(progressProvider.notifier);
    await progress.addStar(Game.letters);
    await progress.addDoneLetter(letter);
    return AnswerResult.correctWithStar;
  }
}

final letterPracticeProvider = NotifierProvider.autoDispose
    .family<LetterPracticeController, LetterPracticeState, String>(
      LetterPracticeController.new,
    );
