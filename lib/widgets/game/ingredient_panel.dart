// lib/widgets/game/ingredient_panel.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_2/widgets/game/ingredient_button.dart'; // Đổi tên package nếu cần

class IngredientPanel extends StatelessWidget {
  final List<Map<String, String>> ingredientCatalog;
  final List<String> pickedIngredients;
  final Function(String) onTogglePick;

  const IngredientPanel({
    super.key,
    required this.ingredientCatalog,
    required this.pickedIngredients,
    required this.onTogglePick,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nguyên liệu',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 3.6, // Tỉ lệ cho nút
              children: ingredientCatalog.map((m) {
                final name = m['id']!;
                final icon = m['icon']!; // Lấy icon trực tiếp
                return IngredientButton(
                  name: name,
                  icon: icon,
                  isPicked: pickedIngredients.contains(name),
                  onTap: () => onTogglePick(name),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Đã chọn: ${pickedIngredients.join(" + ")}',
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
