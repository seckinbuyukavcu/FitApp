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
    this.gramsPerPiece,
  });

  final String id;
  final String name;
  final String unit; // "g" or "ml"
  final double kcal;
  final double protein;
  final double carb;
  final double fat;

  /// Weight of one piece (1 egg, 1 tomato...). Null if the food can't be
  /// counted in pieces. Lets recipes say "1 tomato" instead of "120 g".
  final double? gramsPerPiece;
}
