import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/theme/style.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Grote kaart om een spelletje te kiezen (kat of hond).
class GameChoiceCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const GameChoiceCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: ChunkyBox(
        onTap: onTap,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.title(24)),
                  Text(subtitle, style: AppText.normal(16)),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.grey,
              size: 34,
            ),
          ],
        ),
      ),
    );
  }
}
