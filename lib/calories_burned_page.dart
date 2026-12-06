import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/utils/calorie_calc.dart';
import 'core/utils/date_utils.dart';
import 'core/widgets/macro_bar.dart';
import 'core/widgets/panel.dart';
import 'core/widgets/stat_ring.dart';
import 'core/widgets/week_bar_chart.dart';
import 'data/models/activity.dart';
import 'data/models/daily_goals.dart';
import 'data/repos/activity_repo.dart';
import 'data/repos/profile_repo.dart';

/// An activity the user can log, with its MET value (Compendium of Physical
/// Activities) and, for walking-type activities, typical steps per minute
/// used to estimate steps when the user leaves the field empty.
class ActivityType {
  const ActivityType(this.name, this.icon, this.met, {this.stepsPerMin = 0});

  final String name;
  final IconData icon;
  final double met;
  final int stepsPerMin;

  bool get countsSteps => stepsPerMin > 0;

  static const all = [
    ActivityType('Walking', Icons.directions_walk, 3.5, stepsPerMin: 100),
    ActivityType('Running', Icons.directions_run, 9.8, stepsPerMin: 160),
    ActivityType('Cycling', Icons.directions_bike, 7.5),
    ActivityType('Weight training', Icons.fitness_center, 5.0),
    ActivityType('Swimming', Icons.pool, 6.0),
    ActivityType('Trekking', Icons.hiking, 6.0, stepsPerMin: 110),
    ActivityType('HIIT', Icons.bolt, 8.0),
    ActivityType('Yoga', Icons.self_improvement, 2.5),
  ];

  static IconData iconFor(String name) {
    for (final type in all) {
      if (type.name == name) return type.icon;
    }
    return Icons.local_fire_department;
  }
}

class CaloriesBurnedPage extends StatefulWidget {
  const CaloriesBurnedPage({super.key});

  @override
  State<CaloriesBurnedPage> createState() => _CaloriesBurnedPageState();
}

class _CaloriesBurnedPageState extends State<CaloriesBurnedPage> {
  final _repo = ActivityRepository.instance;
  final _profiles = ProfileRepository.instance;
  final _goals = DailyGoals.defaults;
  final _minutesController = TextEditingController();
  final _stepsController = TextEditingController();

  ActivityType _type = ActivityType.all.first;

