import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/features/home/presentation/home_screen.dart';
import 'package:klankie/features/letters/data/letters_data.dart';
import 'package:klankie/features/letters/presentation/letter_practice_screen.dart';
import 'package:klankie/features/letters/presentation/letters_screen.dart';
import 'package:klankie/features/meer_of_minder/presentation/meer_of_minder_screen.dart';
import 'package:klankie/features/progress/presentation/progress_notifier.dart';
import 'package:klankie/features/progress/presentation/reward_screen.dart';
import 'package:klankie/features/progress/presentation/stars_screen.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_repository.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/features/waar_is_dat/presentation/waar_is_dat_screen.dart';
import 'package:klankie/features/waar_is_dat/presentation/waar_is_dat_game_screen.dart';
import 'package:klankie/features/welcome/presentation/welcome_screen.dart';
import 'package:klankie/features/words/data/words_repository.dart';
import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/features/words/presentation/reading_screen.dart';
import 'package:klankie/features/words/presentation/reading_game_screen.dart';
import 'package:klankie/features/words/presentation/words_screen.dart';
import 'package:klankie/features/words/presentation/words_game_screen.dart';

// Alle adressen (paden) van de app op één plek.
// Een scherm opent een ander scherm met context.push(AppRoutes.letters),
// en hoeft dat andere scherm dus niet te importeren.
class AppRoutes {
  static const String welcome = '/welcome';
  static const String home = '/';
  static const String letters = '/letters';
  static const String meerOfMinder = '/meer-of-minder';
  static const String waarIsDat = '/waar-is-dat';
  static const String words = '/words';
  static const String reading = '/reading';
  static const String stars = '/stars';
  static const String reward = '/reward';

  static String letter(String letter) {
    return '$letters/${Uri.encodeComponent(letter)}';
  }

  static String wordsKern(int kernIndex) {
    return '$words/$kernIndex';
  }

  static String readingKern(int kernIndex) {
    return '$reading/$kernIndex';
  }

  // animal is "kat" (2 plaatjes) of "hond" (3 plaatjes).
  static String waarIsDatGame(String animal) {
    return '$waarIsDat/$animal';
  }
}

// Wat het beloningsscherm moet weten. Gaat mee als "extra" bij de route.
class RewardArgs {
  final int correct;
  final int total;
  final String againPath; // het spelletje voor de knop "Nog eens"

  const RewardArgs({
    required this.correct,
    required this.total,
    required this.againPath,
  });
}

