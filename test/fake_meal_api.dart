import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:meal_recipes/services/meal_api_service.dart';

/// Canned TheMealDB responses, so tests never touch the network.
class FakeMealApi {
  FakeMealApi({this.failCategories = false});

  /// When true, `categories.php` answers with HTTP 500.
  bool failCategories;

  /// Every requested URL, in order.
  final requests = <Uri>[];

  late final MealApiService service = MealApiService(
    client: MockClient(_handle),
  );

  Future<http.Response> _handle(http.Request request) async {
    final uri = request.url;
    requests.add(uri);
    final endpoint = uri.pathSegments.last;

    switch (endpoint) {
      case 'categories.php':
        if (failCategories) return http.Response('error', 500);
        return _json({'categories': categories});
      case 'filter.php':
        final category = uri.queryParameters['c'];
        return _json({
          'meals': category == 'Seafood'
              ? [
                  for (final meal in [salmon, shrimp])
                    {
                      'idMeal': meal['idMeal'],
                      'strMeal': meal['strMeal'],
                      'strMealThumb': meal['strMealThumb'],
                    },
                ]
              : null,
        });
      case 'search.php':
        final query = (uri.queryParameters['s'] ?? '').toLowerCase();
        final found = [salmon, shrimp, salmonPie]
            .where(
              (meal) =>
                  (meal['strMeal'] as String).toLowerCase().contains(query),
            )
            .toList();
        return _json({'meals': found.isEmpty ? null : found});
      case 'lookup.php':
        final id = uri.queryParameters['i'];
        final found = [
          salmon,
          shrimp,
          salmonPie,
        ].where((meal) => meal['idMeal'] == id).toList();
        return _json({'meals': found.isEmpty ? null : found});
      case 'random.php':
        return _json({
          'meals': [salmonPie],
        });
    }
    return http.Response('not found', 404);
  }

  static http.Response _json(Object body) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  static final categories = [
    {
      'idCategory': '1',
      'strCategory': 'Beef',
      'strCategoryThumb': 'https://example.com/beef.png',
      'strCategoryDescription': 'Beef is the culinary name for meat.[1]',
    },
    {
      'idCategory': '2',
      'strCategory': 'Seafood',
      'strCategoryThumb': 'https://example.com/seafood.png',
      'strCategoryDescription': 'Seafood is any form of sea life.',
    },
    {
      'idCategory': '3',
      'strCategory': 'Dessert',
      'strCategoryThumb': 'https://example.com/dessert.png',
      'strCategoryDescription': 'Dessert is a course that ends a meal.',
    },
  ];

  static final salmon = _meal(
    id: '100',
    name: 'Baked Salmon',
    category: 'Seafood',
    youtube: 'https://www.youtube.com/watch?v=abc123',
    instructions: 'STEP 1\r\nHeat the oven.\r\n\r\nSTEP 2\r\nBake the salmon.',
    ingredients: {'Salmon': '2 fillets', 'Lemon': '1', 'Salt': ''},
  );

  static final shrimp = _meal(
    id: '101',
    name: 'Garlic Shrimp',
    category: 'Seafood',
    youtube: '',
    instructions: 'Fry the shrimp with garlic.',
    ingredients: {'Shrimp': '300g', 'Garlic': '3 cloves'},
  );

  /// Matches the "salmon" search but belongs to another category.
  static final salmonPie = _meal(
    id: '200',
    name: 'Salmon Pie',
    category: 'Pie',
    youtube: 'https://www.youtube.com/watch?v=pie42',
    instructions: 'Make the pie.',
    ingredients: {'Salmon': '200g', 'Pastry': '1 sheet'},
  );

  static Map<String, dynamic> _meal({
    required String id,
    required String name,
    required String category,
    required String youtube,
    required String instructions,
    required Map<String, String> ingredients,
  }) {
    final json = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strCategory': category,
      'strArea': 'Test',
      'strInstructions': instructions,
      'strMealThumb': 'https://example.com/$id.jpg',
      'strTags': 'Fish, Quick',
      'strYoutube': youtube,
    };
    final entries = ingredients.entries.toList();
    for (var i = 1; i <= 20; i++) {
      final entry = i <= entries.length ? entries[i - 1] : null;
      json['strIngredient$i'] = entry?.key ?? (i < 16 ? '' : null);
      json['strMeasure$i'] = entry?.value ?? (i < 16 ? ' ' : null);
    }
    return json;
  }
}
