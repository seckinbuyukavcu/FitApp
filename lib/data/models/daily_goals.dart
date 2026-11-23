/// Daily targets. Matches users/{uid}.goals in the planned Firestore model.
class DailyGoals {
  const DailyGoals({
    required this.intakeKcal,
    required this.burnKcal,
    required this.steps,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
  });

  final int intakeKcal;
  final int burnKcal;
  final int steps;
  final int proteinG;
  final int carbG;
  final int fatG;

  // Fixed values until GoalService calculates them from the profile
  // (82.5 kg, 170 cm, 21 y male -> about 2500 kcal).
  static const defaults = DailyGoals(
    intakeKcal: 2500,
    burnKcal: 600,
    steps: 9000,
    proteinG: 180,
    carbG: 300,
    fatG: 85,
  );
}
