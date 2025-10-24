// lib/services/audio_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  final AudioPlayer _bgMusicPlayer = AudioPlayer();
  bool _isMusicOn = true;

  // Cho phép bên ngoài đọc trạng thái, nhưng không cho thay đổi
  bool get isMusicOn => _isMusicOn;

  Future<void> playBackgroundMusic() async {
    if (!_isMusicOn) return; // Không phát nếu đang tắt

    final candidates = ['nhac.wav', 'nhac.mp3', 'bg_music.mp3'];
    for (final name in candidates) {
      try {
        await _bgMusicPlayer.setReleaseMode(ReleaseMode.loop);
        await _bgMusicPlayer.setVolume(1.0);
        await _bgMusicPlayer.play(AssetSource(name));
        debugPrint('AudioService: Đã phát $name');
        return; // Phát thành công thì thoát
      } catch (e) {
        debugPrint('AudioService: Không thể phát asset "$name": $e');
      }
    }
  }

  Future<void> stopBackgroundMusic() async {
    try {
      await _bgMusicPlayer.stop();
      debugPrint('AudioService: Nhạc đã dừng');
    } catch (e) {
      debugPrint("AudioService: Không thể dừng nhạc: $e");
    }
  }

  // Hàm để bật/tắt nhạc
  void toggleMusic() {
    _isMusicOn = !_isMusicOn;
    if (_isMusicOn) {
      playBackgroundMusic();
    } else {
      stopBackgroundMusic();
    }
  }

  // Hàm dọn dẹp
  void dispose() {
    _bgMusicPlayer.dispose();
  }
}
