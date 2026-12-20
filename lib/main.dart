import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/screens/categories_screen.dart';
import 'package:meal_recipes/services/meal_api_service.dart';

void main() {
  runApp(MealRecipesApp(api: MealApiService()));
}

class MealRecipesApp extends StatelessWidget {
  const MealRecipesApp({super.key, required this.api});

  final MealApiService api;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.deepOrange);

    return MaterialApp(
      title: 'Рецепти - 233134',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: CategoriesScreen(api: api),
    );
  }
}
