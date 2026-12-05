import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/utils/date_utils.dart';
import 'core/widgets/panel.dart';
import 'data/models/food.dart';
import 'data/models/meal.dart';
import 'data/models/recipe.dart';
import 'data/repos/recipe_repo.dart';
import 'food_picker_sheet.dart';

/// Create a recipe, or edit one when [recipe] is given. Pops with the
/// saved Recipe (or nothing if the user goes back or deletes it).
class RecipeEditorPage extends StatefulWidget {
  const RecipeEditorPage({super.key, this.recipe});

  final Recipe? recipe;

  @override
  State<RecipeEditorPage> createState() => _RecipeEditorPageState();
}

class _RecipeEditorPageState extends State<RecipeEditorPage> {
  final _repo = RecipeRepository.instance;
  late final TextEditingController _nameController;
  late int _servings;
  late List<RecipeIngredient> _ingredients;

  bool get _isEditing => widget.recipe != null;

  bool get _canSave =>
      _nameController.text.trim().isNotEmpty && _ingredients.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipe;
    _nameController = TextEditingController(text: recipe?.name ?? '');
    _servings = recipe?.servings ?? 1;
    _ingredients = [...?recipe?.ingredients];
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Recipe _buildRecipe() {
    final existing = widget.recipe;
    return Recipe(
      id: existing?.id ?? _repo.newId(),
      name: _nameController.text.trim(),
      servings: _servings,
      ingredients: _ingredients,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
  }

  Future<void> _addIngredient() async {
    // Drop focus first, or the keyboard pops back up on the name field
    // when the picker and the dialog close.
    FocusManager.instance.primaryFocus?.unfocus();
    final food = await showFoodPicker(context);
    if (food == null || !mounted) return;
    final ingredient = await _askAmount(food);
    if (ingredient != null) setState(() => _ingredients.add(ingredient));
  }

  Future<void> _editIngredient(int index) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final current = _ingredients[index];
    final ingredient = await _askAmount(current.food, current: current);
    if (ingredient != null) setState(() => _ingredients[index] = ingredient);
  }

  Future<RecipeIngredient?> _askAmount(Food food, {RecipeIngredient? current}) {
    return showDialog<RecipeIngredient>(
      context: context,
      builder: (_) => _AmountDialog(food: food, current: current),
    );
  }

  void _save() {
    if (!_canSave) return;
    final recipe = _buildRecipe();
    _repo.save(recipe);
    Navigator.pop(context, recipe);
  }

