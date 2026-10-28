import 'package:flutter/material.dart';
import 'exercise_model.dart';

class ExerciseSuggestionPage extends StatefulWidget {
  const ExerciseSuggestionPage({super.key});

  @override
  State<ExerciseSuggestionPage> createState() => _ExerciseSuggestionPageState();
}


class _ExerciseSuggestionPageState extends State<ExerciseSuggestionPage> {
  String _selectedArea = 'Chest';
  final List<String> _areas = ['Chest', 'Back', 'Legs', 'Arms', 'Shoulders', 'Core'];

  @override
  Widget build(BuildContext context) {
    List<Exercise> filteredExercises = allExercisesData.where((exercise) { // Filter exercises based on the selected target area
    return exercise.targetArea == _selectedArea; // Check if the exercise's target area matches the selected area
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Suggestions'),
      ),
      
      body: Padding(
        padding: const EdgeInsets.all(20.0), // Add padding around the content
        child: Column(
          
          crossAxisAlignment: CrossAxisAlignment.start, // Align children to the start (left) of the column
          children: [
            
            const Text(
              'TARGET AREA',
              style: TextStyle(
                color: Colors.blueGrey, 
                fontSize: 12,         
                fontWeight: FontWeight.bold,             
              ),
            ),
            const SizedBox(height: 8), // Add some space between the title and the dropdown
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white, // Background color for the dropdown container
                borderRadius: BorderRadius.circular(12), // Rounded corners for the dropdown container
                border: Border.all(color: Colors.grey.shade300), // Border color for the dropdown container
              ),
              child: DropdownButton<String>(
                  isExpanded: true, // Make the dropdown take the full width of the container
                  value: _selectedArea, // Set the currently selected value
                  underline: const SizedBox(), // Remove the default underline
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.blueGrey),
                  items: _areas.map((String area) { // Create a DropdownMenuItem for each area
                    return DropdownMenuItem<String>(
                      value: area,
                      child: Text(
                        area,
                        style: const TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() // Update the state when a new area is selected
                    {
                      
                      _selectedArea = newValue!; // (!) is used to ensure the value is not null
                    });
                  },
              ),
              
            ),
            const SizedBox(height: 16),

            const Text(
              'EXERCISES',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12), 

            Expanded( // Use Expanded to make the ListView take up the remaining space
              child: ListView.builder( // Use ListView to allow scrolling if there are many exercises
                itemCount: filteredExercises.length, // Set the number of items in the list
                itemBuilder:(context, index){
                  final exercise = filteredExercises[index]; // Get the exercise at the current index
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start, // Align children to the start (left) of the column
                    children: [
                      Text(
                        exercise.name, // Display the name of the exercise
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4), // Add some space between the name and the muscles
                      Text(
                        'Muscles: ${exercise.muscles.join(', ')}', // Display the muscles involved in the exercise
                        style: const TextStyle(fontSize: 14, color: Colors.black54),
                      ),
                      const SizedBox(height: 12), // Add some space between exercises
                    ],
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