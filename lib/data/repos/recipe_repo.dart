import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import 'demo_seed.dart';

/// The user's own recipes, stored in the Firestore collection "recipes"
/// (demo: one shared list, no user accounts yet). Same idea as
/// MealRepository: a local copy kept up to date by Firestore.
class RecipeRepository extends ChangeNotifier {
  RecipeRepository._() {
    _subscription = _collection.snapshots().listen(
      _onSnapshot,
      onError: _onError,
    );
    seedOnce('recipes', (batch) {
      batch.set(_collection.doc(demoRecipe.id), demoRecipe.toMap());
    });
  }

  static final RecipeRepository instance = RecipeRepository._();

  final _collection = FirebaseFirestore.instance.collection('recipes');
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
  _subscription;

  final List<Recipe> _recipes = [];

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    _recipes
      ..clear()
      ..addAll(snapshot.docs.map((d) => Recipe.fromMap(d.id, d.data())));
    notifyListeners();
  }

  void _onError(Object error) => debugPrint('Recipes not loaded: $error');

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
  String newId() => _collection.doc().id;

  /// Adds [recipe], or replaces the saved one with the same id (edit).
  void save(Recipe recipe) {
    _collection.doc(recipe.id).set(recipe.toMap());
  }

  void remove(Recipe recipe) {
    _collection.doc(recipe.id).delete();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  /// Demo recipe so the list isn't empty, written once (see seedOnce).
  /// MealRepository's demo data logs one portion of it.
  static final demoRecipe = Recipe(
    id: 'demo-chicken-saute',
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
  );
}
