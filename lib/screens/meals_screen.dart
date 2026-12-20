import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:meal_recipes/models/category.dart';
import 'package:meal_recipes/models/meal_summary.dart';
import 'package:meal_recipes/screens/meal_detail_screen.dart';
import 'package:meal_recipes/services/meal_api_service.dart';
import 'package:meal_recipes/widgets/meal_grid_tile.dart';
import 'package:meal_recipes/widgets/random_meal_button.dart';
import 'package:meal_recipes/widgets/search_field.dart';
import 'package:meal_recipes/widgets/status_views.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({
    super.key,
    required this.api,
    required this.category,
    this.searchDebounce = const Duration(milliseconds: 400),
  });

  final MealApiService api;
  final Category category;

  final Duration searchDebounce;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  late Future<List<MealSummary>> _mealsFuture;

  Timer? _debounce;
  String _query = '';

  List<MealSummary>? _searchResults;
  bool _searching = false;
  Object? _searchError;

  int _searchId = 0;

  @override
  void initState() {
    super.initState();
    _mealsFuture = widget.api.fetchMealsByCategory(widget.category.name);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _reloadMeals() {
    setState(() {
      _mealsFuture = widget.api.fetchMealsByCategory(widget.category.name);
    });
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    setState(() => _query = query);

    if (query.isEmpty) {
      _searchId++;
      setState(() {
        _searchResults = null;
        _searching = false;
        _searchError = null;
      });
      return;
    }

    setState(() => _searching = true);
    _debounce = Timer(widget.searchDebounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    final id = ++_searchId;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final results = await widget.api.searchMealsInCategory(
        widget.category.name,
        query,
      );
      if (!mounted || id != _searchId) return;
      setState(() {
        _searchResults = results;
        _searching = false;
      });
    } catch (error) {
      if (!mounted || id != _searchId) return;
      setState(() {
        _searchError = error;
        _searching = false;
      });
    }
  }

  void _open(MealSummary meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MealDetailScreen(api: widget.api, mealId: meal.id, preview: meal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [RandomMealButton(api: widget.api)],
      ),
      body: Column(
        children: [
          SearchField(
            hintText: 'Пребарај јадења од ${widget.category.name}...',
            onChanged: _onQueryChanged,
          ),
          SizedBox(
            height: 4,
            child: _searching ? const LinearProgressIndicator() : null,
          ),
          Expanded(child: _query.isEmpty ? _allMeals() : _searchBody()),
        ],
      ),
    );
  }

  Widget _allMeals() {
    return FutureBuilder<List<MealSummary>>(
      future: _mealsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(message: 'Се вчитуваат јадењата...');
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: errorMessage(snapshot.error),
            onRetry: _reloadMeals,
          );
        }
        final meals = snapshot.data ?? const [];
        if (meals.isEmpty) {
          return const EmptyView(
            message: 'Нема јадења во оваа категорија.',
            icon: Icons.no_meals,
          );
        }
        return _grid(meals, header: '${meals.length} јадења');
      },
    );
  }

  Widget _searchBody() {
    if (_searchError != null) {
      return ErrorView(
        message: errorMessage(_searchError),
        onRetry: () => _search(_query),
      );
    }
    final results = _searchResults;
    if (results == null) {
      return const LoadingView(message: 'Се пребарува...');
    }
    if (results.isEmpty) {
      return EmptyView(
        message: 'Нема јадења од ${widget.category.name} за „$_query“.',
      );
    }
    return _grid(results, header: 'Резултати за „$_query“: ${results.length}');
  }

  Widget _grid(List<MealSummary> meals, {required String header}) {
    final theme = Theme.of(context);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          sliver: SliverToBoxAdapter(
            child: Text(
              header,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return MealGridTile(meal: meal, onTap: () => _open(meal));
            },
          ),
        ),
      ],
    );
  }
}
