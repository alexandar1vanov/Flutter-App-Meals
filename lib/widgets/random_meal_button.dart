import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/screens/meal_detail_screen.dart';
import 'package:meal_recipes/services/meal_api_service.dart';

/// AppBar button that opens a random "recipe of the day".
class RandomMealButton extends StatelessWidget {
  const RandomMealButton({super.key, required this.api});

  final MealApiService api;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Рандом рецепт на денот',
      icon: const Icon(Icons.casino_outlined),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MealDetailScreen.random(api: api),
        ),
      ),
    );
  }
}
