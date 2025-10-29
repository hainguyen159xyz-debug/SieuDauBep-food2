// lib/widgets/game/kitchen_panel.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/models/recipe.dart';
import 'package:diacritic/diacritic.dart';

class KitchenPanel extends StatelessWidget {
  final Recipe? recipe;
  final List<Recipe>? orderRecipes;
  final double cookProgress;
  final bool isCooking;
  final VoidCallback onCookPressed;

  const KitchenPanel({
    super.key,
    required this.recipe,
    this.orderRecipes,
    required this.cookProgress,
    required this.isCooking,
    required this.onCookPressed,
  });

  // 🔸 Lấy danh sách toàn bộ nguyên liệu trong đơn hàng
  List<String> _getAllIngredients() {
    if (orderRecipes == null || orderRecipes!.isEmpty) {
      return recipe?.ingredients ?? ["-"];
    }

    final Set<String> allIngredients = {};
    for (final r in orderRecipes!) {
      allIngredients.addAll(r.ingredients);
    }
    return allIngredients.toList();
  }

  // 🔸 Xác định đường dẫn ảnh PNG của từng món ăn
  String _getDishIconPath(String name) {
    final lower = removeDiacritics(name.toLowerCase());
    if (lower.contains('pho bo')) return 'assets/phobo.png';
    if (lower.contains('mi xao')) return 'assets/mixaocarot.png';
    if (lower.contains('hamburger')) return 'assets/hamburger.png';
    if (lower.contains('tom sot bo')) return 'assets/tomsotbo.png';
    if (lower.contains('banh mi tom')) return 'assets/banhmitom.png';
    if (lower.contains('banh mi heo quay')) return 'assets/banhmiheoquay.png';
    if (lower.contains('com chien')) return 'assets/comchientrung.png';
    if (lower.contains('banh trung')) return 'assets/banhtrung.png';
    if (lower.contains('tra dao')) return 'assets/tradao.png';
    return 'assets/banhtrung.png'; // fallback nếu không khớp
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Gian bếp',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
              shadows: [
                Shadow(offset: Offset(1, 1), blurRadius: 4, color: Colors.black26),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 🧊 Khung chính hiệu ứng kính mờ
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Hiệu ứng nền mờ trong suốt
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                  ),
                  // Làm mờ nền phía sau
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const Text(
                              'Món cần làm',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                                shadows: [
                                  Shadow(
                                    offset: Offset(0.5, 0.5),
                                    blurRadius: 2,
                                    color: Colors.black26,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // 🍽️ Hiển thị các món ăn
                            if (orderRecipes != null && orderRecipes!.isNotEmpty)
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 20,
                                runSpacing: 14,
                                children: orderRecipes!.map((r) {
                                  String iconPath = _getDishIconPath(r.name);
                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.3),
                                            width: 1.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        padding: const EdgeInsets.all(6),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.asset(
                                            iconPath,
                                            width: 65,
                                            height: 65,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        r.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                          shadows: [
                                            Shadow(
                                                offset: Offset(1, 1),
                                                blurRadius: 2,
                                                color: Colors.black26),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              )
                            else
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  'Chưa có món cần làm',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.black,
                                  ),
                                ),
                              ),

                            const SizedBox(height: 10),
                            Text(
                              'Nguyên liệu: ${_getAllIngredients().join(" + ")}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                                shadows: [
                                  Shadow(
                                      offset: Offset(0.5, 0.5),
                                      blurRadius: 2,
                                      color: Colors.black45),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 🔥 Thanh tiến trình nấu ăn với hiệu ứng đẹp
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: LinearProgressIndicator(
                                    value: cookProgress,
                                    minHeight: 18,
                                    backgroundColor:
                                        Colors.white.withOpacity(0.25),
                                    color: Colors.orangeAccent,
                                  ),
                                ),
                                Text(
                                  '${(cookProgress * 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isCooking ? 'Đang nấu...' : 'Chưa nấu',
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 🍳 Nút COOK
          ElevatedButton.icon(
            onPressed: isCooking ? null : onCookPressed,
            icon: const Icon(Icons.local_fire_department, size: 22),
            label: const Text(
              'COOK',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrangeAccent,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 10,
            ),
          ),
        ],
      ),
    );
  }
}
