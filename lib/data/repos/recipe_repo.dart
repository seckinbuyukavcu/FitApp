import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

/// In-memory storage for the user's own recipes (same idea as
/// MealRepository). Later this is swapped for a Firestore version that
/// reads and writes users/{uid}/recipes with the same methods.
class RecipeRepository extends ChangeNotifier {
  RecipeRepository._() {
    _seedDemoData();
  }

  static final RecipeRepository instance = RecipeRepository._();

  final List<Recipe> _recipes = [];
  int _nextId = 0;

  /// All recipes, A to Z.
  List<Recipe> get recipes =>
      [..._recipes]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  Recipe? byId(String id) {
    for (final r in _recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Id for a recipe that hasn't been saved yet.
  String newId() => 'r${_nextId++}';

  /// Adds [recipe], or replaces the saved one with the same id (edit).
  void save(Recipe recipe) {
    final index = _recipes.indexWhere((r) => r.id == recipe.id);
    if (index == -1) {
      _recipes.add(recipe);
    } else {
      _recipes[index] = recipe;
    }
    notifyListeners();
  }

  void remove(Recipe recipe) {
    _recipes.removeWhere((r) => r.id == recipe.id);
    notifyListeners();
  }

  // Demo recipe so the list isn't empty. Delete this when the Firestore
  // repository is connected.
  void _seedDemoData() {
    _recipes.add(
      Recipe(
        id: newId(),
        name: 'Chicken sauté',
        servings: 2,
        createdAt: DateTime.now(),
        ingredients: const [
          RecipeIngredient(foodId: 'chicken_breast', quantity: 300, unit: 'g'),
          RecipeIngredient(foodId: 'tomato', quantity: 1, unit: 'pc'),
          RecipeIngredient(foodId: 'onion', quantity: 1, unit: 'pc'),
          RecipeIngredient(foodId: 'green_pepper', quantity: 2, unit: 'pc'),
          RecipeIngredient(foodId: 'butter', quantity: 20, unit: 'g'),
        ],
      ),
    );
  }
}
