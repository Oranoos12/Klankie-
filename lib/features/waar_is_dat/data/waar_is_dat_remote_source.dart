import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'package:klankie/core/errors/app_exception.dart';

// Haalt de vragen van "Waar is dat?" van het internet (vereiste 9: webservice).
// Alle controles op wat er binnenkomt staan hier, op één plek:
// HTTPS, timeout, status 200, maximale grootte en de SHA-256 vingerafdruk.
class WaarIsDatRemoteSource {
  // De "raw"-link van het JSON-bestand in de GitHub Gist.
  // De link wijst naar één vaste versie van de Gist.
  static const String webUrl =
      'https://gist.githubusercontent.com/Wout8624/78566caa8a0b25e073b33f4b9e8f0f9c/raw/84f5734a75d9fbb0f76505107dd51b6c11504b60/gistfile1.txt';

  // De SHA-256 "vingerafdruk" van het juiste JSON-bestand.
  // De inhoud van deze vaste versie mag nooit veranderen. Is de vingerafdruk
  // anders, dan is het bestand onderweg of op de server aangepast en
  // gebruiken we het niet.
  // Nieuwe vragen in de Gist? Dan krijg je een nieuwe link en bereken je de
  // nieuwe vingerafdruk, bv. met: sha256sum gistfile1.txt
  static const String webSha256 =
      'dacb78004ba9642cbc9dd21891a3a8344b5783a59cdd5e7bb6694d2381ba6cf8';

  // Het bestand is ongeveer 5 KB. Veel groter? Dan klopt er iets niet en
  // lezen we het niet in, zodat het geheugen niet vol kan lopen.
  static const int maxBytes = 100 * 1024;

  static const Duration timeout = Duration(seconds: 5);

  final http.Client client;
  final String url;
  final String expectedSha256;

  const WaarIsDatRemoteSource({
    required this.client,
    this.url = webUrl,
    this.expectedSha256 = webSha256,
  });

  // Geeft de tekst van het bestand, of gooit een AppException.
  Future<String> fetch() async {
    Uri uri = Uri.parse(url);
    if (uri.scheme != 'https') {
      throw const NetworkException('Alleen HTTPS-links zijn toegelaten.');
    }

    http.Response response;
    try {
      response = await client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const NetworkException('De server antwoordt niet op tijd.');
    } on http.ClientException catch (error) {
      // Ook "geen internetverbinding" komt hier binnen.
      throw NetworkException(error.message);
    }

    if (response.statusCode != 200) {
      throw NetworkException('De server gaf status ${response.statusCode}.');
    }
    int? announcedLength = response.contentLength;
    if (announcedLength != null && announcedLength > maxBytes) {
      throw const DataFormatException('Het bestand is te groot.');
    }
    if (response.bodyBytes.length > maxBytes) {
      throw const DataFormatException('Het bestand is te groot.');
    }
    String hash = sha256.convert(response.bodyBytes).toString();
    if (hash != expectedSha256) {
      throw const IntegrityException('Het bestand is veranderd.');
    }
    try {
      // utf8.decode zodat letters zoals "é" juist ingelezen worden.
      return utf8.decode(response.bodyBytes);
    } on FormatException {
      throw const DataFormatException('Het bestand is geen geldige UTF-8.');
    }
  }
}
