/// One ingredient of a recipe with its measure, e.g. "soy sauce" / "3/4 cup".
class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;
}
