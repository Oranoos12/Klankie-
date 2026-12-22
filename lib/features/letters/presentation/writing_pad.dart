import 'package:material_ui/material_ui.dart';

import 'package:klankie/features/letters/domain/letter_checker.dart';
import 'package:klankie/core/theme/style.dart';

// Het schrijfvlak: de letter staat licht in het midden en het kind
// schrijft er met de vinger over (US4 en US5).
// De lijnen zelf worden bewaard in het oefenscherm (strokes).
class WritingPad extends StatelessWidget {
  final String letter;
  final List<List<Offset>> strokes;
  final void Function(Offset point) onStart;
  final void Function(Offset point) onMove;

  const WritingPad({
    super.key,
    required this.letter,
    required this.strokes,
    required this.onStart,
    required this.onMove,
  });

  // De vinger raakt het scherm: een nieuwe lijn begint.
  void handleStart(DragStartDetails details) {
    onStart(details.localPosition);
  }

  // De vinger beweegt: een punt bij de lijn.
  void handleMove(DragUpdateDetails details) {
    onMove(details.localPosition);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.orange, width: 3),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: GestureDetector(
          onPanStart: handleStart,
          onPanUpdate: handleMove,
          child: CustomPaint(
            painter: PadPainter(letter: letter, strokes: strokes),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

// Tekent de lichte letter en daarover de lijnen van het kind.
class PadPainter extends CustomPainter {
  final String letter;
  final List<List<Offset>> strokes;

  PadPainter({required this.letter, required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. De letter als voorbeeld, in licht oranje.
    LetterChecker.paintLetter(canvas, size, letter, const Color(0xFFFFCDB0));

    // 2. De lijnen van het kind.
    Paint pen = Paint();
    pen.color = AppColors.dark;
    pen.strokeWidth = 14;
    pen.strokeCap = StrokeCap.round;
    pen.strokeJoin = StrokeJoin.round;
    pen.style = PaintingStyle.stroke;

    for (final List<Offset> stroke in strokes) {
      if (stroke.length == 1) {
        // Eén tik: een bolletje.
        Paint dot = Paint();
        dot.color = AppColors.dark;
        canvas.drawCircle(stroke[0], 7, dot);
      }
      for (int i = 1; i < stroke.length; i++) {
        canvas.drawLine(stroke[i - 1], stroke[i], pen);
      }
    }
  }

  @override
  bool shouldRepaint(PadPainter oldDelegate) {
    // Altijd opnieuw tekenen: de lijnen veranderen terwijl het kind schrijft.
    return true;
  }
}
