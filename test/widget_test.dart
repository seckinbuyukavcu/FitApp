import 'package:fit_app/app/theme.dart';
import 'package:fit_app/calories_consumed_page.dart';
import 'package:fit_app/calories_overview_page.dart';
import 'package:fit_app/core/utils/calorie_calc.dart';
import 'package:fit_app/data/foods_catalog.dart';
import 'package:fit_app/data/models/meal.dart';
import 'package:fit_app/data/repos/activity_repo.dart';
import 'package:fit_app/data/repos/meal_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
