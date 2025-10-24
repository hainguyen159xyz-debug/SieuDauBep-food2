// lib/screens/main_menu_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/screens/game_screen.dart';
import 'package:flutter_application_2/services/score_service.dart';
import 'package:flutter_application_2/widgets/shared/leaderboard_dialog.dart';
// Đổi tên package "flutter_application_2" nếu cần

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  // Tạo 1 đối tượng ScoreService
  final ScoreService _scoreService = ScoreService();
  int _highScore = 0;

  @override
  void initState() {
    super.initState();
    _loadHighScore();
  }

  // Hàm tải điểm cao nhất
  Future<void> _loadHighScore() async {
    final score = await _scoreService.getHighestScore();
    if (mounted) {
      // Cập nhật giao diện
      setState(() {
        _highScore = score;
      });
    }
  }

  // Hàm hiển thị bảng xếp hạng
  Future<void> _showLeaderboard() async {
    final scores = await _scoreService.getHighScores();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => LeaderboardDialog(
        scores: scores,
        onClearScores: () async {
          await _scoreService.clearScores();
          _loadHighScore(); // Tải lại điểm (sẽ set _highScore = 0)
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/1234.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      // Phải bọc trong Scaffold/Material để Text không bị gạch chân vàng
      child: Material(
        color: Colors.transparent, // Bỏ viền vàng
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.restaurant_menu,
                size: 100,
                color: Colors.orange,
              ),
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

              // Hiển thị điểm cao với icon cúp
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
                      horizontal: 16,
                      vertical: 8,
                    ),
                    onPressed: _showLeaderboard, // Nhấn vào cúp cũng mở BXH
                  ),
                )
              else
                const SizedBox(height: 40), // Giữ khoảng trống nếu chưa có điểm

              ElevatedButton.icon(
                onPressed: () async {
                  // Đợi màn hình chơi game đóng lại
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GameScreen()),
                  );
                  // Khi quay về, tải lại điểm cao nhất
                  _loadHighScore();
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('BẮT ĐẦU CHƠI'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(fontSize: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Hướng dẫn'),
                      content: const Text(
                        '🍽️ Hướng dẫn chơi:\n\n'
                        '1️⃣ Chọn đúng nguyên liệu cho món ăn.\n'
                        '2️⃣ Nhấn "COOK" để nấu.\n'
                        '3️⃣ Món chính xác được thưởng điểm!',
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
                    horizontal: 32,
                    vertical: 14,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                ), // Nút này chỉ hoạt động nếu MainMenuScreen được push
                icon: const Icon(Icons.exit_to_app),
                label: const Text('THOÁT'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
