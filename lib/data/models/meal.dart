import '../../core/utils/date_utils.dart';
import 'food.dart';

/// One logged food entry. Matches the planned Firestore document
/// users/{uid}/meals/{id}. Nutrition is calculated once when the meal is
/// logged, so later catalog changes don't rewrite history.
class Meal {
  const Meal({
    required this.id,
    required this.foodId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.kcal,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
    required this.day,
    required this.createdAt,
  });

  factory Meal.fromFood({
    required String id,
    required Food food,
    required double quantity,
    required DateTime createdAt,
  }) {
    final factor = quantity / 100;
    return Meal(
      id: id,
      foodId: food.id,
      name: food.name,
      quantity: quantity,
      unit: food.unit,
      kcal: food.kcal * factor,
      proteinG: food.protein * factor,
      carbG: food.carb * factor,
      fatG: food.fat * factor,
      day: dayKey(createdAt),
      createdAt: createdAt,
    );
  }

  final String id;
  final String foodId;
  final String name;
  final double quantity;
  final String unit;
  final double kcal;
  final double proteinG;
  final double carbG;
  final double fatG;
  final String day; // "yyyy-MM-dd"
  final DateTime createdAt;
}

/// Sum of kcal and macros for a group of meals (e.g. one day).
class NutritionTotals {
  const NutritionTotals({
    this.kcal = 0,
    this.proteinG = 0,
    this.carbG = 0,
    this.fatG = 0,
  });

  factory NutritionTotals.of(Iterable<Meal> meals) {
    var kcal = 0.0, protein = 0.0, carb = 0.0, fat = 0.0;
    for (final m in meals) {
      kcal += m.kcal;
      protein += m.proteinG;
      carb += m.carbG;
      fat += m.fatG;
    }
    return NutritionTotals(
      kcal: kcal,
      proteinG: protein,
      carbG: carb,
      fatG: fat,
    );
  }

  final double kcal;
  final double proteinG;
  final double carbG;
  final double fatG;
}
