import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/features/waar_is_dat/presentation/waar_is_dat_controller.dart';
import 'package:klankie/features/waar_is_dat/presentation/widgets/picture_choice.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';
import 'package:klankie/shared/widgets/answer_reaction.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Scherm met de titelbalk en het spelletje.
class WaarIsDatGameScreen extends StatelessWidget {
  final String title;
  final String animal; // "kat" of "hond", voor de knop "Nog eens"
  final List<WaarIsDatQuestion> questions;

  const WaarIsDatGameScreen({
    super.key,
    required this.title,
    required this.animal,
    required this.questions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GameLayout(
            child: WaarIsDatGame(
              title: title,
              animal: animal,
              questions: questions,
            ),
          ),
        ),
      ),
    );
  }
}

// Het spelletje zelf: 5 vragen, telkens 2 of 3 plaatjes (US10).
// De logica staat in WaarIsDatController. Dit widget kijkt naar de state
// en zet de stukjes (vraag, plaatjes, melding) op hun plaats.
class WaarIsDatGame extends ConsumerStatefulWidget {
  final String title;
  final String animal;
  final List<WaarIsDatQuestion> questions;

  const WaarIsDatGame({
    super.key,
    required this.title,
    required this.animal,
    required this.questions,
  });

  @override
  ConsumerState<WaarIsDatGame> createState() {
    return _WaarIsDatGameState();
  }
}

class _WaarIsDatGameState extends ConsumerState<WaarIsDatGame> {
  late final SpeakerService speaker;

  NotifierProvider<WaarIsDatController, WaarIsDatState> get provider {
    return waarIsDatControllerProvider(widget.questions);
  }

  WaarIsDatController get controller => ref.read(provider.notifier);

  @override
  void initState() {
    super.initState();
    speaker = ref.read(speakerServiceProvider);
    // Na de eerste build: dan luistert het scherm al naar de controller.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.speakQuestion();
      }
    });
  }

  @override
  void dispose() {
    speaker.stop();
    super.dispose();
  }

  Future<void> pick(String path) async {
    AnswerResult result = await controller.pick(path);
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
          againPath: AppRoutes.waarIsDatGame(widget.animal),
        ),
      );
      return;
    }
    controller.next();
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch alleen hier in build(): verandert de state, dan tekent
    // Flutter dit widget opnieuw, met de nieuwe state voor de stukjes.
    WaarIsDatState game = ref.watch(provider);
    ScreenHeader header = ScreenHeader(
      title: widget.title,
      game: Game.waarIsDat,
    );
    Widget question = _Question(
      text: game.current.question,
      onSpeak: controller.speakQuestion,
      textSize: isLandscape(context) ? 20 : 24,
    );
    if (isLandscape(context)) {
      return _Landscape(
        game: game,
        header: header,
        question: question,
        onPick: pick,
        onNext: next,
      );
    }
    return _Portrait(
      game: game,
      header: header,
      question: question,
      onPick: pick,
      onNext: next,
    );
  }
}

// Staand: vraag, plaatjes en melding onder elkaar.
class _Portrait extends StatelessWidget {
  final WaarIsDatState game;
  final Widget header;
  final Widget question;
  final void Function(String path) onPick;
  final VoidCallback onNext;

  const _Portrait({
    required this.game,
    required this.header,
    required this.question,
    required this.onPick,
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
                question,
                const SizedBox(height: 20),
                _Pictures(game: game, onPick: onPick, isInRow: false),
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

// Liggend: de titel bovenaan over de hele breedte. Links alleen de vraag,
// rechts grote plaatjes met de melding eronder. De witte uitleg
// "Tik op het beste plaatje" laten we liggend weg.
class _Landscape extends StatelessWidget {
  final WaarIsDatState game;
  final Widget header;
  final Widget question;
  final void Function(String path) onPick;
  final VoidCallback onNext;

  const _Landscape({
    required this.game,
    required this.header,
    required this.question,
    required this.onPick,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    bool isSolved = game.round.isSolved;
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
                  question,
                  if (!isSolved && game.wrongTapped.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      Texts.wrong,
                      style: AppText.titleColor(20, AppColors.orangeText),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 5,
            child: Column(
              children: [
                Expanded(
                  child: _Pictures(game: game, onPick: onPick, isInRow: true),
                ),
                if (isSolved)
                  GoodNextRow(
                    text: Texts.correct,
                    nextLabel: Texts.next,
                    onNext: onNext,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// De luidspreker en de vraag.
class _Question extends StatelessWidget {
  final String text;
  final VoidCallback onSpeak;
  final double textSize;

  const _Question({
    required this.text,
    required this.onSpeak,
    required this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SpeakButton(onTap: onSpeak),
        const SizedBox(width: 16),
        Expanded(child: Text(text, style: AppText.title(textSize))),
      ],
    );
  }
}

// De plaatjes. Staand: 2 naast elkaar, een derde eronder in het midden.
// Liggend (isInRow): allemaal naast elkaar, zo groot als er plaats is.
class _Pictures extends StatelessWidget {
  static const List<String> labels = ['A', 'B', 'C', 'D'];

  final WaarIsDatState game;
  final void Function(String path) onPick;
  final bool isInRow;

  const _Pictures({
    required this.game,
    required this.onPick,
    required this.isInRow,
  });

  // De kleur van de rand: groen als juist, rood als fout getikt.
  Color borderFor(String path) {
    if (game.round.isSolved && path == game.current.rightPath()) {
      return AppColors.green;
    }
    if (game.wrongTapped.contains(path)) {
      return AppColors.red;
    }
    return AppColors.dark;
  }

  Widget picture(int index, double width) {
    String path = game.options[index];
    return SizedBox(
      width: width,
      child: PictureChoice(
        path: path,
        label: labels[index],
        borderColor: borderFor(path),
        onTap: () => onPick(path),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int count = game.options.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isInRow == false) {
          double width = (constraints.maxWidth - 16) / 2;
          return Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [for (int i = 0; i < count; i++) picture(i, width)],
          );
        }

        double gaps = 16.0 * (count - 1);
        double width = (constraints.maxWidth - gaps) / count;
        double maxWidth = constraints.maxHeight - 48;
        if (width > maxWidth) {
          width = maxWidth;
        }
        return Center(
          child: SingleChildScrollView(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < count; i++) ...[
                  if (i > 0) const SizedBox(width: 16),
                  picture(i, width),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// Staand onder de plaatjes: de uitleg, "fout", of "juist" met "Volgende".
class _Feedback extends StatelessWidget {
  final WaarIsDatState game;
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
    String hint = Texts.tapBestPicture;
    if (game.wrongTapped.isNotEmpty) {
      hint = Texts.wrong;
    }
    return ChunkyBox(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Center(
        child: Text(hint, style: AppText.normalColor(18, AppColors.dark)),
      ),
    );
  }
}
