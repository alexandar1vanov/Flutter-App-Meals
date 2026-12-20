import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:meal_recipes/models/category.dart';
import 'package:meal_recipes/models/meal_detail.dart';
import 'package:meal_recipes/services/meal_api_service.dart';
import 'package:meal_recipes/widgets/youtube_link_card.dart';

import 'fake_meal_api.dart';

void main() {
  group('models', () {
    test('Category drops the [n] references from the description', () {
      final category = Category.fromJson(FakeMealApi.categories.first);
      expect(category.name, 'Beef');
      expect(category.cleanDescription, 'Beef is the culinary name for meat.');
    });

    test('MealDetail reads the non-empty ingredients with measures', () {
      final meal = MealDetail.fromJson(FakeMealApi.salmon);
      expect(meal.ingredients.map((i) => i.name), ['Salmon', 'Lemon', 'Salt']);
      expect(meal.ingredients.map((i) => i.measure), ['2 fillets', '1', '']);
      expect(meal.tags, ['Fish', 'Quick']);
      expect(meal.youtubeUrl, 'https://www.youtube.com/watch?v=abc123');
    });

    test('MealDetail has no YouTube link when the field is empty', () {
      expect(MealDetail.fromJson(FakeMealApi.shrimp).youtubeUrl, isNull);
    });

    test('instruction steps skip blank lines and "STEP n" labels', () {
      final meal = MealDetail.fromJson(FakeMealApi.salmon);
      expect(meal.instructionSteps, ['Heat the oven.', 'Bake the salmon.']);
    });

    test('YouTube video id is read from watch and short links', () {
      expect(
        YoutubeLinkCard.videoId('https://www.youtube.com/watch?v=4aZr5hZXP_s'),
        '4aZr5hZXP_s',
      );
      expect(YoutubeLinkCard.videoId('https://youtu.be/xyz'), 'xyz');
    });
  });

  group('MealApiService', () {
    test('calls the TheMealDB endpoints with the right parameters', () async {
      final fake = FakeMealApi();
      final api = fake.service;

      expect(await api.fetchCategories(), hasLength(3));
      expect(await api.fetchMealsByCategory('Seafood'), hasLength(2));
      expect((await api.fetchMealDetail('101')).name, 'Garlic Shrimp');
      expect((await api.fetchRandomMeal()).name, 'Salmon Pie');

      expect(fake.requests.map((uri) => uri.toString()), [
        'https://www.themealdb.com/api/json/v1/1/categories.php',
        'https://www.themealdb.com/api/json/v1/1/filter.php?c=Seafood',
        'https://www.themealdb.com/api/json/v1/1/lookup.php?i=101',
        'https://www.themealdb.com/api/json/v1/1/random.php',
      ]);
    });

    test('search in a category keeps only meals of that category', () async {
      final api = FakeMealApi().service;
      final all = await api.searchMeals('salmon');
      expect(all.map((m) => m.name), ['Baked Salmon', 'Salmon Pie']);

      final seafood = await api.searchMealsInCategory('Seafood', 'salmon');
      expect(seafood.map((m) => m.name), ['Baked Salmon']);
    });

    test('"meals": null means no results', () async {
      final api = FakeMealApi().service;
      expect(await api.searchMeals('nothing'), isEmpty);
      expect(await api.fetchMealsByCategory('Unknown'), isEmpty);
      expect(api.fetchMealDetail('999'), throwsA(isA<MealApiException>()));
    });

    test('HTTP errors and broken JSON become MealApiException', () async {
      final api500 = MealApiService(
        client: MockClient((_) async => http.Response('oops', 500)),
      );
      expect(api500.fetchCategories(), throwsA(isA<MealApiException>()));

      final apiBadJson = MealApiService(
        client: MockClient((_) async => http.Response('<html>', 200)),
      );
      expect(apiBadJson.fetchCategories(), throwsA(isA<MealApiException>()));

      final apiOffline = MealApiService(
        client: MockClient((_) async => throw Exception('offline')),
      );
      expect(apiOffline.fetchCategories(), throwsA(isA<MealApiException>()));
    });
  });
}
