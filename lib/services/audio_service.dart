import 'package:just_audio/just_audio.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  Future<void> playCustomSound(
    String filePath, {
    int durationSeconds = 30,
  }) async {
    try {
      if (_isPlaying) {
        await stop();
      }

      await _player.setFilePath(filePath);
      await _player.setVolume(1.0);
      await _player.setLoopMode(LoopMode.one); // Boucler jusqu'à arrêt

      _isPlaying = true;
      await _player.play();

      // Arrêter automatiquement après la durée spécifiée
      Future.delayed(Duration(seconds: durationSeconds), () {
        if (_isPlaying) {
          stop();
        }
      });
    } catch (e) {
      print('Erreur lors de la lecture audio: $e');
      _isPlaying = false;
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
      _isPlaying = false;
    } catch (e) {
      print('Erreur lors de l\'arrêt audio: $e');
    }
  }

  Future<void> dispose() async {
    await stop();
    await _player.dispose();
  }

  bool get isPlaying => _isPlaying;
}
