import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/models/meal_detail.dart';

/// Chips with the category, cuisine (area) and tags of a recipe.
class MealInfoChips extends StatelessWidget {
  const MealInfoChips({super.key, required this.meal});

  final MealDetail meal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final chips = <Widget>[
      if (meal.category.isNotEmpty)
        Chip(
          avatar: const Icon(Icons.category_outlined, size: 18),
          label: Text(meal.category),
          backgroundColor: colors.primaryContainer,
          side: BorderSide.none,
        ),
      if (meal.area.isNotEmpty)
        Chip(
          avatar: const Icon(Icons.public, size: 18),
          label: Text(meal.area),
          backgroundColor: colors.secondaryContainer,
          side: BorderSide.none,
        ),
      for (final tag in meal.tags) Chip(label: Text('#$tag')),
    ];

    if (chips.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Wrap(spacing: 8, runSpacing: 8, children: chips),
    );
  }
}
