import 'package:flutter/material.dart';

class CaloriesOverviewPage extends StatelessWidget{
  const CaloriesOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Calories Overview")),
      body: const Center(child: Text("Calories Overview")),
    );
  }
}
