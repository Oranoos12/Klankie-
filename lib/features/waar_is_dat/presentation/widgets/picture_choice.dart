import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Een plaatje om op te tikken, met een letter (A, B, C) eronder.
class PictureChoice extends StatelessWidget {
  final String path;
  final String label;
  final Color borderColor;
  final VoidCallback onTap;

  const PictureChoice({
    super.key,
    required this.path,
    required this.label,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ChunkyBox(
          borderColor: borderColor,
          onTap: onTap,
          // De letter (A, B, C), niet het dier: anders verklapt TalkBack het.
          semanticLabel: Texts.picture(label),
          child: AspectRatio(
            aspectRatio: 1,
            child: AppImage(path: path, radius: 0),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppText.title(24)),
      ],
    );
  }
}
