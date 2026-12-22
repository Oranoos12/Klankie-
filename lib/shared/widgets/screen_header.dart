import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/shared/widgets/flying_star.dart';
import 'package:klankie/shared/widgets/buttons.dart';

// Titelbalk met de terugknop bovenaan elk scherm (US2).
// Met een spelletje erbij (game) staat rechts de sterrenteller,
// waar de vliegende ster naartoe vliegt.
class ScreenHeader extends StatelessWidget {
  final String title;
  // Het spelletje waarvan we de sterren tonen. Null = geen teller.
  final Game? game;

  const ScreenHeader({super.key, required this.title, this.game});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundButton(
          icon: Icons.arrow_back_rounded,
          label: Texts.back,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(title, style: AppText.title(30))),
        if (game != null) const SizedBox(width: 12),
        if (game != null) StarCounter(game: game!),
      ],
    );
  }
}
