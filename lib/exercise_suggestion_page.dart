
import 'package:flutter/material.dart';
import 'exercise_model.dart';
import 'app/theme.dart';
import 'exercise_detail_page.dart';

class ExerciseSuggestionPage extends StatefulWidget {
  const ExerciseSuggestionPage({super.key});

  @override
  State<ExerciseSuggestionPage> createState() =>
      _ExerciseSuggestionPageState();
}

class _ExerciseSuggestionPageState extends State<ExerciseSuggestionPage> {
  String _selectedArea = 'Chest';

  final List<String> _areas = [
    'Chest',
    'Back',
    'Legs',
    'Arms',
    'Shoulders',
    'Core',
  ];

  @override
  Widget build(BuildContext context) {
    List<Exercise> filteredExercises = allExercisesData.where((exercise) {
      return exercise.targetArea == _selectedArea;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0E0F11),

      appBar: AppBar(
        title: const Text('Exercise Suggestions'),
        backgroundColor: const Color(0xFF080719),
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'TARGET AREA',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Target area dropdown
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF151F1D),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF303B27),
                ),
              ),

              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedArea,
                underline: const SizedBox(),
                dropdownColor: const Color(0xFF151F1D),
                borderRadius: BorderRadius.circular(12),

                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),

                icon: const Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.lime,
                ),

                items: _areas.map((String area) {
                  return DropdownMenuItem<String>(
                    value: area,
                    child: Text(
                      area,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  );
                }).toList(),

                onChanged: (String? newValue) {
                  if (newValue == null) return;

                  setState(() {
                    _selectedArea = newValue;
                  });
                },
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'EXERCISES',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // Exercise cards
            Expanded(
              child: ListView.builder(
                itemCount: filteredExercises.length,

                itemBuilder: (context, index) {
                  final exercise = filteredExercises[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),

                    child: Material(
                      color: const Color(0xFF151F1D),
                      borderRadius: BorderRadius.circular(14),

                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ExerciseDetailPage(
                                exercise: exercise,
                              ),
                            ),
                          );
                        },

                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFF303B27),
                            ),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      exercise.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),

                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF303B27),
                                      borderRadius: BorderRadius.circular(8),
                                    ),

                                    child: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 14,
                                      color: AppColors.lime,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'Muscles: ${exercise.muscles.join(', ')}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFA5A5AD),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
