import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/letters/data/letters_data.dart';
import 'package:klankie/features/letters/presentation/letter_practice_screen.dart';
import 'package:klankie/features/letters/presentation/widgets/letter_tile.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Overzicht van alle letters en klanken (US3).
// Dit is de "master" van master-detail: tik op een letter om te oefenen.
// Portrait: tik opent het oefenscherm als nieuw scherm.
// Landscape: lijst links en oefenscherm ("detail") rechts, naast elkaar.
class LettersScreen extends ConsumerStatefulWidget {
  const LettersScreen({super.key});

  @override
  ConsumerState<LettersScreen> createState() {
    return _LettersScreenState();
  }
}

class _LettersScreenState extends ConsumerState<LettersScreen> {
  final List<String> allLetters = LettersData.all();

  // De letter die rechts in het paneel staat (alleen in landscape).
  // Dit is UI-state van dit scherm alleen, daarom gewoon setState.
  String? selectedLetter;

  // Landscape: toon de letter rechts in het paneel.
  // Portrait: open het oefenscherm als nieuw scherm.
  void openLetter(String letter) {
    if (isLandscape(context)) {
      setState(() {
        selectedLetter = letter;
      });
      return;
    }
    context.push(AppRoutes.letter(letter));
  }

  // De knop "Volgende" in het paneel kiest de volgende letter uit de lijst.
  void openNextLetter() {
    int index = allLetters.indexOf(selectedLetter!);
    setState(() {
      if (index + 1 >= allLetters.length) {
        selectedLetter = null;
      } else {
        selectedLetter = allLetters[index + 1];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch: komt er een vinkje bij, dan tekent het rooster vanzelf
    // opnieuw. Geen loadDoneLetters() meer nodig.
    List<String> doneLetters = ref.watch(progressProvider).doneLetters;
    bool isWide = isLandscape(context);
    const ScreenHeader header = ScreenHeader(
      title: Texts.lettersTitle,
      game: Game.letters,
    );
    Widget grid = _LetterGrid(
      letters: allLetters,
      doneLetters: doneLetters,
      selectedLetter: isWide ? selectedLetter : null,
      columns: isWide ? 4 : 5,
      onTap: openLetter,
    );

    Widget content = Column(
      children: [
        header,
        const SizedBox(height: 20),
        Expanded(child: grid),
      ],
    );
    if (isWide) {
      // Links de lijst (master), rechts het oefenscherm (detail).
      content = Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              children: [
                header,
                const SizedBox(height: 12),
                Expanded(child: grid),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _Detail(letter: selectedLetter, onNext: openNextLetter),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: content,
        ),
      ),
    );
  }
}

// Het rooster met tegels. GridView.builder bouwt alleen de tegels die op
// het scherm staan (zoals een RecyclerView).
class _LetterGrid extends StatelessWidget {
  final List<String> letters;
  final List<String> doneLetters;
  final String? selectedLetter;
  final int columns;
  final void Function(String letter) onTap;

  const _LetterGrid({
    required this.letters,
    required this.doneLetters,
    required this.selectedLetter,
    required this.columns,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.only(top: 10, bottom: 24),
      itemCount: letters.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 18,
        crossAxisSpacing: 14,
      ),
      itemBuilder: (context, index) {
        String letter = letters[index];
        return LetterTile(
          letter: letter,
          isDone: doneLetters.contains(letter),
          isSelected: letter == selectedLetter,
          onTap: () => onTap(letter),
        );
      },
    );
  }
}

// Het paneel rechts. Nog geen letter gekozen? Dan een korte uitleg.
class _Detail extends StatelessWidget {
  final String? letter;
  final VoidCallback onNext;

  const _Detail({required this.letter, required this.onNext});

  @override
  Widget build(BuildContext context) {
    if (letter == null) {
      return Center(
        child: Text(
          Texts.chooseLetter,
          textAlign: TextAlign.center,
          style: AppText.normal(20),
        ),
      );
    }
    return LetterPracticeScreen(letter: letter!, isPanel: true, onNext: onNext);
  }
}
