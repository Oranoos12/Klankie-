// Toegankelijkheid: kunnen kinderen (en schermlezers zoals TalkBack)
// alle knoppen vinden en raken? Flutter heeft daar vaste richtlijnen voor.
import 'package:flutter_test/flutter_test.dart';

import 'package:klankie/features/letters/presentation/letter_practice_screen.dart';
import 'package:klankie/features/letters/presentation/letters_screen.dart';
import 'package:klankie/features/meer_of_minder/presentation/meer_of_minder_screen.dart';
import 'package:klankie/features/progress/presentation/stars_screen.dart';
import 'package:klankie/features/progress/presentation/reward_screen.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/features/waar_is_dat/presentation/waar_is_dat_game_screen.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/features/words/presentation/reading_game_screen.dart';
import 'package:klankie/features/welcome/presentation/welcome_screen.dart';

import '../helpers/test_app.dart';

void main() {
  late TestDeps deps;

  setUp(() {
    deps = TestDeps();
  });

  // Elke regel: tikdoelen groot genoeg (48x48), elk tikdoel heeft een
  // naam voor de schermlezer, en tekst heeft genoeg contrast.
  Future<void> expectAccessible(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  testWidgets('startscherm', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('letteroverzicht', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(await deps.wrap(const LettersScreen()));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('letter oefenen', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'm')),
    );
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('meer of minder', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(await deps.wrap(const MeerOfMinderScreen()));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('mijn sterren', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(await deps.wrap(const StarsScreen()));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('welkom', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(await deps.wrap(const WelcomeScreen()));
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('beloning', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      await deps.wrap(const RewardScreen(correct: 4, total: 5, againPath: '/')),
    );
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('waar is dat: plaatjes hebben een naam', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      await deps.wrap(
        const WaarIsDatGameScreen(
          title: 'Met de kat',
          animal: 'kat',
          questions: [
            WaarIsDatQuestion(
              question: 'Waar is de kat op de tafel?',
              folder: 'waar',
              rightImage: 'op.webp',
              wrongImages: ['onder.webp'],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    // De letter, niet het antwoord: de schermlezer verklapt niets.
    expect(find.bySemanticsLabel('Plaatje A'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('lezen: plaatjes hebben een naam', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    WordsData data = const WordsData(
      kernen: [
        WordKern(name: 'Test', letters: 'm aa n', words: ['maan', 'zon']),
      ],
      wordsWithPicture: [],
      emoji: {'maan': '🌙', 'zon': '☀️'},
    );
    await tester.pumpWidget(
      await deps.wrap(ReadingGameScreen(data: data, kernIndex: 0)),
    );
    await tester.pumpAndSettle();
    await expectAccessible(tester);
    expect(find.bySemanticsLabel('Plaatje 1'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('de terugknop heeft een naam', (tester) async {
    SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(await deps.wrap(const StarsScreen()));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Terug'), findsOneWidget);
    semantics.dispose();
  });
}
