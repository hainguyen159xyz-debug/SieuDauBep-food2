// lib/widgets/shared/leaderboard_dialog.dart
import 'package:flutter/material.dart';

class LeaderboardDialog extends StatelessWidget {
  final List<int> scores;
  final VoidCallback onClearScores;

  const LeaderboardDialog({
    super.key,
    required this.scores,
    required this.onClearScores,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Bảng Xếp Hạng 🏆'),
      content: _buildLeaderboardContent(context),
      actions: [
        TextButton(
          onPressed: () {
            onClearScores();
            Navigator.pop(context); // Đóng dialog
          },
          child: const Text('Xóa Bảng'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }

  Widget _buildLeaderboardContent(BuildContext context) {
    if (scores.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text('Chưa có điểm nào được ghi. Hãy chơi ngay!'),
      );
    }

    return SizedBox(
      width: double.maxFinite,
      height: 300, // Giới hạn chiều cao
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: scores.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Text(
              '#${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            title: Text(
              '${scores[index]} điểm',
              style: const TextStyle(fontSize: 16),
            ),
            trailing: (index == 0)
                ? const Icon(Icons.star, color: Colors.amber)
                : null,
          );
        },
      ),
    );
  }
}
