import 'package:fit_app/app/theme.dart';
import 'package:fit_app/calories_consumed_page.dart';
import 'package:fit_app/data/foods_catalog.dart';
import 'package:fit_app/data/models/meal.dart';
import 'package:fit_app/data/repos/meal_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

    await tester.tap(find.text('Food'));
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
