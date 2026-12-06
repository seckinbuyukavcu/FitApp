import 'package:flutter/foundation.dart';

import '../../core/utils/date_utils.dart';
import '../models/activity.dart';

/// In-memory activity storage shared by every screen (same idea as
/// MealRepository). The Calories Burned page can call [addActivity];
/// later this is swapped for a Firestore version with the same methods.
class ActivityRepository extends ChangeNotifier {
  ActivityRepository._() {
    _seedDemoData();
  }

  static final ActivityRepository instance = ActivityRepository._();

  final List<Activity> _activities = [];
  int _nextId = 0;

  /// Activities of [day], newest first.
  List<Activity> activitiesOn(DateTime day) {
    final key = dayKey(day);
    return _activities.where((a) => a.day == key).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  double burnedOn(DateTime day) =>
      activitiesOn(day).fold(0, (sum, a) => sum + a.kcal);

  int stepsOn(DateTime day) =>
      activitiesOn(day).fold(0, (sum, a) => sum + a.steps);

  /// Burned kcal for each of the last 7 days, oldest first (last = today).
  List<double> lastSevenDaysBurned() {
    return [for (var i = 6; i >= 0; i--) burnedOn(daysAgo(i))];
  }

  /// Steps for each of the last 7 days, oldest first (last = today).
  List<double> lastSevenDaysSteps() {
    return [for (var i = 6; i >= 0; i--) stepsOn(daysAgo(i)).toDouble()];
  }

  Activity addActivity({
    required String type,
    required int durationMin,
    required int steps,
    required double kcal,
  }) {
    final activity = Activity(
      id: _newId(),
      type: type,
      durationMin: durationMin,
      steps: steps,
      kcal: kcal,
      createdAt: DateTime.now(),
    );
    _activities.add(activity);
    notifyListeners();
    return activity;
  }

  /// Puts back an activity removed with [remove] (the "Undo" action).
  void restore(Activity activity) {
    _activities.add(activity);
    notifyListeners();
  }

  void remove(Activity activity) {
    _activities.removeWhere((a) => a.id == activity.id);
    notifyListeners();
  }

  String _newId() => 'a${_nextId++}';

  // Demo data so the charts aren't empty. Delete this when the Firestore
  // repository is connected.
  void _seedDemoData() {
    // (type, minutes, steps, kcal)
    const days = <int, List<(String, int, int, double)>>{
      6: [('Walking', 60, 8100, 230), ('Weight training', 45, 0, 220)],
      5: [('Walking', 30, 4200, 120)],
      4: [('Running', 35, 6300, 420), ('Walking', 25, 3400, 100)],
      3: [('Weight training', 60, 0, 290), ('Walking', 40, 5600, 150)],
      2: [('Walking', 20, 2900, 80)],
      1: [('Trekking', 90, 11800, 610)],
      0: [('Walking', 35, 5400, 160), ('Weight training', 30, 0, 160)],
    };

    days.forEach((ago, entries) {
      final day = daysAgo(ago);
      for (var i = 0; i < entries.length; i++) {
        final (type, minutes, steps, kcal) = entries[i];
        _activities.add(
          Activity(
            id: _newId(),
            type: type,
            durationMin: minutes,
            steps: steps,
            kcal: kcal,
            createdAt: day.add(Duration(hours: 7, minutes: 150 * i)),
          ),
        );
      }
    });
  }
}
