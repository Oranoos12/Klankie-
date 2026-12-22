import 'dart:convert';

import 'package:klankie/core/errors/app_exception.dart';

// Eén kern van de leesmethode, bv. "Kern 1" met de letters "p aa r e v".
class WordKern {
  final String name;
  final String letters;
  final List<String> words;

  const WordKern({
    required this.name,
    required this.letters,
    required this.words,
  });
}

// Alle kernen, de woorden met een plaatje en een emoji per woord.
class WordsData {
  final List<WordKern> kernen;
  final List<String> wordsWithPicture;
  final Map<String, String> emoji;

  const WordsData({
    required this.kernen,
    required this.wordsWithPicture,
    required this.emoji,
  });

  bool hasPicture(String word) {
    return wordsWithPicture.contains(word);
  }

  // De emoji van een woord, of een lege tekst als er geen is.
  String emojiFor(String word) {
    return emoji[word] ?? '';
  }

  // Leest assets/data/woorden.json.
  // De volgorde volgt de kernen van "Veilig leren lezen" (kim-versie):
  // in elke kern staan alleen woorden met letters die het kind al kent.
  factory WordsData.fromJsonText(String text) {
    Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      throw const DataFormatException('woorden.json is geen geldige JSON.');
    }
    if (data is! Map<String, Object?>) {
      throw const DataFormatException('woorden.json moet een object zijn.');
    }
    Object? kernenJson = data['kernen'];
    Object? picturesJson = data['plaatjes'];
    Object? emojiJson = data['emoji'];
    if (kernenJson is! List<Object?> ||
        picturesJson is! List<Object?> ||
        emojiJson is! Map<String, Object?>) {
      throw const DataFormatException('woorden.json mist een onderdeel.');
    }

    List<WordKern> kernen = [];
    for (final Object? item in kernenJson) {
      if (item is! Map<String, Object?> || item['woorden'] is! List<Object?>) {
        throw const DataFormatException('Een kern is niet geldig.');
      }
      List<String> words = [];
      for (final Object? word in item['woorden'] as List<Object?>) {
        words.add(word.toString());
      }
      kernen.add(
        WordKern(
          name: item['naam'].toString(),
          letters: item['letters'].toString(),
          words: words,
        ),
      );
    }

    List<String> pictures = [];
    for (final Object? word in picturesJson) {
      pictures.add(word.toString());
    }

    Map<String, String> emoji = {};
    for (final String word in emojiJson.keys) {
      emoji[word] = emojiJson[word].toString();
    }

    return WordsData(kernen: kernen, wordsWithPicture: pictures, emoji: emoji);
  }
}

// Klanken van meer dan één letter. De langste staat eerst ("sch" voor "ch").
const List<String> multiLetterKlanken = [
  'sch',
  'aa',
  'ee',
  'oo',
  'uu',
  'ie',
  'oe',
  'eu',
  'ui',
  'ei',
  'ij',
  'ou',
  'au',
  'ch',
  'ng',
  'nk',
];

// Hakt een woord in klanken, zoals op school: "maan" wordt m - aa - n.
List<String> splitInKlanken(String word) {
  List<String> parts = [];
  int i = 0;
  while (i < word.length) {
    String found = word[i]; // standaard: één letter
    for (final String klank in multiLetterKlanken) {
      if (word.startsWith(klank, i)) {
        found = klank;
        break;
      }
    }
    parts.add(found);
    i = i + found.length;
  }
  return parts;
}
