import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/app.dart';
import 'package:klankie/shared/providers/core_providers.dart';

// Startpunt van de app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // De opslag één keer laden. Daarna kan elke repository meteen lezen.
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // ProviderScope bewaart alle providers van Riverpod.
  // Met overrides geven we de geladen opslag door.
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const KlankieApp(),
    ),
  );
}
