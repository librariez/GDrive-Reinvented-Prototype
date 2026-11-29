import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Audio + haptic cue helper (KATHLEEN).
/// Needs assets/sounds/chime.mp3 and assets/sounds/error.mp3 declared in pubspec.yaml.
/// Falls back to the system alert sound if the asset/player fails.
class FeedbackSound {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> play({bool success = true}) async {
    try {
      await _player.stop();
      await _player.play(
        AssetSource(success ? 'sounds/chime.mp3' : 'sounds/error.mp3'),
      );
    } catch (_) {
      SystemSound.play(SystemSoundType.alert);
    }
    success ? HapticFeedback.mediumImpact() : HapticFeedback.heavyImpact();
  }
}
