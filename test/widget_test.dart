import 'package:fit_app/app/theme.dart';
import 'package:fit_app/calories_burned_page.dart';
import 'package:fit_app/calories_consumed_page.dart';
import 'package:fit_app/calories_overview_page.dart';
import 'package:fit_app/core/utils/calorie_calc.dart';
import 'package:fit_app/data/foods_catalog.dart';
import 'package:fit_app/data/models/meal.dart';
import 'package:fit_app/data/models/user_profile.dart';
import 'package:fit_app/data/models/recipe.dart';
import 'package:fit_app/data/repos/activity_repo.dart';
import 'package:fit_app/data/repos/auth_repo.dart';
import 'package:fit_app/data/repos/meal_repo.dart';
import 'package:fit_app/data/repos/profile_repo.dart';
import 'package:fit_app/data/repos/recipe_repo.dart';
import 'package:fit_app/main.dart';
import 'package:fit_app/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Recipe adds up its ingredients, pieces use the piece weight', () {
    const tomato = RecipeIngredient(foodId: 'tomato', quantity: 2, unit: 'pc');
    expect(tomato.amount, 240); // 2 x 120 g

    // Chicken sauté: 300 g chicken (495) + 1 tomato (21.6) + 1 onion (44)
    // + 2 peppers (20) + 20 g butter (143.4) = 724 kcal, 2 servings.
    final sautee = RecipeRepository.instance.recipes.firstWhere(
      (r) => r.name == 'Chicken sauté',
    );
    expect(sautee.total.kcal, closeTo(724, 0.01));
    expect(sautee.perServing.kcal, closeTo(362, 0.01));

    final meal = Meal.fromRecipe(
      id: 't2',
      recipe: sautee,
      servings: 1.5,
      createdAt: DateTime(2026, 12, 1, 19),
    );
    expect(meal.kcal, closeTo(543, 0.01));
    expect(meal.amountText, '1.5 servings');
    expect(meal.isRecipe, isTrue);
  });

  test('Recent meals are unique, newest first, and can be eaten again', () {
    final repo = MealRepository.instance;
    final recent = repo.recentMeals();
    expect(recent, isNotEmpty);
    final keys = recent.map((m) => m.recipeId ?? m.foodId).toList();
    expect(keys.toSet().length, keys.length);

    final countBefore = repo.mealsOn(DateTime.now()).length;
    final again = repo.addAgain(recent.last);
    expect(again.quantity, recent.last.quantity);
    expect(repo.mealsOn(DateTime.now()).length, countBefore + 1);
    expect(repo.recentMeals().first.id, again.id);
    repo.remove(again);
  });

  testWidgets('Login: invalid e-mail is rejected, valid sign-in opens home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const AuthGate()),
    );
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();
    expect(find.text('Enter a valid e-mail'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'spartan@fitapp.dev',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump(const Duration(seconds: 1)); // mock network delay
    await tester.pumpAndSettle();

    expect(AuthRepository.instance.currentUser?.email, 'spartan@fitapp.dev');
    expect(find.text('Track your day'), findsOneWidget);

    await AuthRepository.instance.signOut();
  });

  testWidgets('Calories Consumed: log a recipe by servings', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const CaloriesConsumedPage()),
    );

    await tester.tap(find.byIcon(Icons.restaurant_menu));
    await tester.pumpAndSettle();
    expect(find.text('My recipes'), findsOneWidget);
    await tester.tap(find.text('Chicken sauté'));
    await tester.pumpAndSettle();

    expect(find.textContaining('≈ 362 kcal'), findsOneWidget); // 1 serving
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Added Chicken sauté (1 serving)'), findsOneWidget);
  });

  test('BMR (Mifflin-St Jeor) matches the project example', () {
    // 82.5 kg, 170 cm, 21 y male -> 1787.5 kcal; x 1.4 ≈ 2500 kcal goal.
    final male = bmrMifflinStJeor(
      male: true,
      weightKg: 82.5,
      heightCm: 170,
      age: 21,
    );
    expect(male, closeTo(1787.5, 0.01));
    expect(male * 1.4, closeTo(2502.5, 0.01));

    final female = bmrMifflinStJeor(
      male: false,
      weightKg: 60,
      heightCm: 165,
      age: 25,
    );
    expect(female, closeTo(1345.25, 0.01));
  });

  test('Energy balance: eaten minus (BMR + exercise)', () {
    expect(energyBalance(eatenKcal: 2500, bmrKcal: 1800, burnedKcal: 400), 300);
    expect(
      energyBalance(eatenKcal: 1800, bmrKcal: 1800, burnedKcal: 400),
      -400,
    );
  });

  test('Activity repository sums burned kcal and steps per day', () {
    final repo = ActivityRepository.instance;
    final today = DateTime.now();
    final burnedBefore = repo.burnedOn(today);
    final stepsBefore = repo.stepsOn(today);

    final walk = repo.addActivity(
      type: 'Walking',
      durationMin: 30,
      steps: 4000,
      kcal: 140,
    );
    expect(repo.burnedOn(today), closeTo(burnedBefore + 140, 0.01));
    expect(repo.stepsOn(today), stepsBefore + 4000);
    expect(repo.lastSevenDaysSteps().length, 7);

    repo.remove(walk);
    expect(repo.stepsOn(today), stepsBefore);
  });

  testWidgets('Calories Overview renders all charts', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const CaloriesOverviewPage()),
    );

    expect(find.text('Eaten vs burned'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Calorie balance'), 300);
    expect(find.text('Calorie balance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Meal.fromFood scales nutrition per 100 g / ml', () {
    final meal = Meal.fromFood(
      id: 't1',
      food: foodsById['chicken_breast']!,
      quantity: 300,
      createdAt: DateTime(2026, 11, 23, 12),
    );
    expect(meal.kcal, closeTo(495, 0.01));
    expect(meal.proteinG, closeTo(93, 0.01));
    expect(meal.day, '2026-11-23');
  });

  test('Repository adds, removes and restores meals', () {
    final repo = MealRepository.instance;
    final before = repo.totalsOn(DateTime.now()).kcal;

    final meal = repo.addFood(foodsById['ayran']!, 400);
    expect(repo.totalsOn(DateTime.now()).kcal, closeTo(before + 152, 0.01));

    repo.remove(meal);
    expect(repo.totalsOn(DateTime.now()).kcal, closeTo(before, 0.01));

    repo.restore(meal);
    expect(repo.totalsOn(DateTime.now()).kcal, closeTo(before + 152, 0.01));
    repo.remove(meal);
  });

  testWidgets('Calories Consumed: pick a food and add it', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const CaloriesConsumedPage()),
    );

    final repo = MealRepository.instance;
    final countBefore = repo.mealsOn(DateTime.now()).length;

    await tester.tap(find.byIcon(Icons.restaurant_menu));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'salmon');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salmon'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('200 g'));
    await tester.pump();
    expect(find.textContaining('≈ 416 kcal'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(repo.mealsOn(DateTime.now()).length, countBefore + 1);
    expect(find.text('Added Salmon (200 g)'), findsOneWidget);
  });

  test('Activity kcal = MET x kg x hours', () {
    // Running 30 min at 82.5 kg: 9.8 x 82.5 x 0.5 = 404.25 kcal.
    expect(
      activityKcal(met: 9.8, weightKg: 82.5, minutes: 30),
      closeTo(404.25, 0.01),
    );
  });

  testWidgets('Calories Burned: log a run and undo it', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ProfileRepository.instance.update(UserProfile.example);

    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const CaloriesBurnedPage()),
    );

    final repo = ActivityRepository.instance;
    final countBefore = repo.activitiesOn(DateTime.now()).length;

    await tester.tap(find.widgetWithText(ChoiceChip, 'Running'));
    await tester.pump();
    await tester.tap(find.text('30 min'));
    await tester.pump();
    expect(find.textContaining('≈ 404 kcal'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(repo.activitiesOn(DateTime.now()).length, countBefore + 1);
    expect(find.text('Added Running (30 min, 404 kcal)'), findsOneWidget);
    // Steps are estimated from the duration: 160 / min x 30.
    expect(repo.activitiesOn(DateTime.now()).first.steps, 4800);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(repo.activitiesOn(DateTime.now()).length, countBefore);
  });

  testWidgets('Profile: editing the weight updates the BMI', (tester) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final profiles = ProfileRepository.instance;
    profiles.update(UserProfile.example);
    addTearDown(() => profiles.update(UserProfile.example));

    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const ProfilePage()),
    );
    expect(find.text('Spartan'), findsOneWidget);
    expect(find.text('28.5'), findsOneWidget); // 82.5 / 1.7²

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Weight'), '70');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(profiles.profile.weightKg, 70);
    expect(find.text('24.2'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
  });
}
