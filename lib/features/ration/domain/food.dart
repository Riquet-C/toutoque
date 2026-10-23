import 'dart:math';

const _densityReferenceGrams = 100;

/// Food family: drives how the ration is split and how precisely it is weighed.
enum FoodCategory {
  kibble(weighingDecimals: 0),
  meat(weighingDecimals: 0),
  starch(weighingDecimals: 0),
  vegetable(weighingDecimals: 0),
  oil(weighingDecimals: 1),
  supplement(weighingDecimals: 1);

  const FoodCategory({required this.weighingDecimals});

  final int weighingDecimals;

  double roundForWeighing(double grams) {
    final scale = pow(10, weighingDecimals);
    return (grams * scale).round() / scale;
  }
}

enum WeightBasis { raw, cooked }

enum PackageKind { bag, packet, jar, can, bottle }

/// How a food is sold, to turn grams into something to put in the trolley.
class Package {
  const Package({
    required this.kind,
    required this.grams,
    required this.sizeLabel,
  });

  final PackageKind kind;
  final double grams;

  /// As printed on the shelf, like "12 kg" or "50 cl".
  final String sizeLabel;
}

class Food {
  const Food({
    required this.name,
    required this.category,
    required this.rawKcalPer100g,
    this.cookedToRawWeightRatio = 1,
    this.priceCentsPerKg,
    this.package,
  });

  final String name;
  final FoodCategory category;
  final double rawKcalPer100g;

  /// Cooked weight divided by raw weight: 0.75 for meat that loses water,
  /// 2.8 for rice that absorbs it.
  final double cookedToRawWeightRatio;

  /// Price of one kilogram as bought, before cooking.
  final int? priceCentsPerKg;

  /// Absent for what is bought by weight, like meat.
  final Package? package;

  double get cookedKcalPer100g => rawKcalPer100g / cookedToRawWeightRatio;

  double kcalPer100g(WeightBasis basis) => switch (basis) {
    WeightBasis.raw => rawKcalPer100g,
    WeightBasis.cooked => cookedKcalPer100g,
  };

  double energyOf(double grams, WeightBasis basis) =>
      grams * kcalPer100g(basis) / _densityReferenceGrams;

  double rawGramsFor(double energy) =>
      energy * _densityReferenceGrams / rawKcalPer100g;
}

/// A weighed quantity of one food.
class Portion {
  const Portion({
    required this.food,
    required this.grams,
    this.basis = WeightBasis.raw,
  });

  final Food food;
  final double grams;
  final WeightBasis basis;

  double get energy => food.energyOf(grams, basis);
}
