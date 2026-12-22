// De fouten die de app zelf kent.
// "sealed" betekent: er bestaan alleen deze drie soorten. Een switch over
// een AppException moet ze dus alle drie behandelen, anders klaagt Dart.
sealed class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() {
    return '$runtimeType: $message';
  }
}

// Het internet lukt niet: geen verbinding, timeout of een foute status.
final class NetworkException extends AppException {
  const NetworkException(super.message);
}

// De gegevens kloppen niet: geen geldige JSON, een veld ontbreekt, te groot.
final class DataFormatException extends AppException {
  const DataFormatException(super.message);
}

// Het bestand is veranderd: de SHA-256 vingerafdruk is anders.
final class IntegrityException extends AppException {
  const IntegrityException(super.message);
}
