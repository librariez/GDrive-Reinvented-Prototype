import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'feedback_sound_player_stub.dart'
    if (dart.library.js_interop) 'feedback_sound_player_web.dart'
    as sound_player;

class FeedbackSound {
  static bool _isPrepared = false;
  static bool _isPreparing = false;
  static Future<void> _playQueue = Future.value();
  static DateTime? _lastPlayTime;

  static void initialize() => sound_player.initialize();

  static Future<void> prepare() async {
    if (_isPrepared || _isPreparing) return;

    _isPreparing = true;
    try {
      await sound_player.prime();
      _isPrepared = true;
    } catch (error, stackTrace) {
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

  static Future<void> play({bool success = true}) {
    _playQueue = _playQueue.catchError((_) {}).then((_) async {
      final now = DateTime.now();
      if (_lastPlayTime != null &&
          now.difference(_lastPlayTime!) < const Duration(milliseconds: 120)) {
        return;
      }
      _lastPlayTime = now;

      try {
        await sound_player.play(success ? 'chime.mp3' : 'error.mp3');
      } catch (error, stackTrace) {
        final message = error.toString();
        if (message.contains('AbortError')) {
          return;
        }
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'audio feedback',
            context: ErrorDescription('while playing upload feedback audio'),
          ),
        );
        try {
          await SystemSound.play(SystemSoundType.alert);
        } catch (_) {}
      }

      try {
        await (success
            ? HapticFeedback.mediumImpact()
            : HapticFeedback.heavyImpact());
      } catch (_) {}
    });

    return _playQueue;
  }
}