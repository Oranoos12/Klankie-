import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/features/words/presentation/reading_controller.dart';
import 'package:klankie/features/words/presentation/widgets/word_picture.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';
import 'package:klankie/shared/widgets/answer_reaction.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Het spelletje "Lezen": lees het woord en kies het juiste plaatje uit 3.
// De logica staat in ReadingController. Dit scherm kijkt naar de state
// en zet de stukjes (woord, plaatjes, melding) op hun plaats.
class ReadingGameScreen extends ConsumerStatefulWidget {
  final WordsData data;
  final int kernIndex;

  const ReadingGameScreen({
    super.key,
    required this.data,
    required this.kernIndex,
  });

  @override
  ConsumerState<ReadingGameScreen> createState() {
    return _ReadingGameScreenState();
  }
}

class _ReadingGameScreenState extends ConsumerState<ReadingGameScreen> {
  late final SpeakerService speaker;

  WordKern get kern => widget.data.kernen[widget.kernIndex];

  NotifierProvider<ReadingController, ReadingState> get provider {
    return readingControllerProvider(kern);
  }

  @override
  void initState() {
    super.initState();
    speaker = ref.read(speakerServiceProvider);
  }

  @override
  void dispose() {
    speaker.stop();
    super.dispose();
  }

  Future<void> pick(String word) async {
    AnswerResult result = await ref.read(provider.notifier).pick(word);
    if (!mounted) {
      return;
    }
    reactToAnswer(context, ref, result);
  }

  void next() {
    QuizRound round = ref.read(provider).round;
    if (round.isLastQuestion) {
      context.pushReplacement(
        AppRoutes.reward,
        extra: RewardArgs(
          correct: round.correctCount,
          total: round.total,
          againPath: AppRoutes.readingKern(widget.kernIndex),
        ),
      );
      return;
    }
    ref.read(provider.notifier).next();
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch alleen hier in build(): verandert de state, dan tekent
    // Flutter dit scherm opnieuw, met de nieuwe state voor de stukjes.
    ReadingState game = ref.watch(provider);
    ScreenHeader header = ScreenHeader(
      title: '${Texts.reading}: ${kern.name}',
      game: Game.lezen,
    );
    _Pictures pictures = _Pictures(
      data: widget.data,
      game: game,
      onPick: pick,
      isInRow: isLandscape(context),
    );

    Widget content;
    if (isLandscape(context)) {
      content = _Landscape(
        game: game,
        header: header,
        pictures: pictures,
        onNext: next,
      );
    } else {
      content = _Portrait(
        game: game,
        header: header,
        pictures: pictures,
        onNext: next,
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GameLayout(child: content),
        ),
      ),
    );
  }
}

// Staand: woord, plaatjes en melding onder elkaar.
class _Portrait extends StatelessWidget {
  final ReadingState game;
  final Widget header;
  final Widget pictures;
  final VoidCallback onNext;

  const _Portrait({
    required this.game,
    required this.header,
    required this.pictures,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        header,
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _WordToRead(word: game.currentWord, textSize: 56),
                const SizedBox(height: 10),
                Text(Texts.readAndTap, style: AppText.normal(17)),
                const SizedBox(height: 16),
                pictures,
                const SizedBox(height: 20),
                _Feedback(game: game, onNext: onNext),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Liggend: de titel bovenaan over de hele breedte. Links het woord,
// rechts de plaatjes met de melding eronder. Zo past alles op één
// scherm, ook na een juist antwoord.
class _Landscape extends StatelessWidget {
  final ReadingState game;
  final Widget header;
  final Widget pictures;
  final VoidCallback onNext;

  const _Landscape({
    required this.game,
    required this.header,
    required this.pictures,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    Widget feedback = _Feedback(game: game, onNext: onNext);
    if (game.round.isSolved) {
      feedback = GoodNextRow(
        text: Texts.correct,
        nextLabel: Texts.next,
        onNext: onNext,
      );
    }
    return HeaderAbove(
      header: header,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _WordToRead(word: game.currentWord, textSize: 40),
                  const SizedBox(height: 8),
                  Text(Texts.readAndTap, style: AppText.normal(14)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(child: pictures),
                feedback,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Het woord om te lezen, groot bovenaan.
class _WordToRead extends StatelessWidget {
  final String word;
  final double textSize;

  const _WordToRead({required this.word, required this.textSize});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ChunkyBox(
        color: AppColors.yellow,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Center(child: Text(word, style: AppText.title(textSize))),
      ),
    );
  }
}

// De 3 plaatjes. Staand: 2 naast elkaar, het derde eronder in het midden.
// Liggend (isInRow): alle 3 naast elkaar, zo groot als er plaats is.
class _Pictures extends StatelessWidget {
  final WordsData data;
  final ReadingState game;
  final void Function(String word) onPick;
  final bool isInRow;

  const _Pictures({
    required this.data,
    required this.game,
    required this.onPick,
    required this.isInRow,
  });

  // De kleur van de rand: groen als juist, rood als fout getikt.
  Color borderFor(String word) {
    if (game.round.isSolved && word == game.currentWord) {
      return AppColors.green;
    }
    if (game.wrongTapped.contains(word)) {
      return AppColors.red;
    }
    return AppColors.dark;
  }

  @override
  Widget build(BuildContext context) {
    List<String> options = game.options;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isInRow == false) {
          double width = (constraints.maxWidth - 16) / 2;
          return Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final String word in options)
                _Picture(
                  data: data,
                  word: word,
                  number: options.indexOf(word) + 1,
                  width: width,
                  borderColor: borderFor(word),
                  onTap: () => onPick(word),
                ),
            ],
          );
        }

        double gaps = 14.0 * (options.length - 1);
        double width = (constraints.maxWidth - gaps) / options.length;
        double maxWidth = constraints.maxHeight - 12;
        if (width > maxWidth) {
          width = maxWidth;
        }
        return Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                _Picture(
                  data: data,
                  word: options[i],
                  number: i + 1,
                  width: width,
                  borderColor: borderFor(options[i]),
                  onTap: () => onPick(options[i]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// Eén plaatje om op te tikken.
class _Picture extends StatelessWidget {
  final WordsData data;
  final String word;
  // Plaatje 1, 2 of 3 voor de schermlezer. Niet het woord zelf:
  // dan zou de schermlezer het antwoord verklappen.
  final int number;
  final double width;
  final Color borderColor;
  final VoidCallback onTap;

  const _Picture({
    required this.data,
    required this.word,
    required this.number,
    required this.width,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ChunkyBox(
        borderColor: borderColor,
        onTap: onTap,
        semanticLabel: Texts.picture('$number'),
        child: AspectRatio(
          aspectRatio: 1,
          child: WordPicture(data: data, word: word),
        ),
      ),
    );
  }
}

// Onder de plaatjes: "juist" met "Volgende", of "fout", of niets.
class _Feedback extends StatelessWidget {
  final ReadingState game;
  final VoidCallback onNext;

  const _Feedback({required this.game, required this.onNext});

  @override
  Widget build(BuildContext context) {
    if (game.round.isSolved) {
      return Column(
        children: [
          const MessageCard(text: Texts.correct, isGood: true),
          const SizedBox(height: 14),
          BigButton(label: Texts.next, color: AppColors.green, onTap: onNext),
        ],
      );
    }
    if (game.wrongTapped.isNotEmpty) {
      return Text(
        Texts.wrong,
        style: AppText.titleColor(20, AppColors.orangeText),
      );
    }
    return const SizedBox();
  }
}
