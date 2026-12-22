// Widget-tests voor de schermen.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:klankie/features/home/presentation/home_screen.dart';
import 'package:klankie/features/letters/presentation/letter_practice_screen.dart';
import 'package:klankie/features/letters/presentation/letters_screen.dart';
import 'package:klankie/features/words/presentation/reading_game_screen.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/presentation/stars_screen.dart';
import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/features/waar_is_dat/presentation/waar_is_dat_screen.dart';
import 'package:klankie/features/waar_is_dat/presentation/waar_is_dat_game_screen.dart';
import 'package:klankie/features/waar_is_dat/presentation/widgets/game_choice_card.dart';
import 'package:klankie/features/waar_is_dat/presentation/widgets/picture_choice.dart';
import 'package:klankie/shared/widgets/widgets.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/features/words/presentation/widgets/word_picture.dart';
import 'package:klankie/features/letters/presentation/writing_pad.dart';

import '../helpers/test_app.dart';

// Een groot portrait-scherm, zodat alles past.
void usePortrait(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

void useLandscape(WidgetTester tester) {
  tester.view.physicalSize = const Size(2340, 1080);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

void main() {
  late TestDeps deps;

  setUp(() {
    deps = TestDeps();
  });

  testWidgets('US1 startscherm toont een knop per spelletje', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();

    expect(find.text('Hallo Eyad!'), findsOneWidget);
    expect(find.byType(MenuButton), findsNWidgets(6));
    expect(find.text(Texts.reading), findsOneWidget);
    expect(find.text(Texts.letters), findsOneWidget);
    expect(find.text(Texts.meerOfMinder), findsOneWidget);
    expect(find.text(Texts.waarIsDat), findsOneWidget);
    expect(find.text(Texts.woorden), findsOneWidget);
    expect(find.text(Texts.myStars), findsOneWidget);
  });

  testWidgets('US2 met de terugpijl naar het vorige scherm', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();

    await tester.tap(find.text(Texts.letters));
    await tester.pumpAndSettle();
    expect(find.byType(LettersScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(LettersScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('US13 naam typen en bewaren op het welkomstscherm', (
    tester,
  ) async {
    usePortrait(tester);
    await tester.pumpWidget(await deps.app(savedValues: {}));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Lien');
    await tester.tap(find.text(Texts.welcomeStart));
    await tester.pumpAndSettle();

    expect(deps.progress.readName(), 'Lien');
    expect(find.text('Hallo Lien!'), findsOneWidget);
  });

  testWidgets('US3 overzicht toont letters en klanken', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(await deps.wrap(const LettersScreen()));
    await tester.pumpAndSettle();

    expect(find.text('a'), findsOneWidget);
    expect(find.text('z'), findsOneWidget);

    // De klanken staan onderaan: scroll tot "nk".
    await tester.scrollUntilVisible(find.text('nk'), 300);
    expect(find.text('nk'), findsOneWidget);
  });

  testWidgets('US4 oefenscherm toont de gekozen letter', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'b')),
    );
    await tester.pumpAndSettle();

    expect(find.text('De letter b'), findsOneWidget);
    expect(find.byType(WritingPad), findsOneWidget);
  });

  testWidgets('US4 een klank heeft de titel "De klank"', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'ei')),
    );
    await tester.pumpAndSettle();

    expect(find.text('De klank ei'), findsOneWidget);
  });

  testWidgets('US5 en US6 schrijven met de vinger en wissen', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'o')),
    );
    await tester.pumpAndSettle();

    // Met de vinger over het schrijfvlak slepen.
    await tester.drag(find.byType(WritingPad), const Offset(80, 60));
    await tester.pump();
    WritingPad pad = tester.widget(find.byType(WritingPad));
    expect(pad.strokes.length, 1);
    expect(pad.strokes[0].length, greaterThan(1));

    // Wissen maakt het vlak leeg.
    await tester.tap(find.text(Texts.erase));
    await tester.pump();
    pad = tester.widget(find.byType(WritingPad));
    expect(pad.strokes.length, 0);
  });

  testWidgets('US7 klaar zonder schrijven geeft een melding', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'o')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(Texts.check));
    await tester.pump();
    expect(find.text(Texts.writeFirst), findsOneWidget);
  });

  testWidgets('US8 de luidspreker leest de letter voor', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'm')),
    );
    await tester.pumpAndSettle();
    expect(deps.letterSound.lastPath, 'audio/letters/m.wav');
    deps.letterSound.lastPath = '';

    await tester.tap(find.byType(SpeakButton));
    await tester.pump();
    expect(deps.letterSound.lastPath, 'audio/letters/m.wav');
    expect(deps.speaker.lastText, '');
  });

  testWidgets('US10 en US11 juist plaatje geeft een ster', (tester) async {
    usePortrait(tester);
    List<WaarIsDatQuestion> questions = [
      const WaarIsDatQuestion(
        question: 'Waar is de kat op de tafel?',
        folder: 'waar',
        rightImage: 'op.webp',
        wrongImages: ['onder.webp'],
      ),
    ];
    await tester.pumpWidget(
      await deps.wrap(
        Scaffold(
          body: WaarIsDatGame(
            title: Texts.withCat,
            animal: 'kat',
            questions: questions,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Waar is de kat op de tafel?'), findsOneWidget);

    // Zoek het juiste plaatje (links of rechts, dat is willekeurig).
    Finder right = find.byWidgetPredicate(isRightPicture);
    await tester.tap(right);
    await tester.pumpAndSettle();

    expect(find.text(Texts.correct), findsOneWidget);
    expect(deps.progress.readStars(Game.waarIsDat), 1);
  });

  testWidgets('Lezen: woord lezen en juist plaatje kiezen geeft een ster', (
    tester,
  ) async {
    usePortrait(tester);
    List<String> words = ['maan', 'zon', 'vis'];
    WordsData data = WordsData(
      kernen: [WordKern(name: 'Test', letters: 'm aa n', words: words)],
      wordsWithPicture: [],
      emoji: {'maan': '🌙', 'zon': '☀️', 'vis': '🐟'},
    );
    await tester.pumpWidget(
      await deps.wrap(ReadingGameScreen(data: data, kernIndex: 0)),
    );
    await tester.pumpAndSettle();

    // Het woord bovenaan is het enige woord dat als tekst op het scherm staat.
    String shown = '';
    for (final String word in words) {
      if (find.text(word).evaluate().isNotEmpty) {
        shown = word;
      }
    }
    expect(shown.isNotEmpty, true);
    expect(find.byType(WordPicture), findsNWidgets(3));

    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is WordPicture && widget.word == shown,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(Texts.correct), findsOneWidget);
    expect(deps.progress.readStars(Game.lezen), 1);
  });

  testWidgets('US12 sterren per spelletje', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(
        const StarsScreen(),
        savedValues: {
          'stars_letters': 8,
          'stars_meer_of_minder': 5,
          'stars_waar_is_dat': 3,
          'stars_woorden': 12,
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('8'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text(Texts.totalStars(28)), findsOneWidget);
  });

  testWidgets('US14 landscape: knoppen links, schrijfvlak rechts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2340, 1080);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'a')),
    );
    await tester.pumpAndSettle();

    Offset pad = tester.getTopLeft(find.byType(WritingPad));
    Offset speak = tester.getTopLeft(find.byType(SpeakButton));
    expect(pad.dx, greaterThan(speak.dx + 100));
  });

  testWidgets('US14 portrait: schrijfvlak onder de knoppen', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'a')),
    );
    await tester.pumpAndSettle();

    Offset pad = tester.getTopLeft(find.byType(WritingPad));
    Offset speak = tester.getBottomLeft(find.byType(SpeakButton));
    expect(pad.dy, greaterThan(speak.dy));
  });

  testWidgets('US15 melding als het internet niet lukt', (tester) async {
    usePortrait(tester);
    await tester.runAsync(() async {
      await tester.pumpWidget(await deps.wrap(const WaarIsDatScreen()));
      await Future<void>.delayed(const Duration(seconds: 1));
    });
    await tester.pumpAndSettle();

    expect(find.text(Texts.offline), findsOneWidget);
    expect(find.byType(GameChoiceCard), findsNWidgets(2));
  });

  testWidgets('master-detail landscape: lijst en oefenscherm naast elkaar', (
    tester,
  ) async {
    useLandscape(tester);
    await tester.pumpWidget(await deps.wrap(const LettersScreen()));
    await tester.pumpAndSettle();
    expect(find.text(Texts.chooseLetter), findsOneWidget);

    await tester.tap(find.text('c'));
    await tester.pumpAndSettle();
    expect(find.text('De letter c'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);

    Offset tile = tester.getTopLeft(find.text('a'));
    Offset pad = tester.getTopLeft(find.byType(WritingPad));
    expect(pad.dx, greaterThan(tile.dx + 200));

    await tester.tap(find.text('d'));
    await tester.pumpAndSettle();
    expect(find.text('De letter d'), findsOneWidget);
    expect(find.text('De letter c'), findsNothing);
  });

  testWidgets('master-detail portrait: letter opent een nieuw scherm', (
    tester,
  ) async {
    usePortrait(tester);
    await tester.pumpWidget(await deps.wrap(const LettersScreen()));
    await tester.pumpAndSettle();
    expect(find.text(Texts.chooseLetter), findsNothing);

    await tester.tap(find.text('b'));
    await tester.pumpAndSettle();
    expect(find.text('De letter b'), findsOneWidget);
    expect(find.byType(GridView), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('landscape startscherm: menu in twee kolommen', (tester) async {
    useLandscape(tester);
    await tester.pumpWidget(await deps.app());
    await tester.pumpAndSettle();

    Offset letters = tester.getTopLeft(
      find.widgetWithText(MenuButton, Texts.letters),
    );
    Offset meer = tester.getTopLeft(
      find.widgetWithText(MenuButton, Texts.meerOfMinder),
    );
    expect(meer.dy, letters.dy);
    expect(meer.dx, greaterThan(letters.dx));
  });

  testWidgets('draaien behoudt de vraag van het spelletje', (tester) async {
    usePortrait(tester);
    List<WaarIsDatQuestion> questions = [
      const WaarIsDatQuestion(
        question: 'Waar is de kat op de tafel?',
        folder: 'waar',
        rightImage: 'op.webp',
        wrongImages: ['onder.webp'],
      ),
    ];
    await tester.pumpWidget(
      await deps.wrap(
        WaarIsDatGameScreen(
          title: Texts.withCat,
          animal: 'kat',
          questions: questions,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate(isRightPicture));
    await tester.pumpAndSettle();
    expect(find.text(Texts.next), findsOneWidget);

    tester.view.physicalSize = const Size(2340, 1080);
    await tester.pumpAndSettle();
    expect(find.text('Waar is de kat op de tafel?'), findsOneWidget);
    expect(find.text(Texts.next), findsOneWidget);
  });

  testWidgets('draaien wist de lijnen op het schrijfvlak', (tester) async {
    usePortrait(tester);
    await tester.pumpWidget(
      await deps.wrap(const LetterPracticeScreen(letter: 'o')),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(WritingPad), const Offset(80, 60));
    await tester.pump();

    tester.view.physicalSize = const Size(2340, 1080);
    await tester.pumpAndSettle();
    WritingPad pad = tester.widget(find.byType(WritingPad));
    expect(pad.strokes.length, 0);
  });
}

// Is dit het plaatje met het juiste antwoord ("op.webp")?
bool isRightPicture(Widget widget) {
  if (widget is PictureChoice) {
    return widget.path == 'assets/images/waar/op.webp';
  }
  return false;
}
