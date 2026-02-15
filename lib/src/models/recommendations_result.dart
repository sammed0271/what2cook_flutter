import 'dart:convert';

class Recipe {
  final String name;
  final List<String> ingredients;
  final String instructions;
  final int prepTime;
  final int cookTime;
  final int totalTime;
  final String servings;
  final String cuisine;
  final String diet;
  final double similarityScore;

  Recipe({
    required this.name,
    required this.ingredients,
    required this.instructions,
    required this.prepTime,
    required this.cookTime,
    required this.totalTime,
    required this.servings,
    required this.cuisine,
    required this.diet,
    required this.similarityScore,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      name: json['recipe_name'] ?? 'Unknown Recipe',
      // Splits the comma-separated string into a list for easier UI rendering
      ingredients: (json['translated_ingredients'] as String? ?? '').split(','),
      instructions: json['instructions'] ?? '',
      prepTime: json['prep_time'] ?? 0,
      cookTime: json['cook_time'] ?? 0,
      totalTime: json['total_time'] ?? 0,
      servings: json['servings']?.toString() ?? '0',
      cuisine: json['cuisine'] ?? 'Unknown',
      diet: json['diet'] ?? 'Unknown',
      similarityScore: (json['similarity_score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RecommendationsResult {
  final Map<String, dynamic> rawData;
  final List<String> detectedVegetables;
  final List<Recipe> recipes;

  const RecommendationsResult({
    required this.rawData,
    required this.detectedVegetables,
    required this.recipes,
  });

  factory RecommendationsResult.fromJson(Map<String, dynamic> json) {
    // Safely parse detected_vegetables list
    final List<dynamic> vegList =
        json['detected_vegetables'] as List<dynamic>? ?? [];

    // Safely parse top_3_recipes list into Recipe objects
    final List<dynamic> recipeList =
        json['top_3_recipes'] as List<dynamic>? ?? [];

    return RecommendationsResult(
      rawData: json,
      detectedVegetables: vegList.map((v) => v.toString()).toList(),
      recipes: recipeList
          .map((r) => Recipe.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Returns the raw JSON as a formatted string for debugging
  String get prettyRawJson =>
      const JsonEncoder.withIndent('  ').convert(rawData);
}
