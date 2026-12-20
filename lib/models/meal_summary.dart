/// A short meal entry (id, name, image), as returned by `filter.php`.
class MealSummary {
  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
  });

  final String id;
  final String name;
  final String thumbnailUrl;

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['idMeal'] as String? ?? '',
      name: json['strMeal'] as String? ?? '',
      thumbnailUrl: json['strMealThumb'] as String? ?? '',
    );
  }
}
