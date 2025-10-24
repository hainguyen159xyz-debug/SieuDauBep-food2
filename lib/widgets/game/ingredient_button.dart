// lib/widgets/game/ingredient_button.dart
import 'package:flutter/material.dart';

class IngredientButton extends StatelessWidget {
  final String name;
  final String icon;
  final bool isPicked;
  final VoidCallback onTap;

  const IngredientButton({
    super.key,
    required this.name,
    required this.icon,
    required this.isPicked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isPicked ? Colors.green.shade200 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isPicked ? Colors.green.shade700 : Colors.grey.shade300,
          ),
          boxShadow: isPicked
              ? [
                  BoxShadow(
                    color: Colors.green.shade100,
                    blurRadius: 6,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            // Cho phép tên nguyên liệu xuống dòng nếu quá dài
            Flexible(
              child: Text(
                name,
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isPicked) const SizedBox(width: 6),
            if (isPicked)
              const Icon(Icons.check_circle, size: 18, color: Colors.green),
          ],
        ),
      ),
    );
  }
}
