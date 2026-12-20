import 'package:meal_recipes/models/ingredient.dart';
import 'package:meal_recipes/models/meal_summary.dart';

class MealDetail {
  const MealDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnailUrl,
    required this.ingredients,
    this.youtubeUrl,
    this.tags = const [],
  });

  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnailUrl;
  final List<Ingredient> ingredients;

  final String? youtubeUrl;
  final List<String> tags;

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String? ?? '').trim();
      if (name.isEmpty) continue;
      final measure = (json['strMeasure$i'] as String? ?? '').trim();
      ingredients.add(Ingredient(name: name, measure: measure));
    }

    final youtube = (json['strYoutube'] as String? ?? '').trim();
    final tags = (json['strTags'] as String? ?? '')
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();

    return MealDetail(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? json['strCountry'] as String? ?? '',
      instructions: (json['strInstructions'] as String? ?? '').trim(),
      thumbnailUrl: json['strMealThumb'] as String? ?? '',
      ingredients: ingredients,
      youtubeUrl: youtube.isEmpty ? null : youtube,
      tags: tags,
    );
  }

  List<String> get instructionSteps => instructions
      .split(RegExp(r'\r?\n'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .where((line) => !_stepLabel.hasMatch(line))
      .toList();

  static final _stepLabel = RegExp(
    r'^(step\s*)?\d+[.):]?$',
    caseSensitive: false,
  );

  MealSummary toSummary() =>
      MealSummary(id: id, name: name, thumbnailUrl: thumbnailUrl);
}
