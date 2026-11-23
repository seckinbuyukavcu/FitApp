
class Exercise {
  final String name;
  final String targetArea;
  final List<String> muscles;

  Exercise({
    required this.name,
    required this.targetArea,
    required this.muscles,
  });
}

final List<Exercise> allExercisesData = [
  // CHEST
  Exercise(
    name: 'Bench Press',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Mid chest', 'Triceps'],
  ),
  Exercise(
    name: 'Incline Dumbbell Press',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Shoulders'],
  ),
  Exercise(
    name: 'Dumbbell Fly',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Upper chest'],
  ),
  Exercise(
    name: 'Push-up',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Triceps', 'Shoulders'],
  ),
  Exercise(
    name: 'Cable Crossover',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Lower chest'],
  ),

  // BACK
  Exercise(
    name: 'Pull-up',
    targetArea: 'Back',
    muscles: ['Lats', 'Biceps'],
  ),
  Exercise(
    name: 'Lat Pulldown',
    targetArea: 'Back',
    muscles: ['Lats', 'Biceps'],
  ),
  Exercise(
    name: 'Bent-over Row',
    targetArea: 'Back',
    muscles: ['Mid back', 'Lats', 'Biceps'],
  ),
  Exercise(
    name: 'Seated Cable Row',
    targetArea: 'Back',
    muscles: ['Mid back', 'Lats'],
  ),
  Exercise(
    name: 'Deadlift',
    targetArea: 'Back',
    muscles: ['Lower back', 'Glutes', 'Hamstrings'],
  ),

  // LEGS
  Exercise(
    name: 'Squat',
    targetArea: 'Legs',
    muscles: ['Quadriceps', 'Glutes'],
  ),
  Exercise(
    name: 'Leg Press',
    targetArea: 'Legs',
    muscles: ['Quadriceps', 'Glutes'],
  ),
  Exercise(
    name: 'Leg Extension',
    targetArea: 'Legs',
    muscles: ['Quadriceps'],
  ),
  Exercise(
    name: 'Leg Curl',
    targetArea: 'Legs',
    muscles: ['Hamstrings'],
  ),
  Exercise(
    name: 'Calf Raises',
    targetArea: 'Legs',
    muscles: ['Calves'],
  ),

  // ARMS
  Exercise(
    name: 'Bicep Curl',
    targetArea: 'Arms',
    muscles: ['Biceps'],
  ),
  Exercise(
    name: 'Hammer Curl',
    targetArea: 'Arms',
    muscles: ['Biceps', 'Brachialis'],
  ),
  Exercise(
    name: 'Triceps Pushdown',
    targetArea: 'Arms',
    muscles: ['Triceps'],
  ),
  Exercise(
    name: 'Skull Crushers',
    targetArea: 'Arms',
    muscles: ['Triceps'],
  ),
  Exercise(
    name: 'Concentration Curl',
    targetArea: 'Arms',
    muscles: ['Biceps'],
  ),

  // SHOULDERS
  Exercise(
    name: 'Shoulder Press',
    targetArea: 'Shoulders',
    muscles: ['Front deltoids', 'Side deltoids', 'Triceps'],
  ),
  Exercise(
    name: 'Lateral Raises',
    targetArea: 'Shoulders',
    muscles: ['Side deltoids'],
  ),
  Exercise(
    name: 'Front Raises',
    targetArea: 'Shoulders',
    muscles: ['Front deltoids'],
  ),
  Exercise(
    name: 'Reverse Fly',
    targetArea: 'Shoulders',
    muscles: ['Rear deltoids'],
  ),
  Exercise(
    name: 'Face Pull',
    targetArea: 'Shoulders',
    muscles: ['Rear deltoids', 'Upper back'],
  ),

  // CORE
  Exercise(
    name: 'Plank',
    targetArea: 'Core',
    muscles: ['Abdominals', 'Transverse abdominis'],
  ),
  Exercise(
    name: 'Crunches',
    targetArea: 'Core',
    muscles: ['Upper abdominals'],
  ),
  Exercise(
    name: 'Leg Raises',
    targetArea: 'Core',
    muscles: ['Lower abdominals', 'Hip flexors'],
  ),
  Exercise(
    name: 'Russian Twists',
    targetArea: 'Core',
    muscles: ['Obliques', 'Abdominals'],
  ),
  Exercise(
    name: 'Mountain Climbers',
    targetArea: 'Core',
    muscles: ['Abdominals', 'Obliques'],
  ),
];
