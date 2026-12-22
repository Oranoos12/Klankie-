import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/theme/style.dart';

// Controleert of het kind de letter ongeveer juist geschreven heeft.
// en zonder internet, zo werkt het:
//   1. We leggen een raster van 20 x 20 vakjes over het schrijfvlak.
//   2. We zoeken welke vakjes bij de letter horen.
//   3. We zoeken welke vakjes het kind met zijn vinger raakte.
//   4. Dekking: hoeveel letter-vakjes heeft het kind geraakt?
//      Buiten: hoeveel getekende vakjes liggen ver van de letter?
//   5. Juist als de dekking groot genoeg is en er weinig buiten ligt.
class LetterChecker {
  static const int gridSize = 20;
  static const double minCoverage = 0.6; // minstens 60% van de letter
  static const double maxOutside = 0.3; // hoogstens 30% buiten de letter

  // ---------- De letter tekenen ----------

  // Maakt de tekst klaar in het schoolschrift, zo groot als past.
  static TextPainter makeTextPainter(String letter, Size size, Color color) {
    double fontSize = size.height * 0.55;
    TextPainter painter = TextPainter(
      text: TextSpan(text: letter, style: AppText.school(fontSize, color)),
      textDirection: TextDirection.ltr,
    );
    painter.layout();

    // Te breed (bv. "sch")? Dan maken we de letter kleiner.
    double maxWidth = size.width * 0.85;
    if (painter.width > maxWidth) {
      fontSize = fontSize * maxWidth / painter.width;
      painter = TextPainter(
        text: TextSpan(text: letter, style: AppText.school(fontSize, color)),
        textDirection: TextDirection.ltr,
      );
      painter.layout();
    }
    return painter;
  }

  // Tekent de letter in het midden van het vlak.
  // Het schrijfvlak en de controle gebruiken allebei deze functie,
  // zo liggen de letters precies op dezelfde plek.
  static void paintLetter(
    Canvas canvas,
    Size size,
    String letter,
    Color color,
  ) {
    TextPainter painter = makeTextPainter(letter, size, color);
    double x = (size.width - painter.width) / 2;
    double y = (size.height - painter.height) / 2;
    painter.paint(canvas, Offset(x, y));
  }

  // ---------- Het raster ----------

  static List<List<bool>> makeEmptyGrid() {
    List<List<bool>> grid = [];
    for (int row = 0; row < gridSize; row++) {
      List<bool> cells = [];
      for (int col = 0; col < gridSize; col++) {
        cells.add(false);
      }
      grid.add(cells);
    }
    return grid;
  }

  // Stap 2: welke vakjes horen bij de letter?
  // We tekenen de letter op een onzichtbaar plaatje en kijken per vakje
  // of er een gekleurde pixel in ligt.
  static Future<List<List<bool>>> makeLetterGrid(
    String letter,
    Size size,
  ) async {
    int width = size.width.round();
    int height = size.height.round();

    ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas canvas = Canvas(recorder);
    paintLetter(canvas, size, letter, Colors.black);
    ui.Picture picture = recorder.endRecording();
    ui.Image image = await picture.toImage(width, height);
    ByteData? pixels = await image.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    image.dispose();
    picture.dispose();

    List<List<bool>> grid = makeEmptyGrid();
    if (pixels == null) {
      return grid;
    }

    double cellWidth = width / gridSize;
    double cellHeight = height / gridSize;
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        // We kijken naar 4 x 4 punten in elk vakje.
        for (int i = 0; i < 4; i++) {
          for (int j = 0; j < 4; j++) {
            int x = ((col + (i + 0.5) / 4) * cellWidth).floor();
            int y = ((row + (j + 0.5) / 4) * cellHeight).floor();
            // Elke pixel heeft 4 bytes: rood, groen, blauw, alpha.
            int alpha = pixels.getUint8((y * width + x) * 4 + 3);
            if (alpha > 0) {
              grid[row][col] = true;
            }
          }
        }
      }
    }
    return grid;
  }

  // Stap 3: welke vakjes raakte het kind?
  static List<List<bool>> makeDrawingGrid(
    List<List<Offset>> strokes,
    Size size,
  ) {
    List<List<bool>> grid = makeEmptyGrid();
    for (final List<Offset> stroke in strokes) {
      for (int i = 0; i < stroke.length; i++) {
        markPoint(grid, stroke[i], size);
        // Ook punten tussen twee punten, voor als de vinger snel gaat.
        if (i > 0) {
          for (int step = 1; step < 4; step++) {
            Offset? between = Offset.lerp(stroke[i - 1], stroke[i], step / 4);
            if (between != null) {
              markPoint(grid, between, size);
            }
          }
        }
      }
    }
    return grid;
  }

  static void markPoint(List<List<bool>> grid, Offset point, Size size) {
    int col = (point.dx / size.width * gridSize).floor();
    int row = (point.dy / size.height * gridSize).floor();
    if (col < 0 || col >= gridSize || row < 0 || row >= gridSize) {
      return;
    }
    grid[row][col] = true;
  }

  // Is dit vakje of een buurvakje gevuld? Zo mag het kind een beetje naast
  // de lijn schrijven.
  static bool isNear(List<List<bool>> grid, int row, int col) {
    for (int r = row - 1; r <= row + 1; r++) {
      for (int c = col - 1; c <= col + 1; c++) {
        if (r >= 0 && r < gridSize && c >= 0 && c < gridSize) {
          if (grid[r][c]) {
            return true;
          }
        }
      }
    }
    return false;
  }

  // ---------- Vergelijken ----------

  // Stap 4 en 5: vergelijk het raster van de letter met dat van het kind.
  static bool compare(
    List<List<bool>> letterGrid,
    List<List<bool>> drawingGrid,
  ) {
    int letterCells = 0;
    int letterCellsHit = 0;
    int drawnCells = 0;
    int drawnOutside = 0;

    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        if (letterGrid[row][col]) {
          letterCells++;
          if (isNear(drawingGrid, row, col)) {
            letterCellsHit++;
          }
        }
        if (drawingGrid[row][col]) {
          drawnCells++;
          if (isNear(letterGrid, row, col) == false) {
            drawnOutside++;
          }
        }
      }
    }

    // Niets getekend? Dan is het zeker niet juist.
    if (letterCells == 0 || drawnCells == 0) {
      return false;
    }

    double coverage = letterCellsHit / letterCells;
    double outside = drawnOutside / drawnCells;
    return coverage >= minCoverage && outside <= maxOutside;
  }

  // Alles samen: is de letter juist geschreven?
  static Future<bool> check(
    String letter,
    Size size,
    List<List<Offset>> strokes,
  ) async {
    List<List<bool>> letterGrid = await makeLetterGrid(letter, size);
    List<List<bool>> drawingGrid = makeDrawingGrid(strokes, size);
    return compare(letterGrid, drawingGrid);
  }
}
