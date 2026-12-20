import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/models/meal_detail.dart';
import 'package:meal_recipes/models/meal_summary.dart';
import 'package:meal_recipes/services/meal_api_service.dart';
import 'package:meal_recipes/widgets/ingredient_list.dart';
import 'package:meal_recipes/widgets/instruction_steps.dart';
import 'package:meal_recipes/widgets/meal_info_chips.dart';
import 'package:meal_recipes/widgets/recipe_header.dart';
import 'package:meal_recipes/widgets/section_card.dart';
import 'package:meal_recipes/widgets/status_views.dart';
import 'package:meal_recipes/widgets/youtube_link_card.dart';

/// The full recipe: image, name, ingredients, instructions and YouTube link.
///
/// The default constructor loads one meal by id (`lookup.php`);
/// [MealDetailScreen.random] loads a random "recipe of the day"
/// (`random.php`) and can load another one.
class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({
    super.key,
    required this.api,
    required String this.mealId,
    this.preview,
  });

  const MealDetailScreen.random({super.key, required this.api})
    : mealId = null,
      preview = null;

  final MealApiService api;

  /// The meal to load, or null for a random meal.
  final String? mealId;

  /// Name and image known from the grid, shown while the recipe loads.
  final MealSummary? preview;

  bool get isRandom => mealId == null;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  late Future<MealDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<MealDetail> _load() => widget.isRandom
      ? widget.api.fetchRandomMeal()
      : widget.api.fetchMealDetail(widget.mealId!);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  List<Widget> get _actions => [
    if (widget.isRandom)
      IconButton(
        tooltip: 'Друг рандом рецепт',
        icon: const Icon(Icons.shuffle),
        onPressed: _reload,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<MealDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return _placeholder(
              const LoadingView(message: 'Се вчитува рецептот...'),
            );
          }
          if (snapshot.hasError) {
            return _placeholder(
              ErrorView(
                message: errorMessage(snapshot.error),
                onRetry: _reload,
              ),
            );
          }
          return _RecipeBody(
            meal: snapshot.data!,
            badge: widget.isRandom ? 'Рецепт на денот' : null,
            actions: _actions,
          );
        },
      ),
    );
  }

  /// The loading or error state, under the preview header when one is known.
  Widget _placeholder(Widget child) {
    final preview = widget.preview;
    return CustomScrollView(
      slivers: [
        if (preview != null)
          RecipeHeader(
            mealId: preview.id,
            name: preview.name,
            imageUrl: preview.thumbnailUrl,
          )
        else
          SliverAppBar(
            pinned: true,
            title: Text(widget.isRandom ? 'Рандом рецепт на денот' : 'Рецепт'),
            actions: _actions,
          ),
        SliverFillRemaining(hasScrollBody: false, child: child),
      ],
    );
  }
}

class _RecipeBody extends StatelessWidget {
  const _RecipeBody({required this.meal, required this.actions, this.badge});

  final MealDetail meal;
  final List<Widget> actions;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final youtube = meal.youtubeUrl;

    return CustomScrollView(
      key: ValueKey(meal.id),
      slivers: [
        RecipeHeader(
          mealId: meal.id,
          name: meal.name,
          imageUrl: meal.thumbnailUrl,
          badge: badge,
          actions: actions,
        ),
        SliverList.list(
          children: [
            MealInfoChips(meal: meal),
            SectionCard(
              icon: Icons.shopping_basket_outlined,
              title: 'Состојки',
              trailing: Text('${meal.ingredients.length}'),
              child: IngredientList(ingredients: meal.ingredients),
            ),
            SectionCard(
              icon: Icons.menu_book_outlined,
              title: 'Инструкции',
              child: InstructionSteps(steps: meal.instructionSteps),
            ),
            if (youtube != null) YoutubeLinkCard(url: youtube),
            const SizedBox(height: 24),
          ],
        ),
      ],
    );
  }
}
