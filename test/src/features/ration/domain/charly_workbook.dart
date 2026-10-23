import 'package:dog_ration/features/ration/domain/daily_ration.dart';
import 'package:dog_ration/features/ration/domain/food.dart';
import 'package:dog_ration/features/ration/domain/vet_recipe.dart';
import 'package:flutter_test/flutter_test.dart';

/// Inputs of the reference workbook "Calcul repas Charly.xlsx", sheets
/// Paramètres and Recettes véto, with "Ration 2" + dinde, riz, haricots verts
/// picked on sheet Ration. They pin the formulas, typos included: the vet
/// actually prescribed 24 g of Vit'i5 in recipe 2 and 2 meals a day.

/// Workbook values are printed with about ten significant digits.
Matcher matchesWorkbook(double value) => closeTo(value, 1e-6);

const charlyBodyWeightKg = 28.0;
const charlyIdealWeightKg = 28.2;

const hillsKibble = Food(
  name: "Hill's i/d",
  category: FoodCategory.kibble,
  rawKcalPer100g: 360,
  priceCentsPerKg: 668,
);
const chicken = Food(
  name: 'Poulet',
  category: FoodCategory.meat,
  rawKcalPer100g: 110,
  cookedToRawWeightRatio: 0.75,
);
const turkey = Food(
  name: 'Dinde',
  category: FoodCategory.meat,
  rawKcalPer100g: 105,
  cookedToRawWeightRatio: 0.75,
  priceCentsPerKg: 997,
);
const rice = Food(
  name: 'Riz',
  category: FoodCategory.starch,
  rawKcalPer100g: 350,
  cookedToRawWeightRatio: 2.8,
  priceCentsPerKg: 154,
);
const pasta = Food(
  name: 'Pâtes',
  category: FoodCategory.starch,
  rawKcalPer100g: 355,
  cookedToRawWeightRatio: 2.75,
);
const greenBeans = Food(
  name: 'Haricots verts',
  category: FoodCategory.vegetable,
  rawKcalPer100g: 25,
  priceCentsPerKg: 250,
);
const zucchini = Food(
  name: 'Courgettes',
  category: FoodCategory.vegetable,
  rawKcalPer100g: 18,
);
const rapeseedOil = Food(
  name: 'Huile de colza',
  category: FoodCategory.oil,
  rawKcalPer100g: 900,
  priceCentsPerKg: 300,
);
const salmonOil = Food(
  name: 'Huile de saumon',
  category: FoodCategory.oil,
  rawKcalPer100g: 900,
  priceCentsPerKg: 1900,
);
const vitI5 = Food(
  name: "Vit'i5",
  category: FoodCategory.supplement,
  rawKcalPer100g: 0,
  priceCentsPerKg: 5475,
);

const taurine = Food(
  name: 'Taurine',
  category: FoodCategory.supplement,
  rawKcalPer100g: 0,
);
const lCarnitine = Food(
  name: 'L-carnitine',
  category: FoodCategory.supplement,
  rawKcalPer100g: 0,
);

const recipe1 = VetRecipe(
  name: 'Ration 1',
  meat: Portion(food: chicken, grams: 325),
  starch: Portion(food: rice, grams: 950, basis: WeightBasis.cooked),
  vegetable: Portion(food: zucchini, grams: 250, basis: WeightBasis.cooked),
  oils: [
    Portion(food: rapeseedOil, grams: 20),
    Portion(food: salmonOil, grams: 5),
  ],
  supplement: Portion(food: vitI5, grams: 24),
);

const recipe2 = VetRecipe(
  name: 'Ration 2',
  meat: Portion(food: turkey, grams: 400, basis: WeightBasis.cooked),
  starch: Portion(food: pasta, grams: 780, basis: WeightBasis.cooked),
  vegetable: Portion(food: greenBeans, grams: 125, basis: WeightBasis.cooked),
  oils: [
    Portion(food: rapeseedOil, grams: 20),
    Portion(food: salmonOil, grams: 5),
  ],
  supplement: Portion(food: vitI5, grams: 7),
);

const charlyPlan = FeedingPlan(
  dailyEnergyTarget: 1498,
  recipe: recipe2,
  mealsPerDay: 3,
  kibble: Portion(food: hillsKibble, grams: 120),
);

const charlyChoice = FoodChoice(
  meat: turkey,
  starch: rice,
  vegetable: greenBeans,
);
