// lib/models/mood.dart
enum Mood { normal, happy, angry }

// Hàm tiện ích đi kèm với Mood
String moodEmoji(Mood m) {
  switch (m) {
    case Mood.happy:
      return '😄';
    case Mood.angry:
      return '😡';
    case Mood.normal:
      return '😐';
  }
}
