import 'package:audioplayers/audioplayers.dart';

class AudioService {
  AudioService() : _player = AudioPlayer();

  final AudioPlayer _player;
  bool _alarmPlaying = false;
  bool _disposed = false;

  Future<void> startAlarmLoop() async {
    if (_disposed || _alarmPlaying) return;
    _alarmPlaying = true;
    try {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource('sounds/alarm.wav'));
    } catch (_) {
      _alarmPlaying = false;
    }
  }

  Future<void> stopAlarm() async {
    if (_disposed) return;
    _alarmPlaying = false;
    try {
      await _player.stop();
    } catch (_) {
      // Permission or platform errors should not crash the app.
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _alarmPlaying = false;
    try {
      await _player.stop();
      await _player.dispose();
    } catch (_) {
      // Best-effort cleanup.
    }
  }
}
