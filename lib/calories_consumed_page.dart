import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/utils/date_utils.dart';
import 'core/widgets/macro_bar.dart';
import 'core/widgets/stat_ring.dart';
import 'core/widgets/week_bar_chart.dart';
import 'data/foods_catalog.dart';
import 'data/models/daily_goals.dart';
import 'data/models/food.dart';
import 'data/models/meal.dart';
import 'data/repos/meal_repo.dart';

class CaloriesConsumedPage extends StatefulWidget {
  const CaloriesConsumedPage({super.key});

  @override
  State<CaloriesConsumedPage> createState() => _CaloriesConsumedPageState();
}

class _CaloriesConsumedPageState extends State<CaloriesConsumedPage> {
  final _repo = MealRepository.instance;
  final _goals = DailyGoals.defaults;
  final _quantityController = TextEditingController();
  Food? _food;

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  /// Parsed quantity, or null if the field is empty or invalid.
  /// Accepts both "12.5" and "12,5".
  double? get _quantity {
    final text = _quantityController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(text);
    if (value == null || value <= 0 || value > 5000) return null;
    return value;
  }

  bool get _quantityInvalid =>
      _quantityController.text.trim().isNotEmpty && _quantity == null;

  bool get _canAdd => _food != null && _quantity != null;

  Future<void> _pickFood() async {
    final food = await showModalBottomSheet<Food>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _FoodPickerSheet(),
    );
    if (food != null) setState(() => _food = food);
  }

  void _setQuantity(num value) {
    _quantityController.text = '$value';
    setState(() {});
  }

  void _addMeal() {
    final food = _food;
    final quantity = _quantity;
    if (food == null || quantity == null) return;

    _repo.addFood(food, quantity);
    FocusScope.of(context).unfocus();
    _quantityController.clear();
    setState(() => _food = null);
    _showSnackBar(
      SnackBar(
        content: Text(
          'Added ${food.name} (${formatAmount(quantity)} ${food.unit})',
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
              const _SectionTitle('Add food'),
              const SizedBox(height: 10),
              _buildAddFoodCard(context),
              const SizedBox(height: 24),
              _SectionTitle(
                "Today's meals",
                trailing: '${meals.length} items · ${totals.kcal.round()} kcal',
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
              const _SectionTitle('Last 7 days', trailing: '--- daily goal'),
              const SizedBox(height: 10),
              _Panel(
                child: WeekBarChart(
                  values: _repo.lastSevenDaysKcal(),
                  labels: [
                    for (var i = 6; i >= 1; i--)
                      weekdayShort[daysAgo(i).weekday - 1],
                    'Today',
                  ],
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
    final food = _food;
    final quantity = _quantity;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));

    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickFood,
            child: InputDecorator(
              isEmpty: food == null,
              decoration: InputDecoration(
                labelText: 'Food',
                hintText: 'Tap to choose',
                prefixIcon: const Icon(Icons.restaurant_menu),
                suffixIcon: const Icon(Icons.search),
                border: border,
              ),
              child: Text(
                food?.name ?? '',
                style: const TextStyle(fontSize: 16),
              ),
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
                    suffixText: food?.unit ?? 'g',
                    errorText: _quantityInvalid ? 'Enter 1 - 5000' : null,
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
          if (food != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final amount
                    in food.unit == 'ml'
                        ? const [200, 250, 330, 500]
                        : const [100, 150, 200, 300])
                  ActionChip(
                    label: Text('$amount ${food.unit}'),
                    onPressed: () => _setQuantity(amount),
                  ),
              ],
            ),
          ],
          if (food != null && quantity != null) ...[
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
                      '≈ ${(food.kcal * quantity / 100).round()} kcal  ·  '
                      'P ${(food.protein * quantity / 100).round()} g  ·  '
                      'C ${(food.carb * quantity / 100).round()} g  ·  '
                      'F ${(food.fat * quantity / 100).round()} g',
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

    return _Panel(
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
                    Text(
                      meal.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatAmount(meal.quantity)} ${meal.unit}  ·  '
                      '${clockText(meal.createdAt)}',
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

    return _Panel(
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

class _FoodPickerSheet extends StatefulWidget {
  const _FoodPickerSheet();

  @override
  State<_FoodPickerSheet> createState() => _FoodPickerSheetState();
}

class _FoodPickerSheetState extends State<_FoodPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final screen = MediaQuery.sizeOf(context).height;
    final query = _query.trim().toLowerCase();
    final results = query.isEmpty
        ? foods
        : foods.where((f) => f.name.toLowerCase().contains(query)).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: max(240, (screen - keyboard) * 0.75),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'Choose food',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        'No food found',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    )
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final food = results[index];
                        return ListTile(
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
                          onTap: () => Navigator.pop(context, food),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Material (not Container) so InkWell ripples inside are visible.
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}
