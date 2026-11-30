import 'package:audioplayers/audioplayers.dart';

final AudioPlayer _player = AudioPlayer()..audioCache.prefix = 'lib/assets/';
final Future<void> _releaseModeReady = _player.setReleaseMode(ReleaseMode.stop);

void initialize() {}

Future<void> prime() async {
  await _releaseModeReady;
  await _player.setVolume(0);
  await _player.play(AssetSource('chime.mp3'), position: Duration.zero);
  await _player.stop();
  await _player.setVolume(1);
}

Future<void> play(String assetName) async {
  await _releaseModeReady;
  await _player.stop();
  await _player.play(AssetSource(assetName), position: Duration.zero);
}
