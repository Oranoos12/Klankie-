// Tests voor het veilig downloaden van de vragen (webservice).
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/core/errors/app_exception.dart';
import 'package:klankie/features/waar_is_dat/data/waar_is_dat_remote_source.dart';

import '../../helpers/test_app.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Webservice controleren', () {
    Future<String> fetch(
      http.Client client, {
      String url = WaarIsDatRemoteSource.webUrl,
    }) {
      return WaarIsDatRemoteSource(
        client: client,
        url: url,
        expectedSha256: sha256.convert(gistBytes()).toString(),
      ).fetch();
    }

    test('een goed bestand wordt ingelezen', () async {
      String text = await fetch(answer(200, gistBytes()));
      expect(text, contains('"vragen"'));
    });

    test('een link zonder https wordt niet gebruikt', () async {
      await expectLater(
        fetch(answer(200, gistBytes()), url: 'http://example.com/vragen.json'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('status 404 geeft een NetworkException', () async {
      await expectLater(
        fetch(offlineClient()),
        throwsA(isA<NetworkException>()),
      );
    });

    test('een te groot bestand wordt geweigerd', () async {
      List<int> big = List<int>.filled(WaarIsDatRemoteSource.maxBytes + 1, 32);
      await expectLater(
        fetch(answer(200, big)),
        throwsA(isA<DataFormatException>()),
      );
    });

    test('een veranderd bestand wordt geweigerd', () async {
      List<int> changed = [...gistBytes(), 32];
      await expectLater(
        fetch(answer(200, changed)),
        throwsA(isA<IntegrityException>()),
      );
    });

    test('geen verbinding geeft een NetworkException', () async {
      http.Client client = MockClient((request) async {
        throw http.ClientException('Geen verbinding');
      });
      await expectLater(fetch(client), throwsA(isA<NetworkException>()));
    });
  });
}
