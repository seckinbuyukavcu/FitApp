import 'dart:math';

import 'package:flutter/material.dart';

import 'core/utils/calorie_calc.dart';
import 'core/utils/date_utils.dart';
import 'core/widgets/panel.dart';
import 'core/widgets/week_bar_chart.dart';
import 'data/models/daily_goals.dart';
import 'data/repos/activity_repo.dart';
import 'data/repos/meal_repo.dart';

class CaloriesOverviewPage extends StatelessWidget {
  const CaloriesOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final meals = MealRepository.instance;
    final activities = ActivityRepository.instance;
    final goals = DailyGoals.defaults;
    // Demo profile (82.5 kg, 170 cm, 21 y, male) until the Profile page
    // saves real data.
    final bmr = bmrMifflinStJeor(
      male: true,
      weightKg: 82.5,
      heightCm: 170,
      age: 21,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Calories Overview')),
      body: ListenableBuilder(
        listenable: Listenable.merge([meals, activities]),
        builder: (context, _) {
          final labels = lastSevenDayLabels();
          final eaten = meals.lastSevenDaysKcal();
          final burned = activities.lastSevenDaysBurned();
          final steps = activities.lastSevenDaysSteps();
          final balance = [
            for (var i = 0; i < 7; i++)
              energyBalance(
                eatenKcal: eaten[i],
                bmrKcal: bmr,
                burnedKcal: burned[i],
              ),
          ];

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _WeekSummaryCard(
                eaten: eaten,
                burned: burned,
                steps: steps,
                balance: balance,
              ),
              const SizedBox(height: 24),
              const SectionTitle(
                'Eaten vs burned',
                trailing: '--- intake goal',
              ),
              const SizedBox(height: 10),
              Panel(
                child: _EatenBurnedChart(
                  eaten: eaten,
                  burned: burned,
                  labels: labels,
                  goal: goals.intakeKcal.toDouble(),
                ),
              ),
              const SizedBox(height: 24),
              SectionTitle('Steps', trailing: 'goal ${goals.steps}'),
              const SizedBox(height: 10),
              Panel(
                child: WeekBarChart(
                  values: steps,
                  labels: labels,
                  goal: goals.steps.toDouble(),
                ),
              ),
              const SizedBox(height: 24),
              SectionTitle(
                'Calorie balance',
                trailing: 'BMR ${bmr.round()} kcal',
              ),
              const SizedBox(height: 10),
              Panel(
                child: _BalanceChart(values: balance, labels: labels),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Averages and total balance of the past 6 full days (today is still
/// in progress, so it would pull the averages down).
class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.eaten,
    required this.burned,
    required this.steps,
    required this.balance,
  });

  final List<double> eaten;
  final List<double> burned;
  final List<double> steps;
  final List<double> balance;

  static double _avgOfPastDays(List<double> values) {
    final past = values.sublist(0, values.length - 1);
    return past.reduce((a, b) => a + b) / past.length;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = balance
        .sublist(0, balance.length - 1)
        .reduce((a, b) => a + b);
    final surplus = total >= 0;
    final kg = total / kcalPerKg;
    final accent = surplus ? colors.tertiary : colors.primary;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily average · past 6 days',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.restaurant,
                  label: 'Eaten',
                  value: '${_avgOfPastDays(eaten).round()}',
                  unit: 'kcal',
                ),
              ),
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department,
                  label: 'Burned',
                  value: '${_avgOfPastDays(burned).round()}',
                  unit: 'kcal',
                ),
              ),
              Expanded(
                child: _StatTile(
                  icon: Icons.directions_walk,
                  label: 'Steps',
                  value: '${_avgOfPastDays(steps).round()}',
                  unit: 'per day',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  surplus ? Icons.trending_up : Icons.trending_down,
                  color: accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${surplus ? '+' : '−'}${total.abs().round()} kcal '
                        '${surplus ? 'surplus' : 'deficit'}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                      Text(
                        '≈ ${surplus ? '+' : '−'}'
                        '${kg.abs().toStringAsFixed(2)} kg '
                        'over the past 6 days',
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
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: colors.primary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            unit,
            style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Two bars per day (eaten and burned) with a dashed intake-goal line.
class _EatenBurnedChart extends StatelessWidget {
  const _EatenBurnedChart({
    required this.eaten,
    required this.burned,
    required this.labels,
    required this.goal,
  });

  final List<double> eaten;
  final List<double> burned;
  final List<String> labels;
  final double goal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxValue = [...eaten, ...burned, goal].reduce(max) * 1.1;

    return Column(
      children: [
        Row(
          children: [
            _LegendDot(color: colors.primary, label: 'Eaten'),
            const SizedBox(width: 16),
            _LegendDot(color: colors.tertiary, label: 'Burned (exercise)'),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: LayoutBuilder(
            builder: (context, box) {
              final area = box.maxHeight;
              return Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: area * goal / maxValue,
                    child: DashedLine(color: colors.onSurfaceVariant),
                  ),
                  Positioned.fill(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < eaten.length; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                spacing: 3,
                                children: [
                                  _bar(
                                    area * eaten[i] / maxValue,
                                    colors.primary,
                                  ),
                                  _bar(
                                    area * burned[i] / maxValue,
                                    colors.tertiary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        DayLabels(labels: labels),
      ],
    );
  }

  Widget _bar(double height, Color color) {
    return Expanded(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ),
    );
  }
}

/// Bars grow up from a zero line for a surplus and down for a deficit.
class _BalanceChart extends StatelessWidget {
  const _BalanceChart({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;

  static const _labelSpace = 18.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxAbs = max(1.0, values.map((v) => v.abs()).reduce(max));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Eaten − (BMR + exercise). Above the line you gain, '
          'below it you lose.',
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: LayoutBuilder(
            builder: (context, box) {
              final half = box.maxHeight / 2;
              final barArea = half - _labelSpace;
              return Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: half,
                    child: Container(height: 1, color: colors.outline),
                  ),
                  Positioned.fill(
                    child: Row(
                      children: [
                        for (var i = 0; i < values.length; i++)
                          Expanded(
                            child: _BalanceBar(
                              value: values[i],
                              half: half,
                              barHeight: barArea * values[i].abs() / maxAbs,
                              faded: i == values.length - 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        DayLabels(labels: labels),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _LegendDot(color: colors.tertiary, label: 'Surplus (gain)'),
            _LegendDot(color: colors.primary, label: 'Deficit (loss)'),
            _LegendDot(
              color: colors.onSurfaceVariant.withValues(alpha: 0.5),
              label: 'Today: so far',
            ),
          ],
        ),
      ],
    );
  }
}

class _BalanceBar extends StatelessWidget {
  const _BalanceBar({
    required this.value,
    required this.half,
    required this.barHeight,
    required this.faded,
  });

  final double value;
  final double half;
  final double barHeight;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final surplus = value >= 0;
    final base = surplus ? colors.tertiary : colors.primary;
    final color = faded ? base.withValues(alpha: 0.4) : base;
    final label = Text(
      '${surplus ? '+' : '−'}${value.abs().round()}',
      style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
    );
    final bar = Container(
      height: barHeight,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: surplus
            ? const BorderRadius.vertical(top: Radius.circular(4))
            : const BorderRadius.vertical(bottom: Radius.circular(4)),
      ),
    );

    return Column(
      children: [
        // Upper half: surplus bars grow up from the zero line.
        SizedBox(
          height: half,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: surplus ? [label, const SizedBox(height: 2), bar] : [],
          ),
        ),
        // Lower half: deficit bars grow down from the zero line.
        SizedBox(
          height: half,
          child: Column(
            children: surplus ? [] : [bar, const SizedBox(height: 2), label],
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
