/// Basal metabolic rate (kcal/day), Mifflin–St Jeor:
/// male:   10 × kg + 6.25 × cm − 5 × age + 5
/// female: 10 × kg + 6.25 × cm − 5 × age − 161
double bmrMifflinStJeor({
  required bool male,
  required double weightKg,
  required double heightCm,
  required int age,
}) {
  return 10 * weightKg + 6.25 * heightCm - 5 * age + (male ? 5 : -161);
}

/// Daily energy balance: eaten − (BMR + exercise).
/// Positive = surplus (weight gain), negative = deficit (weight loss).
double energyBalance({
  required double eatenKcal,
  required double bmrKcal,
  required double burnedKcal,
}) {
  return eatenKcal - (bmrKcal + burnedKcal);
}

/// Roughly 7700 kcal of surplus or deficit = 1 kg of body weight.
const kcalPerKg = 7700;

/// Calories burned by an activity: MET × body weight (kg) × hours.
/// MET values come from the Compendium of Physical Activities.
double activityKcal({
  required double met,
  required double weightKg,
  required int minutes,
}) {
  return met * weightKg * minutes / 60;
}
