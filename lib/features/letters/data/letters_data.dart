// De letters en klanken die de kinderen op school leren.
// Alles in kleine letters, want zo leren ze schrijven in het schoolschrift.
class LettersData {
  static const List<String> letters = [
    'a',
    'b',
    'c',
    'd',
    'e',
    'f',
    'g',
    'h',
    'i',
    'j',
    'k',
    'l',
    'm',
    'n',
    'o',
    'p',
    'q',
    'r',
    's',
    't',
    'u',
    'v',
    'w',
    'x',
    'y',
    'z',
  ];

  // Klanken: twee of drie letters die samen één klank maken.
  static const List<String> sounds = [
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
    'sch',
    'ng',
    'nk',
  ];

  // Letters en klanken samen, in de volgorde van het overzicht.
  static List<String> all() {
    List<String> list = [];
    list.addAll(letters);
    list.addAll(sounds);
    return list;
  }

  // Een klank heeft meer dan één letter.
  static bool isSound(String text) {
    return text.length > 1;
  }

  // Een voorbeeldwoord per klank, zoals de kernwoorden op school.
  // De voorleesstem zegt alleen echte woorden: losse klanken ("mmm", "buh")
  // spreekt een computerstem niet goed uit.
  static const Map<String, String> exampleWord = {
    'a': 'kat',
    'b': 'bal',
    'c': 'cactus',
    'd': 'dak',
    'e': 'bed',
    'f': 'fiets',
    'g': 'geit',
    'h': 'huis',
    'i': 'vis',
    'j': 'jas',
    'k': 'kip',
    'l': 'lamp',
    'm': 'maan',
    'n': 'neus',
    'o': 'pop',
    'p': 'pen',
    'q': 'quiz',
    'r': 'roos',
    's': 'sok',
    't': 'tak',
    'u': 'bus',
    'v': 'vos',
    'w': 'wolk',
    'x': 'taxi',
    'y': 'yoghurt',
    'z': 'zon',
    'aa': 'maan',
    'ee': 'been',
    'oo': 'boom',
    'uu': 'vuur',
    'ie': 'fiets',
    'oe': 'boek',
    'eu': 'neus',
    'ui': 'huis',
    'ei': 'ei',
    'ij': 'ijs',
    'ou': 'hout',
    'au': 'auto',
    'ch': 'lach',
    'sch': 'school',
    'ng': 'ring',
    'nk': 'bank',
  };

  // Het voorbeeldwoord, bv. "maan" voor de m.
  static String exampleFor(String letter) {
    String? word = exampleWord[letter];
    if (word == null) {
      return letter;
    }
    return word;
  }
}
