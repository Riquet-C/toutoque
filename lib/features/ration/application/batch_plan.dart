import 'package:collection/collection.dart';

import '../domain/daily_ration.dart';
import '../domain/food.dart';
import '../domain/ration_supply.dart';

class BatchItem {
  const BatchItem({
    required this.food,
    required this.rawGrams,
    required this.cookedGrams,
  });

  final Food food;
  final double rawGrams;
  final double cookedGrams;

  bool get changesWeightWhenCooked => rawGrams != cookedGrams;
}

/// The meat already bought, turned into full days of homemade ration: what to
/// cook, and what goes in each daily box. Rounded for weighing.
class BatchPlan {
  const BatchPlan._({
    required this.days,
    required this.meat,
    required this.dailyRawMeatGrams,
    required this.leftoverRawMeatGrams,
    required this.toCook,
    required this.perBox,
  });

  factory BatchPlan.of(DailyRation ration, {required double rawMeatGrams}) {
    final stock = MeatStock(dailyRation: ration, rawGrams: rawMeatGrams);
    return BatchPlan._(
      days: stock.fullDays,
      meat: ration.meat.food,
      dailyRawMeatGrams: _rounded(ration.meat.food, ration.meat.rawGrams),
      leftoverRawMeatGrams: _rounded(ration.meat.food, stock.leftoverRawGrams),
      toCook: stock.batch.homemadeLines.map(_itemOf).toList(),
      perBox: ration.homemadeLines.map(_itemOf).toList(),
    );
  }

  static BatchItem _itemOf(RationLine line) => BatchItem(
    food: line.food,
    rawGrams: _rounded(line.food, line.rawGrams),
    cookedGrams: _rounded(line.food, line.servedGrams),
  );

  static double _rounded(Food food, double grams) =>
      food.category.roundForWeighing(grams);

  final int days;
  final Food meat;
  final double dailyRawMeatGrams;
  final double leftoverRawMeatGrams;
  final List<BatchItem> toCook;
  final List<BatchItem> perBox;

  bool get coversOneDay => days > 0;

  /// Adds up the rounded figures so it matches what the screen lists.
  double get boxGrams => perBox.map((item) => item.cookedGrams).sum;
}
