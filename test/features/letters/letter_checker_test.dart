// Tests voor de controle van een getekende letter.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/features/letters/domain/letter_checker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('US7 lettercontrole', () {
    const Size size = Size(300, 300);

    test('niets getekend is fout', () async {
      bool result = await LetterChecker.check('o', size, []);
      expect(result, false);
    });

    test('de letter nagetekend is juist', () async {
      // We maken een "tekening" met een punt in elk vakje van de letter.
      List<List<bool>> letterGrid = await LetterChecker.makeLetterGrid(
        'o',
        size,
      );
      double cell = size.width / LetterChecker.gridSize;
      List<List<Offset>> strokes = [];
      for (int row = 0; row < LetterChecker.gridSize; row++) {
        for (int col = 0; col < LetterChecker.gridSize; col++) {
          if (letterGrid[row][col]) {
            strokes.add([Offset((col + 0.5) * cell, (row + 0.5) * cell)]);
          }
        }
      }
      expect(strokes.isNotEmpty, true);
      bool result = await LetterChecker.check('o', size, strokes);
      expect(result, true);
    });

    test('over het hele vlak krabbelen is fout', () async {
      double cell = size.width / LetterChecker.gridSize;
      List<List<Offset>> strokes = [];
      for (int row = 0; row < LetterChecker.gridSize; row++) {
        List<Offset> line = [];
        for (int col = 0; col < LetterChecker.gridSize; col++) {
          line.add(Offset((col + 0.5) * cell, (row + 0.5) * cell));
        }
        strokes.add(line);
      }
      bool result = await LetterChecker.check('o', size, strokes);
      expect(result, false);
    });

    test('alleen een klein stukje is fout', () async {
      List<List<bool>> letterGrid = await LetterChecker.makeLetterGrid(
        'o',
        size,
      );
      double cell = size.width / LetterChecker.gridSize;
      List<List<Offset>> strokes = [];
      // Alleen het eerste vakje van de letter.
      for (
        int row = 0;
        row < LetterChecker.gridSize && strokes.isEmpty;
        row++
      ) {
        for (
          int col = 0;
          col < LetterChecker.gridSize && strokes.isEmpty;
          col++
        ) {
          if (letterGrid[row][col]) {
            strokes.add([Offset((col + 0.5) * cell, (row + 0.5) * cell)]);
          }
        }
      }
      bool result = await LetterChecker.check('o', size, strokes);
      expect(result, false);
    });
  });
}
