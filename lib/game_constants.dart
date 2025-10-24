// lib/game_constants.dart
import 'package:flutter_application_2/models/recipe.dart'; // Đổi tên package nếu cần

// Hằng số thời gian
const Duration cookShort = Duration(seconds: 1);
const Duration cookMedium = Duration(seconds: 2);
const Duration cookLong = Duration(seconds: 3);

// Danh mục nguyên liệu
final List<Map<String, String>> ingredientCatalog = [
  {'id': 'Mì', 'icon': '🍜'},
  {'id': 'Trứng', 'icon': '🥚'},
  {'id': 'Thịt', 'icon': '🍖'},
  {'id': 'Rau', 'icon': '🥬'},
  {'id': 'Tôm', 'icon': '🍤'},
  {'id': 'Cà rốt', 'icon': '🥕'},
  {'id': 'Bánh mì', 'icon': '🍞'},
  {'id': 'Sữa', 'icon': '🥛'},
  {'id': 'Đường', 'icon': '🧂'},
  {'id': 'Cơm', 'icon': '🍚'},
  {'id': 'Trà', 'icon': '🍵'},
  {'id': 'Đào ngâm', 'icon': '🍑'},
  {'id': 'Phở', 'icon': '🍜'},
];

// Danh sách công thức
final List<Recipe> recipesPool = [
  Recipe(
    name: 'Phở Bò',
    ingredients: ['Phở', 'Thịt', 'Rau'],
    cookTime: cookLong,
    score: 12,
  ),
  Recipe(
    name: 'Cơm Chiên Trứng',
    ingredients: ['Cơm', 'Trứng', 'Rau'],
    cookTime: cookMedium,
    score: 10,
  ),
  Recipe(
    name: 'Trà đào',
    ingredients: ['Trà', 'Đường', 'Đào ngâm'],
    cookTime: cookShort,
    score: 8,
  ),
  Recipe(
    name: 'Bánh Mì Tôm',
    ingredients: ['Bánh mì', 'Tôm', 'Rau'],
    cookTime: cookMedium,
    score: 11,
  ),
  Recipe(
    name: 'Mì Xào Cà Rốt',
    ingredients: ['Mì', 'Cà rốt', 'Rau'],
    cookTime: cookMedium,
    score: 9,
  ),
];
