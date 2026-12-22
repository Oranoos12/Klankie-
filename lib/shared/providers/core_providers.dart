import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Providers voor dingen van buitenaf (opslag, internet, assets).
// Een scherm of repository vraagt ze op met ref.watch(...).
// In de tests vervangen we ze met overrides: een nep-internet of lege opslag.

// De opslag op het toestel. SharedPreferences.getInstance() is asynchroon,
// daarom laden we het één keer in main() en geven we het door met een override.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider moet in main() overschreven worden.',
  );
});

// Eén HTTP-client voor de hele app. Wordt gesloten als de app stopt.
final httpClientProvider = Provider<http.Client>((ref) {
  http.Client client = http.Client();
  ref.onDispose(client.close);
  return client;
});

// De bestanden in de app zelf (assets/...).
final assetBundleProvider = Provider<AssetBundle>((ref) {
  return rootBundle;
});