  @override
  void dispose() {
    _minutesController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  /// Parsed duration, or null if the field is empty or out of range.
  int? get _minutes {
    final value = int.tryParse(_minutesController.text.trim());
    if (value == null || value <= 0 || value > 600) return null;
    return value;
  }

  bool get _minutesInvalid =>
      _minutesController.text.trim().isNotEmpty && _minutes == null;

  /// Steps typed by the user, or null when the field is empty.
  int? get _typedSteps => int.tryParse(_stepsController.text.trim());

  bool get _stepsInvalid {
    final text = _stepsController.text.trim();
    if (text.isEmpty) return false;
    final steps = _typedSteps;
    return steps == null || steps < 0 || steps > 100000;
  }

  /// Steps to save: typed value, or an estimate from the duration.
  int _stepsFor(int minutes) {
    if (!_type.countsSteps) return 0;
    return _typedSteps ?? _type.stepsPerMin * minutes;
  }

  bool get _canAdd => _minutes != null && !_stepsInvalid;

  double _kcalFor(int minutes) => activityKcal(
    met: _type.met,
    weightKg: _profiles.profile.weightKg,
    minutes: minutes,
  );

  void _selectType(ActivityType type) {
    setState(() {
      _type = type;
      if (!type.countsSteps) _stepsController.clear();
    });
  }

  void _setMinutes(int minutes) {
    _minutesController.text = '$minutes';
    setState(() {});
  }

  void _addActivity() {
    final minutes = _minutes;
    if (minutes == null || _stepsInvalid) return;

    final activity = _repo.addActivity(
      type: _type.name,
      durationMin: minutes,
      steps: _stepsFor(minutes),
      kcal: _kcalFor(minutes),
    );
    FocusScope.of(context).unfocus();
    _minutesController.clear();
    _stepsController.clear();
    setState(() {});
    _showSnackBar(
      SnackBar(
        content: Text(
          'Added ${activity.type} (${activity.durationMin} min, '
          '${activity.kcal.round()} kcal)',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _repo.remove(activity),
        ),
      ),
    );
  }

  void _deleteActivity(Activity activity) {
    _repo.remove(activity);
    _showSnackBar(
      SnackBar(
        content: Text('Removed ${activity.type}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _repo.restore(activity),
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
      appBar: AppBar(title: const Text('Calories Burned')),
      body: ListenableBuilder(
        listenable: Listenable.merge([_repo, _profiles]),
        builder: (context, _) {
          final today = DateTime.now();
          final activities = _repo.activitiesOn(today);
          final burned = _repo.burnedOn(today);
          final minutes = activities.fold<int>(
            0,
            (sum, a) => sum + a.durationMin,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _DailyBurnCard(
                burnedKcal: burned,
                steps: _repo.stepsOn(today),
                activeMinutes: minutes,
                goals: _goals,
              ),
              const SizedBox(height: 24),
              const SectionTitle('Log activity'),
              const SizedBox(height: 10),
              _buildAddActivityCard(context),
              const SizedBox(height: 24),
              SectionTitle(
                "Today's activities",
                trailing:
                    '${activities.length} '
                    '${activities.length == 1 ? 'activity' : 'activities'}'
                    ' · ${burned.round()} kcal',
              ),
              const SizedBox(height: 10),
              if (activities.isEmpty)
                const _EmptyActivities()
              else
                for (final activity in activities)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ActivityTile(
                      activity: activity,
                      onDelete: () => _deleteActivity(activity),
                    ),
                  ),
              const SizedBox(height: 24),
              const SectionTitle('Last 7 days', trailing: '--- daily goal'),
              const SizedBox(height: 10),
              Panel(
                child: WeekBarChart(
                  values: _repo.lastSevenDaysBurned(),
                  labels: lastSevenDayLabels(),
                  goal: _goals.burnKcal.toDouble(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAddActivityCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final minutes = _minutes;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Activity',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final type in ActivityType.all)
                ChoiceChip(
                  avatar: Icon(type.icon, size: 18),
                  label: Text(type.name),
                  selected: type == _type,
                  showCheckmark: false,
                  onSelected: (_) => _selectType(type),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _minutesController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Duration',
                    suffixText: 'min',
                    prefixIcon: const Icon(Icons.timer_outlined),
                    errorText: _minutesInvalid ? 'Enter 1 - 600' : null,
                    border: border,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (_canAdd) _addActivity();
                  },
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _canAdd ? _addActivity : null,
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in const [15, 30, 45, 60])
                ActionChip(
                  label: Text('$value min'),
                  onPressed: () => _setMinutes(value),
                ),
            ],
          ),
          if (_type.countsSteps) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _stepsController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Steps (optional)',
                hintText: minutes == null
                    ? 'Estimated from duration if empty'
                    : '≈ ${_type.stepsPerMin * minutes} if empty',
                prefixIcon: const Icon(Icons.directions_walk),
                errorText: _stepsInvalid ? 'Enter 0 - 100000' : null,
                border: border,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
          if (minutes != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_fire_department, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '≈ ${_kcalFor(minutes).round()} kcal  ·  '
                      'MET ${formatAmount(_type.met)} × '
                      '${formatAmount(_profiles.profile.weightKg)} kg',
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

class _DailyBurnCard extends StatelessWidget {
  const _DailyBurnCard({
    required this.burnedKcal,
    required this.steps,
    required this.activeMinutes,
    required this.goals,
  });

  final double burnedKcal;
  final int steps;
  final int activeMinutes;
  final DailyGoals goals;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final remaining = goals.burnKcal - burnedKcal;
    final reached = remaining <= 0;
    final percent = (burnedKcal / goals.burnKcal * 100).round();

    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              StatRing(
                progress: burnedKcal / goals.burnKcal,
                size: 128,
                strokeWidth: 12,
                color: colors.tertiary,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      size: 20,
                      color: colors.tertiary,
                    ),
                    Text(
                      '${burnedKcal.round()}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'of ${goals.burnKcal} kcal',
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
                      reached ? 'Goal reached' : 'Left to burn',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      reached
                          ? '+${remaining.abs().round()} kcal'
                          : '${remaining.round()} kcal',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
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
                    Text(
                      '$activeMinutes active min today',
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
            label: 'Steps',
            value: steps.toDouble(),
            goal: goals.steps,
            unit: 'steps',
            color: colors.secondary,
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity, required this.onDelete});

  final Activity activity;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final details = [
      '${activity.durationMin} min',
      if (activity.steps > 0) '${activity.steps} steps',
      clockText(activity.createdAt),
    ].join('  ·  ');

    return Dismissible(
      key: ValueKey(activity.id),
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
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  ActivityType.iconFor(activity.type),
                  size: 22,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.type,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      details,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${activity.kcal.round()} kcal',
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

class _EmptyActivities extends StatelessWidget {
  const _EmptyActivities();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Panel(
      child: Column(
        children: [
          Icon(Icons.directions_run, size: 36, color: colors.onSurfaceVariant),
          const SizedBox(height: 8),
          const Text(
            'No activity logged yet today',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your first workout above.',
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
