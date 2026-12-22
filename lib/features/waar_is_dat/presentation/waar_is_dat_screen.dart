import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/router/app_router.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_repository.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/features/waar_is_dat/presentation/widgets/game_choice_card.dart';
import 'package:klankie/shared/widgets/widgets.dart';

// "Waar is dat?": eerst de vragen laden (asynchroon), dan kiezen:
// de kat (2 plaatjes) of de hond (3 plaatjes) (US10).
class WaarIsDatScreen extends ConsumerWidget {
  const WaarIsDatScreen({super.key});

  // animal is "kat" of "hond": dat staat in het adres, bv. /waar-is-dat/kat.
  void openGame(BuildContext context, String animal) {
    context.push(AppRoutes.waarIsDatGame(animal));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // AsyncValue: laden, fout of klaar. when() kiest wat we tonen.
    AsyncValue<WaarIsDatData> questions = ref.watch(waarIsDatProvider);
    Widget content = questions.when(
      loading: () => const _Loading(),
      error: (error, stackTrace) {
        return _LoadError(
          // Opnieuw proberen: de provider vergeten, dan laadt hij opnieuw.
          onRetry: () => ref.invalidate(waarIsDatProvider),
        );
      },
      data: (data) {
        return _GameChoices(
          data: data,
          onOpen: (animal) => openGame(context, animal),
        );
      },
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const ScreenHeader(title: Texts.waarIsDat),
              const SizedBox(height: 16),
              Expanded(child: content),
            ],
          ),
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.orange),
          const SizedBox(height: 16),
          Text(Texts.loading, style: AppText.normal(18)),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(Texts.loadError, style: AppText.normal(18)),
          const SizedBox(height: 16),
          BigButton(
            label: Texts.retry,
            color: AppColors.orange,
            onTap: onRetry,
          ),
        ],
      ),
    );
  }
}

// De keuze tussen de kat en de hond, met een melding als we offline zijn.
class _GameChoices extends StatelessWidget {
  final WaarIsDatData data;
  final void Function(String animal) onOpen;

  const _GameChoices({required this.data, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    List<Widget> children = [];

    if (data.isFromInternet == false) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(Texts.offline, style: AppText.normal(14)),
        ),
      );
    }

    List<Widget> cards = [];

    if (data.catQuestions.isNotEmpty) {
      cards.add(
        GameChoiceCard(
          emoji: '🐱',
          title: Texts.withCat,
          subtitle: Texts.pickFromPictures(2),
          onTap: () {
            onOpen('kat');
          },
        ),
      );
    }

    if (data.dogQuestions.isNotEmpty) {
      cards.add(
        GameChoiceCard(
          emoji: '🐶',
          title: Texts.withDog,
          subtitle: Texts.pickFromPictures(3),
          onTap: () {
            onOpen('hond');
          },
        ),
      );
    }

    if (isLandscape(context)) {
      children.add(_CardRow(cards: cards));
    } else {
      children.addAll(cards);
    }

    return SingleChildScrollView(child: Column(children: children));
  }
}

class _CardRow extends StatelessWidget {
  final List<Widget> cards;

  const _CardRow({required this.cards});

  @override
  Widget build(BuildContext context) {
    List<Widget> rowChildren = [];
    for (int i = 0; i < cards.length; i++) {
      if (i > 0) {
        rowChildren.add(const SizedBox(width: 16));
      }
      rowChildren.add(Expanded(child: cards[i]));
    }
    return Row(children: rowChildren);
  }
}
