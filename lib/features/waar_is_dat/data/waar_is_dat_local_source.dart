import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// De vragen en plaatjes die in de app zelf zitten (assets).
// Werkt altijd, ook zonder internet (US15).
class WaarIsDatLocalSource {
  static const String localFile = 'assets/data/waar_is_dat.json';

  final AssetBundle bundle;

  const WaarIsDatLocalSource(this.bundle);

  Future<String> load() {
    return bundle.loadString(localFile);
  }

  // Zit dit plaatje in de app?
  Future<bool> imageExists(String path) async {
    try {
      await bundle.load(path);
      return true;
    } on FlutterError {
      // rootBundle geeft een FlutterError als het bestand niet bestaat.
      return false;
    } on Exception {
      return false;
    }
  }
}
