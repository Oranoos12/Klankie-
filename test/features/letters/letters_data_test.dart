// Tests voor de lijst met letters, klanken en geluiden.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/features/letters/data/letter_sound_player.dart';
import 'package:klankie/features/letters/data/letters_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('US3 letters en klanken', () {
    test('de lijst heeft a tot z en de klanken van school', () {
      List<String> all = LettersData.all();
      expect(all.first, 'a');
      expect(all.contains('z'), true);
      expect(all.contains('aa'), true);
      expect(all.contains('ei'), true);
      expect(all.contains('ou'), true);
      expect(all.contains('sch'), true);
      expect(all.length, 26 + LettersData.sounds.length);
    });
  });

  group('US8 voorlezen', () {
    test('de app leest een echt voorbeeldwoord voor', () {
      expect(LettersData.exampleFor('m'), 'maan');
      expect(LettersData.exampleFor('sch'), 'school');
    });

    test('elke letter en klank heeft een voorbeeldwoord', () {
      for (final String letter in LettersData.all()) {
        expect(
          LettersData.exampleWord.containsKey(letter),
          true,
          reason: letter,
        );
      }
    });
  });

  group('LetterSound', () {
    test('letters en klanken staan in hun eigen map', () {
      expect(letterSoundPath('m'), 'audio/letters/m.wav');
      expect(letterSoundPath('sch'), 'audio/klanken/sch.wav');
    });

    test('elke letter en klank heeft een geluidsbestand', () {
      for (final String letter in LettersData.all()) {
        File file = File('assets/${letterSoundPath(letter)}');
        expect(file.existsSync(), true, reason: file.path);
      }
    });
  });
}
