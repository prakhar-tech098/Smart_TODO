import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AlarmLoop {
  static AudioPlayer? _audioPlayer;

  /// Starts the alarm loop.
  /// Ensure you call [AlarmService.cancel(id)] before or immediately after calling this
  /// so the notification sound doesn't clash with this loop.
  static Future<void> start() async {
    // Prevent multiple instances running
    if (_audioPlayer != null) return;

    _audioPlayer = AudioPlayer();

    try {
      // 1. Force audio to use the Android ALARM stream
      // This ensures it plays even if 'Media' volume is muted.
      await _audioPlayer!.setAudioContext( AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: true,
          stayAwake: true,
          usageType: AndroidUsageType.alarm,
          contentType: AndroidContentType.sonification,
          audioFocus: AndroidAudioFocus.gainTransient, // Take over audio focus
        ),

      ));

      // 2. Set Loop Mode
      await _audioPlayer!.setReleaseMode(ReleaseMode.loop);

      // 3. Max Volume (1.0 is 100% of the system Alarm stream volume)
      await _audioPlayer!.setVolume(1.0);

      // 4. Play
      // Ensure 'assets/sounds/alarm.mp3' exists in pubspec.yaml
      await _audioPlayer!.play(AssetSource('sounds/alarm.mp3'));

      debugPrint("Alarm Loop Started");
    } catch (e) {
      debugPrint("Error playing alarm sound: $e");
    }
  }

  static Future<void> stop() async {
    if (_audioPlayer == null) return;

    try {
      await _audioPlayer!.stop();
      await _audioPlayer!.dispose();
    } catch (e) {
      debugPrint("Error stopping alarm: $e");
    } finally {
      _audioPlayer = null;
      debugPrint("Alarm Loop Stopped");
    }
  }
}