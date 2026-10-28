import 'package:flutter/material.dart';

class CaloriesConsumedPage extends StatelessWidget{
  const CaloriesConsumedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calories Consumed')),
      body: const Center(child: Text('Calories Consumed')),
    );
  }

}