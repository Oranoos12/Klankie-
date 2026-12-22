// De spelletjes die sterren geven.
// Een enum in plaats van losse teksten: een tikfout ("leters") kan dan niet,
// want de compiler kent alleen deze vijf waarden.
enum Game {
  letters('letters'),
  meerOfMinder('meer_of_minder'),
  waarIsDat('waar_is_dat'),
  woorden('woorden'),
  lezen('lezen');

  // De naam in de opslag. Blijft dezelfde als vroeger, zodat de sterren
  // van een oudere versie van de app niet verloren gaan.
  final String storageKey;

  const Game(this.storageKey);
}
