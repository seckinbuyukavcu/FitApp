
import 'package:flutter/material.dart';
import 'exercise_model.dart';

import 'app/theme.dart';
import 'core/widgets/exercise_video.dart';

class ExerciseDetailPage extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailPage({
    super.key,
    required this.exercise,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080719),

      appBar: AppBar(
        title: const Text('Exercise Details'),
        backgroundColor: const Color(0xFF080719),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Exercise title card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF151F1D),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF303B27),
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF303B27),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Text(
                      exercise.targetArea.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.lime,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    exercise.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Exercise Details',
                    style: TextStyle(
                      color: Color(0xFFA5A5AD),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Short demo video of the movement
            if (exercise.videoId != null) ...[
              const SizedBox(height: 24),

              const Text(
                'HOW TO DO IT',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF151F1D),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF303B27),
                  ),
                ),

                child: Column(
                  children: [
                    ExerciseVideo(videoId: exercise.videoId!),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Target muscles section
            const Text(
              'TARGET MUSCLES',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 12),

            ...exercise.muscles.map((muscle) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                  color: const Color(0xFF151F1D),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF303B27),
                  ),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      color: AppColors.lime,
                      size: 20,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        muscle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Exercise information section
            const Text(
              'ABOUT THIS EXERCISE',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: const Color(0xFF151F1D),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF303B27),
                ),
              ),

              child: const Text(
                'Exercise instructions and additional information '
                'will be available here.',
                style: TextStyle(
                  color: Color(0xFFA5A5AD),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
