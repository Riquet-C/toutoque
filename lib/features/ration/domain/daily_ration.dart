import 'package:collection/collection.dart';

import 'food.dart';
import 'vet_recipe.dart';

/// Vit'i5 manufacturer dose: 4 g for 100 to 150 g of raw meat.
const _supplementGramsPerDoseStep = 4.0;
const _rawMeatGramsPerDoseStepAtMost = 150.0;
const _rawMeatGramsPerDoseStepAtLeast = 100.0;

const _gramsPerKg = 1000;

typedef GramRange = ({double min, double max});

/// What does not change from one day to the next.
class FeedingPlan {
  const FeedingPlan({
    required this.dailyEnergyTarget,
    required this.recipe,
    required this.mealsPerDay,
    this.kibble,
    this.fixedDoseSupplements = const [],
  });

  /// Kibble included, in kcal.
  final double dailyEnergyTarget;
  final VetRecipe recipe;
  final int mealsPerDay;
  final Portion? kibble;

  /// Optional supplements given at the same dose whatever the kibble share,
  /// such as taurine or L-carnitine capsules.
  final List<Portion> fixedDoseSupplements;
}

/// The foods picked for the day, each one replacing the recipe's food of the
/// same category.
class FoodChoice {
  const FoodChoice({
    required this.meat,
    required this.starch,
    required this.vegetable,
    this.forcedVegetableServedGrams,
  });

  final Food meat;
  final Food starch;
  final Food vegetable;

  /// When set, the vegetable stops following the recipe's energy split and
  /// meat and starch fill what is left.
  final double? forcedVegetableServedGrams;
}

class RationLine {
  const RationLine({
    required this.food,
    required this.rawGrams,
    required this.servedGrams,
    required this.energy,
  });

  factory RationLine.fromRawGrams(Food food, double rawGrams) => RationLine(
    food: food,
    rawGrams: rawGrams,
    servedGrams: rawGrams * food.cookedToRawWeightRatio,
    energy: food.energyOf(rawGrams, WeightBasis.raw),
  );

  factory RationLine.fromServedGrams(Food food, double servedGrams) =>
      RationLine.fromRawGrams(food, servedGrams / food.cookedToRawWeightRatio);

  factory RationLine.forEnergy(Food food, double energy) =>
      RationLine.fromRawGrams(food, food.rawGramsFor(energy));

  final Food food;

  /// Weight as bought and weighed before cooking.
  final double rawGrams;

  /// Weight once cooked, as put in the bowl.
  final double servedGrams;
  final double energy;

  int? get rawCostCents {
    final priceCentsPerKg = food.priceCentsPerKg;
    if (priceCentsPerKg == null) return null;
    return (rawGrams / _gramsPerKg * priceCentsPerKg).round();
  }

  RationLine times(int days) => RationLine(
    food: food,
    rawGrams: rawGrams * days,
    servedGrams: servedGrams * days,
    energy: energy * days,
  );

  double daysCoveredBy(double containerGrams) => containerGrams / rawGrams;
}

/// What a dog eats in a day, whatever feeds it.
abstract interface class Ration {
  int get mealsPerDay;
  List<RationLine> get lines;

  /// Cooked together and frozen as one box a day.
  List<RationLine> get homemadeLines;
}

/// The vet recipe scaled down to the energy left once kibble is counted.
class DailyRation implements Ration {
  const DailyRation._({
    required this.scaleFactor,
    required this.mealsPerDay,
    required this.kibble,
    required this.meat,
    required this.starch,
    required this.vegetable,
    required this.oils,
    required this.supplement,
    required this.fixedDoseSupplements,
  });

  /// Oils and supplement follow the recipe's scale factor. The vegetable
  /// keeps the recipe's vegetable energy, unless its grams are forced. Meat
  /// and starch share the rest with the recipe's meat to starch energy ratio.
  factory DailyRation.compute(FeedingPlan plan, FoodChoice choice) {
    final recipe = plan.recipe;
    final kibble = plan.kibble;
    final fixedDoseSupplements = [
      for (final supplement in plan.fixedDoseSupplements)
        RationLine.fromRawGrams(supplement.food, supplement.grams),
    ];
    final homemadeEnergy =
        plan.dailyEnergyTarget -
        (kibble?.energy ?? 0) -
        fixedDoseSupplements.map((supplement) => supplement.energy).sum;
    final scaleFactor = homemadeEnergy / recipe.totalEnergy;

    final oils = [
      for (final oil in recipe.oils)
        RationLine.fromRawGrams(oil.food, oil.grams * scaleFactor),
    ];
    final vegetable = _vegetableLine(recipe, choice, scaleFactor);
    final meatAndStarchEnergy =
        homemadeEnergy - oils.map((oil) => oil.energy).sum - vegetable.energy;
    final meatEnergy = meatAndStarchEnergy * recipe.meatShareOfMeatAndStarch;

    return DailyRation._(
      scaleFactor: scaleFactor,
      mealsPerDay: plan.mealsPerDay,
      kibble: kibble == null
          ? null
          : RationLine.fromRawGrams(kibble.food, kibble.grams),
      meat: RationLine.forEnergy(choice.meat, meatEnergy),
      starch: RationLine.forEnergy(
        choice.starch,
        meatAndStarchEnergy - meatEnergy,
      ),
      vegetable: vegetable,
      oils: oils,
      supplement: RationLine.fromRawGrams(
        recipe.supplement.food,
        recipe.supplement.grams * scaleFactor,
      ),
      fixedDoseSupplements: fixedDoseSupplements,
    );
  }

  static RationLine _vegetableLine(
    VetRecipe recipe,
    FoodChoice choice,
    double scaleFactor,
  ) {
    final forcedServedGrams = choice.forcedVegetableServedGrams;
    if (forcedServedGrams != null) {
      return RationLine.fromServedGrams(choice.vegetable, forcedServedGrams);
    }
    return RationLine.forEnergy(
      choice.vegetable,
      recipe.vegetable.energy * scaleFactor,
    );
  }

  final double scaleFactor;
  @override
  final int mealsPerDay;
  final RationLine? kibble;
  final RationLine meat;
  final RationLine starch;
  final RationLine vegetable;
  final List<RationLine> oils;
  final RationLine supplement;
  final List<RationLine> fixedDoseSupplements;

  @override
  List<RationLine> get lines => [
    ?kibble,
    meat,
    starch,
    vegetable,
    ...oils,
    supplement,
    ...fixedDoseSupplements,
  ];

  double get totalEnergy => lines.map((line) => line.energy).sum;

  @override
  List<RationLine> get homemadeLines => [meat, starch, vegetable];

  double get homemadeServedGrams =>
      homemadeLines.map((line) => line.servedGrams).sum;

  double servedGramsPerMeal(RationLine line) => line.servedGrams / mealsPerDay;

  double rawMeatGramsPerKgBodyWeight(double bodyWeightKg) =>
      meat.rawGrams / bodyWeightKg;

  /// Dose the manufacturer would give for this much meat in a fully homemade
  /// diet. With kibble, the scaled dose served falls below it.
  GramRange get supplementManufacturerDoseRange => (
    min:
        meat.rawGrams *
        _supplementGramsPerDoseStep /
        _rawMeatGramsPerDoseStepAtMost,
    max:
        meat.rawGrams *
        _supplementGramsPerDoseStep /
        _rawMeatGramsPerDoseStepAtLeast,
  );
}
