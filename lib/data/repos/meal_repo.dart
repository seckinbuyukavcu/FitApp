import 'package:flutter/foundation.dart';

import '../../core/utils/date_utils.dart';
import '../foods_catalog.dart';
import '../models/food.dart';
import '../models/meal.dart';
import '../models/recipe.dart';
import 'recipe_repo.dart';

/// In-memory meal storage shared by every screen. Screens listen to it
/// (ListenableBuilder), so adding a meal on one page updates the others.
/// Later this is swapped for a Firestore version with the same methods.
class MealRepository extends ChangeNotifier {
  MealRepository._() {
    _seedDemoData();
  }

  static final MealRepository instance = MealRepository._();

  final List<Meal> _meals = [];
  int _nextId = 0;

  /// Meals of [day], newest first.
  List<Meal> mealsOn(DateTime day) {
    final key = dayKey(day);
    return _meals.where((m) => m.day == key).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  NutritionTotals totalsOn(DateTime day) => NutritionTotals.of(mealsOn(day));

  /// Total kcal for each of the last 7 days, oldest first (last = today).
  List<double> lastSevenDaysKcal() {
    return [for (var i = 6; i >= 0; i--) totalsOn(daysAgo(i)).kcal];
  }

  Meal addFood(Food food, double quantity) {
    final meal = Meal.fromFood(
      id: _newId(),
      food: food,
      quantity: quantity,
      createdAt: DateTime.now(),
    );
    _meals.add(meal);
    notifyListeners();
    return meal;
  }

  /// Logs [servings] portions of one of the user's recipes.
  Meal addRecipe(Recipe recipe, double servings) {
    final meal = Meal.fromRecipe(
      id: _newId(),
      recipe: recipe,
      servings: servings,
      createdAt: DateTime.now(),
    );
    _meals.add(meal);
    notifyListeners();
    return meal;
  }

  /// Logs an earlier meal again, same food and amount, as eaten now.
  Meal addAgain(Meal earlier) {
    final meal = earlier.copyAsNew(id: _newId(), createdAt: DateTime.now());
    _meals.add(meal);
    notifyListeners();
    return meal;
  }

  /// Foods and recipes eaten lately, newest first, each only once (with
  /// the amount used last time). Feeds the "Eat again" chips.
  List<Meal> recentMeals({int limit = 8}) {
    final newestFirst = [..._meals]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final seen = <String>{};
    final result = <Meal>[];
    for (final meal in newestFirst) {
      final key = meal.isRecipe ? 'recipe:${meal.recipeId}' : meal.foodId!;
      if (seen.add(key)) result.add(meal);
      if (result.length == limit) break;
    }
    return result;
  }

  /// Puts back a meal that was removed (used by "Undo").
  void restore(Meal meal) {
    _meals.add(meal);
    notifyListeners();
  }

  void remove(Meal meal) {
    _meals.removeWhere((m) => m.id == meal.id);
    notifyListeners();
  }

  String _newId() => 'm${_nextId++}';

  // Demo data so the weekly chart isn't empty. Delete this when the
  // Firestore repository is connected.
  void _seedDemoData() {
    const days = <int, List<(String, double)>>{
      6: [
        ('oats', 80),
        ('milk', 250),
        ('chicken_breast', 250),
        ('white_rice', 250),
        ('greek_yogurt', 200),
        ('banana', 120),
        ('almonds', 30),
        ('salmon', 180),
        ('potato', 250),
      ],
      5: [
        ('egg', 150),
        ('whole_wheat_bread', 100),
        ('feta', 60),
        ('tomato', 150),
        ('pizza', 350),
        ('cola', 330),
        ('meatballs', 200),
        ('bulgur', 250),
        ('ayran', 300),
        ('dark_chocolate', 40),
      ],
      4: [
        ('oats', 80),
        ('whey', 30),
        ('banana', 120),
        ('turkey_breast', 200),
        ('pasta', 250),
        ('broccoli', 150),
        ('greek_yogurt', 200),
        ('apple', 180),
        ('lentil_soup', 300),
      ],
      3: [
        ('simit', 120),
        ('feta', 60),
        ('orange_juice', 250),
        ('chicken_breast', 250),
        ('white_rice', 250),
        ('lettuce', 150),
        ('olive_oil', 10),
        ('salmon', 200),
        ('sweet_potato', 250),
        ('walnuts', 30),
      ],
      2: [
        ('egg', 150),
        ('avocado', 100),
        ('whole_wheat_bread', 80),
        ('hamburger', 250),
        ('cola', 330),
        ('beef_steak', 250),
        ('potato', 300),
        ('latte', 350),
        ('peanut_butter', 30),
      ],
      1: [
        ('oats', 80),
        ('milk', 250),
        ('strawberries', 150),
        ('tuna', 150),
        ('chickpeas', 200),
        ('lettuce', 100),
        ('olive_oil', 10),
        ('bulgur', 250),
        ('yogurt', 200),
        ('almonds', 30),
      ],
      0: [('oats', 80), ('milk', 250), ('banana', 120)],
    };

    days.forEach((ago, entries) {
      final day = daysAgo(ago);
      for (var i = 0; i < entries.length; i++) {
        final (foodId, quantity) = entries[i];
        _meals.add(
          Meal.fromFood(
            id: _newId(),
            food: foodsById[foodId]!,
            quantity: quantity,
            createdAt: day.add(Duration(hours: 8, minutes: 75 * i)),
          ),
        );
      }
    });

    // Yesterday's dinner was one portion of the demo recipe.
    final sautee = RecipeRepository.instance.recipes.first;
    _meals.add(
      Meal.fromRecipe(
        id: _newId(),
        recipe: sautee,
        servings: 1,
        createdAt: daysAgo(1).add(const Duration(hours: 19, minutes: 30)),
      ),
    );
  }
}
