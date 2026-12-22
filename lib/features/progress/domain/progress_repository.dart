import 'package:klankie/features/progress/domain/game.dart';

// Wat de app moet kunnen bewaren: de naam, de sterren en de geleerde letters.
// Dit is alleen de afspraak (interface). HOE het bewaard wordt, staat in
// data/shared_prefs_progress_repository.dart. Zo kan een test een nep-versie
// gebruiken, en kan de opslag later veranderen zonder de schermen te raken.
abstract interface class ProgressRepository {
  // Lezen gaat meteen (de gegevens zitten al in het geheugen).
  String readName();
  int readStars(Game game);
  int readTotalStars();
  List<String> readDoneLetters();

  // Schrijven naar het toestel duurt even, dus asynchroon.
  Future<void> saveName(String name);
  Future<void> addStars(Game game, int extraStars);
  Future<void> addDoneLetter(String letter);

  // Alles wissen (recht op verwijdering).
  Future<void> clearAll();
}
