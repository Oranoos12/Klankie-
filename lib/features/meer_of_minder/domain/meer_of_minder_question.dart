import 'dart:math';

// Eén vraag van "Meer of minder": "Wat is 1 meer (of minder) dan 3?".
class MeerOfMinderQuestion {
  final int number; // het aantal appels
  final bool isMore; // true = "1 meer", false = "1 minder"
  final List<int> options; // de 3 cijfers om uit te kiezen

  MeerOfMinderQuestion({
    required this.number,
    required this.isMore,
    required this.options,
  });

  int answer() {
    if (isMore) {
      return number + 1;
    }
    return number - 1;
  }

  bool isCorrect(int choice) {
    return choice == answer();
  }

  // Maakt een willekeurige vraag met getallen tot 9.
  static MeerOfMinderQuestion random() {
    Random random = Random();
    bool isMore = random.nextBool();

    // Bij "minder" beginnen we bij 2, zodat het antwoord nooit 0 is.
    int number = 1 + random.nextInt(9); // 1 tot 9
    if (isMore == false && number < 2) {
      number = 2;
    }

    int answer = number - 1;
    if (isMore) {
      answer = number + 1;
    }

    // Twee foute keuzes dicht bij het juiste antwoord.
    List<int> options = [answer, answer + 1];
    if (answer - 1 >= 1) {
      options.add(answer - 1);
    } else {
      options.add(answer + 2);
    }
    options.shuffle();

    return MeerOfMinderQuestion(
      number: number,
      isMore: isMore,
      options: options,
    );
  }
}
