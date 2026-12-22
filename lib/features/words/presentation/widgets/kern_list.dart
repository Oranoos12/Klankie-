import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// De lijst met kernen: kiezen welke letters je oefent, zoals op school.
// Liggend: twee kleine kaarten naast elkaar. Staand: grote kaarten onder
// elkaar. Gebruikt door "Woorden schrijven" en "Lezen".
class KernList extends StatelessWidget {
  final List<WordKern> kernen;
  final void Function(int index) onTap;

  const KernList({super.key, required this.kernen, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (isLandscape(context)) {
      return GridView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        itemCount: kernen.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisExtent: 76,
        ),
        itemBuilder: (context, index) {
          return KernCard(
            kern: kernen[index],
            compact: true,
            onTap: () => onTap(index),
          );
        },
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: kernen.length,
      itemBuilder: (context, index) {
        return KernCard(kern: kernen[index], onTap: () => onTap(index));
      },
    );
  }
}

// Eén kaart in de lijst met kernen.
class KernCard extends StatelessWidget {
  final WordKern kern;
  final VoidCallback onTap;
  final bool compact;

  const KernCard({
    super.key,
    required this.kern,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _CompactKernCard(kern: kern, onTap: onTap);
    }
    return _LargeKernCard(kern: kern, onTap: onTap);
  }
}

// Liggend: een smalle kaart op één regel.
class _CompactKernCard extends StatelessWidget {
  final WordKern kern;
  final VoidCallback onTap;

  const _CompactKernCard({required this.kern, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ChunkyBox(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(kern.name, style: AppText.title(18)),
                  Text(
                    kern.letters,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleColor(18, AppColors.orangeText),
                  ),
                ],
              ),
            ),
            Text(Texts.wordCount(kern.words.length), style: AppText.normal(14)),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.grey,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

// Staand: een grote kaart met naam, letters en aantal woorden.
class _LargeKernCard extends StatelessWidget {
  final WordKern kern;
  final VoidCallback onTap;

  const _LargeKernCard({required this.kern, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ChunkyBox(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(kern.name, style: AppText.title(22)),
                  Text(
                    kern.letters,
                    style: AppText.titleColor(22, AppColors.orangeText),
                  ),
                  Text(
                    Texts.wordCount(kern.words.length),
                    style: AppText.normal(15),
                  ),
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
