// lib/widgets/game/customer_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_2/models/mood.dart'; // Đổi tên package nếu cần

class CustomerCard extends StatelessWidget {
  final Mood mood;
  final String recipeName;
  final String recipeIngredients;
  final double width;

  const CustomerCard({
    super.key,
    required this.mood,
    required this.recipeName,
    required this.recipeIngredients,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(10),
        width: width,
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.orange.shade200,
              child: Text(
                moodEmoji(mood),
                style: const TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Khách hàng',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    recipeName,
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Yêu cầu: $recipeIngredients',
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
