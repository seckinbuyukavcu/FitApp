import 'package:flutter/material.dart';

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
                color: Colors.white, 
                borderRadius: BorderRadius.circular(12), 
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButton<String>(
                  isExpanded: true, // Make the dropdown take the full width of the container
                  value: _selectedArea, // Set the currently selected value
                  underline: const SizedBox(), // Remove the default underline
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.blueGrey),
                  items: _areas.map((String area) {
                    return DropdownMenuItem<String>(
                      value: area,
                      child: Text(
                        area,
                        style: const TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      
                      _selectedArea = newValue!; 
                    });
                  },
              )
            )
          ],
        ),
      ),
    );
  }
}