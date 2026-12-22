// De score van één ronde van een spelletje (bv. 5 vragen).
// Gedeeld door Meer of minder, Waar is dat?, Lezen en Woorden schrijven.
//
// Immutable: elke methode geeft een NIEUWE QuizRound terug in plaats van
// de oude te veranderen. Zo weet Riverpod precies wanneer er iets veranderd
// is, en kan je elke stap apart testen.
class QuizRound {
  final int index; // welke vraag (0 = de eerste)
  final int total; // hoeveel vragen in deze ronde
  final int correctCount; // hoeveel meteen juist (= hoeveel sterren)
  final bool isSolved; // is de huidige vraag juist beantwoord?
  final bool madeMistake; // was er bij deze vraag al een fout?

  const QuizRound({
    required this.index,
    required this.total,
    required this.correctCount,
    required this.isSolved,
    required this.madeMistake,
  });

  const QuizRound.start(this.total)
    : index = 0,
      correctCount = 0,
      isSolved = false,
      madeMistake = false;

  bool get isLastQuestion => index + 1 >= total;

  // Een ster alleen als het meteen juist was.
  bool get earnsStar => madeMistake == false;

  QuizRound solved() {
    return QuizRound(
      index: index,
      total: total,
      correctCount: earnsStar ? correctCount + 1 : correctCount,
      isSolved: true,
      madeMistake: madeMistake,
    );
  }

  QuizRound mistake() {
    return QuizRound(
      index: index,
      total: total,
      correctCount: correctCount,
      isSolved: false,
      madeMistake: true,
    );
  }

  QuizRound nextQuestion() {
    return QuizRound(
      index: index + 1,
      total: total,
      correctCount: correctCount,
      isSolved: false,
      madeMistake: false,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is QuizRound &&
        other.index == index &&
        other.total == total &&
        other.correctCount == correctCount &&
        other.isSolved == isSolved &&
        other.madeMistake == madeMistake;
  }

  @override
  int get hashCode {
    return Object.hash(index, total, correctCount, isSolved, madeMistake);
  }
}

// Wat er gebeurde na een antwoord. Het scherm reageert daarop:
// een vliegende ster, een blij of een verdrietig hamstertje.
enum AnswerResult {
  ignored, // de vraag was al opgelost
  correctWithStar, // meteen juist: ster!
  correct, // juist, maar na een fout: geen ster
  wrong,
}

// Kiest willekeurig hoogstens [count] items uit een lijst.
List<T> pickRandom<T>(List<T> items, int count) {
  List<T> copy = List.of(items)..shuffle();
  if (copy.length < count) {
    return copy;
  }
  return copy.sublist(0, count);
}
