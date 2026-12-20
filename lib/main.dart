import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app/theme.dart';
import 'calories_burned_page.dart';
import 'calories_consumed_page.dart';
import 'calories_overview_page.dart';
import 'core/widgets/app_logo.dart';
import 'core/widgets/menu_card.dart';
import 'core/widgets/today_summary_card.dart';
import 'data/models/daily_goals.dart';
import 'data/repos/activity_repo.dart';
import 'data/repos/auth_repo.dart';
import 'data/repos/meal_repo.dart';
import 'data/repos/profile_repo.dart';
import 'exercise_suggestion_page.dart';
import 'firebase_options.dart';
import 'login_page.dart';
import 'profile_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
      home: const AuthGate(),
    );
  }
}

/// Shows the login page while nobody is signed in, the home page after.
/// Listens to AuthRepository, so signing in or out switches automatically.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthRepository.instance;
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) =>
          auth.isSignedIn ? const MyHomePage() : const LoginPage(),
    );
  }
}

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
    final activities = ActivityRepository.instance;
    final profiles = ProfileRepository.instance;

    return Scaffold(
      body: SafeArea(
        // Rebuilds when a meal or activity is added/removed on another page.
        child: ListenableBuilder(
          listenable: Listenable.merge([meals, activities, profiles]),
          builder: (context, _) {
            final today = DateTime.now();
            final eatenKcal = meals.totalsOn(today).kcal.round();
            final burnedKcal = activities.burnedOn(today).round();
            final steps = activities.stepsOn(today);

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
                  Text(
                    "Hi ${profiles.profile.name}",
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TodaySummaryCard(
                    eatenKcal: eatenKcal,
                    goalKcal: DailyGoals.defaults.intakeKcal,
                    burnedKcal: burnedKcal,
                    steps: steps,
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
                            subtitle: "$burnedKcal kcal today",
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
