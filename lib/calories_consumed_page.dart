import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/utils/date_utils.dart';
import 'core/widgets/macro_bar.dart';
import 'core/widgets/panel.dart';
import 'core/widgets/stat_ring.dart';
import 'core/widgets/week_bar_chart.dart';
import 'data/models/daily_goals.dart';
import 'data/models/meal.dart';
import 'data/repos/meal_repo.dart';
import 'food_picker_sheet.dart';

class CaloriesConsumedPage extends StatefulWidget {
  const CaloriesConsumedPage({super.key});

  @override
  State<CaloriesConsumedPage> createState() => _CaloriesConsumedPageState();
}

class _CaloriesConsumedPageState extends State<CaloriesConsumedPage> {
  final _repo = MealRepository.instance;
  final _goals = DailyGoals.defaults;
  final _quantityController = TextEditingController();

  /// Picked catalog food or recipe; null until the user chooses one.
  FoodChoice? _choice;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  bool get _isRecipe => _choice is RecipePick;

  /// Name shown in the "Food" field.
  String get _choiceName => switch (_choice) {
    FoodPick(:final food) => food.name,
    RecipePick(:final recipe) => recipe.name,
    null => '',
  };

  /// Unit of the quantity field: g / ml for foods, servings for recipes.
  String get _unitText => switch (_choice) {
    FoodPick(:final food) => food.unit,
    RecipePick() => 'servings',
    null => 'g',
  };

  /// Parsed quantity, or null if the field is empty or invalid.
  /// Accepts both "12.5" and "12,5".
  double? get _quantity {
    final text = _quantityController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(text);
    final limit = _isRecipe ? 20 : 5000;
    if (value == null || value <= 0 || value > limit) return null;
    return value;
  }

  bool get _quantityInvalid =>
      _quantityController.text.trim().isNotEmpty && _quantity == null;

  bool get _canAdd => _choice != null && _quantity != null;

  /// kcal and macros of the current choice + quantity, for the preview.
  NutritionTotals? get _preview {
    final quantity = _quantity;
    if (quantity == null) return null;
    return switch (_choice) {
      FoodPick(:final food) => NutritionTotals.ofFood(food, quantity),
      RecipePick(:final recipe) => recipe.perServing * quantity,
      null => null,
    };
  }

  Future<void> _pickFood() async {
    // An old "Added ..." message would otherwise follow the user into the
    // sheet and the recipe page.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    // Otherwise the keyboard pops back up on the quantity field afterwards.
    FocusManager.instance.primaryFocus?.unfocus();
    final choice = await showFoodOrRecipePicker(context);
    if (choice == null) return;
    setState(() {
      _choice = choice;
      // Recipes are logged in servings; 1 is the usual answer.
      if (choice is RecipePick) _quantityController.text = '1';
    });
  }

  void _setQuantity(num value) {
    _quantityController.text = formatAmount(value.toDouble());
    setState(() {});
  }

  void _addMeal() {
    final choice = _choice;
    final quantity = _quantity;
    if (choice == null || quantity == null) return;

    final meal = switch (choice) {
      FoodPick(:final food) => _repo.addFood(food, quantity),
      RecipePick(:final recipe) => _repo.addRecipe(recipe, quantity),
    };
    FocusScope.of(context).unfocus();
    _quantityController.clear();
    setState(() => _choice = null);
    _showSnackBar(
      SnackBar(content: Text('Added ${meal.name} (${meal.amountText})')),
    );
  }

  /// "Eat again" chip: logs the same food and amount as last time.
  void _eatAgain(Meal earlier) {
    final meal = _repo.addAgain(earlier);
    _showSnackBar(
      SnackBar(
        content: Text('Added ${meal.name} (${meal.amountText})'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _repo.remove(meal),
        ),
      ),
    );
  }

  void _deleteMeal(Meal meal) {
    _repo.remove(meal);
    _showSnackBar(
      SnackBar(
        content: Text('Removed ${meal.name}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _repo.restore(meal),
        ),
      ),
    );
  }

