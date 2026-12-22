import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// Beloningsscherm na een spelletje van 5 vragen.
// Geen eigen state meer: de naam komt uit progressProvider.
class RewardScreen extends ConsumerWidget {
  final int correct;
  final int total;

  // Het adres van het spelletje voor de knop "Nog eens".
  final String againPath;

  const RewardScreen({
    super.key,
    required this.correct,
    required this.total,
    required this.againPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String name = ref.watch(progressProvider).name;
    bool isWide = isLandscape(context);

    // De stukjes, één keer gemaakt en in beide houdingen gebruikt.
    Widget title = Text(
      Texts.rewardTitle(name),
      textAlign: TextAlign.center,
      style: AppText.title(isWide ? 28 : 34),
    );
    Widget result = Text(
      Texts.rewardText(correct, total),
      textAlign: TextAlign.center,
      style: AppText.normal(isWide ? 17 : 20),
    );
    Widget earned = _EarnedStars(stars: correct);
    Widget again = BigButton(
      label: Texts.again,
      color: AppColors.orange,
      // Het spelletje vervangt dit scherm: terug gaat dan naar de lijst.
      onTap: () => context.pushReplacement(againPath),
    );
    Widget home = BigButton(
      label: Texts.toHome,
      color: AppColors.grey,
      onTap: () => context.pop(),
    );

    Widget content = Column(
      children: [
        const _Badge(size: 180),
        const SizedBox(height: 20),
        const Mascot(size: 90, mood: MascotMood.happy),
        const SizedBox(height: 20),
        title,
        const SizedBox(height: 10),
        result,
        const SizedBox(height: 20),
        earned,
        const SizedBox(height: 36),
        again,
        const SizedBox(height: 14),
        home,
      ],
    );
    if (isWide) {
      content = Row(
        children: [
          const Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Badge(size: 130),
                SizedBox(height: 12),
                Mascot(size: 70),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                title,
                const SizedBox(height: 6),
                result,
                const SizedBox(height: 10),
                earned,
                const SizedBox(height: 14),
                again,
                const SizedBox(height: 10),
                home,
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: content,
          ),
        ),
      ),
    );
  }
}

// De grote medaille in een oranje cirkel.
class _Badge extends StatelessWidget {
  final double size;

  const _Badge({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.orangeLight,
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.workspace_premium_rounded,
        color: AppColors.gold,
        size: size * 0.6,
      ),
    );
  }
}

// "Je verdiende 3 sterren" in een vak.
class _EarnedStars extends StatelessWidget {
  final int stars;

  const _EarnedStars({required this.stars});

  @override
  Widget build(BuildContext context) {
    return ChunkyBox(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium_rounded, color: AppColors.gold),
          const SizedBox(width: 10),
          // Flexible: bij een smal scherm loopt lange tekst niet buiten het vak.
          Flexible(
            child: Text(Texts.earnedStars(stars), style: AppText.title(18)),
          ),
        ],
      ),
    );
  }
}
