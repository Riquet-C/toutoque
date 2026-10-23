import 'dart:math';

import 'daily_ration.dart';
import 'food.dart';
import 'pantry.dart';

/// How much of [food] leaves the cupboard each day. Meat, starch and
/// vegetable only leave it when a batch is cooked: day after day, it is the
/// freezer boxes that cover them.
double dailyCupboardGrams(DailyRation ration, Food food) {
  final isHomemade = ration.homemadeLines.any((line) => line.food == food);
  if (isHomemade) return 0;
  return ration.lines.firstWhere((line) => line.food == food).rawGrams;
}

const _weighedPurchaseStepGrams = 10.0;

class ShoppingPeriod {
  const ShoppingPeriod({required this.days, required this.from});

  /// How many days of ration the shopping should cover.
  final int days;
  final DateTime from;
}

class ShoppingItem {
  const ShoppingItem({
    required this.food,
    required this.daysLeft,
    required this.missingGrams,
  });

  final Food food;
  final double daysLeft;

  /// What is missing to last the whole shopping period.
  final double missingGrams;

  bool get isNeeded => missingGrams > 0;

  /// For what is bought by weight, rounded up to the next 10 g.
  double get gramsToBuy =>
      (missingGrams / _weighedPurchaseStepGrams).ceil() *
      _weighedPurchaseStepGrams;

  int? get packagesToBuy {
    final package = food.package;
    if (package == null) return null;
    return (missingGrams / package.grams).ceil();
  }
}

/// Everything the ration uses, split between what to buy to last the period
/// and what is still in stock.
class ShoppingList {
  ShoppingList._(List<ShoppingItem> items)
    : toBuy = items.where((item) => item.isNeeded).toList()
        ..sort((first, second) => first.daysLeft.compareTo(second.daysLeft)),
      inStock = items.where((item) => !item.isNeeded).toList()
        ..sort((first, second) => first.daysLeft.compareTo(second.daysLeft));

  factory ShoppingList.of(
    DailyRation ration,
    Pantry pantry,
    ShoppingPeriod period,
  ) {
    final homemadeFoods = {for (final line in ration.homemadeLines) line.food};

    ShoppingItem itemOf(RationLine line) {
      final dailyGrams = line.rawGrams;
      final stockGrams = pantry.gramsOf(
        line.food.name,
        at: period.from,
        dailyGrams: dailyCupboardGrams(ration, line.food),
      );
      final freezerDays = homemadeFoods.contains(line.food)
          ? pantry.freezerBoxes
          : 0;
      return ShoppingItem(
        food: line.food,
        daysLeft: freezerDays + stockGrams / dailyGrams,
        missingGrams: max(
          0,
          (period.days - freezerDays) * dailyGrams - stockGrams,
        ),
      );
    }

    return ShoppingList._(ration.lines.map(itemOf).toList());
  }

  final List<ShoppingItem> toBuy;
  final List<ShoppingItem> inStock;
}
