// Tests voor de woorden van het eerste leerjaar.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/features/words/domain/words_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Woorden van het eerste leerjaar', () {
    test('een woord wordt in klanken gehakt zoals op school', () {
      expect(splitInKlanken('maan'), ['m', 'aa', 'n']);
      expect(splitInKlanken('schoen'), ['sch', 'oe', 'n']);
      expect(splitInKlanken('ik'), ['i', 'k']);
      expect(splitInKlanken('koning'), ['k', 'o', 'n', 'i', 'ng']);
    });

    test('elke kern gebruikt alleen letters die het kind al kent', () {
      String text = File('assets/data/woorden.json').readAsStringSync();
      WordsData data = WordsData.fromJsonText(text);
      expect(data.kernen.length, 8);

      List<String> known = [];
      int total = 0;
      for (final WordKern kern in data.kernen) {
        known.addAll(kern.letters.split(' '));
        for (final String word in kern.words) {
          total++;
          for (final String part in splitInKlanken(word)) {
            expect(known.contains(part), true, reason: '$word in ${kern.name}');
          }
        }
      }
      expect(total, greaterThan(150));
    });

    test('elk woord heeft een plaatje of een emoji', () {
      String text = File('assets/data/woorden.json').readAsStringSync();
      WordsData data = WordsData.fromJsonText(text);
      for (final WordKern kern in data.kernen) {
        for (final String word in kern.words) {
          bool hasSomething =
              data.hasPicture(word) || data.emojiFor(word).isNotEmpty;
          expect(hasSomething, true, reason: word);
        }
      }
    });

    test('de woorden van de juf staan erin', () {
      String text = File('assets/data/woorden.json').readAsStringSync();
      WordsData data = WordsData.fromJsonText(text);
      List<String> all = [];
      for (final WordKern kern in data.kernen) {
        all.addAll(kern.words);
      }
      for (final String word in [
        'kim',
        'sip',
        'vaar',
        'ver',
        'sim',
        'ik',
        'sis',
        'men',
        'maan',
        'naam',
      ]) {
        expect(all.contains(word), true, reason: word);
      }
    });
  });
}
