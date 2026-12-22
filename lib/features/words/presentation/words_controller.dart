// unawaited(): de stem mag praten terwijl het spelletje verder gaat.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';

// Welk spelletje: alle woorden en welke kern.
// Een record: twee waarden samen, zonder een aparte klasse.
typedef WordsGameArgs = ({WordsData data, int kernIndex});

// Wat het scherm van "Woorden schrijven" moet tonen.
class WordsState {
  final List<String> words; // de woorden van deze ronde
  final QuizRound round;
  final List<String> parts; // het woord in klanken, bv. m - aa - n
  final List<String> tiles; // de klanken om uit te kiezen
  final List<int> slots; // de gekozen tegels (nummer van de tegel)
  final String message;

  const WordsState({
    required this.words,
    required this.round,
    required this.parts,
    required this.tiles,
    required this.slots,
    required this.message,
  });

  String get currentWord => words[round.index];
  bool get isCorrect => round.isSolved;
  bool get isFull => slots.length == parts.length;

  bool isTileUsed(int tileIndex) => slots.contains(tileIndex);

  String get typedWord {
    return slots.map((tileIndex) => tiles[tileIndex]).join();
  }

  WordsState copyWith({QuizRound? round, List<int>? slots, String? message}) {
    return WordsState(
      words: words,
      round: round ?? this.round,
      parts: parts,
      tiles: tiles,
      slots: slots ?? this.slots,
      message: message ?? this.message,
    );
  }
}

// De logica van "Woorden schrijven": luister en leg het woord met tegels.
class WordsController extends Notifier<WordsState> {
  static const int wordsPerRound = 5;
  static const int extraTiles = 3;

  final WordsGameArgs args;

  WordsController(this.args);

  SpeakerService get speaker => ref.read(speakerServiceProvider);

  WordKern get kern => args.data.kernen[args.kernIndex];

  @override
  WordsState build() {
    List<String> picked = pickRandom(kern.words, wordsPerRound);
    return stateFor(picked, QuizRound.start(picked.length));
  }

  // Alle letters en klanken die het kind al kent: van de eerste kern
  // tot en met deze kern.
  List<String> knownLetters() {
    List<String> known = [];
    for (int i = 0; i <= args.kernIndex; i++) {
      known.addAll(args.data.kernen[i].letters.split(' '));
    }
    return known;
  }

  // Maak de tegels klaar: de klanken van het woord + een paar extra.
  WordsState stateFor(List<String> words, QuizRound round) {
    List<String> parts = splitInKlanken(words[round.index]);
    List<String> extra = knownLetters();
    for (final String part in parts) {
      extra.remove(part);
    }
    extra.shuffle();
    List<String> tiles = [...parts, ...extra.take(extraTiles)];
    tiles.shuffle();
    return WordsState(
      words: words,
      round: round,
      parts: parts,
      tiles: tiles,
      slots: const [],
      message: '',
    );
  }

  void speakWord() {
    unawaited(speaker.speak(state.currentWord));
  }

  // Tik op een tegel: hij gaat in het volgende lege vakje.
  void tapTile(int tileIndex) {
    if (state.isCorrect || state.isTileUsed(tileIndex) || state.isFull) {
      return;
    }
    state = state.copyWith(slots: [...state.slots, tileIndex], message: '');
  }

  // Tik op een gevuld vakje: de tegel gaat terug.
  void tapSlot(int slotIndex) {
    if (state.isCorrect || slotIndex >= state.slots.length) {
      return;
    }
    state = state.copyWith(slots: List.of(state.slots)..removeAt(slotIndex));
  }

  Future<AnswerResult> check() async {
    if (state.isCorrect) {
      return AnswerResult.ignored;
    }
    if (state.typedWord != state.currentWord) {
      // Fout: alle tegels terug en opnieuw proberen.
      state = state.copyWith(
        round: state.round.mistake(),
        slots: const [],
        message: Texts.tryAgain,
      );
      unawaited(speaker.speak(Texts.wrong));
      return AnswerResult.wrong;
    }

    bool earnsStar = state.round.earnsStar;
    state = state.copyWith(round: state.round.solved());
    unawaited(speaker.speak(Texts.correct));
    if (earnsStar) {
      await ref.read(progressProvider.notifier).addStar(Game.woorden);
      return AnswerResult.correctWithStar;
    }
    return AnswerResult.correct;
  }

  void next() {
    state = stateFor(state.words, state.round.nextQuestion());
    speakWord();
  }
}

final wordsControllerProvider = NotifierProvider.autoDispose
    .family<WordsController, WordsState, WordsGameArgs>(WordsController.new);
