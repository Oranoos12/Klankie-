import 'dart:convert';

import 'package:klankie/core/errors/app_exception.dart';

// Eén vraag van "Waar is dat?": een zin, één juist plaatje en
// één of meer foute plaatjes.
class WaarIsDatQuestion {
  final String question;
  final String folder; // map in assets/images, bv. "waar" (kat) of "hond"
  final String rightImage;
  final List<String> wrongImages;

  const WaarIsDatQuestion({
    required this.question,
    required this.folder,
    required this.rightImage,
    required this.wrongImages,
  });

  // Maakt een vraag uit JSON. Gegevens van het internet vertrouwen we niet
  // blind: klopt er iets niet, dan geven we een DataFormatException.
  // "fout" mag één bestandsnaam zijn of een lijst van bestandsnamen.
  factory WaarIsDatQuestion.fromJson(Object? json, String folder) {
    if (json is! Map<String, Object?>) {
      throw const DataFormatException('Een vraag moet een JSON-object zijn.');
    }
    Object? question = json['vraag'];
    Object? right = json['juist'];
    Object? wrong = json['fout'];
    if (question is! String || question.trim().isEmpty) {
      throw const DataFormatException('"vraag" ontbreekt.');
    }
    if (right is! String || isSafeFileName(right) == false) {
      throw const DataFormatException('"juist" is geen geldig plaatje.');
    }

    List<String> wrongImages = [];
    if (wrong is String) {
      wrongImages.add(wrong);
    } else if (wrong is List<Object?>) {
      for (final Object? item in wrong) {
        wrongImages.add(item.toString());
      }
    }
    if (wrongImages.isEmpty) {
      throw const DataFormatException('"fout" ontbreekt.');
    }
    for (final String name in wrongImages) {
      if (isSafeFileName(name) == false) {
        throw const DataFormatException('"fout" is geen geldig plaatje.');
      }
    }

    return WaarIsDatQuestion(
      question: question.trim(),
      folder: folder,
      rightImage: right,
      wrongImages: wrongImages,
    );
  }

  // Alleen een gewone bestandsnaam zoals "op.webp", geen mappen.
  // Zo kan een bestand van het internet nooit naar een ander bestand
  // in de app wijzen (path traversal, bv. "../../geheim").
  static bool isSafeFileName(String name) {
    if (name.isEmpty) {
      return false;
    }
    if (name.contains('/') || name.contains('\\') || name.contains('..')) {
      return false;
    }
    return true;
  }

  String rightPath() {
    return 'assets/images/$folder/$rightImage';
  }

  List<String> wrongPaths() {
    List<String> paths = [];
    for (final String name in wrongImages) {
      paths.add('assets/images/$folder/$name');
    }
    return paths;
  }

  // ---------- Een heel JSON-bestand lezen ----------

  // De vragen met de kat: { "vragen": [ {vraag, juist, fout}, ... ] }
  static List<WaarIsDatQuestion> parseCatQuestions(String text) {
    Object? list = decode(text)['vragen'];
    if (list is! List<Object?>) {
      throw const DataFormatException('"vragen" ontbreekt.');
    }
    List<WaarIsDatQuestion> questions = [];
    for (final Object? item in list) {
      questions.add(WaarIsDatQuestion.fromJson(item, 'waar'));
    }
    if (questions.isEmpty) {
      throw const DataFormatException('Er zijn geen vragen.');
    }
    return questions;
  }

  // De vragen met de hond: { "hondvragen": [ ... ] }. Mag ontbreken.
  static List<WaarIsDatQuestion> parseDogQuestions(String text) {
    Object? list = decode(text)['hondvragen'];
    List<WaarIsDatQuestion> questions = [];
    if (list is! List<Object?>) {
      return questions;
    }
    for (final Object? item in list) {
      questions.add(WaarIsDatQuestion.fromJson(item, 'hond'));
    }
    return questions;
  }

  static Map<String, Object?> decode(String text) {
    Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      throw const DataFormatException('Geen geldige JSON.');
    }
    if (data is! Map<String, Object?>) {
      throw const DataFormatException('Het bestand moet een JSON-object zijn.');
    }
    return data;
  }
}

// Het resultaat van het laden: de vragen en of ze van het internet komen.
class WaarIsDatData {
  final List<WaarIsDatQuestion> catQuestions; // kat: kies uit 2 plaatjes
  final List<WaarIsDatQuestion> dogQuestions; // hond: kies uit 3 plaatjes
  final bool isFromInternet;

  const WaarIsDatData({
    required this.catQuestions,
    required this.dogQuestions,
    required this.isFromInternet,
  });
}
