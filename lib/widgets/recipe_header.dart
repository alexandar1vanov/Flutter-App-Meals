import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/widgets/network_thumbnail.dart';

/// Collapsing app bar with the meal image and name.
class RecipeHeader extends StatelessWidget {
  const RecipeHeader({
    super.key,
    required this.mealId,
    required this.name,
    required this.imageUrl,
    this.badge,
    this.actions = const [],
  });

  final String mealId;
  final String name;
  final String imageUrl;

  /// Optional label above the name, e.g. "Рецепт на денот".
  final String? badge;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverAppBar(
      pinned: true,
      expandedHeight: 320,
      actions: actions,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(
          start: 56,
          end: 16,
          bottom: 14,
        ),
        expandedTitleScale: 1.3,
        title: Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            height: 1.15,
            shadows: [Shadow(blurRadius: 6, color: Color(0x99000000))],
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: 'meal-image-$mealId',
              child: NetworkThumbnail(url: imageUrl),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x80000000),
                    Color(0x00000000),
                    Color(0x00000000),
                    Color(0xD9000000),
                  ],
                  stops: [0, 0.3, 0.55, 1],
                ),
              ),
            ),
            if (badge != null)
              Positioned(
                left: 16,
                top: MediaQuery.paddingOf(context).top + kToolbarHeight + 4,
                child: Chip(
                  avatar: const Icon(Icons.auto_awesome, size: 18),
                  label: Text(badge!),
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  side: BorderSide.none,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
