import 'package:collection/collection.dart';

import 'food.dart';

/// Beyond this relative gap between the computed energy and the vet's figure,
/// a raw or cooked weight was most likely misread.
const _calibrationTolerance = 0.05;

/// A homemade recipe as prescribed by the vet, without kibble.
///
/// The ration keeps its energy split between categories, not its grams, so
/// any meat, starch or vegetable can stand in for the prescribed one.
class VetRecipe {
  const VetRecipe({
    required this.name,
    required this.meat,
    required this.starch,
    required this.vegetable,
    required this.oils,
    required this.supplement,
  });

  final String name;
  final Portion meat;
  final Portion starch;
  final Portion vegetable;
  final List<Portion> oils;
  final Portion supplement;

  double get foodsEnergy => meat.energy + starch.energy + vegetable.energy;

  double get oilsEnergy => oils.map((oil) => oil.energy).sum;

  double get totalEnergy => foodsEnergy + oilsEnergy;

  /// The share of the foods' energy one of them brings, oils left out.
  double energyShareOf(Portion portion) => portion.energy / foodsEnergy;

  VetRecipe withSupplementGrams(double grams) => VetRecipe(
    name: name,
    meat: meat,
    starch: starch,
    vegetable: vegetable,
    oils: oils,
    supplement: Portion(
      food: supplement.food,
      grams: grams,
      basis: supplement.basis,
    ),
  );

  double get meatShareOfMeatAndStarch =>
      meat.energy / (meat.energy + starch.energy);

  /// Vets often announce the energy of the foods alone, oils left out.
  double calibrationGap(double announcedKcal) =>
      foodsEnergy / announcedKcal - 1;

  bool isCalibratedWith(double announcedKcal) =>
      calibrationGap(announcedKcal).abs() <= _calibrationTolerance;
}
