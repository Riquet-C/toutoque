import 'daily_ration.dart';
import 'food.dart';

/// A complete kibble fed alone: the whole target comes from the bag.
class KibbleRation implements Ration {
  KibbleRation({
    required Food kibble,
    required double dailyEnergyTarget,
    required this.mealsPerDay,
  }) : kibble = RationLine.forEnergy(kibble, dailyEnergyTarget);

  final RationLine kibble;

  @override
  final int mealsPerDay;

  /// Rounded the way the kitchen scale shows it.
  double get gramsPerMeal =>
      kibble.food.category.roundForWeighing(kibble.rawGrams / mealsPerDay);

  @override
  List<RationLine> get lines => [kibble];

  @override
  List<RationLine> get homemadeLines => const [];
}
