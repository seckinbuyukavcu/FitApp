import 'dart:math';

import 'package:flutter/material.dart';

import 'core/utils/date_utils.dart';
import 'data/foods_catalog.dart';
import 'data/models/food.dart';
import 'data/models/recipe.dart';
import 'data/repos/recipe_repo.dart';
import 'recipe_editor_page.dart';

/// What the user picked in the sheet: a catalog food or one of their
/// recipes. `sealed` = these two are the only kinds (like a Java sealed
/// interface), so a `switch` over it must handle both.
sealed class FoodChoice {
  const FoodChoice();
}

class FoodPick extends FoodChoice {
  const FoodPick(this.food);
  final Food food;
}

class RecipePick extends FoodChoice {
  const RecipePick(this.recipe);
  final Recipe recipe;
}

/// Bottom sheet with catalog foods only (used for recipe ingredients).
Future<Food?> showFoodPicker(BuildContext context) async {
  final choice = await _showSheet(context, includeRecipes: false);
  return choice is FoodPick ? choice.food : null;
}

/// Bottom sheet with "My recipes" on top and the food catalog below.
Future<FoodChoice?> showFoodOrRecipePicker(BuildContext context) {
  return _showSheet(context, includeRecipes: true);
}

Future<FoodChoice?> _showSheet(
  BuildContext context, {
  required bool includeRecipes,
}) {
  return showModalBottomSheet<FoodChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _FoodPickerSheet(includeRecipes: includeRecipes),
  );
}

class _FoodPickerSheet extends StatefulWidget {
  const _FoodPickerSheet({required this.includeRecipes});

  final bool includeRecipes;

  @override
  State<_FoodPickerSheet> createState() => _FoodPickerSheetState();
}

class _FoodPickerSheetState extends State<_FoodPickerSheet> {
  final _recipeRepo = RecipeRepository.instance;
  String _query = '';

  bool _matches(String name) =>
      name.toLowerCase().contains(_query.trim().toLowerCase());

  Future<void> _createRecipe() async {
    final recipe = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(builder: (_) => const RecipeEditorPage()),
    );
    // A new recipe is picked right away.
    if (recipe != null && mounted) Navigator.pop(context, RecipePick(recipe));
  }

  void _editRecipe(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecipeEditorPage(recipe: recipe)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final screen = MediaQuery.sizeOf(context).height;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: max(240, (screen - keyboard) * 0.75),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                widget.includeRecipes ? 'Choose food or recipe' : 'Choose food',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search (e.g. chicken, ayran)',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              // Rebuilds when a recipe is created, edited or deleted.
              child: ListenableBuilder(
                listenable: _recipeRepo,
                builder: (context, _) {
                  final recipes = widget.includeRecipes
                      ? _recipeRepo.recipes.where((r) => _matches(r.name))
                      : const <Recipe>[];
                  final results = foods.where((f) => _matches(f.name));

                  if (recipes.isEmpty && results.isEmpty && _query.isNotEmpty) {
                    return Center(
                      child: Text(
                        'Nothing found',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    );
                  }

                  return ListView(
                    children: [
                      if (widget.includeRecipes) ...[
                        _SheetHeader(
                          'My recipes',
                          action: TextButton.icon(
                            onPressed: _createRecipe,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('New recipe'),
                          ),
                        ),
                        if (_recipeRepo.recipes.isEmpty)
                          ListTile(
                            leading: const Icon(Icons.lightbulb_outline),
                            title: const Text('No recipes yet'),
                            subtitle: const Text(
                              'Combine foods into your own dish, e.g. '
                              'chicken sauté, and add it in one tap.',
                            ),
                            onTap: _createRecipe,
                          ),
                        for (final recipe in recipes)
                          _RecipeTile(
                            recipe: recipe,
                            onTap: () =>
                                Navigator.pop(context, RecipePick(recipe)),
                            onEdit: () => _editRecipe(recipe),
                          ),
                        const _SheetHeader('Foods'),
                      ],
                      for (final food in results)
                        ListTile(
                          title: Text(food.name),
                          subtitle: Text(
                            'per 100 ${food.unit}  ·  '
                            'P ${formatAmount(food.protein)}  '
                            'C ${formatAmount(food.carb)}  '
                            'F ${formatAmount(food.fat)}',
                          ),
                          trailing: Text(
                            '${food.kcal.round()} kcal',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          onTap: () => Navigator.pop(context, FoodPick(food)),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader(this.title, {this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          ?action, // added only if not null
        ],
      ),
    );
  }
}

class _RecipeTile extends StatelessWidget {
  const _RecipeTile({
    required this.recipe,
    required this.onTap,
    required this.onEdit,
  });

  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colors.primary.withValues(alpha: 0.12),
        child: Icon(Icons.menu_book, color: colors.primary, size: 20),
      ),
      title: Text(recipe.name),
      subtitle: Text(
        '${recipe.ingredients.length} ingredients  ·  '
        '${recipe.servings} servings',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${recipe.perServing.kcal.round()} kcal',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'per serving',
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Edit recipe',
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onEdit,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
