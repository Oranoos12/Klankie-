import 'package:flutter/services.dart';

// Controleert de voornaam van het kind.
// We bewaren zo weinig mogelijk: alleen een korte voornaam, geen cijfers,
// geen tekens zoals < > / die in een tekst of een link problemen geven.
class NameValidator {
  static const int maxLength = 20;

  // Letters uit elke taal (ook é, ë, ç, ...), een spatie, een koppelteken
  // en een apostrof. Bv. "Zoë", "Anne-Sophie", "D'Andre".
  static final RegExp allowedCharacter = RegExp(r"[\p{L} '\-]", unicode: true);

  // De hele naam: begint met een letter, daarna alleen toegelaten tekens.
  static final RegExp validName = RegExp(r"^\p{L}[\p{L} '\-]*$", unicode: true);

  static bool isValid(String name) {
    return name.length <= maxLength && validName.hasMatch(name);
  }

  // Maakt de naam netjes: spaties vooraan en achteraan weg,
  // dubbele spaties worden één spatie.
  static String clean(String name) {
    return name.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  // Voor het tekstveld: andere tekens kan het kind niet eens typen.
  static List<TextInputFormatter> inputFormatters() {
    return [
      FilteringTextInputFormatter.allow(allowedCharacter),
      LengthLimitingTextInputFormatter(maxLength),
    ];
  }
}
