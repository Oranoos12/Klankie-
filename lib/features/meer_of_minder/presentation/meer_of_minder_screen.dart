import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/router/app_router.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/meer_of_minder/domain/meer_of_minder_question.dart';
import 'package:klankie/features/meer_of_minder/presentation/meer_of_minder_controller.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/services/speaker_service.dart';
import 'package:klankie/shared/widgets/answer_reaction.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// "Meer of minder": tel de appels en kies het juiste cijfer (US9).
// De logica staat in MeerOfMinderController. Dit scherm toont alleen
// de state en geeft de tikken door.
class MeerOfMinderScreen extends ConsumerStatefulWidget {
  const MeerOfMinderScreen({super.key});

  @override
  ConsumerState<MeerOfMinderScreen> createState() {
    return _MeerOfMinderScreenState();
  }
}

class _MeerOfMinderScreenState extends ConsumerState<MeerOfMinderScreen> {
  late final SpeakerService speaker;

  // In knoppen en andere acties: ref.read.
  MeerOfMinderController get controller {
    return ref.read(meerOfMinderProvider.notifier);
  }

  @override
  void initState() {
    super.initState();
    speaker = ref.read(speakerServiceProvider);
    // Na de eerste build: dan luistert het scherm al naar de controller.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        speakQuestion();
      }
    });
  }

  @override
  void dispose() {
    speaker.stop();
    super.dispose();
  }

  void speakQuestion() {
    controller.speakQuestion();
  }

  Future<void> pick(int choice) async {
    AnswerResult result = await controller.pick(choice);
    if (!mounted) {
      return;
    }
    reactToAnswer(context, ref, result);
  }

  void next() {
    QuizRound round = ref.read(meerOfMinderProvider).round;
    if (round.isLastQuestion) {
      context.pushReplacement(
        AppRoutes.reward,
        extra: RewardArgs(
          correct: round.correctCount,
          total: round.total,
          againPath: AppRoutes.meerOfMinder,
        ),
      );
      return;
    }
    controller.next();
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch alleen hier in build(): verandert de state, dan tekent
    // Flutter dit scherm opnieuw, met de nieuwe state voor de stukjes.
    MeerOfMinderState game = ref.watch(meerOfMinderProvider);
    Widget content = _Portrait(game: game, onPick: pick, onNext: next);
    if (isLandscape(context)) {
      content = _Landscape(game: game, onPick: pick, onNext: next);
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

const ScreenHeader _header = ScreenHeader(
  title: Texts.meerOfMinder,
  game: Game.meerOfMinder,
);

// Staand: vraag, appels, cijfers en melding onder elkaar.
class _Portrait extends StatelessWidget {
  final MeerOfMinderState game;
  final void Function(int choice) onPick;
  final VoidCallback onNext;

  const _Portrait({
    required this.game,
    required this.onPick,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _header,
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _Question(question: game.question, textSize: 24),
                const SizedBox(height: 20),
                _Apples(number: game.question.number, appleSize: 48),
                const SizedBox(height: 20),
                _Options(game: game, onPick: onPick),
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

// Liggend: de titel bovenaan over de hele breedte, de oefening eronder.
// Links alleen de appels, groot en goed te zien. Rechts de vraag, de
// cijfers en de melding. Na een juist antwoord komt de melding over de
// hele breedte onderaan, want in de rechterkolom is ze te smal.
class _Landscape extends StatelessWidget {
  final MeerOfMinderState game;
  final void Function(int choice) onPick;
  final VoidCallback onNext;

  const _Landscape({
    required this.game,
    required this.onPick,
    required this.onNext,
  });

  // Weinig appels: groter tekenen. Veel appels: kleiner, zodat ze passen.
  double appleSize() {
    int number = game.question.number;
    if (number <= 3) {
      return 64;
    }
    if (number <= 6) {
      return 52;
    }
    return 44;
  }

  @override
  Widget build(BuildContext context) {
    bool isSolved = game.round.isSolved;
    Widget row = Row(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: _Apples(
                number: game.question.number,
                appleSize: appleSize(),
              ),
            ),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _Question(question: game.question, textSize: 20),
                const SizedBox(height: 14),
                _Options(game: game, onPick: onPick),
                const SizedBox(height: 14),
                // Rechts alleen de uitleg of "fout", niet de groene melding.
                if (!isSolved) _Feedback(game: game, onNext: onNext),
              ],
            ),
          ),
        ),
      ],
    );

    return HeaderAbove(
      header: _header,
      child: isSolved
          ? Column(
              children: [
                Expanded(child: row),
                const SizedBox(height: 10),
                GoodNextRow(
                  text: Texts.correct,
                  nextLabel: Texts.next,
                  onNext: onNext,
                ),
              ],
            )
          : row,
    );
  }
}

// De luidspreker en de vraag: "Wat is 1 meer dan 3?".
class _Question extends ConsumerWidget {
  final MeerOfMinderQuestion question;
  final double textSize;

  const _Question({required this.question, required this.textSize});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        SpeakButton(
          onTap: ref.read(meerOfMinderProvider.notifier).speakQuestion,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            meerOfMinderText(question),
            style: AppText.title(textSize),
          ),
        ),
      ],
    );
  }
}

// De appels: één appel-emoji per appel.
class _Apples extends StatelessWidget {
  final int number;
  final double appleSize;

  const _Apples({required this.number, required this.appleSize});

  @override
  Widget build(BuildContext context) {
    return ChunkyBox(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (int i = 0; i < number; i++)
                Text('🍎', style: TextStyle(fontSize: appleSize)),
            ],
          ),
          const SizedBox(height: 12),
          Text(Texts.apples(number), style: AppText.title(22)),
        ],
      ),
    );
  }
}

// De drie knoppen met cijfers. Fout getikt: rood. Juist: goud.
class _Options extends StatelessWidget {
  final MeerOfMinderState game;
  final void Function(int choice) onPick;

  const _Options({required this.game, required this.onPick});

  Color colorFor(int option) {
    if (game.round.isSolved && game.question.isCorrect(option)) {
      return AppColors.gold;
    }
    if (game.wrongChoices.contains(option)) {
      return AppColors.redLight;
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    List<int> options = game.question.options;
    return Row(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(
            child: ChunkyBox(
              color: colorFor(options[i]),
              onTap: () => onPick(options[i]),
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Center(
                child: Text('${options[i]}', style: AppText.title(40)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// Onder de cijfers: "juist" met "Volgende", "fout", of de uitleg.
class _Feedback extends StatelessWidget {
  final MeerOfMinderState game;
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
    if (game.wrongChoices.isNotEmpty) {
      return Text(
        Texts.wrong,
        style: AppText.titleColor(20, AppColors.orangeText),
      );
    }
    return Text(Texts.pickNumber, style: AppText.normal(18));
  }
}
