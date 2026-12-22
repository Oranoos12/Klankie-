import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/features/words/presentation/widgets/word_picture.dart';
import 'package:klankie/features/words/presentation/words_controller.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// De stukjes van "Woorden schrijven". Elk stukje kijkt zelf naar de
// controller (ref.watch). Zo tekent Flutter alleen het stukje opnieuw dat
// verandert, en hoeft het scherm niets door te geven behalve [args].

// Bovenaan: het plaatje en de luidspreker, of een feestje als het juist is.
class WordTop extends ConsumerWidget {
  final WordsGameArgs args;
  final double pictureSize;

  const WordTop({super.key, required this.args, required this.pictureSize});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WordsState game = ref.watch(wordsControllerProvider(args));
    WordsController controller = ref.read(
      wordsControllerProvider(args).notifier,
    );
    Widget picture = SizedBox(
      width: pictureSize,
      height: pictureSize,
      child: ChunkyBox(
        onTap: controller.speakWord,
        semanticLabel: Texts.listen,
        child: WordPicture(data: args.data, word: game.currentWord),
      ),
    );

    if (game.isCorrect) {
      String name = ref.watch(progressProvider).name;
      return Row(
        children: [
          picture,
          const SizedBox(width: 16),
          Expanded(child: _Celebration(name: name)),
        ],
      );
    }

    if (isLandscape(context)) {
      // Liggend is de kolom smal: de uitleg komt onder het plaatje.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              picture,
              const SizedBox(width: 16),
              SpeakButton(onTap: controller.speakWord),
            ],
          ),
          const SizedBox(height: 10),
          Text(Texts.listenWord, style: AppText.normal(18)),
        ],
      );
    }

    return Row(
      children: [
        picture,
        const SizedBox(width: 16),
        SpeakButton(onTap: controller.speakWord),
        const SizedBox(width: 12),
        Expanded(child: Text(Texts.listenWord, style: AppText.normal(18))),
      ],
    );
  }
}

class _Celebration extends StatelessWidget {
  final String name;

  const _Celebration({required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.celebration_rounded, color: AppColors.gold, size: 64),
        const SizedBox(height: 10),
        Text(
          Texts.superDone(name),
          textAlign: TextAlign.center,
          style: AppText.titleColor(20, AppColors.green),
        ),
      ],
    );
  }
}

// De vakjes waar het woord in komt: één vakje per klank.
// Tik op een gevuld vakje: de tegel gaat terug.
class WordSlots extends ConsumerWidget {
  final WordsGameArgs args;
  final double size;

  const WordSlots({super.key, required this.args, required this.size});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WordsState game = ref.watch(wordsControllerProvider(args));
    WordsController controller = ref.read(
      wordsControllerProvider(args).notifier,
    );
    List<Widget> boxes = [];
    for (int i = 0; i < game.parts.length; i++) {
      bool isFilled = i < game.slots.length;
      Color color = isFilled ? AppColors.orange : Colors.white;
      if (game.isCorrect) {
        color = AppColors.green;
      }
      boxes.add(
        _LetterBox(
          size: size,
          margin: 6,
          color: color,
          borderColor: isFilled ? AppColors.dark : AppColors.orange,
          text: isFilled ? game.tiles[game.slots[i]] : '',
          textStyle: AppText.titleColor(30, Colors.white),
          onTap: () => controller.tapSlot(i),
        ),
      );
    }
    return Wrap(alignment: WrapAlignment.center, children: boxes);
  }
}

// De tegels om uit te kiezen. Een gebruikte tegel wordt grijs.
class WordTiles extends ConsumerWidget {
  final WordsGameArgs args;
  final double size;

  const WordTiles({super.key, required this.args, required this.size});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WordsState game = ref.watch(wordsControllerProvider(args));
    WordsController controller = ref.read(
      wordsControllerProvider(args).notifier,
    );
    List<Widget> buttons = [];
    for (int i = 0; i < game.tiles.length; i++) {
      bool isUsed = game.isTileUsed(i) || game.isCorrect;
      buttons.add(
        _LetterBox(
          size: size,
          margin: 7,
          color: isUsed ? AppColors.disabled : Colors.white,
          text: game.tiles[i],
          textStyle: AppText.titleColor(
            28,
            isUsed ? AppColors.shadow : AppColors.dark,
          ),
          onTap: () => controller.tapTile(i),
        ),
      );
    }
    return Wrap(alignment: WrapAlignment.center, children: buttons);
  }
}

// Eén vierkant vakje met een letter (voor de vakjes én de tegels).
class _LetterBox extends StatelessWidget {
  final double size;
  final double margin;
  final Color color;
  final Color? borderColor;
  final String text;
  final TextStyle textStyle;
  final VoidCallback onTap;

  const _LetterBox({
    required this.size,
    required this.margin,
    required this.color,
    required this.text,
    required this.textStyle,
    required this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(margin),
      child: SizedBox(
        width: size,
        height: size,
        child: ChunkyBox(
          color: color,
          borderColor: borderColor ?? AppColors.dark,
          radius: 18,
          onTap: onTap,
          child: Center(
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(text, style: textStyle),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// De uitleg onder de vakjes: wat moet het kind doen, of "probeer opnieuw".
class WordInfo extends ConsumerWidget {
  final WordsGameArgs args;
  final double textSize;

  const WordInfo({super.key, required this.args, required this.textSize});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WordsState game = ref.watch(wordsControllerProvider(args));
    String text = Texts.pickLetters;
    if (game.isCorrect) {
      text = Texts.allFilled;
    } else if (game.message.isNotEmpty) {
      text = game.message;
    }
    return Text(text, style: AppText.normal(textSize));
  }
}

// De knop onderaan: "Klaar" (pas als alle vakjes vol zijn) of "Volgende".
class WordButton extends ConsumerWidget {
  final WordsGameArgs args;
  final VoidCallback onCheck;
  final VoidCallback onNext;

  const WordButton({
    super.key,
    required this.args,
    required this.onCheck,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    WordsState game = ref.watch(wordsControllerProvider(args));
    if (game.isCorrect) {
      return BigButton(
        label: Texts.next,
        color: AppColors.green,
        onTap: onNext,
      );
    }
    return BigButton(
      label: Texts.check,
      color: AppColors.orange,
      onTap: game.isFull ? onCheck : null,
    );
  }
}