  Future<void> _delete() async {
    final recipe = widget.recipe!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text(
          '"${recipe.name}" will be removed from your recipes. '
          'Meals you already logged stay as they are.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _repo.remove(recipe);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = _ingredients.fold(
      const NutritionTotals(),
      (sum, i) => sum + i.nutrition,
    );
    final perServing = total * (1 / _servings);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit recipe' : 'New recipe'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete recipe',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Recipe name',
              hintText: 'e.g. Chicken sauté',
              prefixIcon: const Icon(Icons.menu_book),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (_) => setState(() {}),
            // Tapping anywhere else closes the keyboard.
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Servings',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'How many portions the whole recipe makes',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Fewer servings',
                  onPressed: _servings > 1
                      ? () => setState(() => _servings--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '$_servings',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'More servings',
                  onPressed: _servings < 20
                      ? () => setState(() => _servings++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(
            'Ingredients',
            trailing: _ingredients.length == 1
                ? '1 item'
                : '${_ingredients.length} items',
          ),
          const SizedBox(height: 10),
          if (_ingredients.isEmpty)
            Panel(
              child: Text(
                'Add the foods that go into this dish, '
                'e.g. 300 g chicken, 1 tomato, 20 g butter.',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          for (var i = 0; i < _ingredients.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _IngredientTile(
                ingredient: _ingredients[i],
                onTap: () => _editIngredient(i),
                onRemove: () => setState(() => _ingredients.removeAt(i)),
              ),
            ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            onPressed: _addIngredient,
            icon: const Icon(Icons.add),
            label: const Text('Add ingredient'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          if (_ingredients.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SectionTitle('Nutrition'),
            const SizedBox(height: 10),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _BigNumber(
                          label: 'Whole recipe',
                          value: '${total.kcal.round()} kcal',
                        ),
                      ),
                      Expanded(
                        child: _BigNumber(
                          label: 'Per serving',
                          value: '${perServing.kcal.round()} kcal',
                          highlight: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Per serving:  ${perServing.macrosText}',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _canSave ? _save : null,
            icon: const Icon(Icons.check),
            label: const Text('Save recipe'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IngredientTile extends StatelessWidget {
  const _IngredientTile({
    required this.ingredient,
    required this.onTap,
    required this.onRemove,
  });

  final RecipeIngredient ingredient;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final food = ingredient.food;
    final amount = ingredient.inPieces
        ? '${formatAmount(ingredient.quantity)} pc  ·  '
              '${formatAmount(ingredient.amount)} ${food.unit}'
        : '${formatAmount(ingredient.quantity)} ${food.unit}';

    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      amount,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${ingredient.nutrition.kcal.round()} kcal',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                tooltip: 'Remove ingredient',
                icon: const Icon(Icons.close, size: 20),
                color: colors.onSurfaceVariant,
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigNumber extends StatelessWidget {
  const _BigNumber({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: highlight ? colors.primary : null,
          ),
        ),
      ],
    );
  }
}

/// Asks how much of [food] goes into the recipe: grams (or ml), or pieces
/// when the food has a piece weight (1 tomato = 120 g).
class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.food, this.current});

  final Food food;
  final RecipeIngredient? current;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late String _unit;
  late final TextEditingController _controller;

  bool get _canUsePieces => widget.food.gramsPerPiece != null;
  bool get _inPieces => _unit == RecipeIngredient.pieceUnit;

  @override
  void initState() {
    super.initState();
    final current = widget.current;
    _unit =
        current?.unit ??
        (_canUsePieces ? RecipeIngredient.pieceUnit : widget.food.unit);
    _controller = TextEditingController(
      text: current != null
          ? formatAmount(current.quantity)
          : (_inPieces ? '1' : '100'),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Parsed amount, or null if empty or out of range.
  double? get _quantity {
    final value = double.tryParse(_controller.text.trim().replaceAll(',', '.'));
    final limit = _inPieces ? 50 : 5000;
    if (value == null || value <= 0 || value > limit) return null;
    return value;
  }

  RecipeIngredient? get _result {
    final quantity = _quantity;
    if (quantity == null) return null;
    return RecipeIngredient(
      foodId: widget.food.id,
      quantity: quantity,
      unit: _unit,
    );
  }

  void _switchUnit(String unit) {
    setState(() {
      _unit = unit;
      _controller.text = _inPieces ? '1' : '100';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final food = widget.food;
    final result = _result;

    return AlertDialog(
      title: Text(food.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_canUsePieces) ...[
            SegmentedButton<String>(
              segments: [
                const ButtonSegment(
                  value: RecipeIngredient.pieceUnit,
                  label: Text('Pieces'),
                ),
                ButtonSegment(
                  value: food.unit,
                  label: Text(food.unit == 'ml' ? 'Millilitres' : 'Grams'),
                ),
              ],
              selected: {_unit},
              onSelectionChanged: (selection) => _switchUnit(selection.first),
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: InputDecoration(
              labelText: 'Amount',
              suffixText: _inPieces ? 'pc' : food.unit,
              helperText: _inPieces
                  ? '1 pc ≈ ${formatAmount(food.gramsPerPiece!)} ${food.unit}'
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(
            result == null
                ? 'Enter an amount'
                : '≈ ${result.nutrition.kcal.round()} kcal  ·  '
                      '${result.nutrition.macrosText}',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: result == null
              ? null
              : () => Navigator.pop(context, result),
          child: Text(widget.current == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
