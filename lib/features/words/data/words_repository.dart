import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/features/words/domain/words_data.dart';
import 'package:klankie/shared/providers/core_providers.dart';

// Laadt de woorden voor "Woorden schrijven" en "Lezen" uit de app (assets).
class WordsRepository {
  static const String file = 'assets/data/woorden.json';

  final AssetBundle bundle;

  const WordsRepository(this.bundle);

  Future<WordsData> load() async {
    String text = await bundle.loadString(file);
    return WordsData.fromJsonText(text);
  }
}

final wordsRepositoryProvider = Provider<WordsRepository>((ref) {
  return WordsRepository(ref.watch(assetBundleProvider));
});

// De geladen woorden. Een FutureProvider laadt maar één keer en geeft
// het scherm een AsyncValue: laden, fout of klaar.
final wordsProvider = FutureProvider<WordsData>((ref) {
  return ref.watch(wordsRepositoryProvider).load();
});