  void _showSnackBar(SnackBar snackBar) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calories Consumed')),
      body: ListenableBuilder(
        listenable: _repo,
        builder: (context, _) {
          final today = DateTime.now();
          final meals = _repo.mealsOn(today);
          final totals = _repo.totalsOn(today);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _DailyGoalCard(totals: totals, goals: _goals),
              const SizedBox(height: 24),
              const SectionTitle('Add food'),
              const SizedBox(height: 10),
              _buildAddFoodCard(context),
              const SizedBox(height: 24),
              SectionTitle(
                "Today's meals",
                trailing:
                    '${meals.length} ${meals.length == 1 ? 'item' : 'items'}'
                    ' · ${totals.kcal.round()} kcal',
              ),
              const SizedBox(height: 10),
              if (meals.isEmpty)
                const _EmptyMeals()
              else
                for (final meal in meals)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _MealTile(
                      meal: meal,
                      onDelete: () => _deleteMeal(meal),
                    ),
                  ),
              const SizedBox(height: 24),
              const SectionTitle('Last 7 days', trailing: '--- daily goal'),
              const SizedBox(height: 10),
              Panel(
                child: WeekBarChart(
                  values: _repo.lastSevenDaysKcal(),
                  labels: lastSevenDayLabels(),
                  goal: _goals.intakeKcal.toDouble(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAddFoodCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final choice = _choice;
    final preview = _preview;
    final recent = _repo.recentMeals();
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (recent.isNotEmpty) ...[
            Text(
              'Eat again',
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            // Horizontal strip of recently eaten foods; one tap logs it.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final meal in recent)
                    ActionChip(
                      avatar: Icon(
                        meal.isRecipe ? Icons.menu_book : Icons.history,
                        size: 18,
                      ),
                      label: Text('${meal.name} · ${meal.amountText}'),
                      onPressed: () => _eatAgain(meal),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickFood,
            child: InputDecorator(
              isEmpty: choice == null,
              decoration: InputDecoration(
                labelText: 'Food',
                hintText: 'Tap to choose a food or recipe',
                prefixIcon: Icon(
                  _isRecipe ? Icons.menu_book : Icons.restaurant_menu,
                ),
                suffixIcon: const Icon(Icons.search),
                border: border,
              ),
              child: Text(_choiceName, style: const TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    suffixText: _unitText,
                    errorText: _quantityInvalid
                        ? (_isRecipe ? 'Enter 0.5 - 20' : 'Enter 1 - 5000')
                        : null,
                    border: border,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (_canAdd) _addMeal();
                  },
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _canAdd ? _addMeal : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (choice != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...switch (choice) {
                  FoodPick(:final food) => [
                    for (final amount
                        in food.unit == 'ml'
                            ? const [200, 250, 330, 500]
                            : const [100, 150, 200, 300])
                      ActionChip(
                        label: Text('$amount ${food.unit}'),
                        onPressed: () => _setQuantity(amount),
                      ),
                  ],
                  RecipePick() => [
                    for (final servings in const [0.5, 1, 1.5, 2])
                      ActionChip(
                        label: Text(
                          servings == 1
                              ? '1 serving'
                              : '${formatAmount(servings.toDouble())} servings',
                        ),
                        onPressed: () => _setQuantity(servings),
                      ),
                  ],
                },
              ],
            ),
          ],
          if (preview != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.bolt, color: colors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '≈ ${preview.kcal.round()} kcal  ·  '
                      '${preview.macrosText}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({required this.totals, required this.goals});

  final NutritionTotals totals;
  final DailyGoals goals;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final remaining = goals.intakeKcal - totals.kcal;
    final over = remaining < 0;
    final percent = (totals.kcal / goals.intakeKcal * 100).round();

    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              StatRing(
                progress: totals.kcal / goals.intakeKcal,
                size: 128,
                strokeWidth: 12,
                color: over ? colors.error : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${totals.kcal.round()}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'of ${goals.intakeKcal} kcal',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      over ? 'Over goal' : 'Remaining',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${remaining.abs().round()} kcal',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: over ? colors.error : colors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$percent% of your daily goal',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          MacroBar(
            label: 'Protein',
            value: totals.proteinG,
            goal: goals.proteinG,
            color: colors.primary,
          ),
          const SizedBox(height: 12),
          MacroBar(
            label: 'Carbs',
            value: totals.carbG,
            goal: goals.carbG,
            color: colors.tertiary,
          ),
          const SizedBox(height: 12),
          MacroBar(
            label: 'Fat',
            value: totals.fatG,
            goal: goals.fatG,
            color: colors.secondary,
          ),
        ],
      ),
    );
  }
}

class _MealTile extends StatelessWidget {
  const _MealTile({required this.meal, required this.onDelete});

  final Meal meal;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 12, color: colors.onSurfaceVariant);

    return Dismissible(
      key: ValueKey(meal.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (meal.isRecipe) ...[
                          Icon(
                            Icons.menu_book,
                            size: 16,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            meal.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${meal.amountText}  ·  ${clockText(meal.createdAt)}',
                      style: muted,
                    ),
                    Text(
                      'P ${meal.proteinG.round()} g  ·  '
                      'C ${meal.carbG.round()} g  ·  '
                      'F ${meal.fatG.round()} g',
                      style: muted,
                    ),
                  ],
                ),
              ),
              Text(
                '${meal.kcal.round()} kcal',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.close, size: 20),
                color: colors.onSurfaceVariant,
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyMeals extends StatelessWidget {
  const _EmptyMeals();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Panel(
      child: Column(
        children: [
          Icon(Icons.no_meals, size: 36, color: colors.onSurfaceVariant),
          const SizedBox(height: 8),
          const Text(
            'Nothing logged yet today',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your first meal above.',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
