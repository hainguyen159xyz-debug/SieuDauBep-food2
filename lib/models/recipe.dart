// lib/models/recipe.dart
class Recipe {
  final String name;
  final List<String> ingredients;
  final Duration cookTime;
  final int score;

  const Recipe({
    required this.name,
    required this.ingredients,
    required this.cookTime,
    required this.score,
  });
}
