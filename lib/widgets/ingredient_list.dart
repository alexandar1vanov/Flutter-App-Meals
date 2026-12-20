import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/models/ingredient.dart';
import 'package:meal_recipes/widgets/network_thumbnail.dart';

/// The ingredients of a recipe, each with its small image and measure.
class IngredientList extends StatelessWidget {
  const IngredientList({super.key, required this.ingredients});

  final List<Ingredient> ingredients;

  /// TheMealDB serves a small picture for every ingredient name.
  static String imageUrl(String name) =>
      'https://www.themealdb.com/images/ingredients/'
      '${Uri.encodeComponent(name)}-small.png';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (ingredients.isEmpty) {
      return const Text('Нема наведени состојки.');
    }

    return Column(
      children: [
        for (final (index, ingredient) in ingredients.indexed) ...[
          if (index > 0) Divider(height: 1, color: colors.outlineVariant),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    color: colors.surfaceContainerHighest,
                    padding: const EdgeInsets.all(3),
                    child: NetworkThumbnail(
                      url: imageUrl(ingredient.name),
                      width: 34,
                      height: 34,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ingredient.name,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
                if (ingredient.measure.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ingredient.measure,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
