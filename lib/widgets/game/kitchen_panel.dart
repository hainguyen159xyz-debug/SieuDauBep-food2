// lib/widgets/game/kitchen_panel.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_2/models/recipe.dart'; // Đổi tên package nếu cần

class KitchenPanel extends StatelessWidget {
  final Recipe? recipe;
  final double cookProgress;
  final bool isCooking;
  final VoidCallback onCookPressed;

  const KitchenPanel({
    super.key,
    required this.recipe,
    required this.cookProgress,
    required this.isCooking,
    required this.onCookPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            'Gian bếp',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                width: double.infinity,
                // Dùng SingleChildScrollView để tránh lỗi tràn khi mở bàn phím (nếu có)
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Text(
                        'Món cần làm',
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                      const SizedBox(height: 12),
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.orange.shade100,
                        child: Text(
                          recipe != null ? recipe!.name.split(' ').first : '-',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        recipe?.name ?? '-',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Nguyên liệu: ${recipe?.ingredients.join(" + ") ?? "-"}',
                      ),
                      const SizedBox(height: 14),
                      LinearProgressIndicator(value: cookProgress),
                      const SizedBox(height: 10),
                      Text(
                        isCooking ? 'Đang nấu...' : 'Chưa nấu',
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: isCooking ? null : onCookPressed,
            icon: const Icon(Icons.local_fire_department, size: 22),
            label: const Text(
              'COOK',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
