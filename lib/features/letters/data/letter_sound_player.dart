import 'dart:developer';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/features/letters/data/letters_data.dart';

// Speelt de ingesproken letters en klanken af (interface).
// Een computerstem spreekt losse klanken ("mmm", "sch") niet goed uit,
// daarom gebruiken we op het letterscherm echte opnames.
abstract interface class LetterSoundPlayer {
  Future<void> play(String letter);
  Future<void> stop();
}

// Waar het bestand staat, relatief aan de assets-map.
// Letters: audio/letters/m.wav, klanken: audio/klanken/sch.wav.
String letterSoundPath(String letter) {
  if (LettersData.isSound(letter)) {
    return 'audio/klanken/$letter.wav';
  }
  return 'audio/letters/$letter.wav';
}

// Speelt de WAV-bestanden af met audioplayers.
class AudioPlayersLetterSound implements LetterSoundPlayer {
  AudioPlayer? player;

  @override
  Future<void> play(String letter) async {
    try {
      player ??= AudioPlayer();
      await player!.stop();
      await player!.play(AssetSource(letterSoundPath(letter)));
    } on Exception catch (error) {
      // Geen geluid? Dan werkt de app gewoon verder.
      log('Klank afspelen lukt niet', name: 'letter_sound', error: error);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await player?.stop();
    } on Exception catch (error) {
      log('Klank stoppen lukt niet', name: 'letter_sound', error: error);
    }
  }

  Future<void> dispose() async {
    await player?.dispose();
  }
}

final letterSoundPlayerProvider = Provider<LetterSoundPlayer>((ref) {
  AudioPlayersLetterSound player = AudioPlayersLetterSound();
  ref.onDispose(player.dispose);
  return player;
});
