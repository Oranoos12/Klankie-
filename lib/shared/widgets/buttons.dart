import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/shared/widgets/chunky_box.dart';

// Oranje ronde knop met een icoon (terug, luidspreker).
// Een icoon zegt niets voor een schermlezer: daarom is label verplicht.
// Lang drukken toont hetzelfde label als tooltip.
class RoundButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Tooltip(
        message: label,
        child: ChunkyBox(
          color: AppColors.orange,
          radius: 32,
          onTap: onTap,
          semanticLabel: label,
          child: Icon(icon, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}

// De luidsprekerknop.
class SpeakButton extends StatelessWidget {
  final VoidCallback onTap;

  const SpeakButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return RoundButton(
      icon: Icons.volume_up_rounded,
      label: Texts.listen,
      onTap: onTap,
    );
  }
}

// Grote knop over de hele breedte (Klaar, Volgende, Nog eens).
// Als onTap null is, is de knop uitgeschakeld (licht van kleur).
class BigButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const BigButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color buttonColor = color;
    Color borderColor = AppColors.dark;
    if (onTap == null) {
      buttonColor = color.withValues(alpha: 0.6);
      borderColor = AppColors.grey;
    }
    return SizedBox(
      width: double.infinity,
      child: ChunkyBox(
        color: buttonColor,
        borderColor: borderColor,
        radius: 32,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(label, style: AppText.titleColor(26, Colors.white)),
        ),
      ),
    );
  }
}
