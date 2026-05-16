import 'package:audioplayers/audioplayers.dart';

class AudioService {
  AudioService() : _player = AudioPlayer();

  final AudioPlayer _player;

  Future<void> startAlarmLoop() async {
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(AssetSource('sounds/alarm.wav'));
  }

  Future<void> stopAlarm() async {
    await _player.stop();
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
