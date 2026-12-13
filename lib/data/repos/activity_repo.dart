import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../core/utils/date_utils.dart';
import '../models/activity.dart';
import 'demo_seed.dart';

/// Activities stored in the Firestore collection "activities" (demo: one
/// shared list, no user accounts yet). Screens listen to it
/// (ListenableBuilder), so a change on one page or another phone shows up
/// everywhere. Reads come from a local copy that Firestore keeps up to
/// date, so the methods below stay synchronous.
class ActivityRepository extends ChangeNotifier {
  ActivityRepository._() {
    _subscription = _collection.snapshots().listen(
      _onSnapshot,
      onError: _onError,
    );
    seedOnce('activities', _writeDemoData);
  }

  static final ActivityRepository instance = ActivityRepository._();

  final _collection = FirebaseFirestore.instance.collection('activities');
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
  _subscription;

  final List<Activity> _activities = [];

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    _activities
      ..clear()
      ..addAll(snapshot.docs.map((d) => Activity.fromMap(d.id, d.data())));
    notifyListeners();
  }

  void _onError(Object error) => debugPrint('Activities not loaded: $error');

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
    final doc = _collection.doc();
    final activity = Activity(
      id: doc.id,
      type: type,
      durationMin: durationMin,
      steps: steps,
      kcal: kcal,
      createdAt: DateTime.now(),
    );
    doc.set(activity.toMap());
    return activity;
  }

  /// Puts back an activity removed with [remove] (the "Undo" action).
  void restore(Activity activity) {
    _collection.doc(activity.id).set(activity.toMap());
  }

  void remove(Activity activity) {
    _collection.doc(activity.id).delete();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  // Demo data so the charts aren't empty, written once (see seedOnce).
  void _writeDemoData(WriteBatch batch) {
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
        final doc = _collection.doc();
        final activity = Activity(
          id: doc.id,
          type: type,
          durationMin: minutes,
          steps: steps,
          kcal: kcal,
          createdAt: day.add(Duration(hours: 7, minutes: 150 * i)),
        );
        batch.set(doc, activity.toMap());
      }
    });
  }
}
