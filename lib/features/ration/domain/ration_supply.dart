import 'package:collection/collection.dart';

import 'daily_ration.dart';

/// What several days of the same ration add up to: what to cook for a batch,
/// or what to buy.
class RationSupply {
  const RationSupply({required this.dailyRation, required this.days});

  final DailyRation dailyRation;
  final int days;

  List<RationLine> get lines =>
      dailyRation.lines.map((line) => line.times(days)).toList();

  RationLine get meat => dailyRation.meat.times(days);

  /// What is cooked together, then shared out into one box a day.
  List<RationLine> get homemadeLines =>
      dailyRation.homemadeLines.map((line) => line.times(days)).toList();

  /// Foods without a price are left out of the total.
  int get rawCostCents => lines.map((line) => line.rawCostCents).nonNulls.sum;
}

/// Meat already bought: how many full days of ration it covers.
class MeatStock {
  const MeatStock({required this.dailyRation, required this.rawGrams});

  final DailyRation dailyRation;
  final double rawGrams;

  double get exactDays => rawGrams / dailyRation.meat.rawGrams;

  int get fullDays => exactDays.floor();

  RationSupply get batch =>
      RationSupply(dailyRation: dailyRation, days: fullDays);

  double get leftoverRawGrams => rawGrams - batch.meat.rawGrams;
}
