import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/main.dart';
import 'package:meal_recipes/widgets/category_card.dart';
import 'package:meal_recipes/widgets/meal_grid_tile.dart';
import 'package:meal_recipes/widgets/youtube_link_card.dart';

import 'fake_meal_api.dart';

Future<FakeMealApi> _startApp(WidgetTester tester, {bool fail = false}) async {
  final fake = FakeMealApi(failCategories: fail);
  await tester.pumpWidget(MealRecipesApp(api: fake.service));
  await tester.pumpAndSettle();
  return fake;
}

Future<void> _openSeafood(WidgetTester tester) async {
  await tester.tap(find.text('Seafood'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home screen lists category cards with name and description', (
    tester,
  ) async {
    await _startApp(tester);

    expect(find.text('Категории на јадења'), findsOneWidget);
    expect(find.byType(CategoryCard), findsNWidgets(3));
    expect(find.text('Seafood'), findsOneWidget);
    expect(find.text('Seafood is any form of sea life.'), findsOneWidget);
    expect(find.byTooltip('Рандом рецепт на денот'), findsOneWidget);
  });

  testWidgets('category search filters the cards', (tester) async {
    await _startApp(tester);

    await tester.enterText(find.byType(TextField), 'dess');
    await tester.pump();
    expect(find.byType(CategoryCard), findsOneWidget);
    expect(find.text('Dessert'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.byType(CategoryCard), findsNothing);
    expect(find.text('Нема категории за „zzz“.'), findsOneWidget);
  });

  testWidgets('a failed load shows an error with a working retry button', (
    tester,
  ) async {
    final fake = await _startApp(tester, fail: true);
    expect(find.text('Настана грешка'), findsOneWidget);

    fake.failCategories = false;
    await tester.tap(find.text('Обиди се повторно'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryCard), findsNWidgets(3));
  });

  testWidgets('tapping a category opens its meals in a grid', (tester) async {
    await _startApp(tester);
    await _openSeafood(tester);

    expect(find.text('2 јадења'), findsOneWidget);
    expect(find.byType(MealGridTile), findsNWidgets(2));
    expect(find.text('Baked Salmon'), findsOneWidget);
    expect(find.text('Garlic Shrimp'), findsOneWidget);
  });

  testWidgets('meal search uses search.php and keeps the category only', (
    tester,
  ) async {
    final fake = await _startApp(tester);
    await _openSeafood(tester);

    await tester.enterText(find.byType(TextField), 'salmon');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      fake.requests.last.toString(),
      'https://www.themealdb.com/api/json/v1/1/search.php?s=salmon',
    );
    // "Salmon Pie" also matches, but it is not a Seafood meal.
    expect(find.byType(MealGridTile), findsOneWidget);
    expect(find.text('Baked Salmon'), findsOneWidget);
    expect(find.text('Salmon Pie'), findsNothing);

    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Нема јадења од Seafood за „pizza“.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.byType(MealGridTile), findsNWidgets(2));
  });

  testWidgets('tapping a meal opens the full recipe', (tester) async {
    final fake = await _startApp(tester);
    await _openSeafood(tester);

    await tester.tap(find.text('Baked Salmon'));
    await tester.pumpAndSettle();

    expect(
      fake.requests.last.toString(),
      'https://www.themealdb.com/api/json/v1/1/lookup.php?i=100',
    );
    expect(find.text('Baked Salmon'), findsOneWidget);
    expect(find.text('Состојки'), findsOneWidget);
    expect(find.text('2 fillets'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Heat the oven.'), 300);
    expect(find.text('Heat the oven.'), findsOneWidget);

    await tester.scrollUntilVisible(find.byType(YoutubeLinkCard), 300);
    expect(find.text('Погледни го видеото на YouTube'), findsOneWidget);
    expect(find.text('https://www.youtube.com/watch?v=abc123'), findsOneWidget);
  });

  testWidgets('a recipe without a video has no YouTube link', (tester) async {
    await _startApp(tester);
    await _openSeafood(tester);

    await tester.tap(find.text('Garlic Shrimp'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Fry the shrimp with garlic.'),
      300,
    );
    expect(find.text('Fry the shrimp with garlic.'), findsOneWidget);
    expect(find.byType(YoutubeLinkCard), findsNothing);
  });

  testWidgets('AppBar button opens a random recipe of the day', (tester) async {
    final fake = await _startApp(tester);

    await tester.tap(find.byTooltip('Рандом рецепт на денот'));
    await tester.pumpAndSettle();

    expect(
      fake.requests.last.toString(),
      'https://www.themealdb.com/api/json/v1/1/random.php',
    );
    expect(find.text('Рецепт на денот'), findsOneWidget);
    expect(find.text('Salmon Pie'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Make the pie.'), 300);
    expect(find.text('Make the pie.'), findsOneWidget);

    await tester.tap(find.byTooltip('Друг рандом рецепт'));
    await tester.pumpAndSettle();
    expect(
      fake.requests.where((uri) => uri.path.endsWith('random.php')),
      hasLength(2),
    );
  });
}
