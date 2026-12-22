// Hulpmiddelen voor de tests: nep-versies van de stem, het geluid en het
// internet, en een functie die een scherm in een ProviderScope zet.
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:klankie/app.dart';
import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/shared/widgets/flying_star.dart';
import 'package:klankie/features/letters/data/letter_sound_player.dart';
import 'package:klankie/features/progress/data/shared_prefs_progress_repository.dart';
import 'package:klankie/features/progress/domain/progress_repository.dart';
import 'package:klankie/shared/providers/core_providers.dart';
import 'package:klankie/shared/services/speaker_service.dart';

// Een stem die niets zegt, maar onthoudt wat ze moest zeggen.
class FakeSpeaker implements SpeakerService {
  final ValueNotifier<bool> talking = ValueNotifier<bool>(false);
  final List<String> spoken = [];

  String get lastText => spoken.isEmpty ? '' : spoken.last;

  @override
  ValueListenable<bool> get isTalking => talking;

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<bool> hasDutchVoice() async {
    return true;
  }
}

// Een speler die niets afspeelt, maar onthoudt welk bestand het was.
class FakeLetterSound implements LetterSoundPlayer {
  String lastPath = '';

  @override
  Future<void> play(String letter) async {
    lastPath = letterSoundPath(letter);
  }

  @override
  Future<void> stop() async {}
}

// Een internet dat altijd "404 niet gevonden" antwoordt.
http.Client offlineClient() {
  return MockClient((request) async {
    return http.Response('niet gevonden', 404);
  });
}

// De nep-onderdelen van één test.
class TestDeps {
  final FakeSpeaker speaker = FakeSpeaker();
  final FakeLetterSound letterSound = FakeLetterSound();
  late SharedPreferences prefs;

  ProgressRepository get progress => SharedPrefsProgressRepository(prefs);

  // Zet de opslag klaar met deze waarden en geeft de overrides terug.
  Future<List<Override>> overrides({
    Map<String, Object> savedValues = const {},
    http.Client? client,
  }) async {
    SharedPreferences.setMockInitialValues(savedValues);
    prefs = await SharedPreferences.getInstance();
    return [
      sharedPreferencesProvider.overrideWithValue(prefs),
      speakerServiceProvider.overrideWithValue(speaker),
      letterSoundPlayerProvider.overrideWithValue(letterSound),
      httpClientProvider.overrideWithValue(client ?? offlineClient()),
    ];
  }

  // Zet een scherm in de app met nep-onderdelen. Het scherm staat op een
  // eigen test-adres, met alle echte routes erbij: zo werkt context.push
  // naar een ander scherm ook in de test. Standaard heet het kind "Eyad".
  Future<Widget> wrap(
    Widget screen, {
    Map<String, Object> savedValues = const {'name': 'Eyad'},
  }) async {
    GoRouter router = GoRouter(
      initialLocation: '/test',
      routes: [
        GoRoute(path: '/test', builder: (context, state) => screen),
        ...appRoutes,
      ],
    );
    return ProviderScope(
      overrides: await overrides(savedValues: savedValues),
      child: MaterialApp.router(
        theme: appTheme(),
        routerConfig: router,
        builder: (context, child) => TapTracker(child: child!),
      ),
    );
  }

  // De hele app met nep-onderdelen.
  Future<Widget> app({
    Map<String, Object> savedValues = const {'name': 'Eyad'},
  }) async {
    return ProviderScope(
      overrides: await overrides(savedValues: savedValues),
      child: const KlankieApp(),
    );
  }
}

// Een ProviderContainer met nep-onderdelen: om controllers en providers
// te testen zonder een scherm te tekenen.
Future<ProviderContainer> testContainer(
  TestDeps deps, {
  Map<String, Object> savedValues = const {'name': 'Eyad'},
}) async {
  ProviderContainer container = ProviderContainer(
    overrides: await deps.overrides(savedValues: savedValues),
  );
  return container;
}
