import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/daily_ration.dart';
import '../domain/feeding_setup.dart';
import '../domain/food.dart';
import '../domain/ration_settings.dart';
import '../domain/vet_recipe.dart';

part 'feeding_repository.g.dart';

/// The only dog with a prescription until recipes can be typed in.
const charlyDogId = 'charly';

/// About 460 g: oil weighs 0.92 g per millilitre.
const _halfLitreBottle = Package(
  kind: PackageKind.bottle,
  grams: 460,
  sizeLabel: '50 cl',
);

const _hillsKibble = Food(
  name: "Croquettes Hill's i/d",
  category: FoodCategory.kibble,
  rawKcalPer100g: 360,
  priceCentsPerKg: 668,
  package: Package(kind: PackageKind.bag, grams: 12000, sizeLabel: '12 kg'),
);
const _chicken = Food(
  name: 'Poulet',
  category: FoodCategory.meat,
  rawKcalPer100g: 110,
  cookedToRawWeightRatio: 0.75,
);
const _turkey = Food(
  name: 'Dinde',
  category: FoodCategory.meat,
  rawKcalPer100g: 105,
  cookedToRawWeightRatio: 0.75,
  priceCentsPerKg: 997,
);
const _rice = Food(
  name: 'Riz',
  category: FoodCategory.starch,
  rawKcalPer100g: 350,
  cookedToRawWeightRatio: 2.8,
  priceCentsPerKg: 154,
  package: Package(kind: PackageKind.packet, grams: 1000, sizeLabel: '1 kg'),
);
const _pasta = Food(
  name: 'Pâtes',
  category: FoodCategory.starch,
  rawKcalPer100g: 355,
  cookedToRawWeightRatio: 2.75,
  package: Package(kind: PackageKind.packet, grams: 1000, sizeLabel: '1 kg'),
);
const _greenBeans = Food(
  name: 'Haricots verts',
  category: FoodCategory.vegetable,
  rawKcalPer100g: 25,
  priceCentsPerKg: 250,
  package: Package(kind: PackageKind.can, grams: 440, sizeLabel: '440 g'),
);
const _rapeseedOil = Food(
  name: 'Huile de colza',
  category: FoodCategory.oil,
  rawKcalPer100g: 900,
  priceCentsPerKg: 300,
  package: _halfLitreBottle,
);
const _salmonOil = Food(
  name: 'Huile de saumon',
  category: FoodCategory.oil,
  rawKcalPer100g: 900,
  priceCentsPerKg: 1900,
  package: _halfLitreBottle,
);
const _vitI5 = Food(
  name: "Vit'i5",
  category: FoodCategory.supplement,
  rawKcalPer100g: 0,
  priceCentsPerKg: 5475,
  package: Package(kind: PackageKind.jar, grams: 600, sizeLabel: '600 g'),
);
const _taurine = Food(
  name: 'Taurine',
  category: FoodCategory.supplement,
  rawKcalPer100g: 0,
);
const _lCarnitine = Food(
  name: 'L-carnitine',
  category: FoodCategory.supplement,
  rawKcalPer100g: 0,
);

/// Recipe 2 of the vet's email, with the oils she asked to add.
const _vetRecipe = VetRecipe(
  name: 'Ration 2',
  meat: Portion(food: _turkey, grams: 400, basis: WeightBasis.cooked),
  starch: Portion(food: _pasta, grams: 780, basis: WeightBasis.cooked),
  vegetable: Portion(food: _greenBeans, grams: 125, basis: WeightBasis.cooked),
  oils: [
    Portion(food: _rapeseedOil, grams: 20),
    Portion(food: _salmonOil, grams: 5),
  ],
  supplement: Portion(food: _vitI5, grams: 24),
);

/// 1498 kcal is the intake Charly tolerates without regurgitating: more
/// volume is not an option for him, whatever the formulas say. Vit'i5 is
/// lowered from the prescribed 24 g, above the brand's dose, because kibble
/// already brings part of the minerals.
const _defaultSettings = RationSettings(
  dailyEnergyTarget: 1498,
  kibbleGramsPerDay: 120,
  supplementGrams: 7,
);

/// Foods and prescriptions written in the code until they can be typed in:
/// only Charly has a prescription.
class FeedingRepository {
  const FeedingRepository();

  /// As written in the vet's email.
  VetRecipe? recipeFor(String dogId) =>
      dogId == charlyDogId ? _vetRecipe : null;

  List<String> instructionsFor(String dogId) => dogId == charlyDogId
      ? const [
          "Tout cuire à l'eau.",
          'Les haricots verts peuvent être remplacés par 125\u00A0g de petits '
              'pois carottes égouttés.',
        ]
      : const [];

  /// Charly's settings before anything was changed in the app.
  RationSettings get defaultSettings => _defaultSettings;

  /// How a dog is fed until it is changed: Charly gets his homemade ration
  /// and Hill's i/d. Dogs created before the feeding question default to a
  /// homemade ration.
  FeedingSetup defaultFeedingSetupFor(String dogId) => dogId == charlyDogId
      ? const FeedingSetup(
          style: FeedingStyle.homemadeWithKibble,
          kibble: _hillsKibble,
        )
      : const FeedingSetup(style: FeedingStyle.homemade);

  /// The stored kibble only keeps a name and an energy: when they match a
  /// kibble written here, its price and bag come back with it.
  Food withKnownDetails(Food kibble) =>
      kibble.name == _hillsKibble.name &&
          kibble.rawKcalPer100g == _hillsKibble.rawKcalPer100g
      ? _hillsKibble
      : kibble;

  /// Null while the dog has no recipe. [kibble], when given, is weighed from
  /// the settings.
  FeedingPlan? planFor(
    String dogId,
    RationSettings settings, {
    required int mealsPerDay,
    Food? kibble,
  }) {
    final recipe = recipeFor(dogId);
    if (recipe == null) return null;
    return FeedingPlan(
      dailyEnergyTarget: settings.dailyEnergyTarget,
      recipe: recipe.withSupplementGrams(settings.supplementGrams),
      mealsPerDay: mealsPerDay,
      kibble: kibble == null
          ? null
          : Portion(food: kibble, grams: settings.kibbleGramsPerDay),
      fixedDoseSupplements: const [
        Portion(food: _taurine, grams: 1),
        Portion(food: _lCarnitine, grams: 2.5),
      ],
    );
  }

  /// Bought according to what the shop has, the first one by default.
  List<Food> get meats => const [_turkey, _chicken];

  FoodChoice foodChoiceWith({required Food meat}) =>
      FoodChoice(meat: meat, starch: _rice, vegetable: _greenBeans);
}

@Riverpod(keepAlive: true)
FeedingRepository feedingRepository(Ref ref) => const FeedingRepository();
