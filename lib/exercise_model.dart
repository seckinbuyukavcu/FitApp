
class Exercise {
  final String name;
  final String targetArea;
  final List<String> muscles;

  /// YouTube id of a short clip (under ~1 min) that only demonstrates the
  /// movement. Shown on the exercise detail page; null = no video.
  final String? videoId;

  Exercise({
    required this.name,
    required this.targetArea,
    required this.muscles,
    this.videoId,
  });
}

final List<Exercise> allExercisesData = [
  // CHEST
  Exercise(
    name: 'Bench Press',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Mid chest', 'Triceps'],
    videoId: 'jNWWmll13aA',
  ),
  Exercise(
    name: 'Incline Dumbbell Press',
    targetArea: 'Chest',
    muscles: ['Upper chest', 'Shoulders'],
    videoId: 'ljyqdC4ydrM',
  ),
  Exercise(
    name: 'Dumbbell Fly',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Upper chest'],
    videoId: 'fUWA_KAXKyQ',
  ),
  Exercise(
    name: 'Push-up',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Triceps', 'Shoulders'],
    videoId: 'cYgwZi7S7NU',
  ),
  Exercise(
    name: 'Cable Crossover',
    targetArea: 'Chest',
    muscles: ['Mid chest', 'Lower chest'],
    videoId: 'Jokaz7dBJNg',
  ),

  // BACK
  Exercise(
    name: 'Pull-up',
    targetArea: 'Back',
    muscles: ['Lats', 'Biceps'],
    videoId: 'l6-aIZTbAR0',
  ),
  Exercise(
    name: 'Lat Pulldown',
    targetArea: 'Back',
    muscles: ['Lats', 'Biceps'],
    videoId: 'lmatGLlm1qs',
  ),
  Exercise(
    name: 'Bent-over Row',
    targetArea: 'Back',
    muscles: ['Mid back', 'Lats', 'Biceps'],
    videoId: 'iQNwcZBlex4',
  ),
  Exercise(
    name: 'Seated Cable Row',
    targetArea: 'Back',
    muscles: ['Mid back', 'Lats'],
    videoId: 'aZhYNKeRHEI',
  ),
  Exercise(
    name: 'Deadlift',
    targetArea: 'Back',
    muscles: ['Lower back', 'Glutes', 'Hamstrings'],
    videoId: 'uPWycTcl05U',
  ),

  // LEGS
  Exercise(
    name: 'Squat',
    targetArea: 'Legs',
    muscles: ['Quadriceps', 'Glutes'],
    videoId: 'nN846CMEShI',
  ),
  Exercise(
    name: 'Leg Press',
    targetArea: 'Legs',
    muscles: ['Quadriceps', 'Glutes'],
    videoId: '5bIHppfq7vk',
  ),
  Exercise(
    name: 'Leg Extension',
    targetArea: 'Legs',
    muscles: ['Quadriceps'],
    videoId: 'Tae3aeJe5Ks',
  ),
  Exercise(
    name: 'Leg Curl',
    targetArea: 'Legs',
    muscles: ['Hamstrings'],
    videoId: 'd6sg829PgNs',
  ),
  Exercise(
    name: 'Calf Raises',
    targetArea: 'Legs',
    muscles: ['Calves'],
    videoId: 'XiRzKM1_ooc',
  ),

  // ARMS
  Exercise(
    name: 'Bicep Curl',
    targetArea: 'Arms',
    muscles: ['Biceps'],
    videoId: 'NdJ_y2BCNkI',
  ),
  Exercise(
    name: 'Hammer Curl',
    targetArea: 'Arms',
    muscles: ['Biceps', 'Brachialis'],
    videoId: 'cGCbs0PNvW0',
  ),
  Exercise(
    name: 'Triceps Pushdown',
    targetArea: 'Arms',
    muscles: ['Triceps'],
    videoId: 'ZlUXjJeT1ek',
  ),
  Exercise(
    name: 'Skull Crushers',
    targetArea: 'Arms',
    muscles: ['Triceps'],
    videoId: 'ZY7HEE_A-ns',
  ),
  Exercise(
    name: 'Concentration Curl',
    targetArea: 'Arms',
    muscles: ['Biceps'],
    videoId: 'Qoofj-B6Big',
  ),

  // SHOULDERS
  Exercise(
    name: 'Shoulder Press',
    targetArea: 'Shoulders',
    muscles: ['Front deltoids', 'Side deltoids', 'Triceps'],
    videoId: 'ciq_eqPw0Wk',
  ),
  Exercise(
    name: 'Lateral Raises',
    targetArea: 'Shoulders',
    muscles: ['Side deltoids'],
    videoId: '0_Zq2pWpstA',
  ),
  Exercise(
    name: 'Front Raises',
    targetArea: 'Shoulders',
    muscles: ['Front deltoids'],
    videoId: 'Z3753s50H98',
  ),
  Exercise(
    name: 'Reverse Fly',
    targetArea: 'Shoulders',
    muscles: ['Rear deltoids'],
    videoId: 'G_QGEWp9KBE',
  ),
  Exercise(
    name: 'Face Pull',
    targetArea: 'Shoulders',
    muscles: ['Rear deltoids', 'Upper back'],
    videoId: '0OSH-u5SkPg',
  ),

  // CORE
  Exercise(
    name: 'Plank',
    targetArea: 'Core',
    muscles: ['Abdominals', 'Transverse abdominis'],
    videoId: 'DA4GVdjoczs',
  ),
  Exercise(
    name: 'Crunches',
    targetArea: 'Core',
    muscles: ['Upper abdominals'],
    videoId: '-HeUSeZA9dg',
  ),
  Exercise(
    name: 'Leg Raises',
    targetArea: 'Core',
    muscles: ['Lower abdominals', 'Hip flexors'],
    videoId: '4a5pNSb12ok',
  ),
  Exercise(
    name: 'Russian Twists',
    targetArea: 'Core',
    muscles: ['Obliques', 'Abdominals'],
    videoId: 'wJrP-5ex8EA',
  ),
  Exercise(
    name: 'Mountain Climbers',
    targetArea: 'Core',
    muscles: ['Abdominals', 'Obliques'],
    videoId: 'DdDyAdYZOMw',
  ),
];
