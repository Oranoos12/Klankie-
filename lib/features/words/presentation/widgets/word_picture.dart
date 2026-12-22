import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Het plaatje van een woord: een foto als die er is, anders de emoji,
// anders een groot oor. Ook gebruikt in het onderdeel "Lezen".
class WordPicture extends StatelessWidget {
  final WordsData data;
  final String word;

  const WordPicture({super.key, required this.data, required this.word});

  @override
  Widget build(BuildContext context) {
    if (data.hasPicture(word)) {
      return AppImage(path: 'assets/images/woorden/$word.jpg', radius: 0);
    }
    String emoji = data.emojiFor(word);
    if (emoji.isNotEmpty) {
      return Container(
        color: Colors.white,
        child: Center(
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(emoji, style: const TextStyle(fontSize: 80)),
            ),
          ),
        ),
      );
    }
    return Container(
      color: AppColors.orangeLight,
      child: const Center(
        child: Icon(Icons.hearing_rounded, color: AppColors.orange, size: 70),
      ),
    );
  }
}
