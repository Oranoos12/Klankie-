import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

// Wat de voorleesstem moet kunnen (interface).
// De schermen kennen alleen dit. In de tests gebruiken we een nep-stem
// die onthoudt wat er gezegd werd, zonder echt geluid.
abstract interface class SpeakerService {
  // Praat de stem nu? Het hamstertje beweegt dan mee.
  ValueListenable<bool> get isTalking;

  Future<void> speak(String text);
  Future<void> stop();

  // Heeft dit toestel een Nederlandse of Vlaamse stem?
  Future<bool> hasDutchVoice();
}

// Leest teksten voor in het Nederlands (extra technologie: flutter_tts).
class FlutterTtsSpeaker implements SpeakerService {
  // Snelheid. Op Android is 0.5 de normale snelheid, op iPhone ongeveer 0.5.
  // Lager = trager, zodat een kind alles goed kan volgen.
  static const double androidSpeed = 0.35;
  static const double iphoneSpeed = 0.40;

  // Toonhoogte. 1.0 is normaal, iets hoger klinkt vriendelijker.
  static const double pitch = 1.15;

  final FlutterTts tts = FlutterTts();
  final ValueNotifier<bool> talking = ValueNotifier<bool>(false);
  bool isReady = false;

  @override
  ValueListenable<bool> get isTalking => talking;

  // Stem één keer klaarzetten.
  Future<void> setUp() async {
    // Vlaamse stem als die er is, anders Nederlandse.
    bool hasFlemish = await tts.isLanguageAvailable('nl-BE') == true;
    if (hasFlemish) {
      await tts.setLanguage('nl-BE');
    } else {
      await tts.setLanguage('nl-NL');
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await tts.setSpeechRate(iphoneSpeed);
    } else {
      await tts.setSpeechRate(androidSpeed);
    }
    await tts.setPitch(pitch);
    await tts.setVolume(1.0);
    tts.setStartHandler(() {
      talking.value = true;
    });
    tts.setCompletionHandler(() {
      talking.value = false;
    });
    tts.setCancelHandler(() {
      talking.value = false;
    });
    tts.setErrorHandler((message) {
      talking.value = false;
    });
    isReady = true;
  }

  // Zonder Nederlandse stem leest het toestel de woorden met een Engelse
  // stem en klinkt alles verkeerd. Dan toont het startscherm een waarschuwing.
  @override
  Future<bool> hasDutchVoice() async {
    try {
      bool flemish = await tts.isLanguageAvailable('nl-BE') == true;
      bool dutch = await tts.isLanguageAvailable('nl-NL') == true;
      return flemish || dutch;
    } on Exception catch (error) {
      // Kunnen we het niet nagaan? Dan geen waarschuwing.
      log('Stem niet na te gaan', name: 'speaker', error: error);
      return true;
    }
  }

  @override
  Future<void> speak(String text) async {
    try {
      if (isReady == false) {
        await setUp();
      }
      await tts.stop();
      await tts.speak(text);
    } on Exception catch (error) {
      // Geen stem op dit toestel? Dan werkt de app verder zonder voorlezen.
      log('Voorlezen lukt niet', name: 'speaker', error: error);
    }
  }

  @override
  Future<void> stop() async {
    talking.value = false;
    try {
      await tts.stop();
    } on Exception catch (error) {
      log('Stoppen lukt niet', name: 'speaker', error: error);
    }
  }

  void dispose() {
    talking.dispose();
  }
}

final speakerServiceProvider = Provider<SpeakerService>((ref) {
  FlutterTtsSpeaker speaker = FlutterTtsSpeaker();
  ref.onDispose(speaker.dispose);
  return speaker;
});

// Heeft dit toestel een Nederlandse stem? Het startscherm toont anders
// een waarschuwing.
final hasDutchVoiceProvider = FutureProvider<bool>((ref) {
  return ref.watch(speakerServiceProvider).hasDutchVoice();
});
