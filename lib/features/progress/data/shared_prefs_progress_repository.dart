import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/domain/progress_repository.dart';
import 'package:klankie/features/welcome/domain/name_validator.dart';
import 'package:klankie/shared/providers/core_providers.dart';

// Bewaart de naam, de sterren en de geleerde letters op het toestel
// met shared_preferences (vereiste 7: lokale opslag).
// De gegevens blijven na een herstart.
class SharedPrefsProgressRepository implements ProgressRepository {
  static const String nameKey = 'name';
  static const String doneLettersKey = 'done_letters';

  final SharedPreferences prefs;

  SharedPrefsProgressRepository(this.prefs);

  static String starsKey(Game game) {
    return 'stars_${game.storageKey}';
  }

  // ---------- Naam ----------

  @override
  String readName() {
    String? name = prefs.getString(nameKey);
    // Opgeslagen gegevens vertrouwen we ook niet blind: een ongeldige naam
    // (bv. van een oude versie) telt als "geen naam".
    if (name == null || NameValidator.isValid(name) == false) {
      return '';
    }
    return name;
  }

  @override
  Future<void> saveName(String name) async {
    await prefs.setString(nameKey, name);
  }

  // ---------- Sterren ----------

  @override
  int readStars(Game game) {
    int? stars = prefs.getInt(starsKey(game));
    if (stars == null || stars < 0) {
      return 0;
    }
    return stars;
  }

  @override
  int readTotalStars() {
    int total = 0;
    for (final Game game in Game.values) {
      total = total + readStars(game);
    }
    return total;
  }

  @override
  Future<void> addStars(Game game, int extraStars) async {
    await prefs.setInt(starsKey(game), readStars(game) + extraStars);
  }

  // ---------- Geleerde letters (groen vinkje in het overzicht) ----------

  @override
  List<String> readDoneLetters() {
    List<String>? done = prefs.getStringList(doneLettersKey);
    if (done == null) {
      return [];
    }
    return done;
  }

  @override
  Future<void> addDoneLetter(String letter) async {
    List<String> done = readDoneLetters();
    if (done.contains(letter)) {
      return;
    }
    await prefs.setStringList(doneLettersKey, [...done, letter]);
  }

  // ---------- Alles wissen ----------

  @override
  Future<void> clearAll() async {
    await prefs.remove(nameKey);
    await prefs.remove(doneLettersKey);
    for (final Game game in Game.values) {
      await prefs.remove(starsKey(game));
    }
  }
}

// De schermen vragen de repository op via deze provider.
// Ze weten niet dat het shared_preferences is: ze kennen alleen de interface.
final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return SharedPrefsProgressRepository(ref.watch(sharedPreferencesProvider));
});
