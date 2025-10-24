// lib/services/score_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  static const String _highScoreKey = 'highScores';

  // Lấy danh sách điểm, sắp xếp từ cao đến thấp
  Future<List<int>> getHighScores() async {
    final prefs = await SharedPreferences.getInstance();
    final scoreStrings = prefs.getStringList(_highScoreKey) ?? [];
    final scores = scoreStrings.map((s) => int.tryParse(s) ?? 0).toList();
    scores.sort((a, b) => b.compareTo(a)); // Sắp xếp cao -> thấp
    return scores;
  }

  // Lấy điểm cao nhất
  Future<int> getHighestScore() async {
    final scores = await getHighScores();
    return scores.isNotEmpty ? scores.first : 0;
  }

  // Lưu điểm mới
  Future<void> saveScore(int score) async {
    if (score <= 0) return; // Không lưu điểm 0

    final prefs = await SharedPreferences.getInstance();
    // Lấy danh sách cũ, hoặc tạo mới nếu chưa có
    final scores = (prefs.getStringList(_highScoreKey) ?? []);
    scores.add(score.toString());
    await prefs.setStringList(_highScoreKey, scores);
  }

  // Xóa bảng xếp hạng
  Future<void> clearScores() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_highScoreKey);
  }
}
