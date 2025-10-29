// lib/models/score_entry.dart
// Dùng để chuyển đổi sang JSON

class ScoreEntry {
  final int score;
  final DateTime timestamp; // Thời gian lưu điểm

  ScoreEntry({required this.score, required this.timestamp});

  // Chuyển đối tượng thành Map (để lưu thành JSON string)
  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'timestamp': timestamp.millisecondsSinceEpoch, // Lưu dạng số mili giây
    };
  }

  // Tạo đối tượng từ Map (đọc từ JSON string đã giải mã)
  factory ScoreEntry.fromJson(Map<String, dynamic> json) {
    return ScoreEntry(
      score: json['score'] as int? ?? 0,
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        json['timestamp'] as int? ?? 0,
      ),
    );
  }

  // Để dễ xem khi in ra console
  @override
  String toString() {
    return 'ScoreEntry(score: $score, timestamp: $timestamp)';
  }
}