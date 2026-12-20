import 'package:cloud_firestore/cloud_firestore.dart';

import '../foods_catalog.dart';
import 'food.dart';
import 'meal.dart';

/// A dish the user puts together from catalog foods, e.g. "Chicken sauté"
/// = 300 g chicken + 1 tomato + 1 onion + 20 g butter. Matches the planned
/// Firestore document users/{uid}/recipes/{id}.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.servings,
    required this.ingredients,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// How many portions the whole recipe makes.
  final int servings;
  final List<RecipeIngredient> ingredients;
  final DateTime createdAt;

  /// Nutrition of the whole pot.
  NutritionTotals get total => ingredients.fold(
    const NutritionTotals(),
    (sum, ingredient) => sum + ingredient.nutrition,
  );

  /// Nutrition of one portion.
  NutritionTotals get perServing => total * (1 / servings);

  /// Firestore document recipes/{id}; ingredients are stored inside it.
  Map<String, dynamic> toMap() => {
    'name': name,
    'servings': servings,
    'ingredients': [for (final i in ingredients) i.toMap()],
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory Recipe.fromMap(String id, Map<String, dynamic> data) {
    return Recipe(
      id: id,
      name: data['name'] as String,
      servings: (data['servings'] as num).toInt(),
      ingredients: [
        for (final i in data['ingredients'] as List)
          RecipeIngredient.fromMap(Map<String, dynamic>.from(i as Map)),
      ],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Recipe copyWith({
    String? name,
    int? servings,
    List<RecipeIngredient>? ingredients,
  }) {
    return Recipe(
      id: id,
      name: name ?? this.name,
      servings: servings ?? this.servings,
      ingredients: ingredients ?? this.ingredients,
      createdAt: createdAt,
    );
  }
}

/// One line of a recipe: [quantity] in [unit] of a catalog food.
class RecipeIngredient {
  const RecipeIngredient({
    required this.foodId,
    required this.quantity,
    required this.unit,
  });

  static const pieceUnit = 'pc';

  final String foodId;
  final double quantity;
  final String unit; // "g", "ml" or "pc" (pieces)

  Map<String, dynamic> toMap() => {
    'foodId': foodId,
    'quantity': quantity,
    'unit': unit,
  };

  factory RecipeIngredient.fromMap(Map<String, dynamic> data) {
    return RecipeIngredient(
      foodId: data['foodId'] as String,
      quantity: (data['quantity'] as num).toDouble(),
      unit: data['unit'] as String,
    );
  }

  Food get food => foodsById[foodId]!;

  bool get inPieces => unit == pieceUnit;

  /// Amount in grams (or ml): pieces are converted with the food's
  /// piece weight.
  double get amount =>
      inPieces ? quantity * (food.gramsPerPiece ?? 0) : quantity;

  NutritionTotals get nutrition => NutritionTotals.ofFood(food, amount);
}
