import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Audio + haptic cue helper (KATHLEEN).
/// Needs assets/chime.mp3 and assets/error.mp3 declared in pubspec.yaml.
/// Falls back to the system alert sound if the asset/player fails.
class FeedbackSound {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> play({bool success = true}) async {
    try {
      await _player.stop();
      await _player.play(
        AssetSource(success ? 'chime.mp3' : 'error.mp3'),
      );
    } catch (_) {
      await SystemSound.play(SystemSoundType.alert);
    }
    await (success
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.heavyImpact());
  }
}
