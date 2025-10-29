// lib/widgets/game/game_stats_bar.dart
import 'package:flutter/material.dart';

class GameStatsBar extends StatelessWidget {
  final int score;
  final int level;
  final int timeLeft;
  final bool isMusicOn;
  final VoidCallback onMusicToggle;
  final VoidCallback onSkip;
  final VoidCallback onReset;

  const GameStatsBar({
    super.key,
    required this.score,
    required this.level,
    required this.timeLeft,
    required this.isMusicOn,
    required this.onMusicToggle,
    required this.onSkip,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        IconButton(
          icon: Icon(
            isMusicOn ? Icons.music_note : Icons.music_off,
            color: Colors.white,
          ),
          onPressed: onMusicToggle,
        ),
        _buildStatBox('Cấp độ', '$level'),
const SizedBox(width: 12),
        _buildStatBox('Điểm', '$score'),
        const SizedBox(width: 12),
        _buildStatBox('Thời gian', '$timeLeft s'),
        const SizedBox(width: 12),
        // Thu nhỏ nút trên màn hình chật
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onSkip,
            icon: const Icon(Icons.sync, size: 16),
            label: const Text('Bỏ qua', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 248, 245, 244),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Reset', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 241, 240, 240),
            ),
          ),
        ),
      ],
    );
  }

  // Đây là hàm _buildStatBox cũ, giờ là 1 phần của widget này
  Widget _buildStatBox(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
