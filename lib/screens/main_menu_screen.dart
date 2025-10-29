// lib/screens/main_menu_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/game_screen.dart';
import 'package:flutter_application_2/services/score_service.dart';
import 'package:flutter_application_2/widgets/shared/leaderboard_dialog.dart';
import 'package:video_player/video_player.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  final ScoreService _scoreService = ScoreService();
  int _highScore = 0;
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/12345.mp4')
      ..initialize().then((_) {
        _controller.setLooping(true);
        _controller.setVolume(0);
        _controller.play();
        setState(() {});
      });
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final score = await _scoreService.getHighestScore();
    if (mounted) {
      setState(() => _highScore = score);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // 🔹 Hiển thị bảng xếp hạng
  Future<void> _showLeaderboard() async {
    final scores = await _scoreService.getHighScores();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => LeaderboardDialog(
        scores: scores,
        onClearScores: () async {
          await _scoreService.clearScores();
          _loadHighScore();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 🎥 Video nền
        if (_controller.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _controller.value.size.width,
              height: _controller.value.size.height,
              child: VideoPlayer(_controller),
            ),
          )
        else
          Container(color: Colors.black),

        // 🧡 Giao diện chính
        Material(
          color: Colors.black.withOpacity(0.4),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.restaurant_menu,
                    size: 100, color: Colors.orange),
                const SizedBox(height: 16),
                const Text(
                  'SIÊU ĐẦU BẾP 🍳',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Trở thành đầu bếp giỏi nhất!',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),

                // 🏆 Hiển thị điểm cao nhất
                if (_highScore > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0, bottom: 16.0),
                    child: ActionChip(
                      avatar: Icon(Icons.emoji_events, color: Colors.amber[800]),
                      label: Text(
                        'ĐIỂM CAO NHẤT: $_highScore',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown[800],
                        ),
                      ),
                      backgroundColor: Colors.amber[200],
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      onPressed: _showLeaderboard,
                    ),
                  )
                else
                  const SizedBox(height: 40),

                // ▶️ Nút bắt đầu
                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GameScreen()),
                    );
                    _loadHighScore();
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('BẮT ĐẦU CHƠI'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 36, vertical: 16),
                    textStyle: const TextStyle(fontSize: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ℹ️ Nút hướng dẫn
                OutlinedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Hướng dẫn'),
                        content: const Text(
                          '🍽️ Cách chơi:\n\n'
                          '1. Chọn đúng nguyên liệu cho món ăn mà khách hàng yêu cầu.\n'
                          '2. Nhấn "COOK" để nấu.\n'
                          '3. Làm nhanh trước khi hết thời gian để đạt điểm và lên cấp.\n'
                          '4. bạn cần phục phụ đủ số khách để nâng cấp.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Đã hiểu'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline),
                  label: const Text('HƯỚNG DẪN'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(height: 20),

                // 📜 Nút bảng xếp hạng (thêm mới)
                OutlinedButton.icon(
                  onPressed: _showLeaderboard,
                  icon: const Icon(Icons.leaderboard),
                  label: const Text('BẢNG XẾP HẠNG'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(height: 20),

                // 🚪 Nút thoát
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.exit_to_app),
                  label: const Text('THOÁT'),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 14),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
