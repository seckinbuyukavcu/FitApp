import 'models/food.dart';

// Approximate values per 100 g / 100 ml (kcal, protein, carb, fat).
Food _f(
  String id,
  String name,
  String unit,
  double kcal,
  double protein,
  double carb,
  double fat, {
  double? piece,
}) => Food(
  id: id,
  name: name,
  unit: unit,
  kcal: kcal,
  protein: protein,
  carb: carb,
  fat: fat,
  gramsPerPiece: piece,
);

final List<Food> foods = [
  // Meat, fish, eggs
  _f('chicken_breast', 'Chicken breast', 'g', 165, 31, 0, 3.6),
  _f('turkey_breast', 'Turkey breast', 'g', 135, 30, 0, 1),
  _f('beef_steak', 'Beef steak', 'g', 250, 26, 0, 15),
  _f('meatballs', 'Meatballs (köfte)', 'g', 230, 17, 6, 15),
  _f('salmon', 'Salmon', 'g', 208, 20, 0, 13),
  _f('tuna', 'Tuna (canned)', 'g', 116, 26, 0, 1),
  _f('egg', 'Egg (boiled)', 'g', 155, 13, 1.1, 11, piece: 50),
  // Grains, bread, legumes
  _f('white_rice', 'Rice (cooked)', 'g', 130, 2.7, 28, 0.3),
  _f('bulgur', 'Bulgur (cooked)', 'g', 83, 3.1, 18.6, 0.2),
  _f('pasta', 'Pasta (cooked)', 'g', 158, 5.8, 31, 0.9),
  _f('oats', 'Oats', 'g', 389, 16.9, 66, 6.9),
  _f('whole_wheat_bread', 'Whole wheat bread', 'g', 247, 13, 41, 3.4),
  _f('white_bread', 'White bread', 'g', 265, 9, 49, 3.2),
  _f('simit', 'Simit', 'g', 290, 9, 55, 4, piece: 120),
  _f('potato', 'Potato (boiled)', 'g', 87, 1.9, 20, 0.1),
  _f('sweet_potato', 'Sweet potato (baked)', 'g', 90, 2, 21, 0.2),
  _f('chickpeas', 'Chickpeas (cooked)', 'g', 164, 8.9, 27, 2.6),
  _f('lentil_soup', 'Lentil soup', 'ml', 60, 3.5, 8, 1.5),
  // Dairy
  _f('milk', 'Milk (whole)', 'ml', 61, 3.2, 4.8, 3.3),
  _f('ayran', 'Ayran', 'ml', 38, 3.2, 2.8, 1.6),
  _f('yogurt', 'Yogurt (plain)', 'g', 61, 3.5, 4.7, 3.3),
  _f('greek_yogurt', 'Greek yogurt', 'g', 97, 9, 3.6, 5),
  _f('cottage_cheese', 'Cottage cheese', 'g', 98, 11, 3.4, 4.3),
  _f('feta', 'White cheese (feta)', 'g', 264, 14, 4, 21),
  _f('cheddar', 'Cheddar cheese', 'g', 403, 25, 1.3, 33),
  _f('whey', 'Whey protein powder', 'g', 400, 80, 8, 6),
  // Fruit and vegetables
  _f('banana', 'Banana', 'g', 89, 1.1, 23, 0.3, piece: 120),
  _f('apple', 'Apple', 'g', 52, 0.3, 14, 0.2, piece: 180),
  _f('orange', 'Orange', 'g', 47, 0.9, 12, 0.1, piece: 150),
  _f('strawberries', 'Strawberries', 'g', 32, 0.7, 7.7, 0.3),
  _f('avocado', 'Avocado', 'g', 160, 2, 8.5, 14.7, piece: 150),
  _f('tomato', 'Tomato', 'g', 18, 0.9, 3.9, 0.2, piece: 120),
  _f('cucumber', 'Cucumber', 'g', 15, 0.7, 3.6, 0.1, piece: 150),
  _f('broccoli', 'Broccoli', 'g', 34, 2.8, 7, 0.4),
  _f('lettuce', 'Lettuce', 'g', 15, 1.4, 2.9, 0.2),
  _f('onion', 'Onion', 'g', 40, 1.1, 9.3, 0.1, piece: 110),
  _f('green_pepper', 'Green pepper', 'g', 20, 0.9, 4.6, 0.2, piece: 50),
  // Nuts, fats, sweets
  _f('almonds', 'Almonds', 'g', 579, 21, 22, 50),
  _f('walnuts', 'Walnuts', 'g', 654, 15, 14, 65),
  _f('peanut_butter', 'Peanut butter', 'g', 588, 25, 20, 50),
  _f('olive_oil', 'Olive oil', 'g', 884, 0, 0, 100),
  _f('butter', 'Butter', 'g', 717, 0.9, 0.1, 81),
  _f('honey', 'Honey', 'g', 304, 0.3, 82, 0),
  _f('dark_chocolate', 'Dark chocolate (70%)', 'g', 598, 7.8, 46, 43),
  // Drinks and fast food
  _f('orange_juice', 'Orange juice', 'ml', 45, 0.7, 10, 0.2),
  _f('cola', 'Cola', 'ml', 42, 0, 10.6, 0),
  _f('latte', 'Latte', 'ml', 50, 3, 4.5, 2.4),
  _f('pizza', 'Pizza (margherita)', 'g', 266, 11, 33, 10),
  _f('hamburger', 'Hamburger', 'g', 254, 13, 30, 9),
];

final Map<String, Food> foodsById = {for (final f in foods) f.id: f};
