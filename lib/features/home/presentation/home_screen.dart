import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/progress/domain/progress_state.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/shared/services/speaker_service.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Startscherm met een knop per spelletje (US1).
// Komt het kind terug met een nieuwe ster, dan tekent dit scherm vanzelf
// opnieuw: het kijkt met ref.watch naar progressProvider.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ProgressState progress = ref.watch(progressProvider);
    // Nog aan het kijken, of een fout? Dan geen waarschuwing tonen.
    bool hasDutchVoice = ref.watch(hasDutchVoiceProvider).value ?? true;
    Widget warning = hasDutchVoice ? const SizedBox() : const _VoiceWarning();

    Widget content;
    if (isLandscape(context)) {
      // Liggend: links de begroeting, rechts het menu in twee kolommen.
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Mascot(size: 70),
                const SizedBox(height: 8),
                Text(Texts.hello(progress.name), style: AppText.title(30)),
                Text(Texts.ready, style: AppText.normal(16)),
                const SizedBox(height: 14),
                _StarsCard(
                  stars: progress.totalStars,
                  padding: 14,
                  textSize: 16,
                ),
                const SizedBox(height: 14),
                warning,
              ],
            ),
          ),
          const SizedBox(width: 20),
          const Expanded(flex: 2, child: _Menu(isGrid: true)),
        ],
      );
    } else {
      // Staand: begroeting, sterren en het menu onder elkaar.
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Texts.hello(progress.name), style: AppText.title(36)),
                    Text(Texts.ready, style: AppText.normal(18)),
                  ],
                ),
              ),
              const Mascot(size: 84),
            ],
          ),
          const SizedBox(height: 24),
          _StarsCard(stars: progress.totalStars, padding: 20, textSize: 20),
          const SizedBox(height: 24),
          warning,
          const _Menu(isGrid: false),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: content,
        ),
      ),
    );
  }
}

// De knoppen van het menu: titel, icoon en het adres van het scherm.
// Een record: drie waarden samen, zonder een aparte klasse.
const List<({String title, IconData icon, String path})> _menuItems = [
  (title: Texts.letters, icon: Icons.title_rounded, path: AppRoutes.letters),
  (
    title: Texts.meerOfMinder,
    icon: Icons.balance_rounded,
    path: AppRoutes.meerOfMinder,
  ),
  (
    title: Texts.waarIsDat,
    icon: Icons.place_outlined,
    path: AppRoutes.waarIsDat,
  ),
  (title: Texts.woorden, icon: Icons.edit_outlined, path: AppRoutes.words),
  (
    title: Texts.reading,
    icon: Icons.menu_book_rounded,
    path: AppRoutes.reading,
  ),
  (
    title: Texts.myStars,
    icon: Icons.workspace_premium_outlined,
    path: AppRoutes.stars,
  ),
];

// Het menu. Staand: onder elkaar. Liggend (isGrid): twee per rij.
class _Menu extends StatelessWidget {
  final bool isGrid;

  const _Menu({required this.isGrid});

  @override
  Widget build(BuildContext context) {
    List<Widget> buttons = [
      for (final item in _menuItems)
        MenuButton(
          title: item.title,
          icon: item.icon,
          compact: isGrid,
          onTap: () => context.push(item.path),
        ),
    ];
    if (isGrid == false) {
      return Column(children: buttons);
    }
    return Column(
      children: [
        for (int i = 0; i < buttons.length; i = i + 2)
          Row(
            children: [
              Expanded(child: buttons[i]),
              const SizedBox(width: 14),
              Expanded(child: buttons[i + 1]),
            ],
          ),
      ],
    );
  }
}

// "Je hebt 12 sterren" in een geel vak.
class _StarsCard extends StatelessWidget {
  final int stars;
  final double padding;
  final double textSize;

  const _StarsCard({
    required this.stars,
    required this.padding,
    required this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    return ChunkyBox(
      color: AppColors.yellow,
      padding: EdgeInsets.all(padding),
      child: Row(
        children: [
          const Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.gold,
            size: 32,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              Texts.youHaveStars(stars),
              style: AppText.title(textSize),
            ),
          ),
        ],
      ),
    );
  }
}

// Waarschuwing als het toestel geen Nederlandse voorleesstem heeft.
class _VoiceWarning extends StatelessWidget {
  const _VoiceWarning();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: ChunkyBox(
        color: AppColors.redLight,
        borderColor: AppColors.red,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.volume_off_rounded, color: AppColors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                Texts.noDutchVoice,
                style: AppText.normalColor(15, AppColors.dark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Eén witte knop in het menu van het startscherm.
class MenuButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool compact;

  const MenuButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    double boxSize = 60;
    double iconSize = 32;
    double padding = 16;
    double gap = 18;
    double textSize = 22;
    double arrowSize = 34;
    double bottom = 18;
    if (compact) {
      boxSize = 50;
      iconSize = 28;
      padding = 12;
      gap = 12;
      textSize = 18;
      arrowSize = 26;
      bottom = 16;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: ChunkyBox(
        radius: 32,
        onTap: onTap,
        padding: EdgeInsets.all(padding),
        child: Row(
          children: [
            Container(
              width: boxSize,
              height: boxSize,
              decoration: BoxDecoration(
                color: AppColors.orangeLight,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.dark, width: 2.5),
              ),
              child: Icon(icon, color: AppColors.orange, size: iconSize),
            ),
            SizedBox(width: gap),
            Expanded(child: Text(title, style: AppText.title(textSize))),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.grey,
              size: arrowSize,
            ),
          ],
        ),
      ),
    );
  }
}
