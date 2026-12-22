// Tests voor het bewaren van naam, sterren en letters.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/features/progress/data/shared_prefs_progress_repository.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/domain/progress_repository.dart';

// De opslag van deze test.
Future<ProgressRepository> repo() async {
  return SharedPrefsProgressRepository(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('US11 en US13 sterren bewaren', () {
    test('een ster erbij verhoogt het aantal met 1', () async {
      expect((await repo()).readStars(Game.letters), 0);
      await (await repo()).addStars(Game.letters, 1);
      expect((await repo()).readStars(Game.letters), 1);
    });

    test('het totaal telt alle spelletjes samen', () async {
      await (await repo()).addStars(Game.letters, 2);
      await (await repo()).addStars(Game.woorden, 3);
      expect((await repo()).readTotalStars(), 5);
    });

    test('opgeslagen sterren worden terug gelezen', () async {
      SharedPreferences.setMockInitialValues({'stars_waar_is_dat': 7});
      expect((await repo()).readStars(Game.waarIsDat), 7);
    });

    test('een geleerde letter staat maar één keer in de lijst', () async {
      await (await repo()).addDoneLetter('a');
      await (await repo()).addDoneLetter('a');
      List<String> done = (await repo()).readDoneLetters();
      expect(done, ['a']);
    });

    test('alles wissen haalt naam, sterren en letters weg', () async {
      await (await repo()).saveName('Zoë');
      await (await repo()).addStars(Game.lezen, 4);
      await (await repo()).addDoneLetter('m');
      await (await repo()).clearAll();
      expect((await repo()).readName(), '');
      expect((await repo()).readTotalStars(), 0);
      expect((await repo()).readDoneLetters(), <String>[]);
    });

    test('een ongeldige opgeslagen naam telt als geen naam', () async {
      SharedPreferences.setMockInitialValues({'name': '<script>'});
      expect((await repo()).readName(), '');
    });
  });
}
