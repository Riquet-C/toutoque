import 'package:collection/collection.dart';

import '../domain/daily_ration.dart';
import '../domain/food.dart';
import '../domain/kibble_ration.dart';

class BowlItem {
  const BowlItem({required this.food, required this.grams});

  final Food food;

  /// Rounded the way the kitchen scale shows it.
  final double grams;
}

/// What goes in the bowl at one meal, rounded for weighing. The total adds up
/// the rounded figures so it matches what the screen lists.
class MealBowl {
  const MealBowl._({
    required this.homemadeGrams,
    required this.homemadeFoods,
    required this.kibble,
    required this.addedAfterCooking,
  });

  factory MealBowl.of(DailyRation ration) {
    BowlItem perMeal(RationLine line) => BowlItem(
      food: line.food,
      grams: line.food.category.roundForWeighing(
        ration.servedGramsPerMeal(line),
      ),
    );

    final kibble = ration.kibble;
    return MealBowl._(
      homemadeGrams: (ration.homemadeServedGrams / ration.mealsPerDay)
          .roundToDouble(),
      homemadeFoods: [for (final line in ration.homemadeLines) line.food],
      kibble: kibble == null ? null : perMeal(kibble),
      addedAfterCooking: [
        for (final oil in ration.oils) perMeal(oil),
        perMeal(ration.supplement),
      ],
    );
  }

  /// Kibble alone: nothing homemade, nothing poured after cooking.
  factory MealBowl.ofKibble(KibbleRation ration) => MealBowl._(
    homemadeGrams: 0,
    homemadeFoods: const [],
    kibble: BowlItem(food: ration.kibble.food, grams: ration.gramsPerMeal),
    addedAfterCooking: const [],
  );

  final double homemadeGrams;
  final List<Food> homemadeFoods;
  final BowlItem? kibble;

  /// Oils and supplement, poured on the warm ration, never a hot one.
  final List<BowlItem> addedAfterCooking;

  double get totalGrams =>
      homemadeGrams +
      (kibble?.grams ?? 0) +
      addedAfterCooking.map((item) => item.grams).sum;
}

/// Given once a day whatever the number of meals, at their full dose.
List<BowlItem> dailySupplementsOf(DailyRation ration) => [
  for (final line in ration.fixedDoseSupplements)
    BowlItem(
      food: line.food,
      grams: line.food.category.roundForWeighing(line.servedGrams),
    ),
];
