import 'package:flutter/material.dart';

import 'app/theme.dart';
import 'calories_burned_page.dart';
import 'calories_consumed_page.dart';
import 'calories_overview_page.dart';
import 'core/widgets/app_logo.dart';
import 'core/widgets/menu_card.dart';
import 'core/widgets/today_summary_card.dart';
import 'data/models/daily_goals.dart';
import 'data/repos/meal_repo.dart';
import 'exercise_suggestion_page.dart';
import 'profile_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fit App',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MyHomePage(),
    );
  }
}

// Fixed until the Calories Burned page saves real activities.
const _mockBurnedKcal = 320;
const _mockSteps = 5400;

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  String _todayText() {
    const days = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];
    final now = DateTime.now();
    return "${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}";
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final meals = MealRepository.instance;

    return Scaffold(
      body: SafeArea(
        // Rebuilds when a meal is added or removed on another page.
        child: ListenableBuilder(
          listenable: meals,
          builder: (context, _) {
            final eatenKcal = meals.totalsOn(DateTime.now()).kcal.round();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const AppLogo(),
                      const Spacer(),
                      IconButton.filledTonal(
                        tooltip: 'Profile',
                        iconSize: 26,
                        onPressed: () => _open(context, const ProfilePage()),
                        icon: const Icon(Icons.person_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _todayText(),
                    style: TextStyle(
                      fontSize: 14,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Hi Spartan",
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TodaySummaryCard(
                    eatenKcal: eatenKcal,
                    goalKcal: DailyGoals.defaults.intakeKcal,
                    burnedKcal: _mockBurnedKcal,
                    steps: _mockSteps,
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    "Track your day",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      spacing: 12,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: MenuCard(
                            icon: Icons.fitness_center,
                            title: "Exercise Suggestions",
                            subtitle: "Workouts by muscle",
                            onTap: () =>
                                _open(context, const ExerciseSuggestionPage()),
                          ),
                        ),
                        Expanded(
                          child: MenuCard(
                            icon: Icons.whatshot,
                            title: "Calories Burned",
                            subtitle: "$_mockBurnedKcal kcal today",
                            onTap: () =>
                                _open(context, const CaloriesBurnedPage()),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      spacing: 12,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: MenuCard(
                            icon: Icons.local_pizza,
                            title: "Calories Consumed",
                            subtitle: "$eatenKcal kcal today",
                            onTap: () =>
                                _open(context, const CaloriesConsumedPage()),
                          ),
                        ),
                        Expanded(
                          child: MenuCard(
                            icon: Icons.auto_graph,
                            title: "Calories Overview",
                            subtitle: "Your week at a glance",
                            onTap: () =>
                                _open(context, const CaloriesOverviewPage()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
