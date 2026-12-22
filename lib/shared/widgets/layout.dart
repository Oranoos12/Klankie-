import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:klankie/shared/widgets/mascot.dart';

bool isLandscape(BuildContext context) {
  return MediaQuery.of(context).orientation == Orientation.landscape;
}

class GameLayout extends StatelessWidget {
  final Widget child;

  const GameLayout({super.key, required this.child});

  // Eén Flex die van richting wisselt, met keys op de kinderen.
  // Zo blijft het spelletje (en zijn vraag) bewaard als je het toestel draait.
  // Met een aparte Row en Column zou Flutter het spelletje opnieuw maken.
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: buildLayout);
  }

  Widget buildLayout(BuildContext context, BoxConstraints constraints) {
    bool landscape = isLandscape(context);

    // Groot hamstertje. Staand: 160. Liggend: zo hoog als het scherm,
    // maar hoogstens een kwart van de breedte, zodat de oefening past.
    double mascotSize = 160;
    if (landscape) {
      mascotSize = min(constraints.maxHeight, constraints.maxWidth * 0.25);
    }

    Widget game = Expanded(key: const ValueKey('game'), child: child);
    Widget mascot = Align(
      key: const ValueKey('mascot'),
      alignment: landscape ? Alignment.bottomCenter : Alignment.centerLeft,
      child: Mascot(size: mascotSize),
    );

    List<Widget> children = [game, mascot];
    if (landscape) {
      children = [
        mascot,
        const SizedBox(key: ValueKey('gap'), width: 12),
        game,
      ];
    }
    return Flex(
      direction: landscape ? Axis.horizontal : Axis.vertical,
      children: children,
    );
  }
}

// Liggend: de titel bovenaan over de hele breedte, de oefening eronder.
// Naast het grote hamstertje is een kolom te smal voor een lange titel.
class HeaderAbove extends StatelessWidget {
  final Widget header;
  final Widget child;

  const HeaderAbove({super.key, required this.header, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        header,
        const SizedBox(height: 12),
        Expanded(child: child),
      ],
    );
  }
}
