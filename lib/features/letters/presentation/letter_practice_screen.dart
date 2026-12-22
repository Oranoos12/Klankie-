import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/router/app_router.dart';

import 'package:klankie/features/letters/presentation/letter_practice_controller.dart';
import 'package:klankie/features/letters/data/letter_sound_player.dart';
import 'package:klankie/features/letters/data/letters_data.dart';
import 'package:klankie/shared/services/speaker_service.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/shared/domain/quiz_round.dart';
import 'package:klankie/shared/widgets/answer_reaction.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/shared/widgets/widgets.dart';
import 'package:klankie/features/letters/presentation/writing_pad.dart';

// Het oefenscherm: de letter in schoolschrift staat groot in het midden,
// het kind schrijft hem na met de vinger. Dit is de "detail" van master-detail.
// Met isPanel = true staat dit scherm als paneel naast het letteroverzicht
// (landscape master-detail). Dan is er geen terugknop en geen Scaffold.
class LetterPracticeScreen extends ConsumerStatefulWidget {
  final String letter;
  final bool isPanel;
  final VoidCallback? onNext;

  const LetterPracticeScreen({
    super.key,
    required this.letter,
    this.isPanel = false,
    this.onNext,
  });

  @override
  ConsumerState<LetterPracticeScreen> createState() {
    return _LetterPracticeScreenState();
  }
}

// De logica (controleren, ster, vinkje) staat in LetterPracticeController.
// De lijnen van de vinger blijven hier: dat is pure tekenstate.
class _LetterPracticeScreenState extends ConsumerState<LetterPracticeScreen> {
  late final SpeakerService speaker;
  late final LetterSoundPlayer letterSound;

  // Met deze sleutel vragen we later de grootte van het schrijfvlak op.
  final GlobalKey padKey = GlobalKey();

  // Alle lijnen van het kind. Elke lijn is een lijst van punten.
  List<List<Offset>> strokes = [];

  Orientation? lastOrientation;

  // Elke letter heeft zijn eigen controller (family).
  NotifierProvider<LetterPracticeController, LetterPracticeState>
  get provider => letterPracticeProvider(widget.letter);

  LetterPracticeController get controller => ref.read(provider.notifier);

  @override
  void initState() {
    super.initState();
    speaker = ref.read(speakerServiceProvider);
    letterSound = ref.read(letterSoundPlayerProvider);
    speakLetter();
  }

