import 'package:flutter/foundation.dart';

import 'package:klankie/features/progress/domain/game.dart';

// Alles wat het kind al bereikt heeft: de naam, de sterren per spelletje
// en de geleerde letters. Immutable: een verandering geeft een nieuw object.
@immutable
class ProgressState {
  final String name;
  final Map<Game, int> stars;
  final List<String> doneLetters;

  const ProgressState({
    required this.name,
    required this.stars,
    required this.doneLetters,
  });

  bool get hasName => name.isNotEmpty;

  int starsFor(Game game) {
    return stars[game] ?? 0;
  }

  int get totalStars {
    int total = 0;
    for (final int count in stars.values) {
      total = total + count;
    }
    return total;
  }

  ProgressState copyWith({
    String? name,
    Map<Game, int>? stars,
    List<String>? doneLetters,
  }) {
    return ProgressState(
      name: name ?? this.name,
      stars: stars ?? this.stars,
      doneLetters: doneLetters ?? this.doneLetters,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProgressState &&
        other.name == name &&
        mapEquals(other.stars, stars) &&
        listEquals(other.doneLetters, doneLetters);
  }

  @override
  int get hashCode {
    return Object.hash(
      name,
      Object.hashAll(stars.entries.map((e) => Object.hash(e.key, e.value))),
      Object.hashAll(doneLetters),
    );
  }
}
