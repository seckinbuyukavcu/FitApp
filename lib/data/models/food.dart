/// A catalog food. Nutrition values are per 100 g (or 100 ml).
class Food {
  const Food({
    required this.id,
    required this.name,
    required this.unit,
    required this.kcal,
    required this.protein,
    required this.carb,
    required this.fat,
  });

  final String id;
  final String name;
  final String unit; // "g" or "ml"
  final double kcal;
  final double protein;
  final double carb;
  final double fat;
}
