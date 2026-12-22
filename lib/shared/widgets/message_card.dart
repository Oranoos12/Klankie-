import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/theme/style.dart';
import 'package:klankie/shared/widgets/buttons.dart';
import 'package:klankie/shared/widgets/chunky_box.dart';

// Liggend: de groene melding en de knop "Volgende" naast elkaar.
// Onder elkaar passen ze niet meer op het scherm.
class GoodNextRow extends StatelessWidget {
  final String text;
  final String nextLabel;
  final VoidCallback onNext;

  const GoodNextRow({
    super.key,
    required this.text,
    required this.nextLabel,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // De melding krijgt meer plaats dan de knop, anders breekt de tekst.
        Expanded(flex: 3, child: MessageCard(text: text, isGood: true)),
        const SizedBox(width: 14),
        Expanded(
          flex: 2,
          child: BigButton(
            label: nextLabel,
            color: AppColors.green,
            onTap: onNext,
          ),
        ),
      ],
    );
  }
}

// Groene (juist) of rode (fout) melding.
// Het grote hamstertje naast de oefening reageert zelf, dus hier een icoon.
class MessageCard extends StatelessWidget {
  final String text;
  final bool isGood;

  const MessageCard({super.key, required this.text, required this.isGood});

  @override
  Widget build(BuildContext context) {
    Color color = AppColors.greenLight;
    Color border = AppColors.green;
    IconData icon = Icons.check_circle_rounded;
    if (isGood == false) {
      color = AppColors.redLight;
      border = AppColors.red;
      icon = Icons.replay_circle_filled_rounded;
    }
    return ChunkyBox(
      color: color,
      borderColor: border,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, color: border, size: 52),
          const SizedBox(width: 14),
          Expanded(child: Text(text, style: AppText.title(20))),
        ],
      ),
    );
  }
}
