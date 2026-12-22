import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/features/progress/domain/progress_state.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// "Mijn sterren": de sterren per spelletje (US12).
class StarsScreen extends ConsumerStatefulWidget {
  const StarsScreen({super.key});

  @override
  ConsumerState<StarsScreen> createState() {
    return _StarsScreenState();
  }
}

class _StarsScreenState extends ConsumerState<StarsScreen> {
  // Vraagt eerst of het echt mag: wissen kan niet ongedaan gemaakt worden.
  Future<void> askClearAll() async {
    bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(Texts.clearAllTitle),
          content: const Text(Texts.clearAllText),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(Texts.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                Texts.confirmClear,
                style: TextStyle(color: AppColors.red),
              ),
            ),
          ],
        );
      },
    );
    if (isConfirmed != true) {
      return;
    }
    await ref.read(progressProvider.notifier).clearAll();
    if (!mounted) {
      return;
    }
    // Terug naar het welkomstscherm, zonder terugpijl naar de oude schermen.
    // go() vervangt de hele stapel, push() zou er bovenop komen.
    context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch: na "Wissen" of een nieuwe ster klopt dit scherm meteen.
    ProgressState progress = ref.watch(progressProvider);
    Widget clearButton = _ClearButton(onPressed: askClearAll);

    Widget content;
    if (isLandscape(context)) {
      // Liggend: links titel, totaal en wisknop; rechts kleine rijen.
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const ScreenHeader(title: Texts.myStars),
                  const SizedBox(height: 20),
                  _TotalStars(
                    total: progress.totalStars,
                    iconSize: 32,
                    textSize: 20,
                  ),
                  const SizedBox(height: 8),
                  clearButton,
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              child: _StarRows(progress: progress, compact: true),
            ),
          ),
        ],
      );
    } else {
      // Staand: de rijen onder elkaar, het totaal onderaan.
      content = Column(
        children: [
          const ScreenHeader(title: Texts.myStars),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: _StarRows(progress: progress, compact: false),
            ),
          ),
          const SizedBox(height: 12),
          _TotalStars(total: progress.totalStars, iconSize: 44, textSize: 26),
          clearButton,
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(padding: const EdgeInsets.all(20), child: content),
      ),
    );
  }
}

// De knop om alle gegevens te wissen (AVG / GDPR).
class _ClearButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ClearButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.grey),
      label: Text(
        Texts.clearAll,
        style: AppText.normalColor(15, AppColors.grey),
      ),
    );
  }
}

// Eén rij per spelletje.
class _StarRows extends StatelessWidget {
  final ProgressState progress;
  final bool compact;

  const _StarRows({required this.progress, required this.compact});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StarRow(
          title: Texts.letters,
          icon: Icons.title_rounded,
          color: AppColors.orangeLight,
          stars: progress.starsFor(Game.letters),
          compact: compact,
        ),
        StarRow(
          title: Texts.meerOfMinder,
          icon: Icons.balance_rounded,
          color: AppColors.greenLight,
          stars: progress.starsFor(Game.meerOfMinder),
          compact: compact,
        ),
        StarRow(
          title: Texts.waarIsDat,
          icon: Icons.place_outlined,
          color: const Color(0xFFF0E4F5),
          stars: progress.starsFor(Game.waarIsDat),
          compact: compact,
        ),
        StarRow(
          title: Texts.woorden,
          icon: Icons.edit_outlined,
          color: const Color(0xFFFFE0B2),
          stars: progress.starsFor(Game.woorden),
          compact: compact,
        ),
        StarRow(
          title: Texts.reading,
          icon: Icons.menu_book_rounded,
          color: const Color(0xFFDDEEFF),
          stars: progress.starsFor(Game.lezen),
          compact: compact,
        ),
      ],
    );
  }
}

// Het totaal van alle sterren.
class _TotalStars extends StatelessWidget {
  final int total;
  final double iconSize;
  final double textSize;

  const _TotalStars({
    required this.total,
    required this.iconSize,
    required this.textSize,
  });

  @override
  Widget build(BuildContext context) {
    return ChunkyBox(
      color: AppColors.orangeLight,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.gold,
            size: iconSize,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              Texts.totalStars(total),
              style: AppText.title(textSize),
            ),
          ),
        ],
      ),
    );
  }
}

// Eén rij: icoon, naam, balk en het aantal sterren.
class StarRow extends StatelessWidget {
  // Bij zoveel sterren is de balk vol.
  static const int fullBar = 50;

  final String title;
  final IconData icon;
  final Color color;
  final int stars;
  final bool compact;

  const StarRow({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.stars,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    double progress = stars / fullBar;
    if (progress > 1) {
      progress = 1;
    }

    double boxSize = 60;
    double iconSize = 32;
    double padding = 16;
    double gap = 16;
    double titleSize = 20;
    double barHeight = 14;
    double barGap = 8;
    double bottom = 18;
    double badgeIcon = 22;
    double badgeText = 18;
    if (compact) {
      boxSize = 40;
      iconSize = 24;
      padding = 8;
      gap = 10;
      titleSize = 15;
      barHeight = 9;
      barGap = 4;
      bottom = 10;
      badgeIcon = 18;
      badgeText = 15;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: ChunkyBox(
        padding: EdgeInsets.all(padding),
        child: Row(
          children: [
            Container(
              width: boxSize,
              height: boxSize,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(compact ? 12 : 18),
                border: Border.all(color: AppColors.dark, width: 2.5),
              ),
              child: Icon(icon, color: AppColors.dark, size: iconSize),
            ),
            SizedBox(width: gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.title(titleSize)),
                  SizedBox(height: barGap),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: barHeight,
                      color: AppColors.gold,
                      backgroundColor: AppColors.orangeLight,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: gap),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 8 : 12,
                vertical: compact ? 4 : 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.orangeLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.dark, width: 2.5),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.gold,
                    size: badgeIcon,
                  ),
                  const SizedBox(width: 4),
                  Text('$stars', style: AppText.title(badgeText)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
