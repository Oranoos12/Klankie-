import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/theme/style.dart';
import 'package:klankie/shared/widgets/chunky_box.dart';

// Vierkante tegel met een letter (overzicht) of letter om te kiezen.
// Met een groen vinkje als de letter al geleerd is.
// Een gekozen tegel (isSelected) is licht oranje met een oranje rand.
class LetterTile extends StatelessWidget {
  final String letter;
  final bool isDone;
  final bool isSelected;
  final VoidCallback? onTap;

  const LetterTile({
    super.key,
    required this.letter,
    required this.isDone,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    Color color = Colors.white;
    Color borderColor = AppColors.dark;
    if (isSelected) {
      color = AppColors.orangeLight;
      borderColor = AppColors.orange;
    }

    List<Widget> layers = [];
    layers.add(
      Positioned.fill(
        child: ChunkyBox(
          radius: 20,
          color: color,
          borderColor: borderColor,
          onTap: onTap,
          child: Center(
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Text(letter, style: AppText.title(28)),
              ),
            ),
          ),
        ),
      ),
    );
    if (isDone) {
      layers.add(const Positioned(top: -8, right: -8, child: CheckBadge()));
    }
    return Stack(clipBehavior: Clip.none, children: layers);
  }
}

// Groen rondje met een vinkje.
class CheckBadge extends StatelessWidget {
  const CheckBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.green,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.dark, width: 2.5),
      ),
      child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
    );
  }
}
