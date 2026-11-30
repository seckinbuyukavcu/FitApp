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
}
