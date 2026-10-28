class Exercise {
  final String name;          // Name of the exercise
  final String targetArea;    // Target area of the exercise
  final List<String> muscles; // List of muscles involved in the exercise

  Exercise({ // Constructor for the Exercise class
    required this.name,
    required this.targetArea,
    required this.muscles,
  });
}
final List<Exercise> allExercisesData = [ // List of all exercises
  Exercise(
    name: 'Bench Press',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Mid chest', 'Lower chest'],
  ),
  Exercise(
    name: 'Incline Dumbbell Press',
    targetArea: 'Chest',
    muscles: ['Upper chest'],
  ),
  Exercise(
    name: 'Dumbbell Fly',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Mid chest', 'Lower chest'],
  ),
  Exercise(
    name: 'Push-up',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Triceps'],
  ),
  Exercise(
    name: 'Pull-up',
    targetArea: 'Back',
    muscles: ['Lats', 'Biceps'],
  ),
];