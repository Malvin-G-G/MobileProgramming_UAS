import 'package:audioplayers/audioplayers.dart';

class SoundService {
  SoundService._();

  static Future<void> play(String name) async {
    try {
      final player = AudioPlayer();
      player.onPlayerComplete.listen((_) => player.dispose());
      await player.play(AssetSource('sound/$name.wav'));
    } catch (_) {}
  }
}
