import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/features/progress/data/shared_prefs_progress_repository.dart';
import 'package:klankie/features/progress/domain/game.dart';
import 'package:klankie/features/progress/domain/progress_repository.dart';
import 'package:klankie/features/progress/domain/progress_state.dart';

// De vooruitgang van het kind, voor alle schermen samen.
// Een scherm dat ref.watch(progressProvider) doet, wordt automatisch
// opnieuw getekend als er een ster bijkomt. Geen loadData() meer nodig
// na het terugkomen van een ander scherm.
class ProgressNotifier extends Notifier<ProgressState> {
  ProgressRepository get repository => ref.read(progressRepositoryProvider);

  // De beginwaarde: alles lezen uit de opslag.
  @override
  ProgressState build() {
    ProgressRepository repo = ref.watch(progressRepositoryProvider);
    Map<Game, int> stars = {};
    for (final Game game in Game.values) {
      stars[game] = repo.readStars(game);
    }
    return ProgressState(
      name: repo.readName(),
      stars: stars,
      doneLetters: repo.readDoneLetters(),
    );
  }

  Future<void> saveName(String name) async {
    await repository.saveName(name);
    state = state.copyWith(name: name);
  }

  Future<void> addStar(Game game) async {
    await repository.addStars(game, 1);
    state = state.copyWith(
      stars: {...state.stars, game: state.starsFor(game) + 1},
    );
  }

  Future<void> addDoneLetter(String letter) async {
    if (state.doneLetters.contains(letter)) {
      return;
    }
    await repository.addDoneLetter(letter);
    state = state.copyWith(doneLetters: [...state.doneLetters, letter]);
  }

  Future<void> clearAll() async {
    await repository.clearAll();
    state = const ProgressState(name: '', stars: {}, doneLetters: []);
  }
}

final progressProvider = NotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);
