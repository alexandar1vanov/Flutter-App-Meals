import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:meal_recipes/models/category.dart';
import 'package:meal_recipes/models/meal_detail.dart';
import 'package:meal_recipes/models/meal_summary.dart';

class MealApiException implements Exception {
  const MealApiException(this.message);

  final String message;

  @override
  String toString() => 'MealApiException: $message';
}

String errorMessage(Object? error) =>
    error is MealApiException ? error.message : 'Неочекувана грешка: $error';

class MealApiService {
  MealApiService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  Future<List<Category>> fetchCategories() async {
    final json = await _get('categories.php');
    final list = json['categories'] as List<dynamic>? ?? const [];
    return list
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> fetchMealsByCategory(String category) async {
    final json = await _get('filter.php', {'c': category});
    return _meals(json).map(MealSummary.fromJson).toList();
  }

  Future<List<MealDetail>> searchMeals(String query) async {
    final json = await _get('search.php', {'s': query});
    return _meals(json).map(MealDetail.fromJson).toList();
  }

  Future<List<MealSummary>> searchMealsInCategory(
    String category,
    String query,
  ) async {
    final meals = await searchMeals(query);
    return meals
        .where((meal) => meal.category.toLowerCase() == category.toLowerCase())
        .map((meal) => meal.toSummary())
        .toList();
  }

  Future<MealDetail> fetchMealDetail(String id) async {
    final json = await _get('lookup.php', {'i': id});
    final meals = _meals(json);
    if (meals.isEmpty) {
      throw MealApiException('Рецептот со id $id не е пронајден.');
    }
    return MealDetail.fromJson(meals.first);
  }

  Future<MealDetail> fetchRandomMeal() async {
    final json = await _get('random.php');
    final meals = _meals(json);
    if (meals.isEmpty) {
      throw const MealApiException('Не е добиен рандом рецепт.');
    }
    return MealDetail.fromJson(meals.first);
  }

  void dispose() => _client.close();

  List<Map<String, dynamic>> _meals(Map<String, dynamic> json) {
    final list = json['meals'];
    if (list is! List) return const [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? query,
  ]) async {
    final uri = Uri.parse('$_baseUrl/$endpoint')
        .replace(queryParameters: query);

    final http.Response response;
    try {
      response = await _client.get(uri);
    } catch (error) {
      throw MealApiException('Нема врска со серверот ($error).');
    }

    if (response.statusCode != 200) {
      throw MealApiException('Серверот врати грешка ${response.statusCode}.');
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      throw const MealApiException('Неважечки одговор од серверот.');
    }
  }
}
