import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/date_utils.dart';

/// One logged exercise. Matches the planned Firestore document
/// users/{uid}/activities/{id}.
class Activity {
  Activity({
    required this.id,
    required this.type,
    required this.durationMin,
    required this.steps,
    required this.kcal,
    required this.createdAt,
  }) : day = dayKey(createdAt);

  final String id;
  final String type; // e.g. "Walking", "Weight training"
  final int durationMin;
  final int steps;
  final double kcal;
  final String day; // "yyyy-MM-dd"
  final DateTime createdAt;

  /// Firestore document activities/{id}. [day] is stored too, so the
  /// data is easy to read in the Firebase console.
  Map<String, dynamic> toMap() => {
    'type': type,
    'durationMin': durationMin,
    'steps': steps,
    'kcal': kcal,
    'day': day,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  factory Activity.fromMap(String id, Map<String, dynamic> data) {
    return Activity(
      id: id,
      type: data['type'] as String,
      durationMin: (data['durationMin'] as num).toInt(),
      steps: (data['steps'] as num).toInt(),
      kcal: (data['kcal'] as num).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
