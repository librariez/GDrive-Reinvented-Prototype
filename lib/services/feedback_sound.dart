import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'feedback_sound_player_stub.dart'
    if (dart.library.js_interop) 'feedback_sound_player_web.dart'
    as sound_player;

class FeedbackSound {
  static bool _isPrepared = false;
  static bool _isPreparing = false;

  static void initialize() => sound_player.initialize();

  static Future<void> prepare() async {
    if (_isPrepared || _isPreparing) return;

    _isPreparing = true;
    try {
      await sound_player.prime();
      _isPrepared = true;
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'audio feedback',
          context: ErrorDescription('while preparing upload feedback audio'),
        ),
      );
    } finally {
      _isPreparing = false;
    }
  }

  static Future<void> play({bool success = true}) async {
    try {
      final playback = sound_player.play(success ? 'chime.mp3' : 'error.mp3');
      await playback;
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'audio feedback',
          context: ErrorDescription('while playing upload feedback audio'),
        ),
      );
      await SystemSound.play(SystemSoundType.alert);
    }

    await (success
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.heavyImpact());
  }
}
