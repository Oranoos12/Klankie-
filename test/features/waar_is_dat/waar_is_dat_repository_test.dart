// Tests voor het laden van de vragen van "Waar is dat?".
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/core/errors/app_exception.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_local_source.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_remote_source.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_repository.dart';
import 'package:klankie/features/waar_is_dat/domain/waar_is_dat_question.dart';

import '../../helpers/test_app.dart';

// Vragen laden zonder internet: altijd de vragen op het toestel.
WaarIsDatRepository offlineRepository() {
  return WaarIsDatRepository(
    remote: WaarIsDatRemoteSource(client: offlineClient()),
    local: WaarIsDatLocalSource(rootBundle),
  );
}

// Een nep-internet dat altijd dit antwoord geeft.
http.Client answer(int status, List<int> body) {
  return MockClient((request) async {
    return http.Response.bytes(body, status);
  });
}

// Een geldig vragenbestand (de lokale lijst).
List<int> gistBytes() {
  return File('assets/data/waar_is_dat.json').readAsBytesSync();
}

// Mocktail: nep-versies waarvan we kunnen kiezen wat ze antwoorden
// (when) en achteraf kunnen nakijken hoe vaak ze gebruikt werden (verify).
class MockRemoteSource extends Mock implements WaarIsDatRemoteSource {}

class MockLocalSource extends Mock implements WaarIsDatLocalSource {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('US10 waar is dat', () {
    test('een goede vraag wordt ingelezen', () {
      String json =
          '{"vragen": [{"vraag": "Waar is de kat op de tafel?", "juist": "op.webp", "fout": "onder.webp"}]}';
      List<WaarIsDatQuestion> questions = WaarIsDatQuestion.parseCatQuestions(
        json,
      );
      expect(questions.length, 1);
      expect(questions[0].rightPath(), 'assets/images/waar/op.webp');
    });

    test('een gevaarlijke bestandsnaam wordt geweigerd', () {
      String json =
          '{"vragen": [{"vraag": "Test?", "juist": "../geheim.txt", "fout": "op.webp"}]}';
      expect(() {
        WaarIsDatQuestion.parseCatQuestions(json);
      }, throwsA(isA<DataFormatException>()));
    });

    test('alle plaatjes uit de lokale lijst bestaan', () {
      String text = File('assets/data/waar_is_dat.json').readAsStringSync();
      List<WaarIsDatQuestion> questions = WaarIsDatQuestion.parseCatQuestions(
        text,
      );
      expect(questions.length, 25);
      for (final WaarIsDatQuestion question in questions) {
        expect(
          File(question.rightPath()).existsSync(),
          true,
          reason: question.rightPath(),
        );
        for (final String path in question.wrongPaths()) {
          expect(File(path).existsSync(), true, reason: path);
        }
      }
    });

    test('alle woorden en het muisje hebben een plaatje', () {
      List<String> words = [
        'maan',
        'zon',
        'vis',
        'kat',
        'boom',
        'roos',
        'huis',
        'bal',
      ];
      for (final String word in words) {
        String path = 'assets/images/woorden/$word.jpg';
        expect(File(path).existsSync(), true, reason: path);
      }
      expect(File('assets/images/mascotte.jpg').existsSync(), true);
    });

    test('de hond heeft 25 vragen met telkens 3 plaatjes', () {
      String text = File('assets/data/waar_is_dat.json').readAsStringSync();
      List<WaarIsDatQuestion> dogs = WaarIsDatQuestion.parseDogQuestions(text);
      expect(dogs.length, 25);
      for (final WaarIsDatQuestion question in dogs) {
        expect(question.wrongPaths().length, 2);
        expect(
          File(question.rightPath()).existsSync(),
          true,
          reason: question.rightPath(),
        );
        for (final String path in question.wrongPaths()) {
          expect(File(path).existsSync(), true, reason: path);
          expect(path == question.rightPath(), false);
        }
      }
    });

    test('een vraag zonder plaatje wordt overgeslagen', () async {
      List<WaarIsDatQuestion> questions = [
        const WaarIsDatQuestion(
          question: 'Met plaatjes',
          folder: 'waar',
          rightImage: 'op.webp',
          wrongImages: ['onder.webp'],
        ),
        const WaarIsDatQuestion(
          question: 'Zonder plaatje',
          folder: 'waar',
          rightImage: 'bestaat_niet.webp',
          wrongImages: ['op.webp'],
        ),
      ];
      List<WaarIsDatQuestion> kept = await offlineRepository()
          .keepQuestionsWithImages(questions);
      expect(kept.length, 1);
      expect(kept[0].question, 'Met plaatjes');
    });
  });

  group('US15 laden met reserve', () {
    test('als het internet faalt, komen de lokale vragen', () async {
      WaarIsDatData data = await offlineRepository().load();
      expect(data.isFromInternet, false);
      expect(data.catQuestions.isNotEmpty, true);
      expect(data.dogQuestions.isNotEmpty, true);
    });

    test('het juiste bestand van internet wordt gebruikt', () async {
      WaarIsDatRepository repository = WaarIsDatRepository(
        remote: WaarIsDatRemoteSource(
          client: answer(200, gistBytes()),
          expectedSha256: sha256.convert(gistBytes()).toString(),
        ),
        local: WaarIsDatLocalSource(rootBundle),
      );
      WaarIsDatData data = await repository.load();
      expect(data.isFromInternet, true);
    });
  });

  group('WaarIsDatRepository met mocks', () {
    late MockRemoteSource remote;
    late MockLocalSource local;
    late WaarIsDatRepository repository;
    final String questions = File('assets/data/waar_is_dat.json')
        .readAsStringSync();

    setUp(() {
      remote = MockRemoteSource();
      local = MockLocalSource();
      repository = WaarIsDatRepository(remote: remote, local: local);
      // Standaard: alle plaatjes bestaan en het lokale bestand is goed.
      when(() => local.imageExists(any())).thenAnswer((_) async => true);
      when(() => local.load()).thenAnswer((_) async => questions);
    });

    test('geen internet: de lokale vragen, één poging online', () async {
      when(() => remote.fetch())
          .thenThrow(const NetworkException('geen verbinding'));

      WaarIsDatData data = await repository.load();

      expect(data.isFromInternet, false);
      verify(() => remote.fetch()).called(1);
      verify(() => local.load()).called(1);
    });

    test('internet werkt: het lokale bestand wordt niet gelezen', () async {
      when(() => remote.fetch()).thenAnswer((_) async => questions);

      WaarIsDatData data = await repository.load();

      expect(data.isFromInternet, true);
      verifyNever(() => local.load());
    });

    test('kapotte vragen van internet: toch de lokale vragen', () async {
      when(() => remote.fetch()).thenAnswer((_) async => '{kapot');

      WaarIsDatData data = await repository.load();

      expect(data.isFromInternet, false);
      expect(data.catQuestions, isNotEmpty);
    });

    test('geen enkel plaatje: een duidelijke fout', () async {
      when(() => remote.fetch()).thenAnswer((_) async => questions);
      when(() => local.imageExists(any())).thenAnswer((_) async => false);

      expect(repository.load(), throwsA(isA<DataFormatException>()));
    });
  });
}
