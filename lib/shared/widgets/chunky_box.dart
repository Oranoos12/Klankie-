import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/theme/style.dart';

// Een vak met een dikke rand en een schaduw onderaan, zoals in de mockup.
// Als onTap niet null is, kan je erop tikken.
class ChunkyBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final Color borderColor;
  final double radius;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  // Naam voor de schermlezer (TalkBack). Nodig als er alleen een icoon of
  // plaatje in het vak staat: tekst leest de schermlezer zelf al voor.
  // Met een naam leest hij alleen die naam, niet wat erin staat (een emoji
  // zou anders het antwoord verklappen).
  final String? semanticLabel;

  const ChunkyBox({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.borderColor = AppColors.dark,
    this.radius = 28,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, offset: Offset(0, 6)),
        ],
      ),
      child: Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: borderColor, width: 3),
        ),
        child: Semantics(
          button: onTap != null,
          label: semanticLabel,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: padding,
              child: ExcludeSemantics(
                excluding: semanticLabel != null,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