  // In het paneel blijft dit scherm staan als je een andere letter kiest.
  // Dan beginnen we opnieuw met de nieuwe letter. De melding en het vinkje
  // horen bij de controller van de oude letter, die zijn vanzelf weg.
  @override
  void didUpdateWidget(LetterPracticeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letter != widget.letter) {
      strokes = [];
      speakLetter();
    }
  }

  @override
  void dispose() {
    speaker.stop();
    letterSound.stop();
    super.dispose();
  }

  void clearLinesAfterRotation(Orientation orientation) {
    if (lastOrientation != null && lastOrientation != orientation) {
      strokes = [];
      // Niet tijdens build de state veranderen: na deze frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          controller.clearMessage();
        }
      });
    }
    lastOrientation = orientation;
  }

  // De letter laten horen (US8).
  void speakLetter() {
    speaker.stop();
    letterSound.play(widget.letter);
  }

  bool get isLocked => ref.read(provider).isCorrect;

  // Een nieuwe lijn begint waar de vinger het scherm raakt.
  void startLine(Offset point) {
    if (isLocked) {
      return;
    }
    setState(() {
      List<Offset> newLine = [point];
      strokes.add(newLine);
    });
    controller.clearMessage();
  }

  // De vinger beweegt: voeg het punt toe aan de laatste lijn.
  void addPoint(Offset point) {
    if (isLocked || strokes.isEmpty) {
      return;
    }
    setState(() {
      strokes.last.add(point);
    });
  }

  // Alles wissen en opnieuw beginnen (US6).
  void erase() {
    setState(() {
      strokes = [];
    });
    controller.clearMessage();
  }

  // Controleren of de letter juist is (US7).
  Future<void> checkLetter() async {
    Size? padSize = padKey.currentContext?.size;
    if (padSize == null) {
      return;
    }
    String checkedLetter = widget.letter;
    AnswerResult result = await controller.check(padSize, strokes);
    if (!mounted || checkedLetter != widget.letter) {
      return;
    }
    reactToAnswer(context, ref, result);
  }

  // Naar de volgende letter of klank uit de lijst.
  void nextLetter() {
    if (widget.onNext != null) {
      widget.onNext!();
      return;
    }
    List<String> all = LettersData.all();
    int index = all.indexOf(widget.letter);
    if (index == -1 || index + 1 >= all.length) {
      context.pop();
      return;
    }
    context.pushReplacement(AppRoutes.letter(all[index + 1]));
  }

  String getTitle() {
    if (LettersData.isSound(widget.letter)) {
      return Texts.soundTitle(widget.letter);
    }
    return Texts.letterTitle(widget.letter);
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch alleen hier in build(): verandert de state, dan tekent
    // Flutter dit scherm opnieuw, met de nieuwe state voor de stukjes.
    String name = ref.watch(progressProvider).name;
    LetterPracticeState practice = ref.watch(provider);
    clearLinesAfterRotation(MediaQuery.of(context).orientation);

    bool isPanel = widget.isPanel;
    Widget header = ScreenHeader(title: getTitle(), game: Game.letters);
    if (isPanel) {
      header = Text(getTitle(), style: AppText.title(30));
    }
    Widget speakRow = _SpeakRow(
      letter: widget.letter,
      isSmall: isPanel,
      onSpeak: speakLetter,
    );
    Widget pad = WritingPad(
      key: padKey,
      letter: widget.letter,
      strokes: strokes,
      onStart: startLine,
      onMove: addPoint,
    );
    Widget bottom = _Bottom(
      practice: practice,
      name: name,
      isPanel: isPanel,
      onCheck: checkLetter,
      onErase: erase,
      onNext: nextLetter,
    );

    Widget content;
    if (isLandscape(context)) {
      // Links de knoppen, rechts het schrijfvlak (US14).
      Widget row = Row(
        children: [
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isPanel) ...[header, const SizedBox(height: 16)],
                  speakRow,
                  const SizedBox(height: 20),
                  bottom,
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(flex: 3, child: pad),
        ],
      );
      // Als eigen scherm staat de titel bovenaan over de hele breedte,
      // want naast het grote hamstertje is de linkerkolom te smal.
      content = isPanel ? row : HeaderAbove(header: header, child: row);
    } else {
      // Portrait: alles onder elkaar.
      content = Column(
        children: [
          header,
          const SizedBox(height: 16),
          speakRow,
          const SizedBox(height: 16),
          Expanded(child: pad),
          const SizedBox(height: 16),
          bottom,
        ],
      );
    }

    if (isPanel) {
      return content;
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

// De luidspreker met "Luister en schrijf" en een voorbeeldwoord.
class _SpeakRow extends StatelessWidget {
  final String letter;
  final bool isSmall; // in het smalle paneel: kleinere tekst
  final VoidCallback onSpeak;

  const _SpeakRow({
    required this.letter,
    required this.isSmall,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SpeakButton(onTap: onSpeak),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Texts.listenAndWrite,
                style: AppText.normalColor(isSmall ? 14 : 18, AppColors.dark),
              ),
              Text(
                Texts.asIn(LettersData.exampleFor(letter)),
                style: AppText.titleColor(
                  isSmall ? 16 : 20,
                  AppColors.orangeText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Onderaan: wissen en klaar, of de groene melding als het juist is.
class _Bottom extends StatelessWidget {
  final LetterPracticeState practice;
  final String name;
  final bool isPanel;
  final VoidCallback onCheck;
  final VoidCallback onErase;
  final VoidCallback onNext;

  const _Bottom({
    required this.practice,
    required this.name,
    required this.isPanel,
    required this.onCheck,
    required this.onErase,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    if (practice.isCorrect) {
      return Column(
        children: [
          MessageCard(text: Texts.wellDone(name), isGood: true),
          const SizedBox(height: 14),
          BigButton(
            label: Texts.nextLetter,
            color: AppColors.green,
            onTap: onNext,
          ),
        ],
      );
    }

    Widget check = BigButton(
      label: Texts.check,
      color: AppColors.orange,
      onTap: onCheck,
    );
    Widget erase = BigButton(
      label: Texts.erase,
      color: AppColors.grey,
      onTap: onErase,
    );
    return Column(
      children: [
        if (practice.message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              practice.message,
              textAlign: TextAlign.center,
              style: AppText.titleColor(20, AppColors.orangeText),
            ),
          ),
        // In het smalle paneel staan de knoppen onder elkaar.
        if (isPanel) ...[check, const SizedBox(height: 14), erase],
        if (!isPanel)
          Row(
            children: [
              Expanded(child: erase),
              const SizedBox(width: 14),
              Expanded(child: check),
            ],
          ),
      ],
    );
  }
}
