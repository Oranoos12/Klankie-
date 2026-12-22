import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/core/errors/app_exception.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_local_source.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_remote_source.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';
import 'package:klankie/shared/providers/core_providers.dart';

// Laadt de vragen van "Waar is dat?" (vereiste 8: asynchroon).
// Eerst van het internet. Lukt dat niet, dan de vragen op het toestel (US15).
// Het scherm weet niet waar de vragen vandaan komen: het vraagt alleen load().
class WaarIsDatRepository {
  final WaarIsDatRemoteSource remote;
  final WaarIsDatLocalSource local;

  const WaarIsDatRepository({required this.remote, required this.local});

  Future<WaarIsDatData> load() async {
    String text;
    bool isFromInternet;
    try {
      text = await remote.fetch();
      // Meteen controleren: gooit een fout als de vragen niet kloppen.
      WaarIsDatQuestion.parseCatQuestions(text);
      isFromInternet = true;
    } on AppException catch (error) {
      log(
        'Vragen van internet niet gebruikt',
        name: 'waar_is_dat',
        error: error,
      );
      text = await local.load();
      isFromInternet = false;
    }

    List<WaarIsDatQuestion> cats = await keepQuestionsWithImages(
      WaarIsDatQuestion.parseCatQuestions(text),
    );
    List<WaarIsDatQuestion> dogs = await keepQuestionsWithImages(
      WaarIsDatQuestion.parseDogQuestions(text),
    );
    if (cats.isEmpty && dogs.isEmpty) {
      throw const DataFormatException(
        'Er zijn nog geen plaatjes voor de vragen.',
      );
    }
    return WaarIsDatData(
      catQuestions: cats,
      dogQuestions: dogs,
      isFromInternet: isFromInternet,
    );
  }

  // Alleen de vragen houden waarvan alle plaatjes in de app zitten.
  // Zo krijgt een kind nooit een vraag met een leeg plaatje.
  Future<List<WaarIsDatQuestion>> keepQuestionsWithImages(
    List<WaarIsDatQuestion> questions,
  ) async {
    List<WaarIsDatQuestion> result = [];
    for (final WaarIsDatQuestion question in questions) {
      bool allThere = await local.imageExists(question.rightPath());
      for (final String path in question.wrongPaths()) {
        if (await local.imageExists(path) == false) {
          allThere = false;
        }
      }
      if (allThere) {
        result.add(question);
      }
    }
    return result;
  }
}

final waarIsDatRepositoryProvider = Provider<WaarIsDatRepository>((ref) {
  return WaarIsDatRepository(
    remote: WaarIsDatRemoteSource(client: ref.watch(httpClientProvider)),
    local: WaarIsDatLocalSource(ref.watch(assetBundleProvider)),
  );
});

// De geladen vragen. autoDispose: bij elk bezoek aan het scherm opnieuw
// proberen van het internet. "Opnieuw proberen" = ref.invalidate(...).
final waarIsDatProvider = FutureProvider.autoDispose<WaarIsDatData>((ref) {
  return ref.watch(waarIsDatRepositoryProvider).load();
});