// De routes. Een route in "routes:" van een andere route is een kind:
// /letters/b ligt boven /letters, en dat ligt boven /. Zo werkt de
// terugpijl ook als je de app op een diep adres opent.
final List<RouteBase> appRoutes = [
  GoRoute(
    path: AppRoutes.welcome,
    builder: (context, state) => const WelcomeScreen(),
  ),
  GoRoute(
    path: AppRoutes.reward,
    // Geen score meegegeven (bv. een fout adres)? Dan terug naar start.
    redirect: (context, state) {
      if (state.extra is RewardArgs) {
        return null;
      }
      return AppRoutes.home;
    },
    builder: (context, state) {
      RewardArgs args = state.extra! as RewardArgs;
      return RewardScreen(
        correct: args.correct,
        total: args.total,
        againPath: args.againPath,
      );
    },
  ),
  GoRoute(
    path: AppRoutes.home,
    builder: (context, state) => const HomeScreen(),
    routes: [
      GoRoute(
        path: 'letters',
        builder: (context, state) => const LettersScreen(),
        routes: [
          GoRoute(
            path: ':letter',
            // Alleen letters en klanken uit de lijst: niets anders openen.
            redirect: (context, state) {
              String letter = state.pathParameters['letter'] ?? '';
              if (LettersData.all().contains(letter)) {
                return null;
              }
              return AppRoutes.letters;
            },
            builder: (context, state) {
              return LetterPracticeScreen(
                letter: state.pathParameters['letter']!,
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: 'meer-of-minder',
        builder: (context, state) => const MeerOfMinderScreen(),
      ),
      GoRoute(
        path: 'waar-is-dat',
        builder: (context, state) => const WaarIsDatScreen(),
        routes: [
          GoRoute(
            path: ':animal',
            builder: (context, state) {
              return _WaarIsDatGameRoute(
                animal: state.pathParameters['animal']!,
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: 'words',
        builder: (context, state) => const WordsScreen(),
        routes: [
          GoRoute(
            path: ':kern',
            builder: (context, state) {
              return _KernRoute(
                kern: state.pathParameters['kern']!,
                builder: (data, kernIndex) {
                  return WordsGameScreen(data: data, kernIndex: kernIndex);
                },
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: 'reading',
        builder: (context, state) => const ReadingScreen(),
        routes: [
          GoRoute(
            path: ':kern',
            builder: (context, state) {
              return _KernRoute(
                kern: state.pathParameters['kern']!,
                builder: (data, kernIndex) {
                  return ReadingGameScreen(data: data, kernIndex: kernIndex);
                },
              );
            },
          ),
        ],
      ),
      GoRoute(path: 'stars', builder: (context, state) => const StarsScreen()),
    ],
  ),
];

// De router. Hij leest de naam uit progressProvider:
// - nog geen naam? Dan altijd naar /welcome.
// - wel een naam en op /welcome? Dan naar het startscherm.
// Verandert de naam (bewaren of alles wissen), dan kijkt hij opnieuw.
final routerProvider = Provider<GoRouter>((ref) {
  GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: appRoutes,
    redirect: (context, state) {
      bool hasName = ref.read(progressProvider).hasName;
      bool isAtWelcome = state.matchedLocation == AppRoutes.welcome;
      if (!hasName && !isAtWelcome) {
        return AppRoutes.welcome;
      }
      if (hasName && isAtWelcome) {
        return AppRoutes.home;
      }
      return null;
    },
  );
  ref.listen(progressProvider.select((progress) => progress.hasName), (
    previous,
    next,
  ) {
    router.refresh();
  });
  ref.onDispose(router.dispose);
  return router;
});

// ---------- Routes die eerst gegevens nodig hebben ----------

// Laadt de woorden en opent dan het spelletje van kern nummer [kern].
class _KernRoute extends ConsumerWidget {
  final String kern;
  final Widget Function(WordsData data, int kernIndex) builder;

  const _KernRoute({required this.kern, required this.builder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AsyncValue<WordsData> words = ref.watch(wordsProvider);
    return words.when(
      loading: () => const _RouteLoading(),
      error: (error, stackTrace) => const _RouteError(),
      data: (data) {
        int? kernIndex = int.tryParse(kern);
        if (kernIndex == null ||
            kernIndex < 0 ||
            kernIndex >= data.kernen.length) {
          return const _RouteError();
        }
        return builder(data, kernIndex);
      },
    );
  }
}

// Laadt de vragen en opent dan het spelletje met de kat of de hond.
class _WaarIsDatGameRoute extends ConsumerWidget {
  final String animal;

  const _WaarIsDatGameRoute({required this.animal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    AsyncValue<WaarIsDatData> questions = ref.watch(waarIsDatProvider);
    return questions.when(
      loading: () => const _RouteLoading(),
      error: (error, stackTrace) => const _RouteError(),
      data: (data) {
        if (animal == 'kat' && data.catQuestions.isNotEmpty) {
          return WaarIsDatGameScreen(
            title: Texts.withCat,
            animal: animal,
            questions: data.catQuestions,
          );
        }
        if (animal == 'hond' && data.dogQuestions.isNotEmpty) {
          return WaarIsDatGameScreen(
            title: Texts.withDog,
            animal: animal,
            questions: data.dogQuestions,
          );
        }
        return const _RouteError();
      },
    );
  }
}

class _RouteLoading extends StatelessWidget {
  const _RouteLoading();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: AppColors.orange)),
    );
  }
}

class _RouteError extends StatelessWidget {
  const _RouteError();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text(Texts.loadError, style: AppText.normal(18))),
    );
  }
}
