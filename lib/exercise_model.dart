
class Exercise {
  final String name;
  final String targetArea;
  final List<String> muscles;

  /// Photo of the movement shown on the exercise detail page, e.g.
  /// 'assets/images/bench_press.jpg'. If the file is missing a placeholder
  /// is shown instead.
  final String? imagePath;

  Exercise({
    required this.name,
    required this.targetArea,
    required this.muscles,
    this.imagePath,
  });
}

final List<Exercise> allExercisesData = [
  // CHEST
  Exercise(
    name: 'Bench Press',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Mid chest', 'Triceps'],
    imagePath: 'assets/images/bench_press.jpg',
  ),
  Exercise(
    name: 'Incline Dumbbell Press',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Shoulders'],
    imagePath: 'assets/images/incline_dumbbell_press.jpg',
  ),
  Exercise(
    name: 'Dumbbell Fly',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Upper chest'],
    imagePath: 'assets/images/dumbbell_fly.jpg',
  ),
  Exercise(
    name: 'Push-up',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Triceps', 'Shoulders'],
    imagePath: 'assets/images/push_up.jpg',
  ),
  Exercise(
    name: 'Cable Crossover',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Lower chest'],
    imagePath: 'assets/images/cable_crossover.jpg',
  ),

  // BACK
  Exercise(
    name: 'Pull-up',
    targetArea: 'Back',
    muscles: ['Lats', 'Biceps'],
    imagePath: 'assets/images/pull_up.jpg',
  ),
  Exercise(
    name: 'Lat Pulldown',
    targetArea: 'Back',
    muscles: ['Lats', 'Biceps'],
    imagePath: 'assets/images/lat_pulldown.jpg',
  ),
  Exercise(
    name: 'Bent-over Row',
    targetArea: 'Back',
    muscles: ['Mid back', 'Lats', 'Biceps'],
    imagePath: 'assets/images/bent_over_row.jpg',
  ),
  Exercise(
    name: 'Seated Cable Row',
    targetArea: 'Back',
    muscles: ['Mid back', 'Lats'],
    imagePath: 'assets/images/seated_cable_row.jpg',
  ),
  Exercise(
    name: 'Deadlift',
    targetArea: 'Back',
    muscles: ['Lower back', 'Glutes', 'Hamstrings'],
    imagePath: 'assets/images/deadlift.jpg',
  ),

  // LEGS
  Exercise(
    name: 'Squat',
    targetArea: 'Legs',
    muscles: ['Quadriceps', 'Glutes'],
    imagePath: 'assets/images/squat.jpg',
  ),
  Exercise(
    name: 'Leg Press',
    targetArea: 'Legs',
    muscles: ['Quadriceps', 'Glutes'],
    imagePath: 'assets/images/leg_press.jpg',
  ),
  Exercise(
    name: 'Leg Extension',
    targetArea: 'Legs',
    muscles: ['Quadriceps'],
    imagePath: 'assets/images/leg_extension.jpg',
  ),
  Exercise(
    name: 'Leg Curl',
    targetArea: 'Legs',
    muscles: ['Hamstrings'],
    imagePath: 'assets/images/leg_curl.jpg',
  ),
  Exercise(
    name: 'Calf Raises',
    targetArea: 'Legs',
    muscles: ['Calves'],
    imagePath: 'assets/images/calf_raises.jpg',
  ),

  // ARMS
  Exercise(
    name: 'Bicep Curl',
    targetArea: 'Arms',
    muscles: ['Biceps'],
    imagePath: 'assets/images/bicep_curl.jpg',
  ),
  Exercise(
    name: 'Hammer Curl',
    targetArea: 'Arms',
    muscles: ['Biceps', 'Brachialis'],
    imagePath: 'assets/images/hammer_curl.jpg',
  ),
  Exercise(
    name: 'Triceps Pushdown',
    targetArea: 'Arms',
    muscles: ['Triceps'],
    imagePath: 'assets/images/triceps_pushdown.jpg',
  ),
  Exercise(
    name: 'Skull Crushers',
    targetArea: 'Arms',
    muscles: ['Triceps'],
    imagePath: 'assets/images/skull_crushers.jpg',
  ),
  Exercise(
    name: 'Concentration Curl',
    targetArea: 'Arms',
    muscles: ['Biceps'],
    imagePath: 'assets/images/concentration_curl.jpg',
  ),

  // SHOULDERS
  Exercise(
    name: 'Shoulder Press',
    targetArea: 'Shoulders',
    muscles: ['Front deltoids', 'Side deltoids', 'Triceps'],
    imagePath: 'assets/images/shoulder_press.jpg',
  ),
  Exercise(
    name: 'Lateral Raises',
    targetArea: 'Shoulders',
    muscles: ['Side deltoids'],
    imagePath: 'assets/images/lateral_raises.jpg',
  ),
  Exercise(
    name: 'Front Raises',
    targetArea: 'Shoulders',
    muscles: ['Front deltoids'],
    imagePath: 'assets/images/front_raises.jpg',
  ),
  Exercise(
    name: 'Reverse Fly',
    targetArea: 'Shoulders',
    muscles: ['Rear deltoids'],
    imagePath: 'assets/images/reverse_fly.jpg',
  ),
  Exercise(
    name: 'Face Pull',
    targetArea: 'Shoulders',
    muscles: ['Rear deltoids', 'Upper back'],
    imagePath: 'assets/images/face_pull.jpg',
  ),

  // CORE
  Exercise(
    name: 'Plank',
    targetArea: 'Core',
    muscles: ['Abdominals', 'Transverse abdominis'],
    imagePath: 'assets/images/plank.jpg',
  ),
  Exercise(
    name: 'Crunches',
    targetArea: 'Core',
    muscles: ['Upper abdominals'],
    imagePath: 'assets/images/crunches.jpg',
  ),
  Exercise(
    name: 'Leg Raises',
    targetArea: 'Core',
    muscles: ['Lower abdominals', 'Hip flexors'],
    imagePath: 'assets/images/leg_raises.jpg',
  ),
  Exercise(
    name: 'Russian Twists',
    targetArea: 'Core',
    muscles: ['Obliques', 'Abdominals'],
    imagePath: 'assets/images/russian_twists.jpg',
  ),
  Exercise(
    name: 'Mountain Climbers',
    targetArea: 'Core',
    muscles: ['Abdominals', 'Obliques'],
    imagePath: 'assets/images/mountain_climbers.jpg',
  ),
];
