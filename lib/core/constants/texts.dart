// Alle teksten van de app op één plek (vereiste 6: resources).
// Zo staan er geen teksten verspreid in de schermen.
class Texts {
  static const String appTitle = 'Klankie';

  // Namen voor de schermlezer (knoppen met alleen een icoon).
  static const String back = 'Terug';
  static const String listen = 'Luister';

  // Welkomstscherm
  static const String welcomeHello = 'Hallo!';
  static const String welcomeQuestion = 'Hoe heet jij?';
  static const String welcomeHint = 'Typ je naam';
  static const String welcomeStart = 'Start!';

  // Startscherm
  static const String ready = 'Klaar om te spelen?';
  static const String letters = 'Letters';
  static const String meerOfMinder = 'Meer of minder';
  static const String waarIsDat = 'Waar is dat?';
  static const String woorden = 'Woorden schrijven';
  static const String myStars = 'Mijn sterren';
  static const String reading = 'Lezen';
  static const String readAndTap =
      'Lees het woord en tik op het juiste plaatje.';

  static String hello(String name) {
    return 'Hallo $name!';
  }

  static String youHaveStars(int stars) {
    return 'Je hebt al $stars sterren!';
  }

  // Letters
  static const String lettersTitle = 'Letters en klanken';
  static const String chooseLetter = 'Tik op een letter om te oefenen.';
  static const String listenAndWrite = 'Luister en schrijf de letter na.';
  static const String erase = 'Wissen';
  static const String check = 'Klaar';
  static const String nextLetter = 'Volgende';
  static const String writeFirst = 'Schrijf eerst met je vinger.';
  static const String tryAgain = 'Bijna! Probeer nog eens.';

  // Naam van een plaatje-knop voor de schermlezer: "Plaatje A".
  static String picture(String label) {
    return 'Plaatje $label';
  }

  static String asIn(String word) {
    return 'zoals in: $word';
  }

  static const String noDutchVoice =
      'Er is geen Nederlandse stem op dit toestel. Installeer ze via '
      'Instellingen > Systeem > Talen > Tekst-naar-spraak.';

  static String letterTitle(String letter) {
    return 'De letter $letter';
  }

  static String soundTitle(String sound) {
    return 'De klank $sound';
  }

  static String wellDone(String name) {
    return 'Goed zo, $name! Je bent een ster!';
  }

  // Meer of minder
  static const String pickNumber = 'Kies het juiste cijfer hierboven.';

  static String moreQuestion(int number) {
    return 'Wat is 1 meer dan $number?';
  }

  static String lessQuestion(int number) {
    return 'Wat is 1 minder dan $number?';
  }

  static String apples(int count) {
    if (count == 1) {
      return '1 appel';
    }
    return '$count appels';
  }

  // Waar is dat?
  static const String tapBestPicture = 'Tik op het beste plaatje!';
  static const String withCat = 'De kat';
  static const String withDog = 'De hond';

  static String pickFromPictures(int count) {
    return 'Kies uit $count plaatjes';
  }

  static const String loading = 'Vragen laden...';
  static const String offline =
      'Laden van internet lukte niet: we gebruiken de vragen op het toestel.';
  static const String loadError = 'Er ging iets mis bij het laden.';
  static const String retry = 'Opnieuw proberen';

  // Woorden schrijven
  static const String chooseKern = 'Kies een kern:';
  static const String listenWord = 'Luister en leg het woord!';

  static String wordCount(int count) {
    return '$count woorden';
  }

  static const String pickLetters = 'Kies de juiste letters:';
  static const String allFilled = 'Alles ingevuld!';
  static const String next = 'Volgende';

  static String superDone(String name) {
    return 'Super gedaan, $name!';
  }

  // Goed of fout
  static const String correct = 'Goed zo! Super gedaan!';
  static const String wrong = 'Oei, bijna! Probeer nog eens.';

  // Beloning
  static const String again = 'Nog eens';
  static const String toHome = 'Naar het begin';

  static String rewardTitle(String name) {
    return 'Goed gedaan, $name!';
  }

  static String rewardText(int correct, int total) {
    return 'Je had $correct van de $total juist!';
  }

  static String earnedStars(int stars) {
    if (stars == 1) {
      return '+1 ster verdiend!';
    }
    return '+$stars sterren verdiend!';
  }

  // Mijn sterren
  static String totalStars(int stars) {
    return 'Totaal: $stars sterren!';
  }

  // Alles wissen (voor de ouders)
  static const String clearAll = 'Alles wissen';
  static const String clearAllTitle = 'Alles wissen?';
  static const String clearAllText =
      'De naam, alle sterren en de geleerde letters worden van dit toestel '
      'gewist. Dit kan niet ongedaan gemaakt worden.';
  static const String cancel = 'Annuleren';
  static const String confirmClear = 'Wissen';
}
