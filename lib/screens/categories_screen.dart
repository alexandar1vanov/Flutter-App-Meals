import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/models/category.dart';
import 'package:meal_recipes/screens/meals_screen.dart';
import 'package:meal_recipes/services/meal_api_service.dart';
import 'package:meal_recipes/widgets/category_card.dart';
import 'package:meal_recipes/widgets/random_meal_button.dart';
import 'package:meal_recipes/widgets/search_field.dart';
import 'package:meal_recipes/widgets/status_views.dart';

/// Home screen: every meal category as a card, with a search box.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.api});

  final MealApiService api;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late Future<List<Category>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchCategories();
  }

  Future<void> _reload() async {
    final future = widget.api.fetchCategories();
    setState(() {
      _future = future;
    });
    try {
      await future;
    } catch (_) {
      // The FutureBuilder shows the error.
    }
  }

  /// Categories whose name contains the search text (case ignored).
  List<Category> _filter(List<Category> categories) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return categories;
    return categories
        .where((category) => category.name.toLowerCase().contains(query))
        .toList();
  }

  void _open(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MealsScreen(api: widget.api, category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Категории на јадења'),
        actions: [RandomMealButton(api: widget.api)],
      ),
      body: Column(
        children: [
          SearchField(
            hintText: 'Пребарај категории...',
            onChanged: (value) => setState(() => _query = value),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView(
                    message: 'Се вчитуваат категориите...',
                  );
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: errorMessage(snapshot.error),
                    onRetry: _reload,
                  );
                }

                final categories = _filter(snapshot.data ?? const []);
                if (categories.isEmpty) {
                  return EmptyView(
                    message: _query.trim().isEmpty
                        ? 'Нема категории.'
                        : 'Нема категории за „${_query.trim()}“.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 6, bottom: 16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return CategoryCard(
                        category: category,
                        onTap: () => _open(category),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
