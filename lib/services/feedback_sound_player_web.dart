import 'dart:js_interop';

import 'package:web/web.dart' as web;

final Map<String, web.HTMLAudioElement> _players = {};

void initialize() {
  for (final assetName in ['chime.mp3', 'error.mp3']) {
    _players.putIfAbsent(assetName, () {
      final audio = web.HTMLAudioElement()
        ..src = Uri.base.resolve('assets/assets/$assetName').toString()
        ..preload = 'auto';
      audio.load();
      return audio;
    });
  }
}

Future<void> prime() async {
  initialize();
  final audio = _players['chime.mp3']!
    ..muted = true
    ..currentTime = 0;
  final playback = audio.play().toDart;
  await playback;
  audio
    ..pause()
    ..currentTime = 0
    ..muted = false;
}

Future<void> play(String assetName) async {
  initialize();
  final audio = _players[assetName];
  if (audio == null) {
    throw ArgumentError.value(assetName, 'assetName', 'Unknown feedback sound');
  }
  audio
    ..muted = false
    ..currentTime = 0;
  await audio.play().toDart;
}
