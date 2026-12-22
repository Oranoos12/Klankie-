import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/features/words/presentation/widgets/word_tiles.dart';
import 'package:klankie/features/words/presentation/words_controller.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';
import 'package:klankie/shared/widgets/answer_reaction.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Het spelletje "Woorden schrijven": luister naar het woord en leg het
// met de klanken. De logica staat in WordsController, de stukjes van het
// scherm in widgets/word_tiles.dart. Dit scherm zet ze op hun plaats.
class WordsGameScreen extends ConsumerStatefulWidget {
  final WordsData data;
  final int kernIndex;

  const WordsGameScreen({
    super.key,
    required this.data,
    required this.kernIndex,
  });

  @override
  ConsumerState<WordsGameScreen> createState() {
    return _WordsGameScreenState();
  }
}

class _WordsGameScreenState extends ConsumerState<WordsGameScreen> {
  late final SpeakerService speaker;

  WordsGameArgs get args => (data: widget.data, kernIndex: widget.kernIndex);

  WordsController get controller {
    return ref.read(wordsControllerProvider(args).notifier);
  }

  @override
  void initState() {
    super.initState();
    speaker = ref.read(speakerServiceProvider);
    // Na de eerste build: dan luistert het scherm al naar de controller.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.speakWord();
      }
    });
  }

  @override
  void dispose() {
    speaker.stop();
    super.dispose();
  }

  Future<void> check() async {
    AnswerResult result = await controller.check();
    if (!mounted) {
      return;
    }
    reactToAnswer(context, ref, result);
  }

  void next() {
    QuizRound round = ref.read(wordsControllerProvider(args)).round;
    if (round.isLastQuestion) {
      context.pushReplacement(
        AppRoutes.reward,
        extra: RewardArgs(
          correct: round.correctCount,
          total: round.total,
          againPath: AppRoutes.wordsKern(widget.kernIndex),
        ),
      );
      return;
    }
    controller.next();
  }

  @override
  Widget build(BuildContext context) {
    // Het scherm zelf kijkt nergens naar: de stukjes doen dat zelf.
    // Daarom tekent Flutter na een tik alleen die stukjes opnieuw.
    ScreenHeader header = ScreenHeader(
      title: widget.data.kernen[widget.kernIndex].name,
      game: Game.woorden,
    );
    WordButton button = WordButton(args: args, onCheck: check, onNext: next);

    Widget content = _Portrait(args: args, header: header, button: button);
    if (isLandscape(context)) {
      content = _Landscape(args: args, header: header, button: button);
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

// Staand: alles onder elkaar, de knop helemaal onderaan.
class _Portrait extends StatelessWidget {
  final WordsGameArgs args;
  final Widget header;
  final Widget button;

  const _Portrait({
    required this.args,
    required this.header,
    required this.button,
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
                WordTop(args: args, pictureSize: 140),
                const SizedBox(height: 20),
                WordSlots(args: args, size: 64),
                const SizedBox(height: 16),
                WordInfo(args: args, textSize: 18),
                const SizedBox(height: 10),
                WordTiles(args: args, size: 66),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        button,
      ],
    );
  }
}

// Liggend: de titel bovenaan over de hele breedte. Links het plaatje,
// rechts de vakjes, de tegels en de knop.
class _Landscape extends StatelessWidget {
  final WordsGameArgs args;
  final Widget header;
  final Widget button;

  const _Landscape({
    required this.args,
    required this.header,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    return HeaderAbove(
      header: header,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              child: WordTop(args: args, pictureSize: 120),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        WordSlots(args: args, size: 54),
                        const SizedBox(height: 6),
                        WordInfo(args: args, textSize: 16),
                        const SizedBox(height: 6),
                        WordTiles(args: args, size: 52),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                button,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
