import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/date_utils.dart';
import 'food.dart';
import 'recipe.dart';

/// One logged food or recipe. Matches the planned Firestore document
/// users/{uid}/meals/{id}. Nutrition is calculated once when the meal is
/// logged, so later catalog or recipe changes don't rewrite history.
class Meal {
  const Meal({
    required this.id,
    this.foodId,
    this.recipeId,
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

  /// [quantity] grams (or ml) of a catalog food.
  factory Meal.fromFood({
    required String id,
    required Food food,
    required double quantity,
    required DateTime createdAt,
  }) {
    final nutrition = NutritionTotals.ofFood(food, quantity);
    return Meal(
      id: id,
      foodId: food.id,
      name: food.name,
      quantity: quantity,
      unit: food.unit,
      kcal: nutrition.kcal,
      proteinG: nutrition.proteinG,
      carbG: nutrition.carbG,
      fatG: nutrition.fatG,
      day: dayKey(createdAt),
      createdAt: createdAt,
    );
  }

  /// [servings] portions of the user's own [recipe] (e.g. 1.5).
  factory Meal.fromRecipe({
    required String id,
    required Recipe recipe,
    required double servings,
    required DateTime createdAt,
  }) {
    final nutrition = recipe.perServing * servings;
    return Meal(
      id: id,
      recipeId: recipe.id,
      name: recipe.name,
      quantity: servings,
      unit: servingUnit,
      kcal: nutrition.kcal,
      proteinG: nutrition.proteinG,
      carbG: nutrition.carbG,
      fatG: nutrition.fatG,
      day: dayKey(createdAt),
      createdAt: createdAt,
    );
  }

  static const servingUnit = 'serving';

  final String id;
  final String? foodId; // set for catalog foods
  final String? recipeId; // set for the user's own recipes
  final String name;
  final double quantity;
  final String unit; // "g", "ml" or "serving"
  final double kcal;
  final double proteinG;
  final double carbG;
  final double fatG;
  final String day; // "yyyy-MM-dd"
  final DateTime createdAt;

  bool get isRecipe => recipeId != null;

  /// Firestore document meals/{id}.
  Map<String, dynamic> toMap() => {
    'foodId': foodId,
    'recipeId': recipeId,
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'kcal': kcal,
    'proteinG': proteinG,
    'carbG': carbG,
    'fatG': fatG,
    'day': day,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory Meal.fromMap(String id, Map<String, dynamic> data) {
    return Meal(
      id: id,
      foodId: data['foodId'] as String?,
      recipeId: data['recipeId'] as String?,
      name: data['name'] as String,
      quantity: (data['quantity'] as num).toDouble(),
      unit: data['unit'] as String,
      kcal: (data['kcal'] as num).toDouble(),
      proteinG: (data['proteinG'] as num).toDouble(),
      carbG: (data['carbG'] as num).toDouble(),
      fatG: (data['fatG'] as num).toDouble(),
      day: data['day'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// "300 g", "250 ml", "1 serving", "1.5 servings"
  String get amountText {
    final amount = formatAmount(quantity);
    if (unit != servingUnit) return '$amount $unit';
    return quantity == 1 ? '$amount serving' : '$amount servings';
  }

  /// Same food and amount again, logged as a new entry at [createdAt]
  /// ("Eat again").
  Meal copyAsNew({required String id, required DateTime createdAt}) {
    return Meal(
      id: id,
      foodId: foodId,
      recipeId: recipeId,
      name: name,
      quantity: quantity,
      unit: unit,
      kcal: kcal,
      proteinG: proteinG,
      carbG: carbG,
      fatG: fatG,
      day: dayKey(createdAt),
      createdAt: createdAt,
    );
  }
}

/// Sum of kcal and macros for a group of meals (e.g. one day), one food
/// amount or a whole recipe.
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

  /// Nutrition of [amount] g (or ml) of [food]; catalog values are per 100.
  factory NutritionTotals.ofFood(Food food, double amount) {
    final factor = amount / 100;
    return NutritionTotals(
      kcal: food.kcal * factor,
      proteinG: food.protein * factor,
      carbG: food.carb * factor,
      fatG: food.fat * factor,
    );
  }

  final double kcal;
  final double proteinG;
  final double carbG;
  final double fatG;

  NutritionTotals operator +(NutritionTotals other) => NutritionTotals(
    kcal: kcal + other.kcal,
    proteinG: proteinG + other.proteinG,
    carbG: carbG + other.carbG,
    fatG: fatG + other.fatG,
  );

  NutritionTotals operator *(double factor) => NutritionTotals(
    kcal: kcal * factor,
    proteinG: proteinG * factor,
    carbG: carbG * factor,
    fatG: fatG * factor,
  );

  /// "P 31 g · C 4 g · F 12 g"
  String get macrosText =>
      'P ${proteinG.round()} g  ·  C ${carbG.round()} g  ·  F ${fatG.round()} g';
}
